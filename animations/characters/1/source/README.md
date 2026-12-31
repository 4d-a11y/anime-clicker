# 蒼翼弓使｜頭部拆件來源交接

本階段已從 ChatGPT Library 的 `cangyi_stage1_source_package.zip` 取出頭部區域參考，並建立獨立交接包。

## 來源交接包內容

- `00_full_character_alpha_source.png`：1024×1536 RGBA 全身透明原圖。
- `01_head_hair_upper_region_reference.png`：同畫布頭部區域參考。
- `02_head_hair_upper_alpha_mask.png`：來源區域 Alpha 遮罩。
- `03_head_hair_region_review.png`：棋盤格檢視圖。
- `manifest.json`：尺寸、Alpha 範圍與限制。

交接包檔名：`cangyi_head_stage2_reference_handoff.zip`（本次對話提供的下載檔）。

## 檢驗結果

頭部區域參考同時包含頭髮、臉、頸部、衣領及肩部上緣，並非獨立頭部圖層。不可直接匯入 Spine 當成單一 head slot，否則肩部會隨頭部旋轉。

## 尚未完成

- `head_face` 獨立透明 PNG
- `hair_front` / `hair_back` 獨立透明 PNG
- `neck` 獨立透明 PNG
- 被頭髮與衣領遮住區域的補繪
- Spine mesh / weights / 專案與動畫匯出

## 交付狀態

`reference-handoff-created; production-layers-not-delivered`

交接包內圖片是高解析來源參考，不是遊戲可載入的 Spine 部件。正式部件須為同尺寸、同原點的透明 RGBA PNG。
