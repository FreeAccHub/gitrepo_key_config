#!/bin/bash

SSH_DIR="${1:-.ssh}"
KEY_FILE="$SSH_DIR/id_ed25519"
DEFAULT_EMAIL="username@users.noreply.github.com"

# 创建 SSH 目录并生成 key（如果不存在）
if [ ! -f "$KEY_FILE" ]; then
    mkdir -p "$SSH_DIR"
    ssh-keygen -t ed25519 -C "" -f "$KEY_FILE" -N ""
    echo "SSH key generated: $KEY_FILE"
    echo "Public key:"
    cat "$KEY_FILE.pub"
fi

# 获取绝对路径
KEY_PATH="$(cd "$(dirname "$KEY_FILE")" && pwd)/$(basename "$KEY_FILE")"

# 检查是否是 git 仓库
if git rev-parse --git-dir > /dev/null 2>&1; then
    # 配置 Git 使用指定的 SSH key
    git config core.sshCommand "ssh -i $KEY_PATH -o IdentitiesOnly=yes"

    # 交互式配置用户名和邮箱
    CURRENT_NAME=$(git config user.name 2>/dev/null)
    CURRENT_EMAIL=$(git config user.email 2>/dev/null)

    read -p "Enter git user.name [username]: " GIT_NAME
    read -p "Enter git user.email [$DEFAULT_EMAIL]: " GIT_EMAIL

    git config user.name "${GIT_NAME:-username}"
    git config user.email "${GIT_EMAIL:-$DEFAULT_EMAIL}"

    echo ""
    echo "Done! Git config updated."
else
    echo ""
    echo "Not a git repository, skipping git config."
fi

# 生成 .env.sh
cat > .env.sh << EOF
export GIT_SSH_COMMAND="ssh -i $KEY_PATH -o IdentitiesOnly=yes"
EOF

echo "Generated .env.sh for shell environment."

# 检查 .gitignore 是否包含 SSH 目录
if [ -f ".gitignore" ]; then
    if ! grep -q "^$SSH_DIR\$" .gitignore && ! grep -q "^$SSH_DIR/" .gitignore; then
        echo ""
        echo "WARNING: $SSH_DIR is not in .gitignore! Your SSH key may be exposed."
        echo "Run: echo '$SSH_DIR' >> .gitignore"
    fi
else
    echo ""
    echo "WARNING: No .gitignore file found! Your SSH key may be exposed."
    echo "Run: echo '$SSH_DIR' >> .gitignore"
fi
