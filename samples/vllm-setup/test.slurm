#!/bin/bash -l
#SBATCH --job-name=qhpc-vllm-test
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --gres=gpu:1
#SBATCH --mem=16G
#SBATCH --time=00:15:00
#SBATCH --output=vllm-test-%j.out

set -euo pipefail

# Submit from the repository root. Override account/partition/node via sbatch.
cd "$SLURM_SUBMIT_DIR"
module --force purge
module load StdEnv/2023 cuda/13 python/3.14 arrow/25 opencv/4.14

model_dir="${1:-$HOME/models/opt-125m}"
venv_dir="${2:-$HOME/.venvs/qhpc-vllm-cac}"
if [[ ! -d "$model_dir" || ! -f "$venv_dir/bin/activate" ]]; then
    echo "Run install.sh and download the test model first; see the sample README." >&2
    exit 1
fi
source "$venv_dir/bin/activate"

hostname
nvidia-smi
python -m pip check

# Use the local model without contacting Hugging Face from the compute node.
export HF_HUB_OFFLINE=1
export TRANSFORMERS_OFFLINE=1
python -u samples/vllm-setup/check-vllm.py "$model_dir"
