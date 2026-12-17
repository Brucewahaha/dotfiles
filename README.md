# Dotfiles

用 [chezmoi](https://www.chezmoi.io/) 部署个人配置。可自动安装 Zimfw、Starship 和 tmux 插件，本机偏好放到单独的覆盖文件。

**已有旧版配置？** 先看 [旧版升级步骤](docs/maintenance.md#从旧版配置升级)，可保留机器上的组件选择与个性化设置。

**操作手册**：[Zsh、Zimfw 和 Starship 安装与自动加载](#zsh-安装与自动加载) · [tmux](docs/tmux.md) · [Neovim](docs/neovim.md) · [Vim](docs/vim.md) · [Zsh、Starship、Kitty 与桌面](docs/usage.md) · [同步、更新与回退](docs/maintenance.md)

在已部署的机器上离线查看：

```sh
less "$(chezmoi source-path)/docs/tmux.md"
less "$(chezmoi source-path)/docs/neovim.md"
```

## 新机器：三步

1. 按系统选一行安装基础软件。只用 Vim 时，Vim 本身就能加载配置；不需要 Zsh、Starship 或插件管理器。

```sh
sudo apt update && sudo apt install curl git zsh tmux vim # Debian / Ubuntu
sudo dnf install git zsh tmux vim-enhanced               # Fedora
sudo pacman -S --needed git zsh tmux vim                 # Arch
sudo zypper install git zsh tmux vim                     # openSUSE
sudo apk add git zsh tmux vim                            # Alpine
brew install git zsh tmux vim starship                   # Homebrew
```

还没有 [chezmoi](https://www.chezmoi.io/install/) 时，用系统包管理器安装，或在有 `curl` 的机器上安装到用户目录：

```sh
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
curl -fsSL https://get.chezmoi.io | sh -s -- -b "$HOME/.local/bin"
chezmoi --version
```

`export` 对当前会话生效。仓库的 Zsh 会自动添加此目录；只用其他 Shell 时，记得把该行放进自己的启动文件。自动下载 Starship 需要 `curl` 和 `tar`，已有 `starship` 时会跳过下载。

2. 全新机器执行下面的命令，在 `Profile` 里选预设。最后的布尔问题输入 `y` 回车，会在部署时为选中的 Zsh 安装 Zimfw、模块和缺少的 Starship，为选中的 tmux 安装 TPM 和插件。直接回车默认关闭。已有个人配置时，先看[迁移步骤](docs/maintenance.md#首次接管已有机器)。

```sh
chezmoi init --apply Brucewahaha/dotfiles
```

| 预设 | 部署的配置 |
|---|---|
| `server`（新机器默认） | Zsh、tmux、Vim |
| `desktop` | server + Neovim、Kitty、Zathura，沿用现有桌面 |
| `sway` | desktop + Sway、Waybar、Wofi 等 |
| `niri` | desktop + Niri、Noctalia，仅显式选择时启用 |
| `custom` | 先选桌面 `core`（无）、`sway`、`niri`、`all`，再用 chezmoi 原生多选菜单选择组件，包括 XFCE Terminal、Restic |

3. 执行 `chezmoi status` 检查部署差异。选了 Zsh 可执行 `exec zsh -l` 立即使用。终端跟随用户默认 Shell；想永久切换可执行 `chsh -s "$(command -v zsh)"` 后重新登录。图标需在终端选择 Nerd Font。

桌面应用和字体另装。Neovim 需要 0.11+，首次打开由 Lazy 安装插件。可选 CLI 工具按需安装，Zsh 启动时自动检测，例如：

```sh
sudo apt install bat fzf ripgrep fd-find zoxide direnv    # Debian / Ubuntu
brew install bat fzf ripgrep fd zoxide direnv lsd tealdeer yazi atuin
```

## Zsh 安装与自动加载

Zimfw 管理插件，Starship 渲染提示符。两者在**每次打开交互式 Zsh** 时自动加载，不需要 systemd、桌面自启动项，也不必每次登录重新安装。`installPlugins` 只控制部署时是否安装插件，不控制启动时是否加载。

### 1. 安装一次

先准备 Git、Zsh、curl、tar 和 chezmoi（见[新机器三步](#新机器三步)）。选含 `zsh` 的预设或在 `custom` 勾选 `zsh`。已初始化的机器：

```sh
chezmoi init --prompt        # 最后一项输 y 回车；只保存选择，到此退出是正常的
grep '^installPlugins' ~/.config/chezmoi/chezmoi.toml  # 应为 true
chezmoi managed --include=scripts  # 选了 zsh 时应有 bootstrap_zsh.sh
chezmoi diff
chezmoi apply --verbose      # 这一步才实际部署、运行需要执行的安装脚本
```

也可以用 `chezmoi init --prompt --apply` 一步选择并部署。旧版机器先[拉取新版本](docs/maintenance.md#从旧版配置升级)。安装时会打印 `[Starship]` 和 `[Zimfw]`。脚本从 PATH（包括 `~/.local/bin`）查找 Starship，缺失时通过[官方安装器](https://starship.rs/guide/#installation)装到 `~/.local/bin`。想自己管理版本，可先用 `brew install starship` 等方式安装。

脚本是 `run_onchange`：上次成功后内容没变就不会重复运行，即使后来手动删了软件也一样。若之前选了 `no`、安装中断或要补装，先部署配置，再直接执行：

```sh
~/.config/zsh/bootstrap-zsh.sh
```

### 2. 让新终端默认进入 Zsh

先运行 `zsh -il` 试用，输入 `exit` 返回原 Shell。执行 `echo "$SHELL"` 查看登录环境中的默认 Shell；Linux 也可用 `getent passwd "$(id -un)" | cut -d: -f7` 核对账户设置。若已是 Zsh，跳过下面的 `chsh`。

```sh
command -v zsh                       # 确认这个路径在 /etc/shells 中
cat /etc/shells
chsh -s "$(command -v zsh)"          # 修改当前用户的登录 Shell
```

注销桌面并重新登录，或断开 SSH 后重新连接。只想立即切换当前终端用 `exec zsh -l`，它不会永久修改登录 Shell。若终端配置指定了 Bash，需改回“使用默认 Shell”。无法使用 `chsh` 的 Kitty 用户可在 `~/.config/kitty/local.conf` 写 `shell /bin/zsh --login`，路径按实际情况调整。

### 3. 验证自动加载

**直接打开一个新终端**，不要先手动运行 `zsh`。依次检查：

```sh
echo "$ZSH_VERSION"           # 应显示版本；为空说明当前不是 Zsh
dotfiles-check                 # 当前 Zsh 的 Zimfw、插件和 Starship 应全部显示 [OK]
chezmoi verify ~/.zshenv ~/.config/zsh ~/.config/starship.toml && echo 'Zsh 配置一致'
echo "$ZDOTDIR"               # 应为 ~/.config/zsh 展开后的路径
whence -w zimfw starship       # 预期 zimfw: function、starship: command
zimfw list                     # 列出插件
sleep 1                        # 下一条提示符第一行右端应显示约 1 秒的耗时
```

仓库已经配置好 `~/.zshenv` → `~/.config/zsh/.zshrc` → `core.zsh`。其中 `core.zsh` 加载 `$ZIM_HOME/init.zsh` 并执行 `eval "$(starship init zsh)"`，无需再往 `~/.zshrc` 追加初始化代码。

- **Zsh 已启动但两个都没加载**：先查 `chezmoi status`，确认启用了 `zsh` 并部署了 `~/.zshenv` 和 `~/.config/zsh/`。本机定制写 `local.zsh`。
- **只有 Zimfw 缺失**：重新执行上面的 `bootstrap-zsh.sh`，然后 `exec zsh -l`。`zimfw` 是 Zsh 函数，不是独立程序。
- **只有 Starship 缺失**：检查 `command -v starship`、`echo "$STARSHIP_CONFIG"` 和 `~/.config/starship.toml`。只有图标变方块时，在终端选用 Nerd Font。
- **只有 tmux 还在用 Bash**：运行 `tmux show -gv default-shell` 检查。需要时在 `~/.tmux.local.conf` 写 `set -g default-shell /bin/zsh`（按实际路径调整），执行 `tmux source-file ~/.tmux.conf`，再新建窗格。已有窗格不会自行切换 Shell。

## 单独选择软件

`custom` 选择的是**配置**。除 Starship 可自动补装外，软件本体用系统包管理器安装；Zsh/tmux 插件可以由 chezmoi 自动安装。预设里的软件不必全部安装。

例如在新 Debian / Ubuntu 机器上只用 Zsh（已安装 chezmoi）：

```sh
sudo apt update && sudo apt install git zsh curl tar
chezmoi init --apply Brucewahaha/dotfiles
# Profile 选 custom，Desktop 选 core，Components 只勾选 zsh，安装插件选 yes
exec zsh -l
```

已有机器只想追加 Kitty：

```sh
sudo apt install kitty                  # Debian / Ubuntu
chezmoi init --prompt                   # custom → core → 保留原组件，再勾选 kitty
chezmoi diff ~/.config/kitty
chezmoi apply ~/.config/kitty
```

`Components` 多选默认带入已有组件。如已使用 Sway/Niri，在 `Desktop` 中保留相应桌面。也可以用 `chezmoi edit-config` 在 `[data]` 下设置 `preset = "custom"` 和 `components = ["zsh", "tmux", "vim", "kitty"]`。固定预设重新初始化时会按预设生成列表。要自动安装 Zsh/tmux 插件，设 `installPlugins = true` 后执行完整的 `chezmoi apply`，按路径部署不会触发安装脚本。

## 已有机器与插件

如果已有 `~/.zshrc`，先把其中独有的 PATH、工具初始化和别名迁移到下面的本机文件。部署 `~/.zshenv` 后，交互式 Zsh 会改读 `~/.config/zsh/.zshrc`，不会再自动读旧入口。不要在 `local.zsh` 里重新加载整个旧入口，以免重复初始化。

```sh
chezmoi init --prompt   # 重新选择；只生成本机 chezmoi 配置
chezmoi diff            # 先看差异，尤其是原有 Shell 入口
chezmoi apply
```

选择保存在 `~/.config/chezmoi/chezmoi.toml`。取消组件不会删除已部署文件。旧版自定义选择在 `chezmoi init` 时从 `enable_*` 迁移为 `components` 数组；原 `installZshTools` 不再安装系统软件。

开启 `installPlugins` 后，完整 apply 会联网安装选中组件的插件，无需 sudo。安装脚本变化后会再次执行，已有 Git 仓库默认不更新。也可在部署后手动安装或修复：

```sh
~/.config/zsh/bootstrap-zsh.sh    # Starship、Zimfw、Git/解压/搜索/Vi 插件、自动建议、语法高亮
~/.local/bin/bootstrap-tmux       # TPM 及声明的插件
```

两个命令均支持 `--update`，分别更新 Zimfw 和模块、TPM 本身。tmux 插件用前缀键后按 `U` 更新。Starship 由系统或安装器单独更新。

## 只在本机生效的改动

直接创建下面的文件，**不要 `chezmoi add` 它们**。普通 `apply` 不会覆盖它们，`status` 也不会报告其内容变化。共享配置才使用 `chezmoi edit --apply` 或修改后 `chezmoi re-add`。

| 本机文件 | 用途示例 |
|---|---|
| `~/.config/zsh/env.local.zsh` | 在检测工具前设置 PATH，如 `path=("$HOME/tools/bin" $path)` |
| `~/.config/zsh/local.zsh` | 覆盖别名、环境变量和快捷键，如 `alias ll='ls -lah'` |
| `~/.tmux.local.conf` | `set -g mouse off`，在 TPM 前加载 |
| `~/.vimrc.local` | `set norelativenumber` |
| `~/.config/nvim/local.lua` | `vim.opt.relativenumber = false` |
| `~/.config/kitty/local.conf` | `font_size 14` 或 `shell /usr/bin/zsh --login` |
| `~/.config/sway/outputs`、`~/.config/sway/local` | 显示器与本机快捷键 |
| `~/.config/niri/local.kdl` | 缺失时创建，后续保留本机内容 |
| `~/.config/restic/environment` | `RESTIC_REPOSITORY`、`BACKUP_MOUNTPOINT` 等 |

## Debian 13 桌面（可选，独立执行）

```sh
sh "$(chezmoi source-path)/system/debian/setup-sway.sh"     # 安装 Sway 依赖、设置 Fcitx5 和用户音频服务
sh "$(chezmoi source-path)/system/debian/setup-lightdm.sh"  # 仅使用 LightDM + Sway 时：覆盖系统登录配置并启用服务
```

## 日常入口

```sh
chezmoi status                          # 本机文件和仓库目标的差异
chezmoi edit --apply ~/.tmux.conf       # 修改共享配置并部署到本机
git -C "$(chezmoi source-path)" status  # 仓库里哪些改动还没有提交
chezmoi update                          # 在其他机器拉取并应用已推送的提交
```

具体的提交、推送、插件更新与故障恢复见[维护手册](docs/maintenance.md)。
