# macOS Disk Cleanup Tool 🧹

> A safe and efficient macOS disk space cleanup script

[![macOS](https://img.shields.io/badge/macOS-Supported-blue)](https://www.apple.com/macos/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/Shell-Bash-orange)](https://www.gnu.org/software/bash/)

🌐 **Languages**: [English](README.md) | [中文](README-zh.md) | [日本語](README-ja.md) | [Français](README-fr.md)

## 🎯 What is this?

A **safe and efficient** macOS disk space cleanup script that helps you:

- 🧹 Clean system caches and logs
- 🗑️ Remove temporary files
- 🐳 Clean up Docker unused resources
- 📦 Clean package manager caches
- 🔧 Free up disk space safely

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Safe** | Preview mode by default, execute only with `--execute` |
| **Selective** | Only cleans system caches, never touches user data |
| **Transparent** | Shows exactly what will be cleaned before execution |
| **Reversible** | Moves files to Trash instead of permanent deletion |

## 🚀 Quick Start

### Download

```bash
# Clone the repository
git clone https://github.com/yourusername/macos-cleanup-tool.git
cd macos-cleanup-tool

# Or download directly
curl -O https://raw.githubusercontent.com/yourusername/macos-cleanup-tool/main/cleanup.sh
chmod +x cleanup.sh
```

### Usage

```bash
# Preview (safe, no changes)
./cleanup.sh

# Execute cleanup
./cleanup.sh --execute

# Show help
./cleanup.sh --help
```

## 📋 What gets cleaned?

| Item | Description | Safety |
|------|-------------|--------|
| Chrome cache | Google Chrome browser cache | ✅ Safe |
| Telegram cache | Telegram app cache | ✅ Safe |
| Go build cache | Go compiler cache | ✅ Safe |
| Playwright cache | Playwright browser cache | ✅ Safe |
| WeChat DevTools | WeChat developer tools cache | ✅ Safe |
| pip cache | Python package cache | ✅ Safe |
| Homebrew cache | Homebrew package cache | ✅ Safe |
| CoreSimulator logs | iOS Simulator logs | ✅ Safe |
| Google logs | Google application logs | ✅ Safe |
| Gradle cache | Gradle build cache | ✅ Safe |

## 📊 Example Output

```
==========================================
       macOS Disk Cleanup Tool
==========================================

[INFO] Current disk status:
  Used: 245G / 500G  |  Available: 255G  |  Usage: 49%

Preview items to clean:

  [Preview] Chrome cache (2.3G)
  [Preview] Telegram cache (1.1G)
  [Preview] Go build cache (890M)

Estimated space to free: 4.2GB

[INFO] Currently in preview mode, no changes made.
[INFO] To execute cleanup, run: ./cleanup.sh --execute
```

## 🛡️ Safety First

1. **Default Preview Mode**: Only shows what will be cleaned
2. **Explicit Execution**: Must use `--execute` to actually clean
3. **Trash, Not Delete**: Files are moved to Trash for easy recovery
4. **User Data Protection**: Never touches Downloads, Documents, or project files
5. **Whitelist Support**: Use `--whitelist` to exclude specific items

## 📚 Documentation

- [中文文档](README-zh.md)
- [日本語ドキュメント](README-ja.md)
- [Documentation Française](README-fr.md)

## 🔧 Requirements

- macOS 10.14 or later
- Bash shell
- Terminal access

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## 📄 License

MIT License - see [LICENSE](LICENSE) file

## 🙏 Acknowledgments

- Inspired by various macOS cleanup tools
- Thanks to the macOS community
- Thanks to all contributors

---

**Star ⭐ this project if it helps you free up disk space!**
