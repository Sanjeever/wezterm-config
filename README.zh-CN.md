# WezTerm 配置

[English](README.md) · 简体中文

我在 Windows 和 macOS 上共用一份 [WezTerm](https://wezterm.org/) 配置 [wezterm.lua](wezterm.lua)。两个平台使用相同的深色配色和快捷键。标签栏显示前台进程、当前目录和本地时间。

| 平台 | 启动命令 | 字号 | 窗口按钮 |
| --- | --- | --- | --- |
| Windows | PowerShell 7，带 `-NoLogo` 参数 | 12.5 pt | 右侧 |
| macOS | `/bin/zsh -l` | 15 pt | 左侧原生按钮 |

## 安装

先安装 WezTerm 和 Git。Windows 下默认从 `C:\Program Files\PowerShell\7\pwsh.exe` 启动 PowerShell 7。如果安装在其他位置，请修改 `config.default_prog`。

如果 `~/.config/wezterm` 已有文件，请先将该目录移到别处。在 PowerShell 或 zsh 中执行以下命令，然后打开 WezTerm。

```sh
git clone https://github.com/Sanjeever/wezterm-config.git "$HOME/.config/wezterm"
```

请安装支持编程连字的 [Cascadia Code](https://github.com/microsoft/cascadia-code/releases)。macOS 上可运行 `brew install --cask font-cascadia-code` 安装。中文在 macOS 上使用苹方简体（PingFang SC），在 Windows 上使用 Microsoft YaHei UI。运行 `wezterm ls-fonts --text "A中 -> != =>"` 可检查字体和连字效果。

## 常用快捷键

两个平台均使用 Control 键。macOS 上的 Alt 对应 Option 键。

| 快捷键 | 操作 |
| --- | --- |
| `Ctrl+Shift+T` / `Ctrl+Shift+N` | 新建标签页 / 窗口 |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | 切换到下一个 / 上一个标签页 |
| `Ctrl+Shift+\` / `Ctrl+Shift+-` | 向右 / 向下分屏（美式键盘） |
| `Ctrl+Shift` + `H` / `J` / `K` / `L` | 切换到左 / 下 / 上 / 右侧窗格 |
| `Ctrl+Alt+Shift` + `H` / `J` / `K` / `L` | 沿对应方向调整窗格大小，每次移动三个字符格 |
| `Ctrl+Shift+Z` / `Ctrl+Shift+W` | 切换窗格放大状态 / 关闭当前窗格 |
| `Ctrl+Shift+F` / `Ctrl+Shift+P` | 搜索终端历史输出 / 打开命令面板 |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | 复制 / 粘贴 |

### Codex CLI

在 macOS 上，当前台进程为 `codex` 时，按 `Shift+Enter` 或 `Ctrl+J` 换行。`Cmd+V` 和 `Ctrl+Shift+V` 都能粘贴文本或图片。WezTerm 通过系统自带的 `osascript` 检查剪贴板格式。遇到图片时，向 Codex 发送 `Ctrl+V`。文本由终端正常粘贴，保留换行。

在 Windows 上，WezTerm 将 `Ctrl+Shift+V` 转发为 `Ctrl+V`，让 Codex 直接读取剪贴板中的文本或图片。`Ctrl+J` 通过 Win32 按键事件发送。

## 更新

```sh
git -C "$HOME/.config/wezterm" pull --rebase
```

WezTerm 会自动重新加载修改后的 `wezterm.lua`。
