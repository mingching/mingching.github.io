#!/usr/bin/env python3
"""Build the website from CV citations, enriched with website links and full names."""
from __future__ import annotations

import argparse
import json
import re
from collections import Counter
from pathlib import Path


MONTH_NUMBERS = {"jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "jun": 6,
                 "jul": 7, "aug": 8, "sep": 9, "oct": 10, "nov": 11, "dec": 12}
MONTH_LABELS = {1: "Jan.", 2: "Feb.", 3: "Mar.", 4: "Apr.", 5: "May", 6: "Jun.",
                7: "Jul.", 8: "Aug.", 9: "Sep.", 10: "Oct.", 11: "Nov.", 12: "Dec."}
MONTH_NAMES = {1: ("jan", "january"), 2: ("feb", "february"), 3: ("mar", "march"),
               4: ("apr", "april"), 5: ("may",), 6: ("jun", "june"),
               7: ("jul", "july"), 8: ("aug", "august"), 9: ("sep", "sept", "september"),
               10: ("oct", "october"), 11: ("nov", "november"), 12: ("dec", "december")}


def bib_entries(text: str):
    start = 0
    while True:
        at = text.find("@", start)
        if at < 0:
            return
        begin = text.find("{", at)
        if begin < 0:
            raise ValueError("BibTeX entry without an opening brace")
        depth = 0
        for end in range(begin, len(text)):
            if text[end] == "{":
                depth += 1
            elif text[end] == "}":
                depth -= 1
                if depth == 0:
                    yield text[at : end + 1]
                    start = end + 1
                    break
        else:
            raise ValueError("Unclosed BibTeX entry")


def parse(block: str):
    match = re.match(r"@(\w+)\s*\{\s*([^,]+),", block, re.S)
    if not match:
        raise ValueError(f"Invalid BibTeX header: {block[:80]}")
    kind, key = match.groups()
    body = block[match.end() : -1]
    fields = {}
    # Accept plain BibTeX years and month macros as well as braced/quoted values.
    field_re = re.compile(r'(?m)^\s*([A-Za-z][\w-]*)\s*=\s*([{"]?)')
    hits = list(field_re.finditer(body))
    for index, hit in enumerate(hits):
        name = hit.group(1).lower()
        tail = hits[index + 1].start() if index + 1 < len(hits) else len(body)
        value = body[hit.end() : tail].strip().rstrip(",").strip()
        if hit.group(2) and value.endswith("}" if hit.group(2) == "{" else '"'):
            value = value[:-1]
        fields[name] = value.strip().replace("\\{", "{").replace("\\}", "}")
    return kind.lower(), key.strip(), fields


