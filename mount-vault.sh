#!/usr/bin/env bash
# MeshMind —— 把「真相源」机器上的 vault 经 sshfs 挂载到本机，作为单一记忆源。
# 幂等：已挂载则跳过；未挂载但本地有内容则备份让位。
#
# 配置（环境变量或改下方默认值）：
#   MESHMIND_REMOTE_HOST   真相源 user@host（必填，如 zor@100.81.102.40）
#   MESHMIND_REMOTE_VAULT  真相源 vault 真实绝对路径；留空则自动 readlink ~/vault
#   MESHMIND_LOCAL_MOUNT   本机挂载点，默认 $HOME/vault
set -euo pipefail

REMOTE_HOST="${MESHMIND_REMOTE_HOST:-user@your-tailscale-ip}"
REMOTE_VAULT="${MESHMIND_REMOTE_VAULT:-}"
LOCAL_MOUNT="${MESHMIND_LOCAL_MOUNT:-$HOME/vault}"

if [ "$REMOTE_HOST" = "user@your-tailscale-ip" ]; then
  echo "✗ 请先设置 MESHMIND_REMOTE_HOST（或改脚本顶部默认值）" >&2
  exit 1
fi

# 远程 ~/vault 常为符号链接，sshfs 不跟随，需解析真实路径
if [ -z "$REMOTE_VAULT" ]; then
  REMOTE_VAULT="$(ssh -o BatchMode=yes "$REMOTE_HOST" 'readlink -f "$HOME/vault"' 2>/dev/null)"
fi
[ -n "$REMOTE_VAULT" ] || { echo "✗ 无法解析远程 vault 路径，请显式设置 MESHMIND_REMOTE_VAULT" >&2; exit 1; }
REMOTE="$REMOTE_HOST:$REMOTE_VAULT"

if mountpoint -q "$LOCAL_MOUNT"; then
  echo "✓ $LOCAL_MOUNT 已挂载，跳过"
  exit 0
fi

if [ -d "$LOCAL_MOUNT" ] && [ -n "$(ls -A "$LOCAL_MOUNT" 2>/dev/null)" ]; then
  BACKUP="$HOME/vault-local-presync"
  mv "$LOCAL_MOUNT" "$BACKUP"
  echo "→ 本地 $LOCAL_MOUNT 已备份为 ~/$BACKUP"
fi

mkdir -p "$LOCAL_MOUNT"
sshfs "$REMOTE" "$LOCAL_MOUNT" \
  -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3 \
  -o default_permissions,uid="$(id -u)",gid="$(id -g)" \
  && echo "✓ 已挂载 $LOCAL_MOUNT -> $REMOTE (单一真相源)" \
  || { echo "✗ 挂载失败，请确认 sshfs 已装、SSH 可达且免密" >&2; exit 1; }
