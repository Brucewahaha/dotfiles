# Dotfiles

用 [chezmoi](https://www.chezmoi.io/) 在多台机器间共享配置。每台机器可独立选择组件、关闭插件、覆盖默认设置。

| 你想做什么？ | 从这里开始 |
|---|---|
| 第一次安装 | [全新机器](#新机器三步) · [接管已有配置](docs/maintenance.md#首次接管已有机器) |
| 更新另一台电脑 | [日常同步](#日常更新) · [从旧版迁移](docs/maintenance.md#从旧版配置升级) |
| 调整当前机器 | [增减组件](#增减组件) · [关闭插件](#开关-zsh-插件) · [本机覆盖](#只在本机生效的改动) |
| 查操作或排错 | [Zsh 与 Starship](docs/usage.md#zsh) · [tmux](docs/tmux.md) · [Neovim](docs/neovim.md) · [Vim](docs/vim.md) · [Kitty](docs/usage.md#kitty) · [维护手册](docs/maintenance.md) |

## 新机器：三步

### 1. 安装基础软件

按系统选一行。下面覆盖默认 `server` 预设；只用部分组件时，可省略不用的软件。

```sh
sudo apt update && sudo apt install git curl tar zsh vim tmux fzf  # Debian / Ubuntu
sudo dnf install git curl tar zsh vim-enhanced tmux fzf           # Fedora
sudo pacman -S --needed git curl tar zsh vim tmux fzf              # Arch
sudo zypper install git curl tar zsh vim tmux fzf                  # openSUSE
sudo apk add git curl tar zsh vim tmux fzf                        # Alpine
brew install chezmoi git zsh vim tmux fzf starship                # Homebrew
```

若还没安装 [chezmoi](https://www.chezmoi.io/install/)，可以用官方安装器：

```sh
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
curl -fsSL https://get.chezmoi.io | sh -s -- -b "$HOME/.local/bin"
chezmoi --version
```

### 2. 选预设并部署

```sh
chezmoi init --apply Brucewahaha/dotfiles
```

| Profile | 部署内容 |
|---|---|
| `server`（默认） | Zsh、tmux、Vim |
| `desktop` | server + Neovim、Kitty、Zathura，沿用现有桌面 |
| `sway` / `niri` | desktop + 对应桌面配置 |
| `custom` | 先选桌面（`core` 表示无桌面），再多选组件，包括 XFCE Terminal 和 Restic |

**最后一项输入 `y` 再回车**，自动安装所选组件的插件；直接回车默认跳过。

- Zsh：补装 Starship、fzf-tab、自动建议、语法高亮。`fzf-tab` 需要系统已安装 `fzf`。
- tmux：安装 TPM、tmux-sensible 和 Catppuccin Mocha。
- 其他应用和字体另装。[Neovim](docs/neovim.md) 需要 0.11+，首次启动由 Lazy 安装插件。

### 3. 启用并检查

先执行 `chezmoi status`，无输出表示配置文件一致。选了 Zsh 时执行 `exec zsh -l`，进入新 Shell 后运行 `dotfiles-check`。其他组件见[安装验收](docs/maintenance.md#安装验收)。

## Zsh 安装与自动加载

每次启动交互式 Zsh 都会自动加载已安装的插件和 Starship，无需开机服务。要让新终端默认进入 Zsh，确认 `command -v zsh` 的路径列在 `/etc/shells` 中，再运行 `chsh -s "$(command -v zsh)"`，注销并重新登录。

**没看到下载？** `chezmoi init --prompt` 只保存选择，`chezmoi apply --verbose` 才执行安装。脚本成功后不会每次重复下载。缺少插件时可[手动补装](docs/maintenance.md#软件插件与配置分别更新)。

## 开关 Zsh 插件

临时关闭增强补全用 `disable-fzf-tab`，恢复用 `enable-fzf-tab`。想在本机长期关闭，编辑 `~/.config/zsh/env.local.zsh`，**只写需要关闭的行**：

```zsh
ZSH_DISABLE_FZF_TAB=1          # 关闭增强 Tab，保留 fzf 其他快捷键
ZSH_DISABLE_AUTOSUGGESTIONS=1  # 关闭自动建议
ZSH_DISABLE_HIGHLIGHTING=1     # 关闭语法高亮
```

执行 `exec zsh -l` 生效。删除对应行再重开即可恢复。开关只控制加载；`installPlugins` 控制安装。

## 日常更新

```sh
chezmoi update       # 拉取并应用已推送的配置
exec zsh -l          # Zsh 配置变化时重开 Shell
```

想先看差异、提交自己的修改或恢复旧版本？见[维护手册](docs/maintenance.md)。

## 增减组件

```sh
chezmoi init --prompt    # 选 custom，保留需要的桌面和组件
chezmoi diff             # 检查即将部署的内容
chezmoi apply
```

方向键或 `j/k` 移动，空格勾选，Enter 确认。例如只用 Zsh：`custom` → `core` → 只勾 `zsh`。取消组件不会删除已部署的文件。选择保存在 `~/.config/chezmoi/chezmoi.toml`。

## 只在本机生效的改动

直接创建和编辑下列文件，无需 `chezmoi add`。它们的内容不会随仓库同步。

| 本机文件 | 示例或用途 |
|---|---|
| `~/.config/zsh/env.local.zsh` | PATH、插件开关，启动早期加载 |
| `~/.config/zsh/local.zsh` | 别名、快捷键、`STARSHIP_CONFIG` |
| `~/.tmux.local.conf` | `set -g mouse off` |
| `~/.vimrc.local` | `set norelativenumber` |
| `~/.config/nvim/local.lua` | `vim.opt.scrolloff = 8` |
| `~/.config/kitty/local.conf` | `font_size 14` |
| `~/.config/sway/outputs`、`~/.config/sway/local` | 显示器、快捷键 |
| `~/.config/niri/local.kdl` | 缺失时创建，后续保留本机内容 |
| `~/.config/restic/environment` | 备份仓库和挂载点 |

更多：[可选命令行工具](docs/usage.md#可选命令行工具) · [Git 状态符号](docs/usage.md#starship-的-git-状态) · [桌面部署与备份](docs/usage.md#桌面与其他组件)。离线查阅：`less "$(chezmoi source-path)/docs/tmux.md"`，也可换成 `neovim.md` 等文件名。
