# Ming-Ching Chang’s LaTeX CV

The editable Windows project is in `D:\___RESEARCH\RESUME__MING\__CV_Ming\cv_chang`. Open `cv_chang.tex` there, or edit the same sources in [the GitHub CV folder](https://github.com/mingching/mingching.github.io/tree/main/CV). This edition follows the December 2026 Word CV and uses standard LaTeX lists and BibTeX.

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

The website bibliography is [../data/chang.bib](../data/chang.bib). The CV has its own curated bibliography because it retains the Word CV’s categories, authorship annotations, and preprint entries. For publications that appear in both places, reuse the same key when possible.

## Build and sync on Windows

1. In the parent folder, double-click **git_pull_cv_chang.bat** to get the latest committed sources.
2. Edit the files inside **cv_chang**. Double-click **build_cv_chang.bat** there to generate **cv_chang.pdf** beside the sources. The build runs Tectonic, which handles BibTeX automatically. Its executable path is set near the top of the batch file. The PDF and compiler outputs are local.
3. To publish, double-click **publish_cv_chang.bat** inside **cv_chang**. After you review the built PDF, this script copies it to the website root, commits the CV sources and public PDF together if changed, and pushes to GitHub. Once GitHub Pages deploys, the sidebar opens the [public CV](https://mingching.github.io/CV_Ming-Ching_Chang.pdf). The PDF inside **CV/** stays ignored.
4. To commit source edits on their own, use **git_commit_push_all_cv_chang.bat** in the parent folder.

From scripts, use `build_cv_chang.bat --no-pause` to return the build status immediately.

**git_discard_local_pull_cv_chang.bat** previews changes and asks you to type DISCARD before restoring the GitHub version. It discards uncommitted CV edits and untracked source files. Ignored PDFs and build outputs stay on disk. In the dedicated checkout it preserves any unpushed commits on a local recovery branch before resetting main.

The local project folder is a Windows directory junction to the CV directory inside the adjacent **.cv-website** sparse checkout. Both paths refer to the same files. Word documents, the parent bibliography, and other files beside the checkout are outside its scope. The three parent launchers have source copies in [windows](windows). To reinstall them, copy those three files into the parent folder.

On another platform, compile in this folder with **tectonic cv_chang.tex** or **latexmk -pdf cv_chang.tex**.
