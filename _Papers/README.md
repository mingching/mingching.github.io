# 論文 PDF 管理

根目錄只有 `_Papers` 和 `_CV` 使用底線前綴。網站內部資料統一放在 `data/`。詳見[目錄說明](../docs/Website-folders.md)。

以 `_Papers`（大寫 P）為唯一論文 PDF 目錄，平放於網站根目錄下，不建立年份、會議或 `assets/papers` 子目錄。每份檔案使用 `YYYY-MM_CONF_Keyword[_Keyword].pdf`。年份四碼，月份 01 至 12，會議或期刊用慣用短名（CVPR、CVPRW、ICIP、PAMI、TMM 等）。優先選方法名，再選一個可區分論文的主題詞。只用英數、連字號和底線，不留空白，不使用作者清單、整句題名、投稿編號或 Final 等字樣。

- 月份優先採用已核對的會議或期刊出版年月，只有預印本時使用首次公開年月和 `arXiv`。缺月份先查書目、會議資料或原稿，不能以檔案修改日期代替。舊站檔名作為線索。
- 補充資料沿用主文完整檔名，僅在副檔名前加 `_Supp`。例如 `2025-02_WACV_ObjAware_IMD.pdf` 和 `2025-02_WACV_ObjAware_IMD_Supp.pdf`。核對兩者屬同一篇。海報和投影片分別用 `_Poster` 和 `_Slides`，網頁標明實際類型。
- 同文不同版本優先保存可公開的作者定稿。歷史版本另存時可用 `_Archive`，原檔明列草稿用 `_Draft`。檔名相似不可直接覆蓋。先比對 SHA-256，完全相同只存一份。兩個舊站原始資料夾保留原檔。

## 本機保存與公開網站

1. 將整理好的 PDF 放到本資料夾。原始專案、Word、LaTeX、投稿信及授權資料仍保存在網站以外。論文縮圖放在根目錄的 `images/`，用相同檔名主體加 `.jpg`。
2. 本目錄預設不進 Git，也不由 Python 自動發佈。僅要在本機保存時到此為止。Git 複製或還原網站不會復原被忽略的 PDF，請保留原始檔和獨立備份。
3. 公開前核對題名、作者順序、版本、授權範圍、署名與 DOI。僅允許個人網站自存的稿件留在個人網站。可獨立散布的稿件才考慮 [mingching/papers](https://github.com/mingching/papers)。有外部網址的論文也可繼續直接引用原站。
4. 新增站內公開 PDF 時，在本目錄的 `.gitignore` 末行加入 `!完整檔名.pdf`，並在 [paper_files.json](../data/paper_files.json) 的 `papers` 中加入 `"完整檔名.pdf": []`。空陣列會產生 `/_Papers/完整檔名.pdf`。請勿以萬用字元放行整個目錄。
5. 在 [publication_pdf_links.json](../data/publication_pdf_links.json) 依 CV 引用代碼設定 `paper_url` 和 `pdf_label`。需要精選卡片才調整 [publications.yml](../data/publications.yml)。更新書目後，在網站根目錄執行 `python scripts/build_publication_data.py` 和 `python -B scripts/build_website.py --check`。檢查 Git 變更與本機建置後，再按原有網站流程發佈。
6. 舊檔在 `paper_files.json` 有網址對照。非空陣列中的名稱是要保留的舊網址檔名，網站繼續用 `/assets/papers/舊檔名.pdf`。建置時 [Python 建置程式](../scripts/build_website.py) 從本目錄輸出對應的檔案。勿另建同名來源資料夾，勿整批複製本機論文庫至建置結果。

## 選詞範例

| 內容 | 檔名 |
|---|---|
| 方法名加任務 | `2026-09_AVSS_MAESTRO_ImageEditing.pdf` |
| 方法名已能辨識 | `2024-10_ICIP_SET-NAS.pdf` |
| 會議海報 | `2026-06_CVPRW_MaCVi_ThermalDet_Poster.pdf` |
| 同篇補充資料 | `2022-11_ECCV_ImageEditing_Supp.pdf` |
