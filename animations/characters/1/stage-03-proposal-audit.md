# 蒼翼弓使：提交前程式方案稽核（Stage 03）

## 稽核結論

使用者貼上的 Spine 4.1 / 35 骨骼 / 30 插槽範例，**不可直接放進本專案主線**。它描述的是另一套專案目錄與另一個 runtime，與目前遊戲的既有資料契約不相容。

## 已核實的專案現況

- 遊戲入口是根目錄的單檔 `index.html`；目前沒有可供該範例使用的 `package.json`、`src/` TypeScript 建置目錄。
- 遊戲已有 `window.GameSpineAdapter.play(...)` 同步接點；正式 Spine 播放成功前，角色立繪與既有動作 fallback 必須保留。
- `animations/character-manifest.json` 的目標架構是 PixiJS 8 + 官方 `@esotericsoftware/spine-pixi-v8`，目前狀態仍是 `planned-not-installed`，Spine Editor / Runtime 精確版本尚未鎖定。
- `stage-02-rig-hierarchy.json` 是較新的層級契約：33 根骨骼、16 個插槽、4 組約束。舊 `rig-spec.json` 曾留有另一份 31 根骨骼、16 個插槽清單；本次已將舊清單同步至 stage-02。
- 目前沒有正式 Spine 匯出 JSON、atlas、texture page，也沒有可驗收的 .spine 專案、真實獨立拆件、Mesh 或 weights。

## 為何不採用貼上的 4.1 方案

1. **Runtime 不同**：貼上程式指定 `@esotericsoftware/spine-webgl` 4.1 與自建 WebGL renderer；本專案已選定的架構方向是 PixiJS 8 + 官方 spine-pixi-v8。官方 runtime 要求 Editor 與 Runtime 的 major.minor 相符，故不能把 4.1 controller 直接接到現有 4.2 導向契約。
2. **目錄不相容**：貼上程式指定 `src/data`、`src/animation`、`assets/characters`，但目前遊戲不是該 TypeScript 專案結構；直接照貼不會被現有遊戲載入。
3. **骨架規格不相容**：貼上腳本產生 35／30；本專案已有 33／16 的正式層級契約。任意改成 35／30 會破壞既有骨骼、插槽命名與素材切件對位。
4. **事件名稱不相容**：本專案事件為 `arrow_release`、`skill_release`、`ultimate_release`；貼上腳本讓多個 clip 共用 `arrow_release`，無法直接對接目前事件契約。
5. **素材不完整**：以固定 128×128 區域建立附件，不代表已經有對位的角色透明 PNG、網格、權重或遮擋區補畫；空白附件不能當成可播放角色。

## 本次實際提交的修正

- 將 `rig-spec.json` 的骨骼與插槽清單同步至 stage-02 的 33／16，並記錄來源路徑及數量。
- 新增 `scripts/validate-cangyi-rig-contract.mjs`，檢查父骨骼、插槽綁定、約束參照、8 個動畫名稱與三個事件契約。
- 加強 `scripts/validate-spine-assets.mjs`：runtime-ready 匯出中，八個動畫都必須有骨骼時間軸；只有動畫名稱或事件、沒有骨骼軌道的空殼會被拒絕。
- 更新測試 fixture，覆蓋空動畫拒絕情境；將 rig contract validator 加入 GitHub Actions。

## 尚未完成、不得宣稱已完成

- 正式透明 PNG 拆件與遮擋區重建。
- Spine 編輯器專案、Mesh / Weights 與八組實際動畫曲線。
- 匹配版本的 runtime 安裝、正式匯出 JSON + atlas + PNG。
- 遊戲內實際 Spine 載入、八個 clip 播放與行動裝置效能驗收。

## 官方版本參考

- Spine PixiJS runtime 文件：<https://esotericsoftware.com/spine-pixi>
- Spine JSON 格式：<https://esotericsoftware.com/spine-json-format/>

> 本文件只記錄方案稽核與程式驗證修正；CI 通過不等於美術拆件、Spine 專案或動畫已完成。
