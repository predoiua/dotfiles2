#!/usr/bin/env bash

set -e          # Exit on error
# set -o pipefail # Exit on pipe error
set -x          # Enable verbosity

#######################
# NEOVIM
#######################

mandatory_apps=(nvim stow)
for app in ${mandatory_apps[@]}; do
    if ! command -v $app > /dev/null; then
        echo "$app is not installed. Please install it."
        exit 1
    fi
done

NVIM=$HOME/.neovim
mkdir -p $NVIM

program=nvim
stow -v --target=$HOME $program
echo "Done $program"

# Python and SQL tools. Installed with uv because Mason needs python3-venv for them.
if command -v uv > /dev/null; then
    for tool in basedpyright ruff sqlfluff; do
        command -v $tool > /dev/null || uv tool install $tool
    done
else
    echo "WARNING: uv is not installed, skipping basedpyright, ruff and sqlfluff."
fi

# ripgrep powers file search, text search and SQL navigation
command -v rg > /dev/null || echo "WARNING: ripgrep (rg) is not installed."
