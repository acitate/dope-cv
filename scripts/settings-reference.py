#!/usr/bin/env python3
"""Generate docs/settings-reference.md from template/dope-cv.toml.

The TOML file is the single source of truth: every setting, its default, and
its allowed values (the trailing comment) come from there.
Usage: scripts/settings-reference.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXT_KEYS = {"font-family", "font-weight", "font-style", "font-stretch", "size", "color",
             "letter-spacing", "letter-case"}
table_re = re.compile(r"^(#\s*)?\[([a-z0-9.-]+)\]\s*$")
key_re = re.compile(r"^(#\s*)?([a-z][a-z0-9-]*)\s*=\s*(.+?)(?:\s{2,}#\s*(.*))?$")

sections, table, pending = [], None, []
for raw in (ROOT / "template" / "dope-cv.toml").read_text().splitlines():
    line = raw.strip()
    m = table_re.match(line)
    if m:
        # The comment lines right above a table header describe the table.
        table = {"name": m.group(2), "intro": " ".join(pending), "keys": []}
        sections.append(table)
        pending = []
        continue
    m = key_re.match(line)
    if m and table is not None:
        table["keys"].append({"key": m.group(2), "default": m.group(3).strip(),
                              "inherited": bool(m.group(1)), "doc": m.group(4) or ""})
        pending = []
        continue
    if line.startswith("# ") and not line.startswith(("# ═", "# Inherited")):
        pending.append(line[2:])
    else:
        pending = []

out = ["# Settings reference", "",
       "Generated from `template/dope-cv.toml` by `scripts/settings-reference.py`; do not edit by hand.",
       "", "Every text part also accepts the eight [text settings](#text): "
       "`font-family`, `font-weight`, `font-style`, `font-stretch`, `size`, `color`, "
       "`letter-spacing`, `letter-case`. In the tables below, *inherited* means the "
       "line is commented out in the file and the value comes from a more general table.",
       "", "Any table can also be written under `[resume.…]` or `[cover-letter.…]` to apply to one document only.", ""]
doc_for = {}
for t in sections:
    for k in t["keys"]:
        if k["doc"]:
            doc_for[t["name"] + "." + k["key"]] = k["doc"]


def describe(table_name, k):
    """A key's own comment, or the comment of the key it inherits from."""
    if k["doc"]:
        return k["doc"]
    head, dot, rest = table_name.partition(".")
    if head.endswith("-entry"):
        return doc_for.get("entry" + dot + rest + "." + k["key"], "")
    return ""
for t in sections:
    name = t["name"]
    out.append(f"## `[{name}]`")
    out.append("")
    if t["intro"]:
        out.append(t["intro"])
        out.append("")
    own = [k for k in t["keys"] if not (k["key"] in TEXT_KEYS and name != "text" and k["inherited"])]
    text_set = [k for k in t["keys"] if k["key"] in TEXT_KEYS and not k["inherited"] and name != "text"]
    rows = [k for k in own if k not in text_set]
    if rows:
        out.append("| Setting | Default | Allowed values |")
        out.append("| --- | --- | --- |")
        for k in rows:
            doc = describe(name, k)
            shown = f"`{k['default']}`" + (" *(inherited)*" if k["inherited"] else "")
            out.append(f"| `{k['key']}` | {shown} | {doc.replace('|', chr(92) + '|')} |")
        out.append("")
    if not rows and not text_set:
        head, _, part = name.partition(".")
        source = f"[entry.{part}]" if head.endswith("-entry") and part else "[entry]" if head.endswith("-entry") else "the table above"
        out.append(f"Every setting is inherited from `{source}` (shown commented out in the file). Uncomment one to change it for this table only.")
        out.append("")
    if text_set:
        out.append("Text settings set here: " + ", ".join(f"`{k['key']} = {k['default']}`" for k in text_set) + ".")
        out.append("")
(ROOT / "docs" / "settings-reference.md").write_text("\n".join(out) + "\n")
print(f"{len(sections)} tables")
