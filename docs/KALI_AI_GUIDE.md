# Kali AI Assistant - 完整使用指南

## 🛡️ 简介

Kali AI Assistant 是 Claude Desktop for Linux 的增强版本，专门为 Kali Linux 和安全测试优化。通过集成多个 MCP (Model Context Protocol) 服务器，它为 AI 提供了访问强大安全工具的能力。

## ✨ 核心功能

### 1. **三大 MCP 服务器集成**

#### 🔧 Desktop Commander MCP
- **功能**：终端命令执行、文件系统操作、代码编辑
- **用途**：系统管理、文件操作、脚本执行
- **状态**：自动安装 (通过 npx)

#### 🎯 Project Astro MCP
- **功能**：Kali Linux 安全工具集成
- **支持工具**：
  - Nmap - 网络扫描
  - Metasploit - 漏洞利用框架
  - SQLMap - SQL 注入测试
  - Hydra - 密码爆破
  - Gobuster - 目录/文件暴力破解
  - FFUF - Web 模糊测试
- **状态**：需要手动安装 (脚本自动处理)

#### ⚡ HexStrike AI MCP
- **功能**：150+ 网络安全工具自动化
- **特性**：
  - 自动化渗透测试
  - 漏洞发现
  - Bug Bounty 自动化
  - 安全研究
- **状态**：需要手动安装 (脚本自动处理)

### 2. **Kali Linux 优化**

- 自动检测 Kali Linux 环境
- 检查常用安全工具是否安装
- 提供缺失工具的安装建议
- 优化的环境变量和路径配置

### 3. **智能配置管理**

- MCP 服务器配置自动化
- 配置文件备份和恢复
- 交互式配置管理界面
- JSON 验证和错误检查

## 📦 安装方法

### 方法 1: 一键安装（推荐）

```bash
# 克隆仓库
git clone https://github.com/fishke22/claude-desktop-debian.git
cd claude-desktop-debian

# 切换到 Kali AI 分支
git checkout claude/kali-ai-tool-integration-011CUhmjyxuzUn9kJQXXyAqr

# 运行一键安装脚本
./install-kali-ai.sh
```

### 方法 2: 分步安装

```bash
# 1. 构建 Claude Desktop
./build.sh --arch amd64

# 2. 安装生成的 .deb 包
sudo dpkg -i claude-desktop_*.deb

# 3. 配置 Kali AI 集成
./scripts/kali-integration/setup-kali-ai.sh
```

### 方法 3: 仅安装 MCP 服务器

如果已经安装了 Claude Desktop：

```bash
# 运行 Kali AI 配置脚本
./scripts/kali-integration/setup-kali-ai.sh
```

## 🔧 配置

### MCP 配置文件位置

```
~/.config/Claude/claude_desktop_config.json
```

### 标准配置示例

```json
{
  "mcpServers": {
    "desktop-commander": {
      "command": "npx",
      "args": ["-y", "@wonderwhy-er/desktop-commander-mcp"],
      "env": {}
    },
    "project-astro": {
      "command": "node",
      "args": ["/home/user/.local/share/kali-ai-mcp-servers/project_astro/server.js"],
      "env": {}
    },
    "hexstrike-ai": {
      "command": "/home/user/.local/share/kali-ai-mcp-servers/hexstrike-ai/venv/bin/python",
      "args": ["/home/user/.local/share/kali-ai-mcp-servers/hexstrike-ai/server.py"],
      "env": {}
    }
  }
}
```

## 🎮 使用指南

### 启动 Claude Desktop

```bash
claude-desktop
```

### MCP 管理命令

安装完成后，您可以使用以下命令管理 MCP 服务器：

```bash
# 查看当前配置
kali-ai-mcp status

# 交互式管理界面
kali-ai-mcp

# 编辑配置
kali-ai-mcp edit

# 重启 Claude Desktop
kali-ai-mcp restart
```

### 使用 MCP 管理器

```bash
# 启动交互式界面
./scripts/kali-integration/mcp-manager.sh
```

菜单选项：
1. **Show current configuration** - 显示当前 MCP 配置
2. **List available MCP servers** - 列出可用的 MCP 服务器
3. **Add MCP server** - 添加新的 MCP 服务器
4. **Edit configuration** - 编辑配置文件
5. **Backup configuration** - 备份当前配置
6. **Restore configuration** - 恢复配置备份
7. **Restart Claude Desktop** - 重启 Claude Desktop

## 💡 实际应用场景

### 场景 1: 网络扫描

**任务**: 扫描目标网络并识别开放端口

```
与 Claude 对话：

"使用 Nmap 扫描 192.168.1.0/24 网络，识别所有活跃主机和开放端口"
```

Claude 将通过 Project Astro MCP 执行：
- 网络主机发现
- 端口扫描
- 服务识别
- 结果分析和报告

### 场景 2: Web 应用测试

**任务**: 测试 Web 应用安全性

```
"对 https://example.com 进行安全测试：
1. 目录扫描
2. 查找潜在的 SQL 注入点
3. 测试常见漏洞"
```

Claude 将使用：
- Gobuster/FFUF 进行目录发现
- SQLMap 测试 SQL 注入
- 其他安全工具进行全面检查

### 场景 3: 系统管理

**任务**: 文件系统操作和脚本执行

```
"帮我找到系统中所有大于 100MB 的日志文件，并创建一个清理脚本"
```

Claude 通过 Desktop Commander MCP：
- 搜索文件系统
- 分析文件大小
- 生成清理脚本
- 执行清理操作

### 场景 4: 漏洞研究

