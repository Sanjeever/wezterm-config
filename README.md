# WezTerm config

English · [简体中文](README.zh-CN.md)

My [WezTerm](https://wezterm.org/) setup for Windows and macOS lives in one file, [wezterm.lua](wezterm.lua). Both platforms share a dark color scheme and keyboard shortcuts. The tab bar shows the foreground process, current directory, and local time.

| Platform | Startup command | Font size | Window buttons |
| --- | --- | --- | --- |
| Windows | PowerShell 7 with `-NoLogo` | 12.5 pt | Right |
| macOS | `/bin/zsh -l` | 15 pt | Left, native |

## Install

Install WezTerm and Git. On Windows, the configuration expects PowerShell 7 at `C:\Program Files\PowerShell\7\pwsh.exe`. If you installed it elsewhere, edit `config.default_prog`.

If `~/.config/wezterm` already contains files, move the directory aside before cloning. Run this command in PowerShell or zsh, then open WezTerm.

```sh
git clone https://github.com/Sanjeever/wezterm-config.git "$HOME/.config/wezterm"
```

Install [Cascadia Code](https://github.com/microsoft/cascadia-code/releases) for programming ligatures. On macOS, run `brew install --cask font-cascadia-code`. Chinese text uses PingFang SC on macOS and Microsoft YaHei UI on Windows. Check the fonts and ligatures with `wezterm ls-fonts --text "A中 -> != =>"`.

## Shortcuts

These bindings use Control on both platforms. On macOS, use Option for Alt.

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+T` / `Ctrl+Shift+N` | Open a tab / window |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Switch to the next / previous tab |
| `Ctrl+Shift+\` / `Ctrl+Shift+-` | Split right / down on a US keyboard |
| `Ctrl+Shift` + `H` / `J` / `K` / `L` | Focus the pane to the left / down / up / right |
| `Ctrl+Alt+Shift` + `H` / `J` / `K` / `L` | Resize the pane by three cells in that direction |
| `Ctrl+Shift+Z` / `Ctrl+Shift+W` | Toggle pane zoom / close the current pane |
| `Ctrl+Shift+F` / `Ctrl+Shift+P` | Search scrollback / open the command palette |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / paste |

### Codex CLI

On macOS, when the foreground process is `codex`, press `Shift+Enter` or `Ctrl+J` to insert a newline. Both `Cmd+V` and `Ctrl+Shift+V` paste text or images. WezTerm uses the system `osascript` tool to check clipboard formats. For images it sends `Ctrl+V` to Codex. For text it uses normal terminal paste, preserving line breaks.

On Windows, WezTerm forwards `Ctrl+Shift+V` as `Ctrl+V` so Codex can read text or images from the clipboard. It sends `Ctrl+J` as Win32 key events.

## Update

```sh
git -C "$HOME/.config/wezterm" pull --rebase
```

WezTerm automatically reloads changes to `wezterm.lua`.
