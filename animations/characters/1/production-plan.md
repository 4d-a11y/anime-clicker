# 蒼翼弓使（角色 ID 1）— Spine 2D 製作規格

> 狀態：美術參考與綁定規格階段。此文件不是已完成的 Spine 專案，也不代表已有可播放的骨骼動畫。

## 美術基準

- **遊戲身份基準**：`data.json` 的角色 ID 1 為「蒼翼弓使」，`gender: M`；遊戲原始展示立繪為根目錄 `1.jpg`，優化顯示圖為 `images/characters/1.webp`。兩者用於核對遊戲內身份與辨識度，不是可直接拆件的透明角色母版。
- **主要製作參考組**：使用者提供的四張圖，以 `source/user-provided-four-reference-images.md` 登記的原始檔名、SHA-256 及用途為準：`CC614931-DE76-40B2-A803-B3982A334F1D.jpeg` 作全身造型與比例工作參考；`05825E5E-B772-495F-AD5D-59707B832ABD.jpeg` 作骨架／pivot／IK／draw-order 規劃；`47D0761A-F7D4-4E4D-8C0B-160DA3934BA5.jpeg` 作動作姿勢參考；`69A3AEAC-5B93-4393-848A-4376CFCBBD36.jpeg` 作弓箭、特效、表情與手部參考。
- **來源關係**：四張主要製作參考圖是美術與動畫製作依據；`1.jpg` 是遊戲展示身份基準。兩者用途不同，需交叉校準，不能將其中一張誤稱為另一張的唯一來源。
- **舊 Library 素材包隔離**：`cangyi_stage1_source_package.zip`、`cangyi_head_torso_stage1.zip`、`cangyi_archer_component_layers_v1.zip`、`cangyi_archer_spine_clean_v2.zip`、`cangyi_archer_spine_pilot_assets.zip` 只作歷史參考與技術比對。它們不是已驗收的正式拆件來源；其去背圖、遮罩與區域裁切不得直接套用到四張主要參考圖或混入正式 atlas。舊素材與正式來源差異尚未全部完成逐件像素驗收，因此先隔離保留，不刪除。
- **外觀基準**：銀白短髮、藍色眼睛、尖耳、修長男性體態、白／青藍羽飾披風、深色服裝、銀色護甲與長弓。角色資料以男性（`M`）為準。
- **製作原則**：四張圖均為 RGB 參考，不是可直接匯入 Spine 的透明圖層。必須重新建立一致畫布、獨立部件與關節遮擋補繪；任何舊遮罩均不得未經對位驗收直接重用。

## 素材交付要求

正式 Spine 專案需要透明背景、可獨立編輯的 PNG 圖層；目前概念圖／動作表不能直接替代這些圖層。

### 必要圖層

1. body：軀幹、腰、骨盆，需補全被衣物遮擋的區域。
2. head：頭部、耳朵、頸部。
3. face：眼白、瞳孔、眼皮、眉毛、嘴型；至少中性、攻擊、受擊三種表情。
4. hair：後髮、側髮、瀏海分層，瀏海與髮束需可獨立擺動。
5. arms：左右上臂、前臂、手掌分件；肩、肘、腕關節處需預留重疊區。
6. legs：左右大腿、小腿、腳掌分件；膝、踝關節處需預留重疊區。
7. costume：披風前片、披風後片、左右披風尾、衣襬、肩飾、腰帶、袋子、吊飾。
8. equipment：弓身、弓弦、箭袋、箭矢、羽飾；弓弦必須獨立。
9. vfx：蓄力光、能量箭、射擊拖尾、命中環、技能光效。特效與角色身體分開。

### 骨架命名（建議）

- root
- hip → waist → chest → neck → head
- shoulder_L → arm_upper_L → arm_lower_L → hand_L
- shoulder_R → arm_upper_R → arm_lower_R → hand_R
- thigh_L → calf_L → foot_L
- thigh_R → calf_R → foot_R
- hair_bangs_01..03、hair_side_L/R_01..02
- cloak_tail_L/R_01..05
- bow、bow_string、quiver、tassel
- IK_foot_L、IK_foot_R

左右命名以角色自身左右為準，不以畫面左右為準。

## 動畫清單

| 動畫 | 內容 |
|---|---|
| idle | 呼吸、眨眼、頭髮與披風物理擺動 |
| attack | 抬弓、搭箭、拉弦、放箭、回復 |
| skill | 蓄力、能量箭成形、發射 |
| ultimate | 展開箭陣、集中能量、連續射擊／終結箭 |
| hit | 受擊後仰、短暫失衡 |
| defend | 舉弓格擋、身體重心後移 |
| victory | 收弓、站穩、披風回擺 |
| defeat | 身體失力、單膝跪地、低頭 |

## Spine 綁定與輸出驗收

- 所有關節圖層需有足夠重疊，避免旋轉時露出空洞。
- 披風、頭髮使用獨立物理鏈；弓與弓弦需獨立控制。
- 拉弓姿勢必須檢查肩、肘、腕與弓弦的連動，不可只旋轉整隻手臂。
- 交付 Spine 專案原檔，以及 runtime 可讀取的 skeleton JSON、atlas、texture PNG。
- 遊戲端需載入正式 Spine runtime，並在實際戰鬥中驗證八個動畫名稱與播放切換。
- 只有完成匯出、載入及遊戲內測試後，才能標記為「Spine 動畫完成」。

## 目前缺少的正式交付物

- 完整透明分層角色 PNG（含遮擋區補畫）。
- Spine 編輯器專案檔（.spine）。
- 骨骼網格、權重與八個動畫時間軸。
- Spine 匯出檔及遊戲端 runtime 整合測試。

## 參考圖說明

角色主視覺、動作參考、拆件參考與骨骼配置圖均屬製作參考，不可直接當成可變形的獨立圖層。正式拆件應由主視覺逐區重建，並保留一致的畫布尺寸、錨點與命名。