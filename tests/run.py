#!/usr/bin/env python3
"""dope-cv test runner.

Usage: python3 tests/run.py [filter]

Suites:
  config      tests/config/*.typ compile; their `assert`s check resolved values.
  errors      tests/errors/*.typ must fail; stderr must contain the line(s)
              given in `// expect:` comments at the top of each file.
  coverage    every key in src/config/schema.typ appears in
              template/dope-cv.toml (active or commented out), and the reverse.
  variants    tests/variants/*.typ compile to PNG in tests/out/ for review.
  template    template/ and examples/*/ compile as a user would compile them,
              against a staged @preview/dope-cv:0.1.0; also with an empty TOML.
  examples    examples/*/ share identical .typ files.
  source      src/ has no styling literals outside config/ and no user-facing
              strings outside content/.

Exit status is non-zero if anything fails.
"""
import os, re, shutil, subprocess, sys, tempfile, tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "tests" / "out"
FILTER = sys.argv[1] if len(sys.argv) > 1 else ""
results = []


def record(name, ok, detail=""):
    results.append((name, ok, detail))
    print(("PASS " if ok else "FAIL ") + name + ("" if ok or not detail else "\n     " + detail.strip().replace("\n", "\n     ")))


def typst(*args, cwd=ROOT, package_path=None):
    cmd = ["typst", *args]
    if package_path:
        cmd[2:2] = ["--package-path", str(package_path)]
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)


def compile_file(path, out, fmt=None, root=ROOT, package_path=None):
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    args = ["compile", "--root", str(root), str(path), str(out)]
    if fmt == "png":
        args[1:1] = ["--ppi", "100"]
    return typst(*args, package_path=package_path)


def wanted(suite):
    return FILTER in suite or FILTER == ""


# ── config ─────────────────────────────────────────────────────────────────
def suite_config():
    for path in sorted((ROOT / "tests" / "config").glob("*.typ")):
        r = compile_file(path, OUT / "config" / (path.stem + ".pdf"))
        record(f"config/{path.name}", r.returncode == 0, r.stderr)


# ── errors ─────────────────────────────────────────────────────────────────
def suite_errors():
    for path in sorted((ROOT / "tests" / "errors").glob("*.typ")):
        expects = [m.group(1).strip() for m in re.finditer(r"^// expect: (.*)$", path.read_text(), re.M)]
        r = compile_file(path, OUT / "errors" / (path.stem + ".pdf"))
        if not expects:
            record(f"errors/{path.name}", False, "no `// expect:` line")
        elif r.returncode == 0:
            record(f"errors/{path.name}", False, "compiled without error")
        else:
            missing = [e for e in expects if e not in r.stderr]
            record(f"errors/{path.name}", not missing,
                   "missing: " + "; ".join(missing) + "\n" + r.stderr[:600])


# ── coverage ───────────────────────────────────────────────────────────────
KEY_LINE = re.compile(r"^(#\s*)?([a-z][a-z0-9-]*)\s*=\s")
TABLE_LINE = re.compile(r"^(#\s*)?\[([a-z0-9.-]+)\]\s*$")


def toml_key_paths(text):
    paths, table = set(), ""
    for line in text.splitlines():
        line = line.strip()
        m = TABLE_LINE.match(line)
        if m:
            table = m.group(2)
            paths.add(table)
            continue
        m = KEY_LINE.match(line)
        if m:
            paths.add(f"{table}.{m.group(2)}" if table else m.group(2))
    return paths


def schema_key_paths():
    r = typst("query", "--root", str(ROOT), str(ROOT / "tests" / "meta" / "schema-keys.typ"),
              "<schema-keys>", "--field", "value", "--one")
    if r.returncode != 0:
        raise RuntimeError(r.stderr)
    import json
    data = json.loads(r.stdout)
    return set(data["paths"]), set(data["maps"])


