# 蒼翼弓使（角色 ID 1）— 素材製作進度

## 本輪收到的參考
1. 全身角色立繪：外觀、服裝、武器比例基準。
2. 四姿勢戰鬥圖：待機、拉弓、射擊及回復姿勢參考。
3. 部件表：弓、能量箭、能量環、三種表情及三種手部姿勢參考。
4. 骨骼配置圖：骨骼層級、左右肢體、弓控制、披風物理與 IK 的參考。

## 本輪已整理的素材（ChatGPT Library 素材包；目前未提交到 GitHub）
- `00_full_character_cutout.png`：全身合成角色初步去背。
- `01_bow_reference.png`：弓參考裁切。
- `02_energy_arrow.png`、`03_energy_ring.png`：技能特效參考裁切。
- `04_face_neutral.png`、`05_face_shout.png`、`06_face_strained.png`：表情參考裁切。
- `07_arm_fist.png`、`08_arm_open_hand.png`、`09_arm_relaxed_hand.png`：手臂／手部姿勢參考裁切。

## 重新檢驗後的素材包狀態

- `cangyi_stage1_source_package.zip`：保留 1024×1536 RGBA 全身去背合成圖與同畫布區域參考遮罩；可作為分件起始底稿，尚非獨立圖層。
- `cangyi_head_torso_stage1.zip`：頭部與軀幹區域遮罩參考，不是可單獨綁定的頭／身 PNG。
- `cangyi_archer_component_layers_v1.zip`：弓、箭、能量環、表情與手部姿勢參考裁切；不是肩／肘／腕骨骼分件。
- `cangyi_archer_spine_clean_v2.zip` 是精簡參考包；`cangyi_archer_spine_pilot_assets.zip` 內含相同的五張完整重複圖片（全身去背、弓、能量箭、能量環、中性表情），並另有較舊的表情／手部參考裁切。不要把兩個 ZIP 當成兩套獨立正式素材。
- `cangyi_archer_base_matte_v2.zip` 的人物服裝與弓造型屬舊版本，與目前 ID 1 主視覺不一致，已排除於本輪來源。
- 上述 ZIP 都留在 ChatGPT Library，不在 GitHub main；GitHub 目前沒有 `layers/` 正式分層目錄。

## 誠實的製作狀態
以上是初步去背及參考裁切，不等於完整 Spine 分層素材。全身圖仍為合成圖；表情與手部圖是參考裁切，並非從全身立繪無縫分離出的可綁定圖層。尚未完成遮擋區補繪、正式分層、mesh/weights、`.spine` 專案或動畫匯出。

## 下一個製作關卡
依照 `rig-spec.json` 的命名建立真正圖層：`body_base`、`head_face`、`hair_back`、`hair_front`、`upper_arm_near`、`forearm_near`、`upper_arm_far`、`forearm_far`、`torso_costume`、`skirt_coat_panels`、`leg_near`、`leg_far`、`bow_main`、`bow_string`、`arrow`、`star_compass`。所有圖層需共用畫布原點與比例，並補齊關節遮擋區。

> 不要把這輪的測試圖片或測試頁面當成角色正式素材。不要把 CSS 動效標示為 Spine 動畫。
