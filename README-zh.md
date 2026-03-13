# macOS 磁盘清理工具 🧹

> 安全高效的 macOS 磁盘空间清理脚本

[![macOS](https://img.shields.io/badge/macOS-支持-blue)](https://www.apple.com/macos/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/Shell-Bash-orange)](https://www.gnu.org/software/bash/)

🌐 **语言**: [English](README.md) | [中文](README-zh.md) | [日本語](README-ja.md) | [Français](README-fr.md)

## 🎯 这是什么？

一个**安全高效**的 macOS 磁盘空间清理脚本，帮助您：

- 🧹 清理系统缓存和日志
- 🗑️ 删除临时文件
- 🐳 清理 Docker 未使用资源
- 📦 清理包管理器缓存
- 🔧 安全释放磁盘空间

## ✨ 特性

| 特性 | 说明 |
|---------|-------------|
| **安全** | 默认预览模式，只有使用 `--execute` 才执行 |
| **选择性** | 只清理系统缓存，从不触碰用户数据 |
| **透明** | 执行前准确显示将要清理的内容 |
| **可恢复** | 文件移动到废纸篓，而非永久删除 |

## 🚀 快速开始

### 下载

```bash
# 克隆仓库
git clone https://github.com/yourusername/macos-cleanup-tool.git
cd macos-cleanup-tool

# 或直接下载
curl -O https://raw.githubusercontent.com/yourusername/macos-cleanup-tool/main/cleanup.sh
chmod +x cleanup.sh
```

### 使用

```bash
# 预览（安全，不执行）
./cleanup.sh

# 执行清理
./cleanup.sh --execute

# 显示帮助
./cleanup.sh --help
```

## 📋 清理项目

| 项目 | 说明 | 安全性 |
|------|-------------|--------|
| Chrome 缓存 | Google Chrome 浏览器缓存 | ✅ 安全 |
| Telegram 缓存 | Telegram 应用缓存 | ✅ 安全 |
| Go 编译缓存 | Go 编译器缓存 | ✅ 安全 |
| Playwright 缓存 | Playwright 浏览器缓存 | ✅ 安全 |
| 微信开发者工具 | 微信开发者工具缓存 | ✅ 安全 |
| pip 缓存 | Python 包缓存 | ✅ 安全 |
| Homebrew 缓存 | Homebrew 包缓存 | ✅ 安全 |
| CoreSimulator 日志 | iOS 模拟器日志 | ✅ 安全 |
| Google 日志 | Google 应用日志 | ✅ 安全 |
| Gradle 缓存 | Gradle 构建缓存 | ✅ 安全 |

## 🛡️ 安全第一

1. **默认预览模式**：只显示将要清理的内容
2. **显式执行**：必须使用 `--execute` 才真正清理
3. **废纸篓而非删除**：文件移动到废纸篓，便于恢复
4. **用户数据保护**：从不触碰下载、文档或项目文件
5. **白名单支持**：使用 `--whitelist` 排除特定项目

## 📚 文档

- [English Documentation](README.md)
- [日本語ドキュメント](README-ja.md)
- [Documentation Française](README-fr.md)

## 📄 许可证

MIT 许可证 - 查看 [LICENSE](LICENSE) 文件

---

**如果这个项目帮您释放了磁盘空间，请 Star ⭐ 支持！**
