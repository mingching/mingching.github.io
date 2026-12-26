#!/usr/bin/env python3
"""Build the public static site from the CV, reviewed files and HTML templates."""
from __future__ import annotations

import argparse
from collections import Counter
from datetime import datetime, timezone
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from urllib.parse import urlsplit, unquote
from xml.etree import ElementTree as ET

import yaml
from jinja2 import Environment, FileSystemLoader
from markupsafe import Markup, escape

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
CV_FILES = ("README.md", "chang.bib", "cv.bst", "cv_after_publications.tex",
            "cv_before_publications.tex", "cv_chang.tex", "publications.tex")
PUBLIC_DATA = ("chang.bib", "crossref_date_cache.json", "publication_pdf_links.json")
# Preserve the five original script URLs without exposing new local tooling.
PUBLIC_SCRIPTS = ("build_publication_data.py", "enrich_bib_dates.py", "migrate_legacy_bib.py",
                  "normalize_bib_titles.py", "rekey_publication_bib.py")


def load(name):
    path = DATA / name
    text = path.read_text(encoding="utf-8-sig")
    return json.loads(text) if path.suffix == ".json" else yaml.safe_load(text)


def grouped(rows, key):
    groups = {}
    for row in rows:
        groups.setdefault(str(row[key]), []).append(row)
    return groups


def annual(rows):
    return dict(sorted(grouped(rows, "year").items(), reverse=True))


def counts(rows):
    return [{"year": year, "count": len(items)} for year, items in annual(rows).items()]


def context():
    site = load("site.yml")
    records = load("bib_publications.json")["publications"]
    stats = load("publication_stats.yml")
    patents = [r for r in records if r["entry_type"] == "patent"]
    papers = [r for r in records if r["entry_type"] != "patent"]
    formal = [p for p in papers if not p.get("additional_record")]
    published = [p for p in formal if not p.get("awaiting_year")]
    disclosures = load("patent_disclosures.yml")
    teaching = load("teaching.yml")
    references = {}
    for r in records:
        references.setdefault(r["title"], r)
    by_country = {}
    for country in ("US", "Taiwan", "China"):
        items = [r for r in patents if country in r["jurisdictions"]]
        by_country[country] = (len(items), annual(items))
    years = load("publication_year_counts.yml")
    if {str(r["year"]): r["count"] for r in years} != Counter(p["year"] for p in published):
        raise ValueError("Publication counts by year disagree with the CV")
    scholar = load("scholar_stats.yml")
    return dict(
        site=site, author=site["author"], navigation=load("navigation.yml")["main"],
        stats=stats, scholar=scholar, citations=int(scholar["citations"]),
        selected=grouped(load("publications.yml"), "category"), publication_year_counts=years,
        journal_year_counts=load("journal_publication_year_counts.yml"),
        patent_year_counts=counts(patents), disclosure_year_counts=counts(disclosures),
        patent_groups=by_country, disclosures=annual(disclosures), disclosure_count=len(disclosures),
        in_press=[p for p in formal if p.get("awaiting_year")], by_year=annual(published),
        by_topic=grouped(formal, "category"), additional=grouped(
            [p for p in papers if p.get("additional_record")], "additional_record"),
        journals=[p for p in formal if p["entry_type"] == "article"],
        prestigious=[p for p in formal if p.get("cv_section") ==
                     "Prestigious Peer-Reviewed Conference and Workshop Publications"],
        abstracts=[p for p in formal if p.get("cv_section") == "Peer-Reviewed Short/Abstract Publications"],
        resources=load("paper_resources.yml"), references=references, teaching=teaching,
        course_total=sum(len(t["courses"]) for t in teaching), service=load("service.yml"),
        paper_count=len(papers),
    )


def bold_names(text):
    # Only the author's **bold** notation is interpreted. Escape all other HTML.
    return Markup(re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", str(escape(text))))


def copy_assets(out):
    def copy(src, dst=None):
        source = ROOT / src
        target = out / (dst or src)
        if not source.resolve().is_relative_to(ROOT) or not target.resolve().is_relative_to(out):
            raise ValueError(f"Invalid public path: {src}")
        if target.exists() or source.is_symlink():
            raise ValueError(f"Duplicate public path or symbolic link: {src}")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)

    for name in ("CV_Ming-Ching_Chang.pdf", "run_server.sh", "assets/js/main.min.js",
                 "assets/js/theme.js", "assets/js/collapse.js"):
        copy(name)
    for directory, extensions in (
        ("assets/css", {".css"}), ("assets/fonts", {".woff", ".woff2", ".eot", ".svg", ".ttf"}),
        ("images", {".ico", ".jpg", ".jpeg", ".png", ".svg", ".gif", ".mp4", ".webmanifest", ".webp"}),
    ):
        for path in (ROOT / directory).iterdir():
            if path.is_file() and path.suffix.lower() in extensions and not path.name.startswith("."):
                copy(path.relative_to(ROOT))

    copy("images/mcc_name_160.jpg", "mcc_name_160.jpg")
    for name in PUBLIC_DATA:
        copy(f"data/{name}")
    # Keep existing download URLs after moving the Windows tools out of _CV.
    for name in ("bat_print.bat", "publication_counts.ps1"):
        copy(f"scripts/{name}", f"CV/{name}")
    for name in CV_FILES:
        copy(f"_CV/{name}", f"CV/{name}")
    for name in PUBLIC_SCRIPTS:
        copy(f"scripts/{name}")

    files = load("paper_files.json")
    for name, aliases in files["papers"].items():
        if not aliases:
            copy(f"_Papers/{name}")
        for alias in aliases:
            copy(f"_Papers/{name}", f"assets/papers/{alias}")
    for name, alias in files["thumbnails"].items():
        if not all(re.fullmatch(r"[\w.-]+\.(?:jpg|png|webp)", s, re.I) for s in (name, alias)):
            raise ValueError(f"Invalid thumbnail mapping: {name}")
        copy(f"images/{name}", f"images/papers/{alias}")