def suite_coverage():
    try:
        schema, maps = schema_key_paths()
    except RuntimeError as e:
        record("coverage/schema-query", False, str(e))
        return
    toml = toml_key_paths((ROOT / "template" / "dope-cv.toml").read_text())
    # Collapse open maps and drop per-document mirrors.
    reduced = set()
    for p in toml:
        if p.split(".")[0] in ("resume", "cover-letter"):
            continue
        for m in maps:
            if p.startswith(m + "."):
                p = m
        reduced.add(p)
    missing = sorted(schema - reduced)
    extra = sorted(reduced - schema)
    record("coverage/schema-keys-in-toml", not missing, "not in dope-cv.toml: " + ", ".join(missing))
    record("coverage/toml-keys-in-schema", not extra, "not in schema: " + ", ".join(extra))
    # Styling only: no URLs, email addresses, file paths, or sample names.
    text = (ROOT / "template" / "dope-cv.toml").read_text()
    found = re.findall(r"https?://\S+|www\.\S+|\b\S+\.(?:com|org|net|io)\b|\S+@\S+\.\S+|\S+\.(?:png|jpe?g|svg|pdf|typ)\b(?<!\*\.typ)|John|Smith", text)
    # Mentions of cv.typ and sections/*.typ point users to where content goes.
    found = [f for f in found if f not in ("sections/*.typ", "cv.typ")]
    record("coverage/toml-has-styling-only", not found, ", ".join(found))
    # The shipped file must also be valid TOML.
    try:
        tomllib.loads((ROOT / "template" / "dope-cv.toml").read_text())
        record("coverage/toml-parses", True)
    except Exception as e:  # noqa: BLE001
        record("coverage/toml-parses", False, str(e))


# ── variants ───────────────────────────────────────────────────────────────
def suite_variants():
    shutil.rmtree(OUT / "variants", ignore_errors=True)
    (OUT / "variants").mkdir(parents=True, exist_ok=True)
    for path in sorted(p for p in (ROOT / "tests" / "variants").glob("*.typ") if not p.name.startswith("_")):
        r = compile_file(path, OUT / "variants" / (path.stem + "-{p}.png"), fmt="png")
        record(f"variants/{path.name}", r.returncode == 0 and "warning" not in r.stderr, r.stderr)


# ── template & examples ────────────────────────────────────────────────────
def stage_package(tmp):
    dest = tmp / "packages" / "preview" / "dope-cv" / "0.1.0"
    dest.mkdir(parents=True)
    for item in ["typst.toml", "LICENSE", "src", "template"]:
        src = ROOT / item
        (shutil.copytree if src.is_dir() else shutil.copy)(src, dest / item)
    return tmp / "packages"


def compile_project(name, project, package_path, documents=("resume.typ", "cover-letter.typ"), png=False):
    for doc in documents:
        out = OUT / "projects" / name / (Path(doc).stem + ("-{p}.png" if png else ".pdf"))
        out.parent.mkdir(parents=True, exist_ok=True)
        r = compile_file(project / doc, out, fmt="png" if png else None, root=project, package_path=package_path)
        # The modern-cv equivalent asks for Times New Roman like modern-cv's
        # sample; a missing font is the only warning allowed.
        warnings = [l for l in r.stderr.splitlines() if l.startswith("warning")
                    and not (name.endswith("modern-cv-equivalent") and "unknown font family" in l)]
        record(f"template/{name}/{doc}", r.returncode == 0 and not warnings, r.stderr)


def suite_template():
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        pkg = stage_package(tmp)
        fresh = tmp / "fresh"
        shutil.copytree(ROOT / "template", fresh)
        compile_project("fresh", fresh, pkg, png=True)
        empty = tmp / "empty"
        shutil.copytree(ROOT / "template", empty)
        (empty / "dope-cv.toml").write_text("")
        compile_project("empty-toml", empty, pkg, png=True)
        for example in sorted((ROOT / "examples").glob("*/")):
            if (example / "cv.typ").exists():
                compile_project(f"example-{example.name}", example, pkg, png=True)


def suite_examples():
    examples = [e for e in sorted((ROOT / "examples").glob("*/")) if (e / "cv.typ").exists()
                and e.name != "modern-cv-equivalent"]
    if len(examples) < 3:
        record("examples/at-least-three", False, f"found {len(examples)}")
        return
    record("examples/at-least-three", True)
    def typ_files(d):
        return {p.relative_to(d): p.read_bytes() for p in d.rglob("*.typ")}
    first = typ_files(examples[0])
    for other in examples[1:]:
        same = typ_files(other) == first
        record(f"examples/{other.name}-same-typ-as-{examples[0].name}", same)
    tomls = [(e / "dope-cv.toml").read_bytes() for e in examples]
    record("examples/different-toml", len(set(tomls)) == len(tomls))


