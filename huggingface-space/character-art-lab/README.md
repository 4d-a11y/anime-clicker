---
title: Anime Clicker Character Art Lab
emoji: 🏹
colorFrom: blue
colorTo: indigo
sdk: gradio
app_file: app.py
python_version: "3.10"
short_description: Browser-based reference image refinement for character art
---

# 蒼翼弓使素材工作台（ZeroGPU 原型）

這是一個**瀏覽器操作的角色圖片微調原型**，使用 Hugging Face Spaces Gradio + ZeroGPU + Diffusers，不需要在 Windows 安裝 Python、ComfyUI、CUDA 或 Cloudflare Tunnel。

## 目前功能

- 上傳角色參考圖。
- 輸入正向與負向提示詞。
- 調整保留原圖程度、步數、提示詞強度與隨機種子。
- 生成一張圖並在瀏覽器預覽、下載。

## 部署方式

1. 登入 Hugging Face，開啟 [建立 Space](https://huggingface.co/new-space)。
2. SDK 選 **Gradio**，硬體選 **ZeroGPU**，建立 Space。
3. 將此資料夾內的 `README.md`、`app.py`、`requirements.txt` 放進該 Space 的根目錄。
4. 等待第一次建置及模型下載完成，再從 Space 網頁操作。

免費個人帳號需符合 Hugging Face 的帳號資格，才能自行託管 ZeroGPU Space；官方文件目前列出帳號需已驗證且建立超過 30 天，免費帳號最多可託管兩個 ZeroGPU Space。

## 限制與重要說明

- 免費 ZeroGPU 帳號每日 GPU 額度目前為 **5 分鐘**，會排隊，額度用完需等下次重設；不適合大量出圖。
- 免費硬體閒置時會休眠，不是 24 小時常駐服務。
- 這是 Diffusers 圖片微調介面，**不是 ComfyUI**。
- 此原型不會自動拆分身體圖層、不會補出被遮擋的肢體、不會建立 Spine 骨骼/權重，也不會生成八種可播放動畫。
- 生成結果必須另行下載並納入專案素材；此版本不會自動寫入 GitHub。
- 模型使用 Stable Diffusion v1.5，依其 CreativeML OpenRAIL-M 授權條款使用。

官方限制：
- [ZeroGPU 使用說明與每日額度](https://huggingface.co/docs/hub/spaces-zerogpu)
- [Spaces 免費硬體與休眠說明](https://huggingface.co/docs/hub/spaces-overview)
- [Stable Diffusion v1.5 模型卡](https://huggingface.co/stable-diffusion-v1-5/stable-diffusion-v1-5)