def metadata(out, site):
    home = site["url"].rstrip("/") + "/"
    now = datetime.now(timezone.utc).isoformat(timespec="seconds")
    feed = ET.Element("feed", xmlns="http://www.w3.org/2005/Atom")
    ET.SubElement(feed, "link", href=home+"feed.xml", rel="self", type="application/atom+xml")
    ET.SubElement(feed, "link", href=home, rel="alternate", type="text/html")
    ET.SubElement(feed, "updated").text = now
    ET.SubElement(feed, "id").text = home+"feed.xml"
    ET.SubElement(feed, "title", type="html").text = site["title"]
    ET.SubElement(feed, "subtitle").text = site["description"]
    author = ET.SubElement(feed, "author")
    for field in ("name", "email", "uri"):
        ET.SubElement(author, field).text = site["author"][field]
    ET.ElementTree(feed).write(out/"feed.xml", encoding="utf-8", xml_declaration=True)
    sitemap = ET.Element("urlset", xmlns="http://www.sitemaps.org/schemas/sitemap/0.9")
    for rel in [""] + sorted(p.relative_to(out).as_posix() for p in out.rglob("*.pdf")):
        ET.SubElement(ET.SubElement(sitemap, "url"), "loc").text = home+rel
    ET.ElementTree(sitemap).write(out/"sitemap.xml", encoding="utf-8", xml_declaration=True)
    (out/"robots.txt").write_text(f"Sitemap: {home}sitemap.xml\n", encoding="utf-8")
    redirects = {"/about/": home, "/about.html": home}
    (out/"redirects.json").write_text(json.dumps(redirects, separators=(",", ":")), encoding="utf-8")


def build(out):
    data = context()
    copy_assets(out)
    env = Environment(loader=FileSystemLoader(ROOT / "templates"), autoescape=True)
    env.filters["bold_names"] = bold_names
    env.filters["json_attr"] = lambda obj: json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
    env.globals["version"] = lambda path: sha256((out / path).read_bytes()).hexdigest()[:12]
    page = env.get_template("index.html").render(**data)
    if page.count('class="all-publication-item"') != data["paper_count"]:
        raise ValueError("Missing or duplicate publication rows")
    for url in re.findall(r'(?:href|src)="([^"]+)"', page):
        path = urlsplit(url)
        if not path.netloc and not path.scheme and path.path not in ("", "/"):
            if not (out / unquote(path.path).lstrip("/")).is_file():
                raise ValueError(f"Missing local asset: {url}")
    (out / "index.html").write_text(page, encoding="utf-8", newline="\n")
    redirect = env.get_template("redirect.html").render(site=data["site"])
    (out / "about").mkdir()
    for name in ("about/index.html", "about.html"):
        (out / name).write_text(redirect, encoding="utf-8", newline="\n")
    metadata(out, data["site"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT/"build",
                        help="Dedicated output folder named build")
    parser.add_argument("--check", action="store_true", help="Require the tracked catalog to be current")
    args = parser.parse_args()
    dest = args.output.absolute()
    if (dest.name != "build" or dest.is_symlink() or dest.resolve() != dest
            or ROOT.is_relative_to(dest) or (dest.exists() and not dest.is_dir())):
        parser.error("Choose a separate, non-linked directory named build")
    marker = dest / ".site-output"
    if dest.exists() and any(dest.iterdir()) and (not marker.is_file() or marker.is_symlink() or
            marker.read_text(encoding="utf-8").strip() != "Generated by build_website.py"):
        parser.error(f"Refusing to replace an unmarked directory: {dest}")
    subprocess.run([sys.executable, "-B", "scripts/build_publication_data.py"] +
                   (["--check"] if args.check else []), cwd=ROOT, check=True)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent, prefix=".site-") as tmp:
        staging = Path(tmp) / "public"
        staging.mkdir()
        build(staging)
        (staging / ".site-output").write_text("Generated by build_website.py\n", encoding="utf-8")
        previous = Path(tmp) / "previous"
        if dest.exists():
            dest.rename(previous)
        try:
            staging.rename(dest)
        except OSError:
            if previous.exists():
                previous.rename(dest)
            raise
    print(f"Website ready at {dest}")


if __name__ == "__main__":
    main()
