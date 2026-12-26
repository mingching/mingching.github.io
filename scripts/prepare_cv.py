"""Bind a review PDF to its LaTeX inputs and prepare only CV-derived data."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ROOT / "_CV"
GENERATED = ("bib_publications.json", "publication_year_counts.yml",
             "journal_publication_year_counts.yml", "publication_stats.yml")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def status(*paths):
    return subprocess.check_output(
        ["git", "status", "--porcelain", "-uall", "--", *paths], cwd=ROOT
    ).strip()


def prepare_data(apply):
    inputs = ["scripts/build_publication_data.py", "_Papers/.gitignore", "data",
              *[f":(exclude)data/{name}" for name in GENERATED]]
    if status(*inputs):
        raise SystemExit("Review pending website data or build inputs separately first.")
    temp = Path(os.environ.get("MING_SITE_WORK", r"G:\Codex\Temp\mingching-website"))
    temp.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=temp.resolve()) as out:
        subprocess.run([sys.executable, "-B", "scripts/build_publication_data.py",
                        "--output-dir", out], cwd=ROOT, check=True)
        changes = {}
        for name in GENERATED:
            path = ROOT / "data" / name
            text = (Path(out) / name).read_text(encoding="utf8")
            if not path.is_file() or path.read_text(encoding="utf8") != text:
                if status("data/" + name):
                    raise SystemExit(f"Review conflicting generated file first: {name}")
                changes[path] = text
            if path in changes or status("data/" + name):
                print("CV publication data:", name)
        if apply:
            for path, text in changes.items():
                path.write_text(text, encoding="utf8", newline="\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("record", "check", "apply"))
    parser.add_argument("folder", type=Path)
    args = parser.parse_args()
    pdf = args.folder / "cv_chang.pdf"
    stamp = args.folder / "cv_chang.review.json"
    if not pdf.is_file() or not pdf.read_bytes().startswith(b"%PDF-"):
        raise SystemExit("Missing or invalid review PDF.")
    state = {p.name: digest(p) for p in sorted(SOURCES.iterdir())
             if p.suffix.lower() in {".tex", ".bib", ".bst", ".sty", ".cls"}}
    state[pdf.name] = digest(pdf)
    if args.mode == "record":
        stamp.write_text(json.dumps(state, indent=2) + "\n", encoding="utf8")
        return
    if not stamp.is_file() or json.loads(stamp.read_text(encoding="utf8")) != state:
        raise SystemExit("Rebuild and review cv_chang.pdf before publishing.")
    prepare_data(args.mode == "apply")


if __name__ == "__main__":
    main()
