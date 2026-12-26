# Ming-Ching Chang’s LaTeX CV

The editable Windows project is in `D:\___RESEARCH\RESUME__MING\__CV_Ming\cv_chang`. Open `cv_chang.tex` there, or edit the same sources in [the GitHub CV folder](https://github.com/mingching/mingching.github.io/tree/main/_CV). This edition follows the December 2026 Word CV and uses standard LaTeX lists and BibTeX.

## Folder convention

The two personal folders are `_CV/` and `_Papers/`. Keep web metadata in `data/`.
The Windows `cv_chang` junction targets `_CV/`. The Python builder preserves the old `/CV/` URLs and copies the reviewed public PDF.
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

On Windows the website checkout is in WEBSITE_MING\mingching.github.io. Under the same research directory, RESUME__MING\__CV_Ming\cv_chang is a directory junction to its `_CV` folder. Edits through either path are immediately visible in both places.

1. In __CV_Ming run **_git_pull_CV_Ming.bat** before editing. Review any existing local changes first.
2. In **cv_chang** run **_build_cv_chang.bat** to build the PDF with Tectonic. Review **__CV_Ming\cv_chang.pdf**.
3. Run **_generate_publication_counts.bat** for **__CV_Ming\Publication_Counts_Generated.xlsx**. The template is Publication_Counts.xlsx in __CV_Ming or the adjacent CV_Word_upto_2026-12-05 folder. Both scripts also work directly from the website CV directory.
4. In __CV_Ming run **_git_commit_push_all_CV_Ming.bat** to copy the reviewed PDF to the website root, commit CV sources and the public PDF, and push main. Git pushes all pending main commits. Check the [public CV](https://mingching.github.io/CV_Ming-Ching_Chang.pdf) after deployment.

The local Git buttons and bat_print.bat live outside the repository in __CV_Ming. On first setup, **git_clone_CV_Ming.bat** reuses or creates the shared website checkout and links cv_chang. **_git_discard_local_pull_CV_Ming.bat** discards uncommitted CV changes after confirmation and stops if there are unpushed commits.

The website commit-all button includes pending website and CV edits. It does not rebuild or copy the PDF. The website discard button also affects CV sources. The local PDF and Excel workbook live outside Git.

On other platforms, compile in this folder with **tectonic cv_chang.tex** or **latexmk -pdf cv_chang.tex**.