# ── source hygiene ─────────────────────────────────────────────────────────
STYLE_LITERAL = re.compile(
    r"""rgb\(|luma\(|cmyk\(|"\#[0-9a-fA-F]{3,8}"|"""
    r"""\b(?!0(?:\.0+)?(?:pt|em|mm)\b)\d+(?:\.\d+)?(?:pt|mm|cm|in|em)\b|"""
    r"""font:\s*"|\b(?:Roboto|Source Sans|Arial|Helvetica|Times)\b"""
)
STRING_LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')
# Strings outside content/ that are not user-facing text: identifiers, keys,
# option names, units of structure. A user-facing string has a space or a
# capital letter and is not a message to the developer (error messages are
# allowed per the brief and start with the file name).
ALLOWED_STRING = re.compile(r"^[a-z0-9_:/.#@?=&+-]*$|^[\s{}]*$|^dope-cv|^cv\.typ")
MARKUP_WORDS = re.compile(r"\[[^\]\[#]*[A-Za-z]+ [A-Za-z]+[^\]]*\]")
REGEX_CALL = re.compile(r'regex\("(?:[^"\\]|\\.)*"\)')


def suite_source():
    problems = []
    for path in sorted((ROOT / "src").rglob("*.typ")):
        rel = path.relative_to(ROOT / "src")
        top = rel.parts[0]
        for no, line in enumerate(path.read_text().splitlines(), 1):
            code = re.sub(r"//.*$", "", line) if not line.lstrip().startswith("///") else ""
            if top != "config" and STYLE_LITERAL.search(code):
                problems.append(f"style  {rel}:{no}: {line.strip()}")
            if top not in ("config", "content"):
                if MARKUP_WORDS.search(STRING_LITERAL.sub('""', code)):
                    problems.append(f"markup {rel}:{no}: {line.strip()}")
                for s in STRING_LITERAL.findall(REGEX_CALL.sub("", code)):
                    if s and not ALLOWED_STRING.match(s) and not s.startswith(("dope-cv", "cv.typ")):
                        problems.append(f"string {rel}:{no}: \"{s}\"")
    record("source/no-styling-or-strings-outside-config-content", not problems, "\n".join(problems))


# ── reach ──────────────────────────────────────────────────────────────────
# Each setting, changed alone, must change the rendered output. Some settings
# only act in a particular layout; PREREQUISITES switches to it first.
PREREQUISITES = {
    "page.column-gap": "[page]\ncolumns = 2\n",
    "header.picture-column-width": "",
    "header.picture.corner-radius": '[header.picture]\nshape = "rounded"\n',
    "header.address.icon": "[header.address]\nshow-icon = true\n",
    "section-heading.alignment": '[section-heading]\nlayout = "plain"\n',
    "section-heading.box-fill": '[section-heading]\nlayout = "boxed"\n',
    "section-heading.box-inset": '[section-heading]\nlayout = "boxed"\n',
    "section-heading.box-radius": '[section-heading]\nlayout = "boxed"\n[section-heading.rule]\nthickness = "3pt"\n',
    "section-heading.icon.color": '[section-heading.icon]\nname = "star"\n',
    "section-heading.icon.size": '[section-heading.icon]\nname = "star"\n',
    "section-heading.icon.gap": '[section-heading.icon]\nname = "star"\n',
    "certificates.columns": '[certificates]\nlayout = "grid"\n',
    "certificates.gutter": '[certificates]\nlayout = "grid"\n',
    "certificates.card-fill": '[certificates]\nlayout = "grid"\n',
    "certificates.card-border": '[certificates]\nlayout = "grid"\n',
    "certificates.card-inset": '[certificates]\nlayout = "grid"\n',
    "certificates.card-radius": '[certificates]\nlayout = "grid"\ncard-border = "2pt"\n',
    "certificates.icon.color": '[certificates.icon]\nname = "award"\n',
    "certificates.icon.size": '[certificates.icon]\nname = "award"\n',
    "certificates.icon.gap": '[certificates.icon]\nname = "award"\n',
    "skills.columns": '[skills]\nlayout = "grid"\n',
    "skills.tag-fill": '[skills]\nlayout = "tags"\n',
    "skills.tag-border": '[skills]\nlayout = "tags"\n',
    "skills.tag-inset": '[skills]\nlayout = "tags"\n',
    "skills.tag-radius": '[skills]\nlayout = "tags"\ntag-border = "2pt"\n',
    "skills.tag-spacing": '[skills]\nlayout = "tags"\n',
    "header.picture.alignment": '[header]\npicture-column-width = "8cm"\n',
    "header.picture.vertical-alignment": '[header]\nheight = "6cm"\n',
    "footer.right.letter-spacing": '[footer.right]\ncontent = "date"\n',
    "footer.right.letter-case": '[footer.right]\ncontent = "date"\n',
    # The installed Roboto has no italics; use a font that has them.
    "header.first-name.font-style": '[header.first-name]\nfont-family = "Libertinus Serif"\n',
    "header.last-name.font-style": '[header.last-name]\nfont-family = "Libertinus Serif"\n',
    # On A4 the following heading moves to the next page, where space is dropped.
    "certificates.space-below": '[page]\npaper = "a3"\n',
    "skills.space-below": '[page]\npaper = "a3"\n',
    "entry.separator": '[entry]\nlayout = "single-line"\n',
    "entry.date-column-width": '[entry]\nlayout = "date-column"\n',
    "entry.column-gutter": '[entry]\nlayout = "date-column"\n',
}
for kind in ("experience-entry", "education-entry", "project-entry"):
    for key in ("separator", "date-column-width", "column-gutter"):
        PREREQUISITES[f"{kind}.{key}"] = PREREQUISITES[f"entry.{key}"].replace("[entry]", f"[{kind}]")
