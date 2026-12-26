# CV_WEBSITE 工作區整併計畫

**狀態**　目前已把網站建置改為 Python，並加入網站建置與預覽批次檔。以下是下一階段的本機搬移與按鈕設計，尚未搬動網站、履歷或 Windows 連接點。兩份交接檔仍在原處。

## 一個 Git 儲存庫，兩個工作入口

建議把 `CV` 當作私人工作區，放在網站儲存庫旁邊。保留原來的 `cv_chang` 入口，指向同一份履歷來源。GitHub 建置機器只會取得 `mingching.github.io`，所以網站要讀的書目和 LaTeX 來源繼續由儲存庫中的 `_CV` 追蹤。

```text
D:\___RESEARCH\CV_WEBSITE\
├── mingching.github.io\                 Git 儲存庫，保留 .git 與分支
│   ├── _CV\                            唯一的 LaTeX、BibTeX 來源
│   ├── _Papers\                        本機論文庫，依清單公開
│   ├── assets\  data\  images\
│   ├── templates\  scripts\  docs\
│   ├── .github\workflows\
│   ├── CV_Ming-Ching_Chang.pdf          核准後供網站下載的版本
│   ├── requirements.txt
│   └── README.md
├── CV\                                 私人工作區，不屬於 Git
│   ├── cv_chang\                       Junction → ..\mingching.github.io\_CV
│   ├── cv_chang.pdf                    本機審閱版
│   ├── Publication_Counts.xlsx          原始範本
│   ├── Publication_Counts_Generated.xlsx
│   ├── __NOTE_CV.txt
│   └── CV_Ming_handoff.md
├── mingching_githubio_handoff.md
├── ARCHIVE\  ToDo\                     原有網站管理資料
├── tools\                              共用路徑、Git 檢查與訊息
├── Build_CV.bat
├── Build_Counts.bat
├── Build_Website.bat
├── Preview_Website.bat
├── Pull_CV.bat
├── Push_CV.bat
├── Pull_Website.bat
└── Push_Website.bat
```

圖中的相對路徑表示連接方向。建立 Windows Junction 時，以批次檔的 `%~dp0` 計算新的絕對目標。勿將網站中的 `_CV` 改成指向儲存庫外的連結。如此可讓 GitHub Actions 在乾淨的 Linux 工作目錄獨立建置。

## 日常按鈕

| 建議按鈕 | 動作 | Git 影響 |
|---|---|---|
| `Build_CV.bat` | 從 `CV\cv_chang` 執行現有 `_build_cv_chang.bat`，用 Tectonic 產生 `CV\cv_chang.pdf` 供審閱。 | 無。保留已公開的 PDF。 |
| `Build_Counts.bat` | 呼叫 `_generate_publication_counts.bat`，以明確指定的範本和目的地更新 Excel 統計。 | 無。 |
| `Build_Website.bat` | 呼叫儲存庫內 `scripts\build_website.bat`，更新書目、驗證、產生網站。 | 可能更新四份受追蹤的書目資料，不提交。 |
| `Preview_Website.bat` | 呼叫 `scripts\preview_website.bat`，成功後開啟本機 HTTP 服務，網址為 `http://127.0.0.1:4000/`。 | 無提交。 |
| `Pull_CV.bat`、`Pull_Website.bat` | 兩個入口呼叫同一支共用同步程式，顯示各自的改動摘要。 | 兩者均更新整個 main，使用 `git pull --ff-only`。同一個儲存庫無法只拉某一個資料夾的分支歷史。 |
| `Push_CV.bat` | 確認審閱版 PDF 與目前來源相符，列出差異，再複製到網站根目錄。從已提交的網站資料和這次 CV 來源重建書目並驗證。 | 只提交 `_CV/`、公開 CV PDF 及本次 CV 造成的生成資料變更。 |
| `Push_Website.bat` | 執行 Python 網站建置、檢查檔案清單及下載連結、列出 staged diff 後請輸入提交訊息。 | 提交網站範圍，排除未審閱的 `_CV/`、公開 CV PDF 和本機資料。 |

