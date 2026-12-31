# 蒼翼弓使 Spine 2D 製作流程

本目錄將蒼翼弓使（角色 ID 1）設為第一個可重複使用的 Spine 骨骼動畫試作。遊戲目前仍是 vanilla JavaScript；既有 `motion-*` CSS 是過渡效果，不是骨骼動畫。

## 已建立的製作基準

- 角色來源：`1.jpg`、`images/characters/1.webp`；外觀以 repo 原圖為準，不重新設計角色。
- 分件／骨架／動畫藍圖：`animations/characters/1/rig-spec.json`。
- 必備片段：`idle`、`attack`、`skill`、`ultimate`、`hit`、`defend`、`victory`、`defeat`。
- 事件標記：`arrow_release`、`skill_release`、`ultimate_release`，供遊戲傷害與特效同步。
- 角色資產目錄：`animations/characters/1/`。

## 製作步驟

1. 依 rig-spec 從原圖拆出身體、頭髮、手臂、服裝、弓、弦、箭與星盤；補繪原圖被遮擋的像素。不可直接把整張立繪當作骨骼。
2. 在 Spine Editor 建立骨架、slot、skin、IK 與必要的網格權重；先完成 idle，再完成七個戰鬥／結算動作。
3. 每個 clip 加入指定事件標記；以 30 FPS 作為初始製作節奏，實際匯出版本鎖定後記錄在 manifest。
4. 匯出 JSON skeleton、atlas 與 PNG texture 至本角色目錄，並在獨立預覽中檢查八種動畫。
5. 遊戲端採 PixiJS + 官方 spine-pixi runtime 的多角色渲染方向；這比把單一 Spine Web Player 當成整個戰鬥場景更適合四人隊伍。正式接入前，必須鎖定 Spine Editor 與 runtime 相同的 major.minor 版本。
6. 只有在 skeleton、atlas、texture、八種動畫及事件標記全部通過驗證後，才將角色狀態改成 runtime-ready；任何載入失敗都保留原始立繪與既有 CSS fallback。

## 匯出檔案契約

預期檔案：

- `animations/characters/1/character.json`
- `animations/characters/1/character.atlas`
- `animations/characters/1/character.png`
- `animations/characters/1/character.spine`（可選，原始可編輯專案；不要求公開）

Atlas 可引用多張 PNG；若如此，需同步更新 manifest 與自動檢查。不要把 HP、UI、箭矢軌跡或大招光效烘焙進角色貼圖。

## 目前狀態

目前 GitHub 只有原始立繪、動作規格與測試流程，尚無分件 PSD／PNG、Spine 編輯專案、骨架匯出檔或遊戲端 Spine runtime。GitHub Actions 會先驗證藍圖與 manifest，待匯出資產加入後再啟用完整資產檢查。
