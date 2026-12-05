# Ming-Ching Chang’s LaTeX CV

[Open the compiled PDF](Ming-Ching-Chang-CV.pdf). The Word CV supplied on December 5, 2026 was the reference for this edition. The project uses standard LaTeX lists and BibTeX, and builds independently of Word or Python.

## Edit the CV

| File | What to edit |
| --- | --- |
| [chang.bib](chang.bib) | Publication authors, titles, venues, dates, and distinctions. |
| [publications.tex](publications.tex) | The seven publication lists. Each line places one BibTeX key in the CV. Its position determines the order. |
| [cv_before_publications.tex](cv_before_publications.tex) | Education, appointments, grants, awards, and student advising. |
| [cv_after_publications.tex](cv_after_publications.tex) | Patents and disclosures, talks, service, teaching, and other activities. |
| [main.tex](main.tex) | Contact details, margins, typography, list spacing, and footers. |
| [cv.bst](cv.bst) | The shared BibTeX citation style. |

To add a paper, copy a similar entry in chang.bib, give it a unique key, and place its key in publications.tex under the appropriate heading. For example, the WACV paper appears in the Additional list as:

    \cvpaper{ReDiPrune:Relevance:arXiv2026}

LaTeX renumbers the section. BibTeX abbreviates given names and the CV underlines M.-C. Chang. Separate authors with “and”. Use author positions in cvadvised for superscript daggers and cvstars for asterisks. For example, cvadvised = {1,2,3} marks the first three authors. Check positions when reordering names. The fields month, day, and year control the date; cvdetails holds the location or other citation detail. Preserve braces around acronyms when reusing entries in other papers.

The website bibliography is [../data/chang.bib](../data/chang.bib). The CV has its own curated bibliography because it retains the Word CV’s categories, authorship annotations, and preprint entries. For publications that appear in both places, reuse the same key when possible.

## Build and preview

From this folder, run either command with the corresponding TeX tool installed:

    latexmk -pdf main.tex

    tectonic main.tex

Both commands run BibTeX and produce main.pdf. Review it and copy it to Ming-Ching-Chang-CV.pdf to update the tracked preview. From PowerShell in this folder:

    Copy-Item main.pdf Ming-Ching-Chang-CV.pdf
    git status
    git add -- chang.bib publications.tex Ming-Ching-Chang-CV.pdf
    git commit -m "Update CV publications"
    git push

Stage any other source files you edited as well. On GitHub, open a source file and choose the pencil icon to edit it. A browser edit updates the source immediately after you commit. Rebuild and commit the PDF to refresh the preview.
