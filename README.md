# VS Code WSL 离线安装

通过 GitHub Releases 托管 VS Code Server 离线包，在无外网的 WSL 环境中一键安装。

## 背景

VS Code 通过 WSL 远程连接时，会在 WSL 发行版内自动下载并安装 VS Code Server。在无外网的环境中，自动下载会失败。

本工具将有网环境下下载的 VS Code Server 包托管到 GitHub Releases，在 WSL 内通过 `install.sh` 一键离线安装。

## 安装

在 WSL 内执行：

```bash
curl -sL https://raw.githubusercontent.com/afutemp/vscode-wsl/main/install.sh | bash -s <版本号>

# 例如安装 1.119.0
curl -sL https://raw.githubusercontent.com/afutemp/vscode-wsl/main/install.sh | bash -s 1.119.0
```

如果 WSL 没有网络，可以先在有网环境下载脚本和包：

```bash
# 有网环境（Windows 或其他机器）
VERSION="1.119.0"

curl -sL https://raw.githubusercontent.com/afutemp/vscode-wsl/main/install.sh -o install.sh
curl -L -o commit.txt \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/commit.txt"
curl -L -o vscode-server-linux-x64.tar.gz \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/vscode-server-linux-x64.tar.gz"
curl -L -o vscode_cli_linux_x64_cli.tar.gz \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/vscode_cli_linux_x64_cli.tar.gz"

# 传到 WSL 后手动安装（参见下方）
```

## 手动安装

```bash
VERSION="1.119.0"

# 获取 commit hash
curl -L -o commit.txt \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/commit.txt"
COMMIT=$(cat commit.txt)

# 下载
curl -L -o vscode-server-linux-x64.tar.gz \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/vscode-server-linux-x64.tar.gz"
curl -L -o vscode_cli_linux_x64_cli.tar.gz \
    "https://github.com/afutemp/vscode-wsl/releases/download/${VERSION}/vscode_cli_linux_x64_cli.tar.gz"

# 安装 CLI
mkdir -p ~/.vscode-server
tar -xzf vscode_cli_linux_x64_cli.tar.gz -C /tmp/
cp /tmp/code ~/.vscode-server/code-${COMMIT}
chmod +x ~/.vscode-server/code-${COMMIT}

# 安装 Server
mkdir -p ~/.vscode-server/cli/servers/Stable-${COMMIT}/server
tar -xzf vscode-server-linux-x64.tar.gz \
    -C ~/.vscode-server/cli/servers/Stable-${COMMIT}/server/ \
    --strip-components 1
```

## 查看可用版本

```bash
curl -sL https://api.github.com/repos/afutemp/vscode-wsl/releases | python3 -c "
import json, sys
for r in json.load(sys.stdin):
    print(r['tag_name'], '-', r['body'])
"
```

## 离线同步新版本

使用 `sync.py` 将新版本同步到 GitHub Releases：

```bash
python3 sync.py          # 同步最近版本
python3 sync.py --force  # 强制重新同步
python3 sync.py --dry-run # 预览
```

配置文件 `config.yaml` 支持 `extra_versions` 指定固定老版本：

```yaml
sync_count: 2
extra_versions:
  - "1.100.0"
```
