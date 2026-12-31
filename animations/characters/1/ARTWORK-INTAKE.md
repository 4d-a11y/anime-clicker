# 蒼翼弓使 Spine 原畫分層交付規格

本文件是角色 1 進入 Spine 綁定前的素材交付規格。**目前尚未有可直接綁定的分層原畫**；不可把單張合併立繪、骨骼示意圖或帶標註圖片當成已完成的 Spine 素材。

## 交付目標

- 角色：蒼翼弓使（ID 1）
- 原畫依據：遊戲角色原始立繪；保持臉型、眼睛、髮型、服裝、配色、弓與飾件一致。
- 工作檔：分層 PSD 或 Krita KRA。
- 匯出：每個部件一張透明 PNG；全部 PNG 必須使用相同畫布尺寸、相同原點，不可各自裁切。
- 色彩：RGBA、透明背景；保留原始像素比例。
- 不可接受：用一張合併圖切成矩形、以遮罩假裝完整肢體、重畫成不同角色、把光效烘焙進角色身體。

## 必須交付的圖層

請依下列名稱建立圖層／資料夾。若原畫沒有該部位，標記為 `not_applicable`，不可自行新增設計。

| Layer / PNG 名稱 | 內容與要求 |
|---|---|
| `body_base` | 身體底層；補齊被頭髮、手臂、服裝遮住的區域 |
| `head_face` | 頭、臉、耳、頸；五官保持完整，不切穿眼鼻嘴 |
| `hair_back` | 後髮與可獨立擺動髮束 |
| `hair_front` | 瀏海、臉側前髮 |
| `torso_costume` | 軀幹服裝、胸前裝飾與固定配件 |
| `upper_arm_near` | 近側上臂，肩與肘端保留重疊 |
| `forearm_near` | 近側前臂；手掌可獨立成 `hand_near` |
| `upper_arm_far` | 遠側上臂，補齊遮擋區 |
| `forearm_far` | 遠側前臂；手掌可獨立成 `hand_far` |
| `costume_back` | 原畫中確實存在的披帶、後襬或後層衣料 |
| `leg_near` / `leg_far` | 僅在原畫有可辨識腿部且需要全身動作時交付 |
| `bow_main` | 弓身完整獨立，不含弓弦 |
| `bow_string` | 弓弦獨立；需可呈現放鬆與拉開兩種狀態 |
| `arrow` | 箭桿、箭羽、箭頭獨立；不可與手或弓合併 |
| `star_compass` | 僅當原畫確實有該道具時拆出 |
| `shadow` | 可選，角色腳下／身後的獨立陰影 |

## 遮擋補繪與關節規則

1. 移開頭髮後，頭部與頸部輪廓必須完整；移開手臂後，肩、胸與衣服底圖必須完整。
2. 肩、肘、腕等旋轉接縫要有足夠重疊像素；不可留下透明縫。
3. 手握弓的接觸關係要清楚；另一手必須能拉弦，不能把手、箭、弓弦畫在同一圖層。
4. 弓身保持剛性；拉弓主要由弓弦、手臂 IK、箭的位置表現，不要把整把弓拉扁。
5. 臉部以剛性骨骼為主；不要用大幅網格變形扭曲五官。
6. 所有隱藏區域只補齊原設計可合理推知的部分；不新增原畫未出現的盔甲、飾品或紋樣。

## 命名與目錄

工作檔可放在美術交付包中，正式匯出前不要覆蓋遊戲立繪。

```text
animations/characters/1/source/
  aoi-yumi-source.psd        # 或 .kra
  layers/
    body_base.png
    head_face.png
    hair_back.png
    hair_front.png
    torso_costume.png
    upper_arm_near.png
    forearm_near.png
    hand_near.png
    upper_arm_far.png
    forearm_far.png
    hand_far.png
    bow_main.png
    bow_string.png
    arrow.png
    ...
  layer-manifest.json        # layer 名稱、可否缺省、畫布尺寸、原點
```

## 第一個驗收動畫：拉弓射擊

在製作八個正式動作前，先只做 `idle` 與 `attack` 驗收：

- `idle`：胸口呼吸、頭髮與衣料輕微慣性；角色不漂移。
- `attack`：持弓手穩定、拉弦手沿肩肘腕 IK 拉弦、箭與弦對齊；放箭時觸發 `arrow_release`，箭矢才交由遊戲投射物系統處理。
- 驗收重點：肩肘不斷裂、手不穿弓、弦不穿手、箭不漂浮、臉部不變形，動作結束能回到 idle。

## Spine 工程與匯出

完成分層素材後才建立 Spine 專案。先鎖定已授權的 Spine Editor 版本及相容 Runtime 版本，再匯出：

- `character.json`
- `character.atlas`
- `character.png`（或 atlas 宣告的所有紋理頁）
- 八個動畫：`idle`, `attack`, `skill`, `ultimate`, `hit`, `defend`, `victory`, `defeat`
- 三個事件：`arrow_release`, `skill_release`, `ultimate_release`

匯出後執行 `node scripts/validate-spine-assets.mjs`。只有驗證通過、手機與桌機測試完成後，才能把 manifest 狀態改為 `runtime-ready`。

## 目前阻塞項目

- [ ] 可編輯分層原畫（PSD/KRA）
- [ ] 同尺寸透明 PNG 部件
- [ ] layer-manifest.json
- [ ] Spine 編輯器／Runtime 授權與版本鎖定
- [ ] Spine 專案與八個動畫
- [ ] JSON／Atlas／PNG 匯出與事件驗證
- [ ] 遊戲內實機播放測試

**目前狀態：rig blueprint only。** 本規格不代表已經產生骨骼動畫，也不會啟用假動畫替代品。
