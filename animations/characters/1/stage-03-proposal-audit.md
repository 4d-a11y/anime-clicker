# 蒼翼弓使：程式方案與交付狀態稽核（Stage 03）

## 稽核結論

使用者提供的 Spine 4.1 / 35 骨骼 / 30 插槽範例不可直接套入本專案。它使用不同的 runtime、目錄與資料契約；本專案應以目前的 33-bone / 27-slot rig contract 為準，不得混用舊版數量。

## 目前已核實的遊戲與 runtime 狀態

- 遊戲入口仍是根目錄單檔 `index.html`，目前沒有該範例預期的 `package.json`、`src/` TypeScript 建置目錄。
- 遊戲已有 `window.GameSpineAdapter.play(...)` 同步接點；正式 Spine 播放成功前，角色立繪與既有動作 fallback 必須保留。
- `animations/character-manifest.json` 的目標方向為 PixiJS 8 + 官方 `@esotericsoftware/spine-pixi-v8`；runtime 仍是 planned / not installed，Spine Editor 與 runtime 精確版本尚未鎖定。
- 最新 `stage-02-rig-hierarchy.json` 定義 33 根骨骼、27 個獨立插槽及 4 組 IK 約束。
- 最新 `rig-spec.json` 已同步 33 根骨骼與 27 個插槽；其 constraints 欄位記錄約束設計原則，具體 4 組 IK 定義以 stage-02 hierarchy 為準。
- `asset-intake-manifest.json` 仍標示 reference-inventory-only：正式透明圖層、遮擋補繪、Spine 專案、Mesh / weights、JSON / atlas / texture 與動畫匯出均未交付。

## 不採用 4.1 / 35 / 30 範例的原因

1. **Runtime 不同**：範例使用 `@esotericsoftware/spine-webgl` 4.1 與自建 WebGL renderer；本專案的架構方向是 PixiJS 8 + 官方 spine-pixi-v8。Editor 與 runtime 必須鎖定相容版本。
2. **目錄不相容**：範例指定 `src/data`、`src/animation`、`assets/characters`，與目前單檔 HTML 遊戲不相容。
3. **骨架規格不相容**：本專案目前契約為 33 bones / 27 slots / 4 IK constraints。直接套用 35 / 30 會破壞附件、插槽與骨骼對位。
4. **事件契約不可任意更名**：遊戲需要維持 `arrow_release`、`skill_release`、`ultimate_release` 等既有事件語意，並與命中結算同步。
5. **素材不完整**：固定座標建立空白附件不等於角色透明 PNG、遮擋補畫、Mesh 或 weights；空殼 JSON 不可視為可播放角色。

## 已完成且可核實的程式工作

- rig hierarchy 與 rig spec 的骨骼／插槽契約已更新為 33 / 27。
- rig contract validator 檢查必要附件是否各自對應唯一 slot，以及 rig spec 與 hierarchy 是否一致。
- PNG layer validator 會解析 PNG chunk、CRC、zlib scanlines 與 alpha，拒絕無效、全透明或全不透明的圖層。
- layer delivery 測試 fixture 覆蓋偽 PNG、CRC 錯誤、尺寸錯誤、截斷資料及 alpha 不合格等情況。
- 最新瀏覽器 smoke workflow（run 53149636628）與 GitHub Pages deployment（run 53149635767）均已成功；這只證明目前程式測試與部署通過，不代表 Spine runtime 或動畫已完成。

## 尚未完成、不得宣稱已完成

- 27 張真正獨立、同畫布對位的透明 RGBA PNG。
- 關節遮擋區補繪與原畫缺失部分重建。
- Spine 編輯器專案、Mesh / Weights、IK 調整與八組實際動畫曲線。
- 鎖定相容版本的 runtime、正式 JSON + atlas + texture 匯出。
- 遊戲內正式 Spine 載入、八個 clip 播放、事件同步及行動裝置效能驗收。

## 清理與保留

- 四張使用者原始角色參考圖必須保留。
- 歷史 ZIP 僅作封存參考，不可當成正式拆件底稿或混入正式 atlas。
- 測試 fixture 與正式角色圖層必須分開。
- 未完成用途／引用稽核前，不刪除歷史包或來源圖。

> 本文件只記錄程式方案與交付狀態；CI 通過不等於美術拆件、Spine 專案或動畫已完成。
