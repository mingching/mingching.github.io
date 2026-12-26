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
├── cv_chang.pdf                         本機審閱版
├── cv_chang.review.json                 建置時記錄來源與 PDF 雜湊
├── Publication_Counts_Generated.xlsx    論文統計，原檔更新
├── CV_Ming_notes.md                     私人筆記和待辦
├── CV_Ming_handoff.md                   履歷交接
├── mingching_githubio_handoff.md         網站交接
└── ToDo\                                本機工作資料
```

## 在根目錄執行

| 檔名 | 作用 |
|---|---|
| `_build_cv_chang.bat` | 使用 Tectonic 編譯，寫入私人審閱版與雜湊紀錄。完成後自行檢視 PDF。 |
| `_generate_publication_counts.bat` | 先關閉 Excel。以 `Publication_Counts_Generated.xlsx` 的副本更新統計，保留手填的審稿中數量。檢查分類及年度總計後覆寫原檔。若另有 `Publication_Counts.xlsx` 則優先採用它作為範本。 |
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
- 另保留維護工具 `_git_discard_local_pull_githubio.bat`。輸入 DISCARD 會捨棄共用工作目錄中未提交的網站與 CV 修改，包括未追蹤且未忽略的檔案。日常更新請用一般 Pull。
- 根目錄的九個批次檔由 MingTools 的 GitSync 管理。兩組 Git 入口直接存取同一份工作目錄。四個建置與預覽入口以相對路徑呼叫 `mingching.github.io/scripts` 的實作，共用 `scripts/bat_print.bat`。調整入口時同步核對 `githubio`、`CV_Ming` 和兩份交接檔。

## 新電腦與復原

1. 在工作區根目錄執行 `git clone https://github.com/mingching/mingching.github.io.git` 一次。直接編輯 `mingching.github.io/_CV/cv_chang.tex`，不用建立 CV 子目錄或 Junction。
2. 用 MingTools GitSync 安裝兩組入口。另從個人備份還原私人筆記、交接檔、統計檔與未追蹤的論文。若未備份統計結果，可從原始 Excel 範本開始產生。
3. 執行 CV 和網站建置，核對輸出。網站原有的 `/CV/` 下載網址由 Python 建置程式維持，與 Windows 目錄名稱無關。

另見 [網站目錄](Website-folders.md) 和 [論文管理規則](../_Papers/README.md)。