**同步的界線**　兩個 push 按鈕可以選擇本次提交的檔案，但 `git push` 推送的是所有尚未推送的祖先提交。按鈕應先核對 main、origin、連接點、目前暫存區、遠端進度及未推送清單。若有先前提交、另一範圍的暫存內容，或網站和 CV 同時影響同一份生成檔，先顯示衝突並停止，避免把不相關修改帶上線。共同變更可經整體審閱後一次提交。不要自動執行 reset、clean、force push 或覆寫本機編輯。

## 舊檔如何安置

| 現有檔案 | 第二階段處理 |
|---|---|
| `WEBSITE_MING\mingching.github.io` | 在同一磁碟整個搬到新位置，包含隱藏的 `.git`、忽略檔與 `_Papers` 的本機檔。重新 clone 無法還原私人論文。 |
| `RESUME__MING\__CV_Ming` | 私人檔移至 `CV`。排除 `cv_chang` 連接點與 Office 鎖定檔，檢查未儲存文件後重建連接點。其餘 `RESUME__MING` 資料夾保留。 |
| `RESUME__MING\CV_Word_upto_2026-12-05\Publication_Counts.xlsx` | 此為目前實際使用的後備範本。複製一份到新 `CV`，核對雜湊，保留原本 Word 歷史目錄。 |
| `_CV\_build_cv_chang.bat`、`_CV\publication_counts.ps1` | 改成接收輸出目錄或從新根目錄推導。從 `_CV` 或 `cv_chang` 兩種入口執行都應落到同一個 `CV`。過渡期保留舊路徑回退，直至核對完成。 |
| 兩組 `_git_pull_*`、`_git_commit_push_all_*` | 先整理成共用的 `tools\sync.ps1`，由四個容易辨識的按鈕傳入動作和範圍。舊按鈕可暫作轉接。 |
| 兩組 clone、discard、`bat_print.bat` | 初次安裝和還原放在 `tools`，與日常按鈕分開。保留 `_CV` 在獨立 checkout 時所需的列印工具。還原前列出待移除檔案，保護私人庫。 |
| 兩份 handoff、網站的 `ARCHIVE`、`ToDo`、管理備註 | 網站交接檔與網站管理資料放新根目錄，履歷交接檔放 `CV`。更新相對連結、捷徑和本機索引。 |

## 搬移及驗收順序

1. **先驗收目前的網站。** 審閱未提交的目錄整理與 Python 改版，作為同一次網站遷移發佈。首次提交使用原本的網站整體流程，等 GitHub Pages 部署成功後記錄 commit。此步與實際搬移分開，方便定位問題。
2. **保護本機資料。** 先儲存並關閉仍在編輯的 Word、Excel、LaTeX 檔案。記錄 Git HEAD、遠端、工作目錄狀態、連接目標、所有 PDF 和範本的 SHA-256。將 Git 忽略的資料做獨立備份，不要只備份遠端內容。
3. **建立新工作入口。** 先準備新按鈕、範本、私人檔與測試清單。確認新路徑無同名工作區後搬移完整 checkout，建立新 Junction。檢查新位置的兩個入口讀到相同的 `chang.bib`，不得循環複製連接點。
4. **先在本機測試。** 產生審閱 PDF 與 Excel，檢查頁數、文字和統計，重新產生 `_Papers\Index.html` 的本機連結，核對每個 PDF。以測試用 Git 儲存庫驗證兩個 push 的範圍與兩個 pull 的一致性，測試期間不推送正式分支。
5. **切換與回復。** 只有驗收完成後才停用原路徑。可暫時保留舊入口的轉接用捷徑。若驗收失敗，先停止使用新按鈕，將唯一的 checkout 搬回原位置，依舊目標還原 Junction 和批次檔，比對備份清單。不要保留兩份可同時編輯的 Git checkout。

## 現行自動化

- 本機執行 `scripts\build_website.bat` 或 `scripts\preview_website.bat`。首次使用會在 G 槽建立獨立的 Python 環境及安裝相依套件。可用 `MING_SITE_WORK` 指定工作目錄。
- GitHub Actions 從 main 取得網站，安裝 `requirements.txt`，執行 `python -B scripts/build_website.py`，僅上傳 `build/` 至 Pages。原有書目資料同步與 Google Scholar 定時更新保留。雲端不需讀取 Windows 私人資料夾。
- CV 仍以本人審閱過的 PDF 為發佈版本。網站建置不自動替換履歷，不在雲端執行 Excel。
