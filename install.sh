#!/bin/bash
# install-vscode-server.sh
# 从 GitHub Releases 下载并安装 VS Code Server
# 适用于 WSL 离线安装场景
#
# WSL 扩展使用旧路径: ~/.vscode-server/bin/{commit}/
# 不需要 CLI 二进制，只需要 server tarball
#
# 用法:
#   ./install.sh <版本号> [仓库地址]
#   ./install.sh 1.119.0
#   ./install.sh 1.119.0 https://github.com/afutemp/vscode-wsl
#
# 也可以通过环境变量设置:
#   VSCODE_OFFLINE_REPO=https://github.com/afutemp/vscode-wsl ./install.sh 1.119.0

set -euo pipefail

VERSION="${1:?用法: $0 <版本号> [仓库地址]}"
REPO="${2:-${VSCODE_OFFLINE_REPO:-https://github.com/afutemp/vscode-wsl}}"
BASE_DIR="$HOME/.vscode-server"

# Resolve repo to download/release API base URL (strip .git suffix if present)
REPO="${REPO%.git}"
DL_BASE="${REPO}/releases/download/${VERSION}"
API_BASE="${REPO/api.github.com/repos}"
API_BASE="${API_BASE/https:\/\/github.com/https://api.github.com/repos}"

echo "=== VS Code Server 离线安装 (WSL) ==="
echo "版本: $VERSION"
echo "下载: $DL_BASE"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# Get commit hash: try commit.txt asset first, fall back to release API
COMMIT=$(curl -sL "${DL_BASE}/commit.txt" || true)
if [ -z "$COMMIT" ] || echo "$COMMIT" | grep -qi "not found\|error"; then
    COMMIT=""
fi
if [ -z "$COMMIT" ]; then
    COMMIT=$(curl -sL "${API_BASE}/releases/tags/${VERSION}" | grep -oP '(?<=Commit: )([0-9a-f]{40})' || true)
fi
if [ -z "$COMMIT" ]; then
    echo "错误: 无法获取 commit hash（版本 $VERSION 可能不存在）"
    exit 1
fi
echo "Commit: $COMMIT"

INSTALL_DIR="$BASE_DIR/bin/$COMMIT"

# Skip if already installed
if [ -d "$INSTALL_DIR" ] && [ -f "$INSTALL_DIR/bin/code-server" ]; then
    echo "已安装，跳过: ${VERSION} (${COMMIT:0:12})"
    exit 0
fi

# Download
echo "正在下载 server..."
curl -fSL -o "$TMPDIR/vscode-server-linux-x64.tar.gz" \
    "${DL_BASE}/vscode-server-linux-x64.tar.gz"

# Install
mkdir -p "$INSTALL_DIR"
echo "正在解压到 $INSTALL_DIR ..."
tar -xzf "$TMPDIR/vscode-server-linux-x64.tar.gz" -C "$INSTALL_DIR" --strip-components 1

# Verify
if [ -f "$INSTALL_DIR/bin/code-server" ]; then
    echo "安装成功: $VERSION ($COMMIT)"
    echo "  路径: $INSTALL_DIR"
else
    echo "错误: 安装后未找到 code-server"
    rm -rf "$INSTALL_DIR"
    exit 1
fi
