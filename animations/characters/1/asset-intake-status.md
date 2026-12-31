# 蒼翼弓使（角色 ID 1）— 素材製作進度

## 正式來源（已校正）

- 唯一正式母版：GitHub `1.jpg`。
- 遊戲顯示圖：`images/characters/1.webp`。
- 遊戲資料：`data.json` 中 ID 1「蒼翼弓使」，`gender: M`。
- `1.jpg` 是複合式立繪：左側放大臉部特寫、中央全身人物、右側弓與背景裝飾。不可直接將整張圖矩形裁切當作透明頭部或軀幹圖層。

## Library 既有參考包重新判定

已存在 Library 的以下參考素材包：
- `cangyi_stage1_source_package.zip`
- `cangyi_head_torso_stage1.zip`
- `cangyi_archer_component_layers_v1.zip`
- `cangyi_archer_spine_clean_v2.zip`
- `cangyi_archer_spine_pilot_assets.zip`

其中全身透明圖雖然是銀白髮男性弓使，但與正式 `1.jpg` 的披肩、服裝裝飾、弓細節及構圖存在差異，沒有證據證明它是由 `1.jpg` 拆出。因此全部降級為參考資料，不可用作正式 Spine 分件母版；過去依該透明圖建立的區域遮罩及頭部交接圖也不得直接套用。

## 已完成

- 確認遊戲 ID 1 與骨架規格均為男性弓使（M）。
- 確認正式角色母版為 GitHub `1.jpg`。
- 檢查舊 Library 包中的重複參考圖，並記錄哪些不是正式獨立骨骼部件。
- 保留舊交接包供參考，不將其偽裝成正式交付。

## 尚未完成（實際製作缺口）

1. 從正式 `1.jpg` 中隔離中央全身角色，排除左側肖像與右側裝飾背景。
2. 依正式來源建立透明工作底稿及同畫布座標。
3. 正式頭部部件：`head_face`、`hair_front`、`hair_back`、`neck`。
4. 正式軀幹、披風、左右手臂、雙腿、弓、弓弦、箭的獨立透明 PNG。
5. 關節遮擋區補繪、透明邊緣與拼合驗收。
6. Spine mesh／weights、專案檔、Atlas／texture／JSON。
7. 八個正式動畫：`idle`、`attack`、`skill`、`ultimate`、`hit`、`defend`、`victory`、`defeat`。

## 目前結論

正式角色母版已明確，但現有 Library 透明去背圖並非可確認的同源拆件底稿。正式頭部 PNG 尚未交付，Spine 動畫尚未開始。下一步應從 `1.jpg` 重新做中央全身角色隔離與透明底稿，不要繼續沿用舊遮罩。
