# 蒼翼弓使（角色 ID 1）— 素材製作進度

## 已統一的來源規則（2027-01-01）

- **主要製作參考組**：使用者提供的四張正式參考圖，詳見 `source/user-provided-four-reference-images.md`。
  - `CC614931-DE76-40B2-A803-B3982A334F1D.jpeg`：全身造型與比例工作參考。
  - `05825E5E-B772-495F-AD5D-59707B832ABD.jpeg`：Spine 骨架、pivot、IK 與 draw-order 規劃。
  - `47D0761A-F7D4-4E4D-8C0B-160DA3934BA5.jpeg`：動作姿勢參考。
  - `69A3AEAC-5B93-4393-848A-4376CFCBBD36.jpeg`：弓箭、特效、表情與手部參考。
- **遊戲展示身份基準**：根目錄 `1.jpg`，遊戲優化顯示圖為 `images/characters/1.webp`。這是複合式宣傳立繪，用於核對遊戲內角色身份與外觀一致性，不是透明分層母版。
- **補充／舊 Library ZIP**：`cangyi_stage1_source_package.zip`、`cangyi_head_torso_stage1.zip`、`cangyi_archer_component_layers_v1.zip`、`cangyi_archer_spine_clean_v2.zip`、`cangyi_archer_spine_pilot_assets.zip` 僅作歷史參考與技術比對。不得因為透明去背或檔名含 layer 就視為正式分層，也不得未經逐件比對混入正式 atlas。
- 以上規則取代本文件舊版「1.jpg 是唯一製作母版」及「舊 Library 去背圖可作正式拆件底稿」等不精確說法。四張主要參考圖與 1.jpg 的用途不同，並不互相取代。

## 已完成

- 確認遊戲 ID 1 為「蒼翼弓使」，`gender: M`。
- 已登記四張主要製作參考圖及各自用途。
- 已將 `1.jpg` 定位為遊戲展示身份基準。
- 已將舊 Library ZIP 降級為參考／封存材料，避免與正式製作素材混用。
- 已建立 27 個核心透明 PNG 的交付規格及 rig hierarchy 草案。

## 尚未完成（正式交付缺口）

1. 以四張主要參考圖建立一致的角色工作底稿，並對照 `1.jpg` 核對外觀。
2. 完成真正獨立、同畫布座標的 27 個 RGBA PNG 部件。
3. 補繪肩、肘、腕、髖、膝等關節遮擋區，完成透明邊緣及疊圖驗收。
4. 完成 Spine 專案、mesh／weights、Atlas／texture／JSON。
5. 完成並驗收 idle、attack、skill、ultimate、hit、defend、victory、defeat 八個動畫。
6. 整合 runtime，於遊戲戰鬥中驗證動畫切換與事件同步。

## 清理規則

- 新素材必須先通過來源身份、畫布尺寸、透明度、對位、遮擋與遊戲引用驗收。
- 確認新素材已取代舊素材、沒有任何程式／文件／工作流程仍引用舊路徑後，才可刪除舊產物。
- 原始四張參考圖、`1.jpg`、遊戲顯示圖及必要歷史稽核文件不得當成重複垃圾刪除。
- 測試 fixture 必須留在測試目錄／測試程式，不得放進正式角色素材目錄。

## 當前結論

目前是來源與 rig 規格已整理、正式分層及 Spine 動畫尚未交付的階段。不得標示為 runtime-ready，也不得把 CSS／SVG 戰鬥 overlay 或參考裁切稱為正式角色骨骼動畫。
