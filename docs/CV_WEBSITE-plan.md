# CV_WEBSITE 工作區與八個日常入口

2026-12-27 已完成整併。日常操作從 `D:\___RESEARCH\CV_WEBSITE\` 開始，沿用原批次檔名稱。網站和履歷共用一份 Git 歷史。

```text
CV_WEBSITE\
├── mingching.github.io\                 唯一的 Git 工作目錄
│   ├── _CV\                            LaTeX、BibTeX 來源
│   ├── _Papers\                        本機論文庫，依公開清單部署
│   ├── CV_Ming-Ching_Chang.pdf          已審閱的公開版
│   ├── data\  templates\  images\  assets\
│   └── scripts\  docs\  .github\
├── CV\                                 私人工作區
│   ├── cv_chang\                       Junction → ..\mingching.github.io\_CV
│   ├── cv_chang.pdf                     本機審閱版
│   ├── cv_chang.review.json             建置時記錄來源與 PDF 雜湊
│   ├── Publication_Counts.xlsx          原始範本
│   ├── Publication_Counts_Generated.xlsx
│   ├── __NOTE_CV.txt
│   └── CV_Ming_handoff.md
├── mingching_githubio_handoff.md
└── ARCHIVE\  ToDo\                     原有管理資料
```

## 在根目錄執行

| 檔名 | 作用 |
|---|---|
| `_build_cv_chang.bat` | 使用 Tectonic 編譯，寫入私人審閱版與雜湊紀錄。完成後自行檢視 PDF。 |
| `_generate_publication_counts.bat` | 使用 Windows Excel 從範本產生統計，保留範本。 |
| `build_website.bat` | 重新整理四份書目資料，驗證並建置 Python 網站。 |
| `preview_website.bat` | 建置並啟動 [本機預覽](http://127.0.0.1:4000/)，按 Ctrl+C 停止。 |
| `_git_pull_CV_Ming.bat` | 從履歷入口更新整個 main。 |
| `_git_commit_push_all_CV_Ming.bat` | 核對 PDF 和來源的雜湊，確認訊息後複製審閱版，只提交 `_CV`、公開 PDF 與本次產生的四份書目資料。 |
| `_git_pull_githubio.bat` | 從網站入口更新整個 main。兩個 Pull 都使用 fast-forward，同一輪擇一即可。 |
| `_git_commit_push_all_githubio.bat` | 先檢查 CV 是否有變更，再建置網站，列出變更並等待提交訊息。若有 CV 變更會停止。 |

首次建置需要 Python 3.12 或 3.13 和網路。網站預設使用 `G:\Codex\Temp\mingching-website`，可設 `MING_SITE_WORK` 指定專用工作目錄。CV 建置使用本機安裝的 Tectonic。首次使用新版 CV Push 前，先建置並檢視新的審閱版。雜湊核對只能確認檔案一致，人仍需確認內容。

## 同步與保護範圍

- Push 核對 main、origin、推送網址與遠端進度。有尚未推送的提交或落後遠端時停止。先檢視 `git status -sb` 和 `git log --oneline origin/main..HEAD`。網路中斷後已有本機提交時，先核對該提交，再手動重試 `git push origin main`。
- CV Push 遇到範圍外的暫存變更、未提交的網站書目輸入或生成內容衝突就停止。網站 Push 提交網站的全部變更，請逐項檢視。兩種 Push 在提交訊息留白時取消，建置可能已更新本機書目。
- 同一筆更新需要一起改網站與履歷時，先建置並檢視兩者，手動選擇要提交的檔案後整批審閱。請勿強制加入私人論文、索引或 Excel。網站部署只上傳 Python 產生的靜態內容。公開 PDF 由審閱過的檔案提供。
- 原有 Clone、Discard 和 `bat_print.bat` 是維護工具，另行保留。網站 Discard 可能捨棄共用工作目錄中的履歷修改。一般更新請使用 Pull。
- 舊名批次檔由本機 MingTools 的 `GitSync` 管理。根目錄六個轉接入口使用相對路徑。履歷 Git 實作仍在 `CV\`，網站 Git 實作在根目錄。變更範本後，同時驗證 `githubio` 與 `CV_Ming`，並更新兩份交接檔。

## 日後移除 Junction

編譯和統計已直接讀取 `mingching.github.io\_CV`。現在保留連接點供原有編輯路徑與 CV 同步檢查使用。可先把編輯器書籤改指向 `mingching.github.io\_CV\cv_chang.tex`。等不再使用 `CV\cv_chang\` 時，將 GitSync 的 CV Clone、Pull、Push、Discard 和路徑檢查改為只驗證實體 `_CV`，在沒有 Junction 的測試目錄驗證後，再移除連接點本身。保留實體來源和 Git 歷史，避免複製成兩份。

另見 [網站目錄](Website-folders.md) 和 [論文管理規則](../_Papers/README.md)。
