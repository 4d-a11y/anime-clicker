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

## 一次性部署設定

1. 登入 Hugging Face，開啟 [建立 Space](https://huggingface.co/new-space)。
2. SDK 選 **Gradio**，硬體選 **ZeroGPU**，建立 Space。Space 名稱可設為 `anime-clicker-character-art-lab`。
3. 在該 Space 的 Settings 中，新增 **Trusted Publisher**，平台選 GitHub Actions，限定：
   - GitHub repository：`4d-a11y/anime-clicker`
   - Branch：`main`
   - Workflow：`sync-huggingface-space.yml`
4. 在 GitHub 專案的 Settings → Secrets and variables → Actions → Variables，新增：
   - Name：`HF_SPACE_ID`
   - Value：`你的HuggingFace帳號/anime-clicker-character-art-lab`
5. 回到 GitHub Actions，執行 **Sync character art lab to Hugging Face**。成功後，Space 會自動建置並出現瀏覽器工作台。

之後只要更新 GitHub 中 `huggingface-space/character-art-lab/`，Actions 就會自動同步，不必再次手動上傳檔案。使用 Trusted Publishing 不需要把 Hugging Face Token 提供給我或放入 GitHub Secret。

**帳號資格：**免費個人帳號需符合 Hugging Face 的帳號條件，官方目前要求已驗證電子郵件且帳號建立超過 30 天；免費帳號最多可託管兩個 ZeroGPU Space。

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
- [GitHub Actions Trusted Publishing](https://huggingface.co/docs/hub/repositories-github-actions)
- [Stable Diffusion v1.5 模型卡](https://huggingface.co/stable-diffusion-v1-5/stable-diffusion-v1-5)
