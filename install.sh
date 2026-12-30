#!/usr/bin/env bash
# Liga o Lornowo shell na pasta do usuario (links, para um git pull ja atualizar).
set -e
R=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$HOME/.config/quickshell" "$HOME/.local/bin"
ln -sfn "$R/quickshell" "$HOME/.config/quickshell/lornowo"
ln -sfn "$R/themes" "$HOME/.config/themes"
for f in "$R"/bin/*; do ln -sfn "$f" "$HOME/.local/bin/"; done
