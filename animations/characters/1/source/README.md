# 蒼翼弓使｜正式來源基準與素材整理狀態

## 角色身份

本資料夾內已確認的主要參考圖與補充參考圖均屬於同一角色：**蒼翼弓使（角色 ID 1）**。不同姿勢、構圖或生成版本不代表不同角色，但也不代表它們是同一張原稿或可直接拼接的像素來源。

## 三類來源必須分開

1. **主要製作參考組**：使用者先前提供的四張圖，檔名、尺寸、SHA-256 與用途見 [user-provided-four-reference-images.md](./user-provided-four-reference-images.md)。
2. **補充參考組**：三張 Library 圖，見 [library-materials-2027-01-01.md](./library-materials-2027-01-01.md)。
3. **遊戲展示身份基準**：GitHub 根目錄 `1.jpg` 與遊戲顯示圖 `images/characters/1.webp`。它們用來核對遊戲內辨識度，不是透明分層母版。

## 歷史 ZIP 與舊裁切

`cangyi_stage1_source_package.zip`、`cangyi_head_torso_stage1.zip`、`cangyi_archer_component_layers_v1.zip`、`cangyi_archer_spine_clean_v2.zip`、`cangyi_archer_spine_pilot_assets.zip` 均已降級為歷史參考／技術比對材料。其全身去背圖與區域遮罩不是正式拆件底稿，不得直接作為 Spine attachment、不得將舊遮罩座標套用到不同來源圖，也不得混入正式 atlas。完整比對與已撤銷建議見 [source-package-audit.md](../source-package-audit.md)。

## 製作與驗收規則

1. 以四張主要參考圖作為角色造型、骨架、動作與零件規劃依據，並以遊戲展示基準校準辨識度。
2. 建立同一畫布座標下的透明獨立 PNG 部件，補齊被遮擋的關節區域。
3. 驗收透明邊緣、尺寸、對位、遮擋、輪廓與角色身份。
4. 完成 Spine 專案、mesh／weights、JSON、atlas、texture 後，才可接入 runtime。
5. 完成遊戲內八個動畫播放及事件同步測試後，才可標記 runtime-ready。

## 非本角色素材

先前使用者明確指定為暫時測試、之後要更換的粉色長髮持法杖角色圖，不屬於蒼翼弓使。不得用作角色 ID 1 的外觀、貼圖、骨架或動畫參考。

## 當前狀態

- 四張主要參考圖與三張補充參考圖：已分類。
- 正式 27 張透明分層 PNG：尚未交付。
- Spine 專案、mesh／weights、atlas、texture：尚未交付。
- 八個正式動畫：尚未交付。
- 目前狀態：來源與 rig 規格階段，不是 rig-ready 或 runtime-ready。
