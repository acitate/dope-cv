#!/usr/bin/env python3
"""Render modern-cv 0.11.0 sample documents as visual baselines.

Usage: scripts/render-baselines.py /path/to/modern-cv-source

Renders four sets into docs/baselines/:
  resume-*.png, coverletter-*.png              the upstream sample files as shipped
  resume-defaults-*.png, coverletter-defaults-*.png
      the same content with modern-cv's default options (footer on, A4,
      default separators, default font), which dope-cv's defaults must match.
Requires the cached package @preview/modern-cv:0.11.0.
"""
import shutil, subprocess, sys, tempfile
from pathlib import Path

DATE = "datetime(year: 2026, month: 12, day: 25)"
out = Path(__file__).resolve().parent.parent / "docs" / "baselines"
src = Path(sys.argv[1]) / "template"

def strip(text, lines):
    for line in lines:
        assert line in text, line
        text = text.replace(line, "")
    return text

with tempfile.TemporaryDirectory() as tmp:
    tmp = Path(tmp)
    shutil.copytree(src, tmp, dirs_exist_ok=True)
    r = (tmp / "resume.typ").read_text()
    r = strip(r, ['  date: datetime.today().display(),\n', '  show-footer: false,\n',
                  '  show-address-icon: true,\n', '  paper-size: "us-letter",\n',
                  '  contact-items-separator: box[#h(2pt)#text("|")#h(2pt)],\n'])
    (tmp / "resume-defaults.typ").write_text(
        r.replace("#show: resume.with(", f"#show: resume.with(\n  date: {DATE},"))
    c = (tmp / "coverletter.typ").read_text()
    c = strip(c, ['  font: "Times New Roman",\n', '  show-footer: false,\n',
                  '  show-address-icon: true,\n', '  closing: [],\n',
                  '  paper-size: "us-gov-legal",\n'])
    c = c.replace("#show: coverletter.with(", f"#show: coverletter.with(\n  date: {DATE},")
    c = c.replace("#hiring-entity-info(", f"#hiring-entity-info(\n  date: {DATE},")
    (tmp / "coverletter-defaults.typ").write_text(c)
    out.mkdir(parents=True, exist_ok=True)
    for name in ["resume", "coverletter", "resume-defaults", "coverletter-defaults"]:
        subprocess.run(["typst", "compile", "--ppi", "100", str(tmp / f"{name}.typ"),
                        str(out / f"{name}-{{p}}.png")], check=True)
