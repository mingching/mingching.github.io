# 網站目錄與建置方式

本機網站在 `D:\___RESEARCH\CV_WEBSITE\mingching.github.io`。目前以 Python、Jinja2 和 PyYAML 產生靜態網站。網頁樣式直接使用 CSS，不需 Ruby、Bundler、Jekyll 或 Sass。GitHub Pages 只接收建置結果。

## 兩個個人目錄

| 路徑 | 用途 |
|---|---|
| `_CV/` | 履歷來源。`chang.bib` 決定引用資料，`publications.tex` 決定收錄、順序和分類。直接開啟此處的 `cv_chang.tex`。程式都在 `scripts/`，工作區根目錄存放私人檔案，無須 Junction。 |
| `_Papers/` | 論文、海報、簡報、補充資料平放於此。見 [PDF 命名規則](../_Papers/README.md)。`Index.html` 與 `Missing.md` 是本機管理檔，不隨 Git 同步。 |
| `CV_Ming-Ching_Chang.pdf` | 已審閱的公開履歷。網站建置直接複製，沒有重新編譯 LaTeX。 |

只有 `_CV` 和 `_Papers` 使用底線前綴。底線便於辨識，並不提供保密功能。新建的網站內部資料夾採小寫。保留 `.git` 和 `.github` 各自的標準名稱。

## 編輯入口

| 要修改的內容 | 檔案 |
|---|---|
| 首頁簡介、研究主題 | `templates/about.html` |
| 站名、網站網址、作者和聯絡方式 | `data/site.yml`、`templates/profile.html` |
| 頁面組合、版型、導覽列 | `templates/index.html`、`templates/navigation.html`、`data/navigation.yml` |
| 精選論文和縮圖 | `data/publications.yml`、`images/`。新縮圖沿用 PDF 主檔名，副檔名改用 `.jpg`。 |
| 論文、專利、揭露、授課、服務 | `templates/publications.html`、`templates/archive.html`、`templates/rows.html`、`templates/patents.html`、`templates/teaching-service.html` |
| 網站補充書目、專利和舊引用代碼 | `data/chang.bib`。與 `_CV/chang.bib` 分工，勿互相覆寫。 |
| PDF 網址和版本標籤 | `data/publication_pdf_links.json`，以 CV 引用代碼為索引。 |
| 專案、資料集、教學、服務和揭露資料 | `data/paper_resources.yml`、`data/teaching.yml`、`data/service.yml`、`data/patent_disclosures.yml` |
| 顏色、版面、搜尋及深色模式 | `assets/css/main.css` 與 `assets/js/theme.js`。字型在 `assets/fonts/`。 |
| 引用統計 | `google_scholar_crawler/results/` 由排程更新，`data/scholar_stats.yml` 為本機備用值。 |
| 建置與自動化 | `scripts/build_publication_data.py`、`scripts/build_website.py`、`.github/workflows/` |
| 說明與計畫 | `docs/`。八個日常入口見 [CV_WEBSITE 工作區操作說明](CV_WEBSITE-plan.md)。 |

`data/bib_publications.json`、`data/publication_year_counts.yml`、`data/journal_publication_year_counts.yml` 和 `data/publication_stats.yml` 是產生檔，不直接修改。官方論文與預印本分開統計，專利使用獨立清單。

## Windows 本機預覽

- 雙擊 `scripts\build_website.bat` 產生靜態網站。雙擊 `scripts\preview_website.bat` 會先建置，再啟動本機伺服器。開啟 [本機預覽](http://127.0.0.1:4000/)，按 Ctrl+C 結束。修改內容後重新執行。
- 需先有 Python 3.12 或 3.13。批次檔在 `G:\Codex\Temp\mingching-website` 建立隔離環境與 `build`，可用 `MING_SITE_WORK` 改成其他專用工作目錄。首次或套件清單更動時需要連線安裝。兩支批次檔都不操作 Git。
- 使用命令列時，在已啟用的 Python 環境執行以下指令。預設輸出為網站根目錄下的 `build/`，Git 會忽略它。可用 `--output` 指定另一個名稱為 `build` 的專用目錄。網站只會替換有自己標記的舊輸出或空資料夾。

```powershell
python -m pip install -r requirements.txt
python -B scripts/build_website.py
python -B scripts/build_website.py --check
python -m http.server 4000 --bind 127.0.0.1 --directory build
```

第一次建置會先重新產生書目。`--check` 會在產生資料過期時停止，成功時仍會重建網站。建置程式檢查書目筆數、PDF 名稱、授權放行清單的一致性、補充資料配對與站內路徑。授權本身及外部網址的可用性仍須另行確認。

## 公開的檔案範圍

- 舊書籤使用的 `/assets/papers/`、`/images/papers/`、`/CV/`、`/data/` 由建置程式對應，無需在來源目錄重建舊結構。
- PDF 檔名使用 `YYYY-MM_CONF_Keyword[_Keyword].pdf`，不含空白。補充資料沿用主文檔名主體加 `_Supp`。先核對版本與授權，才更新 `_Papers/.gitignore` 的檔名例外及 `data/paper_files.json` 的 `papers`。新檔用空陣列 `[]`，網址為 `/_Papers/完整檔名.pdf`。舊檔保留原先的對照陣列。
- 網站不整批複製 `_Papers`、`_CV`、`data` 或 `scripts`。既有公開來源由明列的檔案清單提供。網站部署不會備份被 Git 忽略的私人檔案。

## 提交與部署

1. 檢查 `git status --short --untracked-files=all` 和 `git diff --check`。只用 `git commit -a` 會漏掉新檔。
2. 手動暫存後查看 `git diff --cached --stat` 和 `git diff --cached --name-status`。核對 `_CV/`、`_Papers/` 的公開檔案、`templates/`、`data/`、CSS、`requirements.txt`、Python 程式與工作流程。不要強制加入私人 PDF、索引、建置輸出或虛擬環境。
3. 純網站變更使用根目錄的 _git_commit_push_all_githubio.bat。履歷變更先建置並審閱，再執行 _git_commit_push_all_CV_Ming.bat。混合變更需要手動審閱後選取提交範圍。
4. main 推送觸發 `.github/workflows/pages.yml`，安裝相依套件、建置並上傳 `build/`。另保留 `build-publications.yml` 書目同步和 `update_google_scholar.yml` 排程。確認部署成功後核對正式首頁、履歷 PDF、搜尋、舊論文網址及手機版。
