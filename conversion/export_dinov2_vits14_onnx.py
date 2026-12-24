#!/usr/bin/env python3
"""Export DINOv2 ViT-S/14 to a fixed-shape ONNX feature extractor."""
import argparse
import os
import sys

os.environ["XFORMERS_DISABLED"] = "1"

import torch
import torch.nn as nn

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(os.path.dirname(SCRIPT_DIR))
SOURCE_DIR = os.path.join(PROJECT_DIR, "source")
sys.path.insert(0, SOURCE_DIR)

from dinov2.models import vision_transformer as vits


class DinoV2Wrapper(nn.Module):
    def __init__(self, backbone: nn.Module):
        super().__init__()
        self.backbone = backbone.eval()

    def forward(self, x: torch.Tensor):
        x = self.backbone.prepare_tokens_with_masks(x)
        for block in self.backbone.blocks:
            x = block(x)
        x_norm = self.backbone.norm(x)
        n_reg = self.backbone.num_register_tokens
        return x_norm[:, 0], x_norm[:, n_reg + 1 :]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--checkpoint", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--img-size", type=int, default=518)
    parser.add_argument("--opset", type=int, default=17)
    args = parser.parse_args()

    torch.manual_seed(0)
    model = vits.vit_small(
        img_size=args.img_size,
        patch_size=14,
        init_values=1.0,
        ffn_layer="mlp",
        block_chunks=0,
        num_register_tokens=0,
        interpolate_antialias=False,
        interpolate_offset=0.1,
    )
    state_dict = torch.load(args.checkpoint, map_location="cpu", weights_only=True)
    model.load_state_dict(state_dict, strict=True)
    wrapper = DinoV2Wrapper(model).eval()
    dummy = torch.randn(1, 3, args.img_size, args.img_size)

    with torch.inference_mode():
        torch.onnx.export(
            wrapper,
            dummy,
            args.output,
            export_params=True,
            opset_version=args.opset,
            do_constant_folding=True,
            input_names=["input"],
            output_names=["cls_token", "patch_tokens"],
            dynamo=False,
        )
    print(f"exported: {args.output}")

    import onnx
    from onnxsim import simplify
    import onnxruntime as ort

    onnx_model = onnx.load(args.output)
    simplified, ok = simplify(onnx_model)
    if not ok:
        raise RuntimeError("onnxsim simplification failed")
    onnx.save(simplified, args.output)
    print("simplified: ok")

    session = ort.InferenceSession(args.output, providers=["CPUExecutionProvider"])
    with torch.inference_mode():
        ref_cls, ref_patch = wrapper(dummy)
    ort_cls, ort_patch = session.run(None, {"input": dummy.numpy()})
    diff_cls = abs(ort_cls - ref_cls.numpy()).max()
    diff_patch = abs(ort_patch - ref_patch.numpy()).max()
    print(f"max|cls diff| = {diff_cls:.3e}, max|patch diff| = {diff_patch:.3e}")
    if diff_cls >= 1e-3 or diff_patch >= 1e-3:
        raise RuntimeError("ONNX Runtime numerical verification failed")
    print("verification passed")


if __name__ == "__main__":
    main()
