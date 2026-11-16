"""Generate a short response with a local model on one allocated GPU."""

import argparse
from importlib.metadata import version
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model_dir", type=Path)
    args = parser.parse_args()
    model_dir = args.model_dir.resolve()
    if not (model_dir / "config.json").is_file():
        parser.error(f"Model config not found in {model_dir}; download the model first.")

    import torch

    print("vLLM:", version("vllm"))
    print("PyTorch:", torch.__version__)
    print("PyTorch CUDA build:", torch.version.cuda)
    if not torch.cuda.is_available():
        raise RuntimeError("CUDA is unavailable. Run this check in a GPU allocation.")
    print("GPU:", torch.cuda.get_device_name(0))

    from vllm import LLM, SamplingParams

    llm = LLM(
        model=str(model_dir),
        dtype="float16",
        tensor_parallel_size=1,
        max_model_len=256,
        max_num_seqs=1,
        gpu_memory_utilization=0.5,
        enforce_eager=True,
    )
    outputs = llm.generate(
        ["Hello, my name is"],
        SamplingParams(temperature=0, max_tokens=16),
    )
    if len(outputs) != 1 or not outputs[0].outputs or not outputs[0].outputs[0].token_ids:
        raise RuntimeError("vLLM did not generate any tokens.")
    print("Generated:", repr(outputs[0].outputs[0].text))
    print("PASS: vLLM generated tokens on the allocated GPU.")


# vLLM may start worker processes; keep model initialization inside main().
if __name__ == "__main__":
    main()
