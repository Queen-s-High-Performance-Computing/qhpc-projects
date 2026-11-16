#!/bin/bash

# Run on the CAC login node. These were instructions provided by the CAC according to their wheelhouse.

# Load necessary modules
module --force purge
module load StdEnv/2023 cuda/13 python/3.14 arrow/25 opencv/4.14

# Create .venv dir for this specific project
venv_dir="${1:-$HOME/.venvs/qhpc-vllm-cac}"
if [[ -e "$venv_dir" ]]; then
    echo "Environment already exists: $venv_dir. Pass a new path as the first argument." >&2
    exit 1
fi

mkdir -p "$(dirname "$venv_dir")"
virtualenv --no-download "$venv_dir"
source "$venv_dir/bin/activate"
python -m pip install --no-index --upgrade pip
python -m pip install --no-index "vllm==0.32.0"
python -m pip check

printf '\nInstalled vLLM in %s\nRun test.slurm next to check GPU inference.\n' "$venv_dir"