**任务**: 使用 HexStrike AI 进行自动化渗透测试

```
"对目标 10.0.0.100 执行全面的安全评估，包括：
- 漏洞扫描
- 服务枚举
- 弱点识别
- 生成详细报告"
```

## 🔒 安全最佳实践

### ⚠️ 重要提醒

1. **授权第一**
   - 仅在授权的系统上使用安全测试工具
   - 获得书面许可后再进行渗透测试
   - 遵守当地法律法规

2. **数据保护**
   - 不要在 AI 对话中包含敏感信息
   - API 密钥和凭证应妥善保管
   - 定期审查和清理测试数据

3. **工具使用**
   - 了解每个工具的功能和影响
   - 在测试环境中先验证命令
   - 保持工具和系统更新

4. **日志记录**
   - 记录所有测试活动
   - 保存测试结果和报告
   - 维护审计跟踪

## 🛠️ 故障排除

### 问题 1: MCP 服务器未显示

**症状**: Claude Desktop 启动后看不到 MCP 工具

**解决方案**:
```bash
# 检查配置
kali-ai-mcp status

# 验证 JSON 格式
cat ~/.config/Claude/claude_desktop_config.json | jq '.'

# 重新运行设置
./scripts/kali-integration/setup-kali-ai.sh
```

### 问题 2: Project Astro 或 HexStrike 无法启动

**症状**: 这些服务器在配置中但不工作

**解决方案**:
```bash
# 检查安装
ls -la ~/.local/share/kali-ai-mcp-servers/

# 手动安装 Project Astro
cd ~/.local/share/kali-ai-mcp-servers/project_astro
npm install

# 手动安装 HexStrike
cd ~/.local/share/kali-ai-mcp-servers/hexstrike-ai
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 问题 3: 权限错误

**症状**: 无法执行某些命令或访问文件

**解决方案**:
```bash
# 确保脚本可执行
chmod +x ~/.local/bin/kali-ai-mcp

# 检查 MCP 服务器目录权限
chmod -R u+rwX ~/.local/share/kali-ai-mcp-servers/
```

### 问题 4: Node.js 或 Python 版本问题

**症状**: MCP 服务器因版本不兼容而失败

**解决方案**:
```bash
# 检查版本
node -v  # 需要 v18+
python3 --version  # 需要 3.8+

# 在 Kali 上更新
sudo apt update
sudo apt install nodejs npm python3 python3-pip
```

## 📊 系统要求

### 最低要求
- **OS**: Linux (Kali Linux 推荐)
- **CPU**: 2 核心
- **RAM**: 4 GB
- **磁盘**: 2 GB 可用空间
- **Node.js**: v18 或更高
- **Python**: 3.8 或更高

### 推荐配置
- **OS**: Kali Linux 2024.1+
- **CPU**: 4+ 核心
- **RAM**: 8 GB+
- **磁盘**: 10 GB+ (用于工具和日志)
- **网络**: 高速互联网连接

## 📚 其他资源

### 官方文档
- [Claude Desktop](https://claude.ai/desktop)
- [Model Context Protocol](https://modelcontextprotocol.io)
- [Kali Linux Tools](https://www.kali.org/tools/)

### MCP 服务器仓库
- [Desktop Commander](https://github.com/wonderwhy-er/DesktopCommanderMCP)
- [Project Astro](https://github.com/whit3rabbit0/project_astro)
- [HexStrike AI](https://github.com/0x4m4/hexstrike-ai)

### 社区和支持
- [Issues](https://github.com/fishke22/claude-desktop-debian/issues)
- [Discussions](https://github.com/fishke22/claude-desktop-debian/discussions)

## 🎯 高级配置

### 添加自定义 MCP 服务器

编辑配置文件：
```bash
kali-ai-mcp edit
```

添加自定义服务器：
```json
{
  "mcpServers": {
    "my-custom-server": {
      "command": "node",
      "args": ["/path/to/server.js"],
      "env": {
        "CUSTOM_VAR": "value"
      }
    }
  }
}
```

### 环境变量配置

为 MCP 服务器设置环境变量：
```json
{
  "mcpServers": {
    "hexstrike-ai": {
      "command": "python",
      "args": ["server.py"],
      "env": {
        "HEXSTRIKE_LOG_LEVEL": "DEBUG",
        "HEXSTRIKE_TIMEOUT": "300"
      }
    }
  }
}
```

## 🔄 更新和维护

### 更新 Claude Desktop

```bash
# 拉取最新代码
cd claude-desktop-debian
git pull origin claude/kali-ai-tool-integration-011CUhmjyxuzUn9kJQXXyAqr

# 重新构建和安装
./build.sh --arch amd64
sudo dpkg -i claude-desktop_*.deb
```

### 更新 MCP 服务器

```bash
# 重新运行设置脚本
./scripts/kali-integration/setup-kali-ai.sh

# 或手动更新
cd ~/.local/share/kali-ai-mcp-servers/project_astro
git pull

cd ~/.local/share/kali-ai-mcp-servers/hexstrike-ai
git pull
source venv/bin/activate
pip install -r requirements.txt --upgrade
```

## 💬 反馈和贡献

我们欢迎您的反馈和贡献！

- **报告 Bug**: [GitHub Issues](https://github.com/fishke22/claude-desktop-debian/issues)
- **功能请求**: [GitHub Discussions](https://github.com/fishke22/claude-desktop-debian/discussions)
- **贡献代码**: 提交 Pull Request

---

**免责声明**: 此工具仅供授权的安全测试和研究使用。用户需对使用此工具的行为负责。未经授权的访问他人系统是非法的。
