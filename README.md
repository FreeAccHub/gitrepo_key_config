# Git SSH Key Setup

## 解决的问题

- GitHub 不允许同一个 SSH key 用于多个账户，本脚本为每个仓库生成独立 key
- 避免使用全局 SSH key 和个人邮箱，保护隐私
- 为特定仓库配置独立身份（匿名提交）

## 使用流程

```bash
# 1. 进入你的 Git 仓库
cd your-repo

# 2. 运行脚本（会在当前目录生成 .ssh 目录和 key）
./setup_git_ssh.sh

# 3. 按提示输入用户名和邮箱（直接回车使用匿名默认值）

# 4. 将公钥添加到 GitHub/GitLab
cat .ssh/id_ed25519.pub

# 5. 正常使用 git 命令即可
git push origin main
```

## 关于 source .env.sh

脚本已通过 `git config core.sshCommand` 配置了 SSH key，通常不需要 source。

如果遇到问题，可以手动 source：

```bash
source .env.sh
git push origin main
```

取消 source 的效果（de-source）：

```bash
unset GIT_SSH_COMMAND
```

## 注意

记得将 `.ssh` 添加到 `.gitignore`：

```bash
echo '.ssh' >> .gitignore
```
