# 🧠 MeshMind

![sync](https://img.shields.io/badge/sync-single--source--of--truth-2ea44f)
![platforms](https://img.shields.io/badge/platforms-opencode%20%2F%20OpenClaw%20%2F%20Hermes-brightgreen)
![license](https://img.shields.io/badge/license-MIT-blue)

> 一份记忆，多机共享。让你在家里的服务器、云主机、随身笔记本上跑的 **opencode / OpenClaw / Hermes** 等智能体，共用同一个知识库（vault），实时同步、单一真相源。

## ✨ 为什么需要它

出门带笔记本，家里/云上有服务器，两边都在跑智能体助手。每个助手都会沉淀记忆（对话纪要、技术笔记、决策记录），但默认各自写本地文件——**记忆很快分叉**：

- 笔记本那边总结了短视频流水线，服务器那边规划了选股软件，谁也看不到谁
- 想「让两个助手共享记忆」？复制来复制去，改一处另一处就过期
- 多智能体（opencode、OpenClaw、Hermes…）各有各的格式，但底层的「知识库」可以是同一份

MeshMind 的解法：**选一台机器做真相源，其余机器把本地 vault 路径用 sshfs 挂载到真相源**。所有智能体读写同一份文件，天然实时同步、零合并冲突。

## 🎯 适用场景

| 你的情况 | MeshMind 帮你 |
|---|---|
| 笔记本 + 家里/云服务器都在跑 opencode | 两边归档进同一个 vault |
| 同时用 opencode 和 OpenClaw / Hermes | 知识库共享，格式各自适配 |
| 多台机器、多个智能体 | 单一真相源，不再复制同步 |

## 🚀 快速开始

```bash
# 1. 装 sshfs（真相源与被挂载机器都需 fuse 支持）
sudo apt install -y sshfs

# 2. 取脚本（任一非真相源机器，推荐 git clone，走 SSH 不受 HTTPS 封锁影响）
git clone git@github.com:zor199511/mesh-mind.git ~/.cache/mesh-mind
cp ~/.cache/mesh-mind/mount-vault.sh ~/mount-vault.sh
chmod +x ~/mount-vault.sh
# 备选：若你的网络能访问 raw.githubusercontent.com，也可单文件拉取
#   curl -fsSL https://raw.githubusercontent.com/zor199511/mesh-mind/main/mount-vault.sh -o ~/mount-vault.sh

# 3. 配置：用环境变量，或直接改脚本顶部
export MESHMIND_REMOTE_HOST="user@your-tailscale-ip"   # 真相源
export MESHMIND_LOCAL_MOUNT="$HOME/vault"             # 本机挂载点（默认）
#    REMOTE_VAULT 留空则自动 readlink ~/vault；若远程是符号链接务必留空让其自动解析

# 4. 挂载
~/mount-vault.sh

# 5. 开机自启
echo '~/mount-vault.sh >/dev/null 2>&1' >> ~/.bashrc
```

## 🧩 工作原理

```
真相源机器 (服务器)                其他机器 (笔记本)
~/vault  (真实知识库)   <——sshfs——   ~/vault (挂载点 = 同一份)
   ↑ opencode 写               ↑ opencode / OpenClaw / Hermes 写
```

- 所有机器读写的是**同一个远端目录**，任意一端归档，其他端秒级可见
- 不需要数据库、不需要中心服务，纯 sshfs + SSH/Tailscale 可达
- 幂等：脚本检测已挂载就跳过；本地若有旧内容先备份让位

## ⚠️ 踩坑（必读）

1. **远程 vault 是符号链接时，sshfs 不跟随，报 `Not a directory`**
   用 `readlink -f "$HOME/vault"` 解析出真实绝对路径作挂载源，别写 `~` 也别写 symlink 本身。脚本默认自动解析，无需手填。
2. **sshfs daemon 持有启动 shell 的 stdout**：在管道型 shell 里会导致命令判定「未结束」而超时。用 `setsid ... </dev/null >log 2>&1 &` 完全脱离可规避。
3. **别用 `pkill -f sshfs` 清理**：`-f` 匹配整条命令行，会误杀执行清理的 bash 自身，造成零输出超时；改用 `pkill -x sshfs`。
4. 挂载依赖机器间 SSH 可达（Tailscale / 端口转发均可），且已配置免密登录。

## 📁 目录结构

```
mesh-mind/
├── README.md          # 本文件
├── mount-vault.sh     # 核心挂载脚本（幂等 + 动态解析 symlink）
├── install.sh         # 可选：安装到 ~/.local/bin 并接入 bashrc
├── LICENSE            # MIT
└── .gitignore
```

## 🛡️ 设计哲学

- **单一真相源**：不做双向合并，避免冲突；一端为权威，其余挂载。
- **最小依赖**：只靠 sshfs + ssh，不引入运行时服务。
- **幂等可重入**：挂过了就跳过，脚本可反复跑、可进 bashrc。
- **通用适配**：方案与智能体无关——opencode 的 vault、OpenClaw/Hermes 的记忆目录，挂载同一个远端目录即可共享。

## 📜 License

MIT —— 随便用、随便改、拿去适配你自己的工具链。

如果它帮你省了记忆同步的心力，**点个 ⭐** 让更多人少熬夜。
