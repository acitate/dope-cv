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
    # The shipped file must also be valid TOML.
    try:
        tomllib.loads((ROOT / "template" / "dope-cv.toml").read_text())
        record("coverage/toml-parses", True)
    except Exception as e:  # noqa: BLE001
        record("coverage/toml-parses", False, str(e))


# ── variants ───────────────────────────────────────────────────────────────
def suite_variants():
    (OUT / "variants").mkdir(parents=True, exist_ok=True)
    for path in sorted((ROOT / "tests" / "variants").glob("*.typ")):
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


SUITES = [("config", suite_config), ("errors", suite_errors), ("coverage", suite_coverage),
          ("variants", suite_variants), ("template", suite_template),
          ("examples", suite_examples), ("source", suite_source)]

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in SUITES:
        if wanted(name):
            fn()
    failed = [r for r in results if not r[1]]
    print(f"\n{len(results) - len(failed)} passed, {len(failed)} failed")
    sys.exit(1 if failed else 0)
