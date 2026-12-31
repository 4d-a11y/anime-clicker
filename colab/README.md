# 舊版 Colab 啟動器（已不建議用於網頁內容生成）

> **請不要再把免費 Colab + Cloudflare Tunnel 當成 ComfyUI 網頁伺服器。**Google 官方說明，免費 Colab 可能終止主要透過外部 Web UI 操作的內容生成工作。這不是加上背景程序或防暫停迴圈就能修好的問題。

## 改用瀏覽器原型

新建的替代方案位於：

- [Hugging Face ZeroGPU 角色素材工作台原始碼](../huggingface-space/character-art-lab/)
- [直接建立 Hugging Face Space](https://huggingface.co/new-space)

新方案使用 Gradio + Diffusers，直接由 Hugging Face 提供瀏覽器介面和動態 GPU，不需要 Colab、Cloudflare Tunnel、本機安裝或 Comfy Cloud 訂閱。

**限制：**它目前只支援參考圖微調，不是完整 ComfyUI；免費帳號每日 GPU 額度為 5 分鐘，且閒置會休眠。此原型不會拆圖層、建立 Spine 骨架或自動製作八種動畫。

## 舊版筆記本

舊版檔案仍保留作為歷史測試紀錄，不建議再執行：
[comfyui-one-click.ipynb](./comfyui-one-click.ipynb)