def yaml_quote(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def display_text(value: str) -> str:
    """Remove BibTeX-only brace protection from text rendered on the website."""
    value = (value or "").replace(r"\textquoteright{}", "’").replace(r"\&", "&").replace("--", "–")
    value = value.replace("\\{", "{").replace("\\}", "}")
    return value.replace("{", "").replace("}", "").strip()


def publication_date(fields: dict[str, str]):
    year = int(fields["year"]) if fields.get("year", "").isdigit() else 0
    month = MONTH_NUMBERS.get(fields.get("month", "").strip().lower(), 0)
    day = 0
    match = re.fullmatch(r"(\d{4})-(\d{2})-(\d{2})", fields.get("date", "").strip())
    if match and int(match.group(1)) == year and int(match.group(2)) == month:
        day = int(match.group(3))
    if month:
        display = f"{MONTH_LABELS[month]} {day}, {year}" if day else f"{MONTH_LABELS[month]} {year}"
    else:
        display = str(year) if year else ""
    return year, month, day, display


def display_venue(venue: str, year: int, month: int) -> str:
    """Keep dates in one canonical final position, not inside the venue text."""
    if not venue or not year:
        return venue
    month_names = "|".join(name.capitalize() for name in MONTH_NAMES.get(month, ()))
    if month_names:
        venue = re.sub(
            rf",?\s*(?:{month_names})\.?\s+{year}(?=\s*(?:\([^)]*\))?\s*$)",
            "",
            venue,
            flags=re.I,
        )
    # Conference and journal exports often prefix or append the publication
    # year to the venue.  The final date display owns that year.  Preserve
    # patent application numbers such as US 2024/0123456.
    venue = re.sub(rf"(?<![\d/]){year}(?![\d/])", "", venue)
    venue = re.sub(r"\(\s*\)", "", venue)
    venue = re.sub(r"\s+,", ",", venue)
    venue = re.sub(r",\s*,+", ",", venue)
    return re.sub(r"\s{2,}", " ", venue).strip(" ,")


def read_records(path):
    records = {}
    for block in bib_entries(path.read_text(encoding="utf-8-sig")):
        kind, key, fields = parse(block)
        if key in records:
            raise ValueError(f"Duplicate key in {path}: {key}")
        records[key] = (kind, fields)
    return records


def cv_citations(path):
    """Mirror the sections used by _CV/publication_counts.ps1."""
    text = re.sub(r"(?<!\\)%[^\n]*", "", path.read_text(encoding="utf-8-sig"))
    sections = re.split(r"\\section\*?\{([^}]+)\}", text)
    seen = set()
    for heading, body in zip(sections[1::2], sections[2::2]):
        for key in re.findall(r"\\cvpaper\s*\{\s*([^}\s]+)\s*\}", body):
            if key in seen:
                raise ValueError(f"Repeated CV citation: {key}")
            seen.add(key)
            yield key, heading
    if not seen:
        raise ValueError("No CV citations found")


def title_key(title):
    return re.sub("[^a-z0-9]", "", display_text(title).lower())


def cv_record(key, kind, fields, details, preprint):
    """The CV determines membership, title and date. Preserve richer web metadata."""
    year = fields.get("year", "").strip()
    if not re.fullmatch(r"\d{4}|to appear", year, re.I):
        raise ValueError(f"{key}: supply a year or 'to appear'")
    result = dict(fields)
    result["year"] = year if year.isdigit() else ""
    same_year = year == details.get("year")
    month = fields.get("month") or (details.get("month", "") if same_year else "")
    result["month"] = month[:3].lower()
    if fields.get("day") and result["year"] and result["month"]:
        result["date"] = f"{year}-{MONTH_NUMBERS[result['month']]:02}-{int(fields['day']):02}"
    elif same_year and not fields.get("date"):
        result["date"] = details.get("date", "")
    if not result["year"]:
        result["pubstate"] = "inpress"
    for field in ("category", "paper_url", "scholar_url", "url"):
        if not fields.get(field) and details.get(field):
            result[field] = details[field]
    if fields.get("url") and not fields.get("scholar_url"):
        result["scholar_url"] = fields["url"]
    result["author"] = fields.get("web_author") or details.get("author") or fields["author"]
    venue = fields.get("journal") or fields.get("booktitle") or fields.get("howpublished", "")
    if preprint:
        result["additional_record"] = "Preprint"
        arxiv = re.search(r"\b\d{4}\.\d{4,5}(?:v\d+)?\b", fields.get("eprint") or details.get("eprint") or venue)
        if arxiv:
            identifier = arxiv.group()
            venue = f"arXiv:{identifier}"
            result["scholar_url"] = "https://arxiv.org/abs/" + identifier
            result["paper_url"] = "https://arxiv.org/pdf/" + identifier
    else:
        if fields.get("cvdetails") and (kind in ("book", "phdthesis") or venue in ("Demo Paper", "IPPR Conference on Computer Vision", "(as participating team)")):
            detail = fields["cvdetails"]
            if fields.get("day"):
                detail = re.sub(r", [A-Za-z]+\.? \d{1,2}$", "", detail)
            venue += ", " + detail
        web_venue = details.get("venue") or details.get("journal") or details.get("booktitle")
        if web_venue and same_year and details.get("kind") == kind and "arxiv" not in web_venue.lower() and "…" not in web_venue:
            venue = web_venue
    result["venue"] = fields.get("venue") or venue
    return result


def website_records(args):
    web = read_records(args.bib)
    cv = read_records(args.cv_bib)
    by_key, by_title = {}, {}
    for key, (kind, fields) in web.items():
        if kind == "patent" or fields.get("supplemental") == "yes":
            yield kind, key, fields
            continue
        fields["kind"] = kind
        by_key[fields.get("cv_key", key)] = fields
        if fields.get("title"):
            by_title[title_key(fields["title"])] = fields
    for key, section in cv_citations(args.cv_list):
        if key not in cv:
            raise ValueError(f"{key} is listed in {args.cv_list} but missing from {args.cv_bib}")
        kind, fields = cv[key]
        if not fields.get("title") or not fields.get("author"):
            raise ValueError(f"{key}: title and author are required")
        details = by_key.get(key) or by_title.get(title_key(fields["title"]), {})
        result = cv_record(key, kind, fields, details, section == "Tech Reports and Preprints")
        result["cv_section"] = section
        yield kind, key, result


def validate_papers(publications):
    """Validate the flat library separately from its reviewed public subset."""
    folder = Path("_Papers")
    manifest = json.loads(Path("data/paper_files.json").read_text(encoding="utf-8"))
    approved = manifest["papers"]
    exceptions = {line[1:] for line in (folder / ".gitignore").read_text(encoding="utf-8").splitlines()
                  if line.startswith("!") and line.endswith(".pdf")}
    if set(approved) != exceptions:
        raise ValueError("Public PDF entries must agree in _Papers/.gitignore and data/paper_files.json")
    names = {file.name for file in folder.iterdir() if file.suffix.lower() == ".pdf"}
    for name in sorted(names | set(approved)):
        if not re.fullmatch(r"(?:19|20)\d{2}-(?:0[1-9]|1[0-2])_[A-Za-z0-9-]+_[A-Za-z0-9-]+"
                            r"(?:_[A-Za-z0-9-]+)?(?:_(?:Supp|Poster|Slides|Archive|Draft))?\.pdf", name):
            raise ValueError(f"Expected YYYY-MM_Venue_Keyword[_Keyword].pdf, got {name}")
        if name not in names:
            raise ValueError(f"Missing public PDF: {name}")
        if name.endswith("_Supp.pdf"):
            main = name.removesuffix("_Supp.pdf") + ".pdf"
            if main not in names or (name in approved and main not in approved):
                raise ValueError(f"{name} needs a matching main paper {main}")
    urls = set()
    for name, old_names in approved.items():
        with (folder / name).open("rb") as stream:
            if b"%PDF-" not in stream.read(1024):
                raise ValueError(f"Missing PDF header or unresolved LFS pointer: {name}")
        if not isinstance(old_names, list):
            raise ValueError(f"Expected an array of legacy names for {name}")
        for old in old_names or [name]:
            if not re.fullmatch(r"[A-Za-z0-9_.-]+\.pdf", old):
                raise ValueError(f"Invalid PDF alias: {old}")
            url = ("/assets/papers/" if old_names else "/_Papers/") + old
            if url in urls:
                raise ValueError(f"Duplicate PDF path: {url}")
            urls.add(url)
    for item in publications:
        for field in ("paper_url", "preprint_pdf_url"):
            url = item.get(field, "")
            if url.startswith(("/assets/papers/", "/_Papers/")) and url not in urls:
                raise ValueError(f"Unmapped PDF for {item['key']}: {url}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--bib", type=Path, default=Path("data/chang.bib"))
    parser.add_argument("--cv-bib", type=Path, default=Path("_CV/chang.bib"))
    parser.add_argument("--cv-list", type=Path, default=Path("_CV/publications.tex"))
    parser.add_argument("--output-dir", type=Path, default=Path("data"))
    parser.add_argument("--check", action="store_true", help="verify outputs without writing them")
    args = parser.parse_args()

    # Apply reviewed links by CV key so editions sharing a title stay distinct.
    links_path = args.bib.with_name("publication_pdf_links.json")
    pdf_links = json.loads(links_path.read_text(encoding="utf-8")) if links_path.exists() else {}
    publications = []
    for kind, key, fields in website_records(args):
        title = fields["title"]
        venue = display_text(fields.get("venue", fields.get("journal", fields.get("booktitle", ""))))
        sort_year, sort_month, sort_day, date_display = publication_date(fields)
        venue = display_venue(venue, sort_year, sort_month)
        publication = {
            "key": key,
            "entry_type": kind,
            "title": display_text(title),
            "authors": display_text(fields.get("author", "")),
            "venue": venue,
            "year": fields.get("year", ""),
            "month": fields.get("month", ""),
            "date_display": date_display,
            "sort_year": sort_year,
            "sort_month": sort_month,
            "sort_day": sort_day,
            "category": fields.get("category", "Unclassified"),
            "scholar_url": fields.get("scholar_url", fields.get("url", "")),
        }
        if fields.get("cv_section"):
            publication["cv_section"] = fields["cv_section"]
        if fields.get("preprint_url"):
            publication["preprint_url"] = fields["preprint_url"]
        if fields.get("supplemental") == "yes":
            publication["additional_record"] = "Other"
        elif fields.get("additional_record"):
            publication["additional_record"] = fields["additional_record"]
        if fields.get("pubstate") == "inpress" and not sort_year and kind != "patent":
            publication["awaiting_year"] = True
            publication["date_display"] = "to appear"
        if kind == "patent" or publication["category"] == "Patents & Technology Transfer":
            # A patent family can include both a granted right in one jurisdiction
            # and an application in another.  The canonical BibTeX may explicitly
            # record that fact; otherwise the venue wording distinguishes a formal
            # patent application from an issued patent.
            publication["patent_status"] = fields.get(
                "patent_status",
                "application" if "Patent App." in venue else "granted",
            )
            jurisdictions = []
            for country, markers in {
                "US": ("US Patent", "US20", "US "),
                "Taiwan": ("Taiwan Patent", "TWI"),
                "China": ("China Patent", "CN"),
            }.items():
                if any(marker in venue for marker in markers):
                    jurisdictions.append(country)
            publication["jurisdictions"] = fields.get("jurisdictions", ", ".join(jurisdictions))
        if fields.get("paper_url"):
            publication["paper_url"] = fields["paper_url"]
        if key in pdf_links:
            links = pdf_links.pop(key)
            allowed = {"paper_url", "pdf_label", "preprint_pdf_url"}
            if kind == "patent" or not links.get("paper_url") or set(links) - allowed:
                raise ValueError(f"{key}: invalid publication PDF metadata")
            for name, value in links.items():
                if name.endswith("_url") and not value.startswith(("https://", "/assets/papers/", "/_Papers/")):
                    raise ValueError(f"{key}: invalid {name}")
            publication.update(links)
        publications.append(publication)

    if pdf_links:
        raise ValueError(f"Unmatched PDF keys in {links_path}: {sorted(pdf_links)}")

    validate_papers(publications)
    publications.sort(key=lambda item: (item.get("awaiting_year", False), item["sort_year"], item["sort_month"], item["sort_day"], item["title"].lower()), reverse=True)
    paper_records = [
        item for item in publications
        if item["entry_type"] != "patent" and not item.get("additional_record")
    ]
    patent_records = [item for item in publications if item["entry_type"] == "patent"]
    journal_records = [item for item in paper_records if item["entry_type"] == "article"]
    annual = Counter(item["sort_year"] for item in paper_records if item["sort_year"])
    journal_annual = Counter(item["sort_year"] for item in journal_records if item["sort_year"])
    catalog = {"publications": publications, "source": "_CV/chang.bib"}
    stats = {
        "paper_publications": len(paper_records),
        "journal_publications": len(journal_records),
        "patents": len(patent_records),
        "source_note": "CV publication entries including works to appear. Preprints are listed separately.",
    }
    outputs = {
        args.output_dir / "bib_publications.json": json.dumps(catalog, indent=2, ensure_ascii=False) + "\n",
        args.output_dir / "publication_year_counts.yml": "\n".join(f"- {{ year: {year}, count: {count} }}" for year, count in sorted(annual.items(), reverse=True)) + "\n",
        args.output_dir / "journal_publication_year_counts.yml": "\n".join(
            f"- {{ year: {year}, count: {count} }}"
            for year, count in sorted(journal_annual.items(), reverse=True)
        ) + "\n",
        args.output_dir / "publication_stats.yml": "\n".join(f"{name}: {yaml_quote(str(value))}" for name, value in stats.items()) + "\n",
    }
    stale = []
    for path, text in outputs.items():
        if not path.exists() or path.read_text(encoding="utf-8") != text:
            stale.append(path)
            if not args.check:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text, encoding="utf-8")
    if args.check and stale:
        raise SystemExit("Generated publication data is stale: " + ", ".join(map(str, stale)))
    print(f"Validated {len(publications)} BibTeX records; {len(paper_records)} paper publications and {len(patent_records)} patents are published on the site.")


if __name__ == "__main__":
    main()