# Settings whose effect cannot show in the sample documents, with the reason.
NO_VISIBLE_EFFECT = {
    "text.font-stretch": "the default fonts have no width variants",
    "paragraph.hyphenate": "no word in the sample needs hyphenation at this width",
    "paragraph.first-line-indent": "Typst does not indent the first paragraph after a heading, and the sample has no consecutive paragraphs outside entries",
    "page.footer-descent": "checked through footer position; see footer tests",
    "header.height": "auto is the default; see the cover-letter override",
    "section-heading.keep-with-next": "only matters at a page break",
    "entry.keep-together": "only matters at a page break",
    "letter.attachment-note.vertical-alignment": "covered by tests/variants/letter-variants.typ",
}
NO_VISIBLE_EFFECT["skills.category.hyphenate"] = "no category name is long enough to hyphenate"
NO_VISIBLE_EFFECT["skills.separator.letter-case"] = "the separator is punctuation, which has no case"
for kind in ("entry", "experience-entry", "education-entry", "project-entry"):
    NO_VISIBLE_EFFECT[f"{kind}.keep-together"] = "only matters at a page break"
    NO_VISIBLE_EFFECT[f"{kind}.bullet.letter-case"] = "the bullet is a symbol, which has no case"
    NO_VISIBLE_EFFECT[f"{kind}.bullet.letter-spacing"] = "tracking after a single symbol is not visible"
STRETCH_REASON = "no installed font has width variants; resolution is checked in tests/config"


def mutate(path, spec, current):
    kind = spec["kind"]
    leaf = path.split(".")[-1]
    if kind == "length":
        if current in ("auto", "none") or current is None:
            return "3cm" if "length" in leaf or "width" in leaf or "size" in leaf else "9pt"
        return "31pt" if not current.endswith("%") else "12%"
    if kind == "color":
        return "#ff00aa"
    if kind == "color-definition":
        return "#ff00aa"
    if kind == "stroke":
        return "3pt #ff00aa"
    if kind == "choice" and leaf == "font-style":
        return "normal" if current in ("italic", "oblique") else "italic"
    if kind == "choice" and leaf == "letter-case":
        return "normal" if current != "normal" else "uppercase"
    if kind == "choice":
        values = spec["values"]
        return values[(values.index(current) + 1) % len(values)] if current in values else values[0]
    if kind == "bool":
        return not current
    if kind == "int":
        return current - 1 if (current or 1) > 1 else 2
    if kind == "string":
        return {"paper": "a5", "page-number-format": "i"}.get(leaf, " ~X~ ")
    if kind == "ratio":
        return "60%"
    if kind == "hyphenate":
        return True
    if kind == "font-family":
        return "Libertinus Serif"
    if kind == "font-weight":
        return "light" if current in ("bold", "extrabold", "black", 700, 800, 900) else "black"
    if kind == "icon":
        return "star"
    if kind == "order":
        return list(reversed(current))[:-1] if current else spec["values"][:1]
    if kind == "rows":
        return [["date", "title"]]
    if kind == "map":
        return None
    raise ValueError(kind)


