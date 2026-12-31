# 瀏覽器骨骼動畫工作台評估（蒼翼弓使）

> 本文件是工具選型紀錄，不代表蒼翼弓使已完成拆件、綁定或動畫。正式遊戲目前仍保留既有 Spine runtime 規格，不在沒有可播放角色資產前擅自切換。

## 結論

對「不在本機安裝、直接在瀏覽器做 2D 骨骼動畫」這個限制，Rive Editor 是目前比 Colab + ComfyUI 更直接的選項：

- 網頁編輯器：https://rive.app/editor
- 可匯入 PNG、JPEG、WebP 及保留分層的 PSD。
- 有骨骼、網格、權重、IK、Auto Weights、時間軸、Graph Editor 和 State Machine。
- 可匯出可在 Web runtime 播放的 .riv 檔，Rive 的 Web JS/WASM runtime 為開源 MIT。
- 官方功能與文件：https://rive.app/features、https://rive.app/docs/editor、https://rive.app/docs/runtimes/web/web-js

## 重要費用限制

Rive Free 方案目前是 $0，但所有 Free runtime exports 會播放 Rive splash screen。官方價格頁目前標示 Cadet 為 US$9/席/月，可匯出不帶 splash 的 .riv。所以：

- 免費版可用來學習、製作及驗證骨架動畫流程。
- 若遊戲正式上線不可出現 Rive 開場，免費版匯出不符合最終交付要求。
- Rive runtime 本身 MIT 開源且無 runtime royalty；這不等於編輯器所有匯出功能都免費。
- 價格可能變動，正式採用前以官方頁為準：https://rive.app/pricing

## 蒼翼弓使素材條件

目前正式來源是完整角色立繪（例如 images/characters/1.webp），不是拆件 PSD。直接把整張全身圖綁一組骨骼只能令整張圖片變形，不能正確分開拉弓手臂、腿、頭髮、披風和弓弦。

真正製作前，仍需要下列獨立圖層，或在 Rive/外部繪圖工作台先拆分並補畫遮擋區：

1. 軀幹、骨盆、頭、頸。
2. 左右上臂、前臂、手掌；左右大腿、小腿、腳掌。
3. 前後髮束、瀏海。
4. 披風各片、衣襬、肩飾。
5. 弓身、弓弦、箭矢、箭袋。
6. 表情與獨立特效。

分件需要補畫被衣服、披風或身體遮住的像素，否則關節旋轉就會露出透明洞。Rive 的 Auto Weights 可協助初始權重，但不能替代遮擋區重建與人工修正。

## Rive 與現有 Spine 規格的關係

Rive 的 .riv 不是 Spine 的 JSON/atlas/texture，兩者 runtime 不相容。專案目前目標是 PixiJS + 官方 Spine runtime，且遊戲中尚無已驗證的 Rive/Spine 角色資產。

在以下條件完成前，不修改 animations/character-manifest.json 的正式 runtime：
- 完成一個蒼翼弓使分件角色檔。
- 完成並匯出一個可播放的 idle 及 attack 測試。
- 在瀏覽器實際載入並檢查弓手手臂、弓弦、披風與頭髮變形。
- 評估免費版 splash 是否能接受；若不能，先決定商用匯出授權預算。
- 確認轉向 Rive 後的角色檔、播放介面與遊戲程式維護成本。

## Colab 舊方案狀態

免費 Colab 不適合作為長駐外部內容生成 Web UI。Google 官方說明免費 managed runtime 可能終止主要透過外部 Web UI 使用的內容生成工作：https://research.google.com/colaboratory/faq.html

舊啟動器保留作歷史測試，不再建議執行。Hugging Face ZeroGPU 原型只供參考圖微調，不會產生角色拆件或骨骼動畫，免費額度也有限；它不是 Rive 或 Spine 的替代品。

## 下一個實際工作

先以 Rive Web Editor 建立一個小型技術驗證：使用角色的獨立頭髮或披風圖層，完成一條骨骼鏈與 idle 變形，再決定是否把整個角色製作流程由 Spine 改為 Rive。不要先改遊戲 runtime，也不要把整張角色立繪直接宣稱為已完成骨骼動畫。