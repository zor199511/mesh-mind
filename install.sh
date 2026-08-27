#!/usr/bin/env bash
# MeshMind 安装器：把 mount-vault.sh 装到 ~/.local/bin/mesh-mind 并接入 bashrc。
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/mount-vault.sh"
DEST="$HOME/.local/bin/mesh-mind"

mkdir -p "$(dirname "$DEST")"
install -m 0755 "$SRC" "$DEST"
echo "✓ 已安装 $DEST"

if ! grep -q "mesh-mind" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# MeshMind：sshfs 挂载共享 vault 为单一真相源\nmesh-mind >/dev/null 2>&1\n' >> "$HOME/.bashrc"
  echo "✓ 已接入 ~/.bashrc（新终端自动挂载）"
else
  echo "• ~/.bashrc 已有 mesh-mind 条目，跳过"
fi
echo "提示：首次运行前请设置 MESHMIND_REMOTE_HOST 环境变量或在脚本内修改。"
