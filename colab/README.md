# 一鍵啟動 ComfyUI（純網頁／Google Colab）

## 開啟筆記本

[在 Google Colab 開啟 ComfyUI 啟動器](https://colab.research.google.com/github/4d-a11y/anime-clicker/blob/main/colab/comfyui-one-click.ipynb)

## 第一次啟動

1. 在 Colab 選「執行階段 → 變更執行階段類型 → T4 GPU」。免費額度用盡或 GPU 暫時不可用時，可能無法分配。
2. 選「執行階段 → 全部執行」。
3. 輸入允許登入 ComfyUI 的電子郵件。
4. 等待 ComfyUI、測試模型與 Cloudflare Quick Tunnel 啟動。
5. 開啟輸出的臨時網址，並以允許的電子郵件完成驗證。

## 這個啟動器目前會做的事

- 在 Google Colab 臨時 GPU VM 安裝 ComfyUI，同時保留 Colab 原有 CUDA PyTorch，不用未鎖定的依賴覆蓋 GPU 版本。
- 下載 Stable Diffusion 1.5 FP16 基礎測試 checkpoint。
- 自動送出 512×512 測試生成工作，等候完成並顯示生成圖；生成測試成功後才建立臨時安全入口。
- 將 ComfyUI 限制在 Colab VM 的 127.0.0.1:8188。
- 透過 Cloudflare Quick Tunnel 暫時提供網頁入口，並限制允許登入的電子郵件。

## 不會自動做的事

- 尚未將 Colab 工作階段自動註冊到 Cloudflare Worker。
- 尚未讓 anime-clicker 直接呼叫這個臨時 ComfyUI。
- 尚未生成蒼翼弓使拆件、mesh、weights 或八種 Spine 動畫。
- 尚未自動上傳生成檔案回 GitHub。

這些不是已完成的功能；必須接續完成 API 橋接、資產工作流程和遊戲端整合後才能啟用。

## 免費方案限制

Google Colab 官方說明免費資源的 GPU 可用性、使用額度、閒置逾時與最長工作階段都會變動；免費工作階段最長可達 12 小時，但不保證能用滿。Cloudflare Quick Tunnel 沒有 uptime 保證，網址每次重啟可能改變，且有並行請求限制。此方案用於臨時網頁製作，不適合正式遊戲長期服務。

模型授權：CreativeML OpenRAIL-M。使用前請閱讀模型卡與授權條款。

官方文件：
- Colab FAQ： https://research.google.com/colaboratory/faq.html
- Cloudflare Quick Tunnel： https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/
- ComfyUI： https://github.com/Comfy-Org/ComfyUI
- 模型卡： https://huggingface.co/Comfy-Org/stable-diffusion-1.5