def toml_value(v):
    import json
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return str(v)
    return json.dumps(v, ensure_ascii=False)


def render(style, doc):
    """Returns (ok, bytes of all pages or the error text)."""
    with tempfile.TemporaryDirectory() as tmp:
        cmd = ["typst", "compile", "--root", str(ROOT), "--ppi", "40", "--input", f"style={style}",
               "--input", f"doc={doc}", str(ROOT / "tests" / "reach" / "doc.typ"), f"{tmp}/p-{{0p}}.png"]
        r = subprocess.run(cmd, capture_output=True)
        if r.returncode != 0:
            return False, r.stderr
        return True, b"".join(p.read_bytes() for p in sorted(Path(tmp).glob("p-*.png")))


def suite_reach():
    import json, hashlib
    r = typst("query", "--root", str(ROOT), str(ROOT / "tests" / "meta" / "schema-keys.typ"),
              "<schema-leaves>", "--field", "value", "--one")
    leaves = json.loads(r.stdout)
    defaults = tomllib.loads((ROOT / "template" / "dope-cv.toml").read_text())
    def lookup(path):
        node = defaults
        for part in path.split("."):
            if not isinstance(node, dict) or part not in node:
                return None
            node = node[part]
        return node
    def effective(path):
        value = lookup(path)
        kind, _, leaf = path.rpartition(".")
        if value is None and kind.split(".")[0].endswith("-entry"):
            value = lookup("entry." + path.split(".", 1)[1])
        if value is None and path.count(".") >= 1:
            value = lookup("text." + leaf)
        return value
    cache = {}
    def image(style, doc):
        key = (style, doc)
        if key not in cache:
            ok, out = render(style, doc)
            cache[key] = hashlib.sha1(out).hexdigest() if ok else "ERROR:" + out.decode(errors="replace")[:300]
        return cache[key]
    failures, skipped = [], 0
    for leaf in leaves:
        path, spec = leaf["path"], leaf["spec"]
        if FILTER and FILTER not in ("reach",) and FILTER not in path:
            continue
        if path in NO_VISIBLE_EFFECT or spec["kind"] == "map" or path.endswith(".font-stretch"):
            skipped += 1
            continue
        table, _, key = path.rpartition(".")
        if path.startswith(("colors.", "fonts.")):
            continue
        new = mutate(path, spec, effective(path))
        doc = "letter" if path.startswith("letter.") else "resume"
        base = PREREQUISITES.get(path, "")
        before = image(base, doc)
        after = image(base + f"\n[{table}]\n{key} = {toml_value(new)}\n" if f"[{table}]" not in base
                      else base.replace(f"[{table}]\n", f"[{table}]\n{key} = {toml_value(new)}\n", 1), doc)
        if before.startswith("ERROR") or after.startswith("ERROR"):
            failures.append(f"{path} = {toml_value(new)}: {(before if before.startswith('ERROR') else after)}")
        elif before == after:
            failures.append(f"{path} = {toml_value(new)}: output unchanged")
    for path in ("colors.accent", "colors.text", "colors.muted", "colors.strong", "colors.rule", "fonts.body", "fonts.display"):
        new = '"#ff00aa"' if path.startswith("colors") else '["Libertinus Serif"]'
        table, _, key = path.partition(".")
        if image("", "resume") == image(f"[{table}]\n{key} = {new}\n", "resume"):
            failures.append(f"{path}: output unchanged")
    record(f"reach/every-setting-changes-output ({len(leaves)} settings, {skipped} documented exceptions)",
           not failures, "\n".join(failures))


SUITES = [("config", suite_config), ("errors", suite_errors), ("coverage", suite_coverage),
          ("variants", suite_variants), ("template", suite_template),
          ("examples", suite_examples), ("source", suite_source), ("reach", suite_reach)]

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in SUITES:
        if wanted(name):
            fn()
    failed = [r for r in results if not r[1]]
    print(f"\n{len(results) - len(failed)} passed, {len(failed)} failed")
    sys.exit(1 if failed else 0)
