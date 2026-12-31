# 蒼翼弓使 ID 1｜Library 來源素材包實際檢驗紀錄

檢驗日期：2027-01-01
檢驗範圍：目前可讀取的 ChatGPT Library 原始 ZIP；不是僅依檔名或先前摘要判斷。

## 來源身份交叉檢查

- GitHub `data.json`：ID 1 名稱「蒼翼弓使」、`gender: M`、技能「蒼穹貫星矢」、形象描述為銀髮男性弓使。
- `animations/characters/1/rig-spec.json`：ID 1、名稱相同、`gender: M`。
- 本次開啟檢查的 Library 圖 `銀羽秘弓的冷峻弓爵.png`：銀白髮男性弓使、黑白青藍服裝、長弓；與 ID 1 的男性弓使設定方向相符。它仍應作為外觀參考，除非明確確認其為最終主立繪，不得自行取代遊戲中的 `1.jpg`。
- 因此，目前可驗證的 gender 欄位是 M；先前稱資料為 F 的說法不正確。

## ZIP 檔案實際內容

| Library 檔案 | 檔案大小 | 已確認內容 | 判定 |
|---|---:|---|---|
| `cangyi_stage1_source_package.zip` | 5,624,246 bytes | 1024×1536 RGBA 全身合成去背圖 1 張；同畫布頭髮、軀幹、手臂、腿、弓、披風區域參考圖 6 張 | 最可靠的分件起始底稿；區域圖不是獨立骨骼部件 |
| `cangyi_head_torso_stage1.zip` | 4,259,299 bytes | 頭部與軀幹區域參考 PNG 2 張及檢視圖 | 遮罩／區域參考，不是獨立頭身圖層 |
| `cangyi_archer_component_layers_v1.zip` | 861,117 bytes | 弓、能量箭、能量環、三種表情、三種手部姿勢 | 局部參考附件；沒有完整肩肘腕分件 |
| `cangyi_archer_spine_clean_v2.zip` | 1,584,087 bytes | 全身去背圖、弓、能量箭、能量環、中性表情 | 精簡參考包；不是 Spine 匯出 |
| `cangyi_archer_spine_pilot_assets.zip` | 2,088,082 bytes | 上述五張圖片及其他表情、手部姿勢參考 | 與 clean_v2 有重複內容，不是另一套完整正式素材 |

## 重複檔案核對

以 SHA-256 比對 `clean_v2` 與 `pilot_assets`，以下五張圖片逐位元完全相同：
- `00_full_character_cutout.png`
- `01_bow_reference.png`
- `02_energy_arrow.png`
- `03_energy_ring.png`
- `04_face_neutral.png`

兩包仍有額外參考內容差異，因此不應把整個 ZIP 當成完全重複檔案；可在正式整合時只保留一份共用圖片，保留其他有用的姿勢參考。

## 明確缺件（不得標示為完成）

1. 共同畫布座標下的獨立身體圖層。
2. 頭髮前後層、頭部、頸部及軀幹的真實分離。
3. 肩、肘、腕、髖、膝遮擋區補繪。
4. 左右手臂與雙腿可獨立旋轉的透明 PNG。
5. 弓弦獨立圖層與可獨立發射的箭矢圖層（現有弓／箭只是參考裁切）。
6. Spine 專案、mesh／weights、Atlas／texture／JSON 匯出。
7. idle、attack、skill、ultimate、hit、defend、victory、defeat 八個正式動畫。

## 下一步製作順序

1. 以 `cangyi_stage1_source_package.zip` 中的 `00_full_character_alpha_source.png` 作為拆件底稿，保持 1024×1536 畫布、原點及 Alpha。
2. 先完成頭部組（head、hair_front、hair_back、neck），疊回母版檢查位置。
3. 再完成軀幹與披風組，處理被頭髮／手臂遮擋的區域。
4. 再拆雙臂、雙腿、弓、弓弦、箭。
5. 通過透明 PNG 分層驗收後，才開始 Spine mesh／weights 與動畫。

## 限制

本次已檢查 ZIP 目錄、檔案大小、全身來源圖尺寸／RGBA，以及重複圖片雜湊；未將參考裁切誤判為 rig-ready layer。這份紀錄本身不是分層美術交付。


## 後續使用者指定正式來源的校正（2027-01-01）

使用者提供正式 GitHub 原圖 `1.jpg` 後，直接對照畫面確認：
- `1.jpg` 是左側放大臉部、中央全身人物、右側弓與裝飾背景的複合式宣傳立繪。
- Library 的 `00_full_character_alpha_source.png` 是另一份透明全身圖。雖然人物概念相近，但披肩／羽飾、服裝裝飾、弓的造型細節及構圖與 `1.jpg` 不完全一致。
- 沒有來源鏈或像素證據可證明 Library 圖是從正式 `1.jpg` 精確分離而來。
- 因此，先前把該 Library 圖判為正式分件起始底稿的結論作廢。它與其區域遮罩只能保留為參考，不能用於正式 rig parts，也不能把它的遮罩座標套用到 `1.jpg`。
- 正式來源以 `1.jpg` 為唯一基準。必須重新從中央全身角色建立透明工作底稿，再進行頭髮／臉／頸／身體分件。

本修正優先於本報告前段中「較適合開始拆件」的舊判斷。
