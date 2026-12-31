# Import spaces before torch/diffusers so ZeroGPU can patch CUDA correctly.
import spaces

import torch
import gradio as gr
from diffusers import AutoPipelineForImage2Image
from PIL import Image

MODEL_ID = "stable-diffusion-v1-5/stable-diffusion-v1-5"

# ZeroGPU requires the pipeline to be initialized at module scope and moved to CUDA.
pipe = AutoPipelineForImage2Image.from_pretrained(
    MODEL_ID,
    torch_dtype=torch.float16,
).to("cuda")
pipe.enable_attention_slicing()


def prepare_reference(image: Image.Image) -> Image.Image:
    """Resize a reference image while preserving its aspect ratio."""
    if image is None:
        raise gr.Error("請先上傳角色參考圖。")

    image = image.convert("RGB")
    width, height = image.size
    if width < 64 or height < 64:
        raise gr.Error("圖片尺寸太小，請使用至少 64×64 像素的圖片。")

    scale = min(768 / max(width, height), 1.0)
    new_width = max(64, int(width * scale) // 8 * 8)
    new_height = max(64, int(height * scale) // 8 * 8)
    return image.resize((new_width, new_height), Image.Resampling.LANCZOS)


@spaces.GPU(duration=120)
def refine_character(
    reference: Image.Image,
    prompt: str,
    negative_prompt: str,
    strength: float,
    steps: int,
    guidance: float,
    seed: int,
):
    """Refine one uploaded character reference image with a diffusion model."""
    if not prompt or not prompt.strip():
        raise gr.Error("請輸入正向提示詞。")

    source = prepare_reference(reference)
    generator = torch.Generator(device="cuda").manual_seed(int(seed))

    try:
        result = pipe(
            prompt=prompt.strip(),
            negative_prompt=(negative_prompt or "").strip(),
            image=source,
            strength=float(strength),
            num_inference_steps=int(steps),
            guidance_scale=float(guidance),
            generator=generator,
        ).images[0]
    except Exception as exc:
        raise gr.Error(f"生成失敗：{type(exc).__name__}: {exc}") from exc

    return result


with gr.Blocks(title="蒼翼弓使素材工作台") as demo:
    gr.Markdown(
        """
        # 🏹 蒼翼弓使素材工作台
        在瀏覽器上傳參考圖並微調角色圖像。首次啟動會下載模型，請等待 Space 完成建置。

        **目前是圖片微調原型，不是 ComfyUI，也不會直接產生 Spine 骨骼或戰鬥動畫。**
        """
    )

    with gr.Row():
        with gr.Column():
            reference = gr.Image(
                label="角色參考圖",
                type="pil",
                image_mode="RGB",
            )
            prompt = gr.Textbox(
                label="正向提示詞",
                lines=4,
                value=(
                    "anime fantasy male archer, silver white hair, elegant dark teal "
                    "and white costume, preserve the same character identity, "
                    "full body, clean detailed anime illustration"
                ),
            )
            negative_prompt = gr.Textbox(
                label="負向提示詞",
                lines=2,
                value=(
                    "different person, different outfit, blurry, low quality, "
                    "extra arms, extra fingers, extra limbs, missing hands, "
                    "text, watermark, cropped body"
                ),
            )

        with gr.Column():
            strength = gr.Slider(
                minimum=0.15,
                maximum=0.75,
                value=0.35,
                step=0.05,
                label="變化幅度（越低越保留原圖）",
            )
            steps = gr.Slider(
                minimum=10,
                maximum=24,
                value=16,
                step=1,
                label="生成步數（會消耗 GPU 額度）",
            )
            guidance = gr.Slider(
                minimum=3.0,
                maximum=9.0,
                value=6.5,
                step=0.5,
                label="提示詞影響程度",
            )
            seed = gr.Number(
                value=20270101,
                precision=0,
                label="隨機種子（相同設定可重現相近結果）",
            )
            run_button = gr.Button("生成角色圖片", variant="primary")

    output = gr.Image(label="生成結果", type="pil")

    run_button.click(
        fn=refine_character,
        inputs=[reference, prompt, negative_prompt, strength, steps, guidance, seed],
        outputs=output,
    )

    gr.Markdown(
        """
        ---
        免費 ZeroGPU 每日額度有限，建議先用低步數測試。完成的圖片請自行下載保存；
        本原型不會自動上傳至 GitHub，也不會修改遊戲正式角色素材。
        """
    )

demo.queue(max_size=2).launch()
