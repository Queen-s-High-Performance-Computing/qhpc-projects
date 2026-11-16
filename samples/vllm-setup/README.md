# vLLM setup and GPU check on the CAC

[install.sh](install.sh) follows CAC's recommended setup (November 2026): load `StdEnv/2023 cuda/13 python/3.14 arrow/25 opencv/4.14` and install `vllm==0.32.0` from the Alliance wheelhouse with `pip --no-index`. No uv or Rust installation is needed.

Requires CAC access, those modules, shared home storage, internet access on the login node for the test model, and a compatible NVIDIA GPU allocation for the test. Resource requests in the job are starting values; adjust them and supply your allocation's account/partition options as needed.

## Install on the login node

From the repository root, in a fresh CAC login shell:

```bash
bash samples/vllm-setup/install.sh
```

This creates `~/.venvs/qhpc-vllm-cac`, checks dependencies, and saves package/module versions inside the environment. It refuses to overwrite an existing environment; pass a new directory as the first argument to install elsewhere. Recreating it still requires the recorded wheels and modules to remain available.

## Test in a GPU allocation

On the **login node**, activate the environment and download the small model used in the vLLM quickstart to shared storage:

```bash
module load StdEnv/2023 cuda/13 python/3.14 arrow/25 opencv/4.14
source "$HOME/.venvs/qhpc-vllm-cac/bin/activate"
hf download facebook/opt-125m --local-dir "$HOME/models/opt-125m"
```

From the repository root, submit [test.slurm](test.slurm). To target the club node:

```bash
sbatch --nodelist=frnt201 samples/vllm-setup/test.slurm
```

The job requests one GPU, loads the same modules, and runs [check-vllm.py](check-vllm.py) with the local model in Hugging Face offline mode. It logs the node, driver, PyTorch/CUDA versions, and GPU name, then uses vLLM to generate up to 16 tokens. Success requires generated tokens and prints `PASS: vLLM generated tokens on the allocated GPU.` in `vllm-test-JOBID.out`; failures exit nonzero. This checks basic inference, not serving performance or response quality.

For custom paths, use `sbatch samples/vllm-setup/test.slurm MODEL_DIRECTORY ENV_DIRECTORY`. This setup and GPU job have not been executed on the CAC.

References: [vLLM 0.32.0 quickstart](https://docs.vllm.ai/en/v0.32.0/getting_started/quickstart/), [Hugging Face model downloads](https://huggingface.co/docs/huggingface_hub/guides/cli#download-to-a-local-folder), [repeatable pip installs](https://pip.pypa.io/en/stable/topics/repeatable-installs/), and [Slurm batch submission](https://slurm.schedmd.com/sbatch.html).
