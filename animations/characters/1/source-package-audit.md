# 蒼翼弓使 ID 1｜Library 來源素材包稽核（已校正）

檢驗日期：2027-01-01

## 最終來源判定

本文件統一記錄歷史 Library ZIP 的檢查結果。**這些 ZIP 一律是歷史參考與技術比對材料，不是正式拆件來源，也不得直接匯入正式 Spine atlas。** 早期曾提出以 ZIP 內去背全身圖作拆件底稿的建議，後續與 GitHub 遊戲展示立繪比對後已撤銷；該建議不再有效。

- 主要製作參考：使用者提供的四張圖，詳見 `source/user-provided-four-reference-images.md`。
- 補充參考：三張 Library 圖，詳見 `source/library-materials-2027-01-01.md`。
- 遊戲展示身份基準：根目錄 `1.jpg` 及 `images/characters/1.webp`。
- `1.jpg` 是複合式宣傳立繪，不是透明分層母版。
- 四張主要參考圖、三張補充參考圖與 `1.jpg` 都屬同一角色身份脈絡，但圖像來源、構圖與像素並不相同；不得未經重建和驗收直接拼接。

## 歷史 ZIP 檢查結果

| Library ZIP | 已確認內容 | 現行用途 |
|---|---|---|
| `cangyi_stage1_source_package.zip` | 1024×1536 RGBA 全身合成去背圖及六張同畫布區域參考圖 | 歷史技術參考；不是正式拆件底稿 |
| `cangyi_head_torso_stage1.zip` | 頭部與軀幹區域參考圖及檢視圖 | 遮罩／區域參考 |
| `cangyi_archer_component_layers_v1.zip` | 弓、能量箭、能量環、表情與手部姿勢參考 | 局部設計參考 |
| `cangyi_archer_spine_clean_v2.zip` | 全身去背圖、弓、能量箭、能量環、中性表情 | 精簡參考包，不是 Spine 匯出 |
| `cangyi_archer_spine_pilot_assets.zip` | clean_v2 的五張相同圖片及額外表情／手部參考 | 延伸參考包，不是完整正式素材 |

clean_v2 與 pilot_assets 內以下五張圖片曾逐位元相同：`00_full_character_cutout.png`、`01_bow_reference.png`、`02_energy_arrow.png`、`03_energy_ring.png`、`04_face_neutral.png`。這只代表兩包有重複檔案，不代表整個 ZIP 完全重複。

## 已撤銷的舊建議

舊版稽核曾建議以 `cangyi_stage1_source_package.zip` 的 `00_full_character_alpha_source.png` 作為 1024×1536 拆件底稿。後續直接對照遊戲 `1.jpg`，確認兩者在披肩／羽飾、服裝裝飾、弓的造型細節與構圖上不完全一致，且沒有來源鏈或像素證據證明它是從 `1.jpg` 精確分離而來。

因此：
1. 不得將該透明圖或區域遮罩當作正式拆件母版。
2. 不得將其遮罩座標套用至 `1.jpg` 或四張主要參考圖。
3. 不得將其部件直接混入正式 atlas。
4. 如未來要重用其中任何局部，必須逐件重新核對身份、輪廓、比例、色彩、畫布座標、透明邊緣與遮擋，並記錄驗收結果。

## 正式素材交付缺口

目前尚未交付：
- 27 張同畫布座標、獨立 RGBA PNG 正式部件。
- 肩、肘、腕、髖、膝等關節遮擋區補繪。
- Spine 編輯器專案、mesh／weights。
- 正式 skeleton JSON、atlas 與 texture PNG。
- idle、attack、skill、ultimate、hit、defend、victory、defeat 八個動畫。

## 清理判定

- **保留**：四張主要參考圖、三張補充參考圖、遊戲 `1.jpg`／`1.webp`、必要稽核文件。
- **隔離保留**：上述歷史 ZIP 及其區域遮罩，僅供追溯與技術比對。
- **目前可刪除**：沒有足夠證據可安全刪除任何歷史來源檔；本次不刪除。
- **測試 fixture**：只屬自動化測試資料，不是角色素材，不得放入正式 layers 目錄。

只有正式新素材完成驗收、遊戲已切換引用，且全專案不再引用被取代檔案後，才可刪除舊產物。

## 最終狀態

來源身份與用途已整理；歷史 ZIP 不具正式拆件資格。正式 27 層 PNG、Spine 專案與八個動畫仍未完成。本文件是來源稽核紀錄，不是素材交付證明。
