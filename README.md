# Ming-Ching Chang’s research website

[Website](https://mingching.github.io/) · [目錄與操作說明](docs/Website-folders.md) · [CV_WEBSITE 工作區與八個入口](docs/CV_WEBSITE-plan.md)

## Build and preview

On Windows run [build_website.bat](scripts/build_website.bat) to build or [preview_website.bat](scripts/preview_website.bat) to serve the result on 127.0.0.1:4000. Both use an isolated environment in `G:\Codex\Temp\mingching-website`. Set `MING_SITE_WORK` to use another work directory. Neither button commits or pushes.

For a shell with Python 3.12 or 3.13 and an active virtual environment, run

```sh
python -m pip install -r requirements.txt
python -B scripts/build_website.py
python -m http.server 4000 --bind 127.0.0.1 --directory build
```

The builder regenerates the publication catalog, validates public files, renders Jinja2 templates, and writes a static site. Run `python -B scripts/build_website.py --check` to require current catalog files before rendering. Only use a dedicated output folder named `build`. The builder replaces its previously generated contents.

## Source map

Only the personal folders [\_CV](_CV/README.md) and [\_Papers](_Papers/README.md) use a leading underscore. Keep internal folders lowercase.

| Task | Edit |
|---|---|
| Publications and CV order | `_CV/chang.bib` and `_CV/publications.tex` |
| Website-specific details and patents | `data/chang.bib` |
| PDF labels and URLs | `data/publication_pdf_links.json` |
| Public PDF and thumbnail mappings | `data/paper_files.json` and `_Papers/.gitignore` |
| Profile, navigation and home | `data/site.yml`, `data/navigation.yml`, `templates/about.html`, `templates/profile.html` |
| Featured papers and research resources | `data/publications.yml`, `data/paper_resources.yml` and `images/` |
| Disclosures, teaching and service | `data/patent_disclosures.yml`, `data/teaching.yml`, `data/service.yml` |
| Layout, style and interactions | `templates/index.html`, `assets/css/main.css`, `assets/js/theme.js` |

Name PDFs `YYYY-MM_CONF_Keyword[_Keyword].pdf` with one or two short keywords and no spaces. A supplement must share the main stem plus `_Supp.pdf`. Verify permissions before registering a public file. Never publish the entire local library. Keep separate backups of ignored files.

## Deployment

GitHub Actions builds with Python on main and uploads only the generated site to Pages. The scheduled Scholar updater and CV-derived catalog workflow run separately. The reviewed root CV PDF remains independent of the website build. The old publication URLs, redirects, sitemap and Atom feed are maintained by [build_website.py](scripts/build_website.py).

See [credits](docs/README-zh.md) for the original theme and font acknowledgments.
