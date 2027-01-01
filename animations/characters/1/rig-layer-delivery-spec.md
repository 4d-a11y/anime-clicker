# 蒼翼弓使｜正式分層製作清單 v1

本文件將已收到的角色立繪、四姿勢戰鬥參考、部件表與骨骼配置圖轉成可執行的分層交付規格。它不是已完成的 PSD，也不代表下列 PNG 已存在。

## 唯一畫布規則
- 所有正式部件使用同一畫布尺寸、同一原點與相同縮放；不可各自裁切後再靠猜測對位。
- 建議先以角色全身主立繪的長寬比建立母版，透明邊界保留足夠旋轉空間。
- 每個部件交付 RGBA PNG；檔名固定、不可用「final2」「new」等重複命名。
- 遮擋區需補畫到關節旋轉後不露底；不能只沿可見輪廓切圖。

## 正式圖層清單（27 個核心透明 PNG 部件；與驗收腳本一致）
| 檔名 | Spine slot / bone | 製作要求 |
|---|---|---|
| 01_body_base.png | body_base / body | 軀幹底層，補齊肩、腰、髖遮擋 |
| 02_neck.png | neck / neck | 頸部，藏於頭部與衣領下 |
| 03_head_face.png | head_face / head | 臉、耳、五官；表情另做附件 |
| 04_hair_back.png | hair_back / hair_back | 後髮，延伸至肩後 |
| 05_hair_front.png | hair_front / hair_front | 前髮與瀏海，與眼睛區分 |
| 06_hair_side_l.png | hair_side_l / head | 左側髮束 |
| 07_hair_side_r.png | hair_side_r / head | 右側髮束 |
| 08_cape_back.png | cape_back / cape_root | 披風背面主體 |
| 09_cape_tail_l.png | cape_tail_l / cape_mid | 左披風尾，至少兩段可變形 |
| 10_cape_tail_r.png | cape_tail_r / cape_mid | 右披風尾，至少兩段可變形 |
| 11_cape_front_l.png | cape_front_l / chest | 左前披肩 |
| 12_cape_front_r.png | cape_front_r / chest | 右前披肩 |
| 13_torso_costume.png | torso_costume / chest | 上身衣物與胸甲 |
| 14_belt_pouches.png | belt_pouches / pelvis | 腰帶、腰包及吊飾 |
| 15_upper_arm_l.png | upper_arm_l / upper_arm_near | 上臂，肩端需延伸進軀幹 |
| 16_forearm_l.png | forearm_l / forearm_near | 前臂，肘端需補畫 |
| 17_hand_l.png | hand_l / hand_near | 握弓手，手指與弓柄需分清 |
| 18_upper_arm_r.png | upper_arm_r / upper_arm_far | 上臂，肩端需延伸進軀幹 |
| 19_forearm_r.png | forearm_r / forearm_far | 前臂，肘端需補畫 |
| 20_hand_r.png | hand_r / hand_far | 拉弦手，需預留拉弦姿勢 |
| 21_thigh_l.png | thigh_l / thigh_near | 大腿，髖端補畫 |
| 22_shin_foot_l.png | shin_foot_l / shin_near | 小腿與腳合併一層；膝踝遮擋完整 |
| 23_thigh_r.png | thigh_r / thigh_far | 大腿，髖端補畫 |
| 24_shin_foot_r.png | shin_foot_r / shin_far | 小腿與腳合併一層；膝踝遮擋完整 |
| 25_bow.png | bow / bow_root | 弓身獨立附件，保留握把與弓臂輪廓 |
| 26_bow_string.png | bow_string / bow_string_top | 弓弦獨立附件，可在拉弓時變形 |
| 27_arrow.png | arrow / arrow_root | 箭矢獨立附件，攻擊時沿瞄準方向移動 |

## 表情與特效（獨立附件，不重複複製全身）
- 表情：neutral、shout、strained；只輸出眼睛／眉／嘴等需要切換的局部，不重複輸出三張頭像。
- 特效：energy_arrow、energy_ring；以透明 PNG 獨立輸出，可在遊戲中開關。
- 箭袋與箭支：quiver、quiver_arrows，掛在背部骨骼，與弓箭攻擊分開控制。

## 骨架父子關係與 pivot
- root → hip → waist → chest → neck → head。
- chest → shoulder_L → arm_upper_L → arm_lower_L → hand_L；右側同理。
- hip → thigh_L → calf_L → foot_L；右側同理。
- chest → cape_back → cloak_tails_L / cloak_tails_R。
- hand_L → bow；bow → bow_string；hand_R → arrow（攻擊時由動畫控制）。
- pivot 放在真實關節中心；武器 pivot 放在握持點；披風尾 pivot 放在布料連接點。

## 驗收條件
1. 隱藏任一肢體圖層時，不會連帶擦除其他部件。
2. 肩、肘、髖、膝、踝各自旋轉 30°，沒有透明破洞或硬切白邊。
3. 披風左右尾可獨立擺動；弓弦可拉伸；箭矢可獨立發射。
4. 所有圖層疊回母版時，位置、比例、色彩與角色參考一致。
5. 完成上述條件後才進 Spine mesh / weights；不可將概念參考裁切宣稱為正式 rig layer。

## 目前狀態
- 已收到四類參考圖並完成整理。
- 已有初步整體去背圖及少量參考裁切。
- **正式 27 個核心透明分層、遮擋補繪、Spine 專案、mesh/weights、八組動畫均尚未完成。**
- 本清單是下一輪美術拆件的明確交付規格，不會把參考裁切重複包裝成正式素材。
