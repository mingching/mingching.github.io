# Ming-Ching Chang’s LaTeX CV

The editable Windows project is in `D:\___RESEARCH\CV_WEBSITE\mingching.github.io\_CV`. Open `cv_chang.tex` there, or edit the same sources in [the GitHub CV folder](https://github.com/mingching/mingching.github.io/tree/main/_CV). This edition follows the December 2026 Word CV and uses standard LaTeX lists and BibTeX.

## Folder convention

The two personal folders are `_CV/` and `_Papers/`. Keep web metadata in `data/`.
The Python builder preserves the old `/CV/` URLs and copies the reviewed public PDF.
See [the folder guide](../docs/Website-folders.md) for the full-site migration checklist.

## Edit the CV

| File | What to edit |
| --- | --- |
| [chang.bib](chang.bib) | Publication authors, titles, venues, dates, and distinctions. |
| [publications.tex](publications.tex) | The seven publication lists. Each line places one BibTeX key in the CV. Its position determines the order. |
| [cv_before_publications.tex](cv_before_publications.tex) | Education, appointments, grants, awards, and student advising. |
| [cv_after_publications.tex](cv_after_publications.tex) | Patents and disclosures, talks, service, teaching, and other activities. |
| [cv_chang.tex](cv_chang.tex) | Contact details, margins, typography, list spacing, and footers. |
| [cv.bst](cv.bst) | The shared BibTeX citation style. |

To add a paper, copy a similar entry in chang.bib, give it a unique key, and place its key in publications.tex under the appropriate heading. For example, the WACV paper appears in the Additional list as:

    \cvpaper{ReDiPrune:Relevance:arXiv2026}

LaTeX renumbers the section. BibTeX abbreviates given names and the CV underlines M.-C. Chang. Separate authors with “and”. Use author positions in cvadvised for superscript daggers and cvstars for asterisks. For example, cvadvised = {1,2,3} marks the first three authors. Check positions when reordering names. The fields month, day, and year control the date; cvdetails holds the location or other citation detail. Preserve braces around acronyms when reusing entries in other papers.

The website and Excel workbook count the six publication sections in **publications.tex**, using **chang.bib** for citations and publication years. Tech reports and preprints have a separate list. Use full author names for new BibTeX entries. The CV style prints initials. Optional category, paper_url and url fields supply website details. [Website metadata](../data/chang.bib) supplies existing full names, links, topics and patents.

## One checkout for the website and CV

Open the [workspace guide](../docs/CV_WEBSITE-plan.md) for the eight daily launchers. On Windows start in D:\___RESEARCH\CV_WEBSITE. Edit the real _CV sources directly. All private files and launchers live beside the checkout. The build tools live in scripts. No junction is needed.

1. Run **_git_pull_CV_Ming.bat** before editing. This updates the shared main branch.
2. Run **_build_cv_chang.bat** with Python and Tectonic available. Review **cv_chang.pdf** beside the launcher. The build records source and PDF hashes in **cv_chang.review.json**.
3. Close Excel. Run **_generate_publication_counts.bat** to refresh **Publication_Counts_Generated.xlsx** in the workspace root. The script uses a copy of the existing report unless a separate **Publication_Counts.xlsx** template is present. Keep private tasks in **CV_Ming_notes.md**.
4. Run **_git_commit_push_all_CV_Ming.bat** after review. It verifies the hashes, checks the publication catalog, and publishes only the CV sources, reviewed PDF and related generated data. Pending commits or conflicting edits require manual review. The website push stops if CV changes are pending.

On other platforms, compile in this folder with **tectonic cv_chang.tex** or **latexmk -pdf cv_chang.tex**.
