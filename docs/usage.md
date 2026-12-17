# 使用与快捷键

部署、插件和本机覆盖见 [README](../README.md)。[更新与排错](maintenance.md) · [Vim](vim.md) · [tmux](tmux.md) · [Zsh](#zsh) · [Kitty](#kitty) · [Neovim](neovim.md) · [桌面与备份](#桌面与其他组件)

## Zsh

[自动加载](../README.md#zsh-安装与自动加载) · [插件开关](../README.md#开关-zsh-插件) · [安装与更新](maintenance.md#软件插件与配置分别更新)

| 按键 | 操作 |
|---|---|
| `Tab` | fzf-tab 筛选候选，继续输入过滤，Enter 确认、Esc 取消。第一次只补全公共前缀时再按一次 |
| `→` | 光标在行尾时接受自动建议 |
| `Ctrl+R` | 搜索命令历史，优先 Atuin |
| `Ctrl+A/E`、`Ctrl+B/F` | 行首 / 行尾、左 / 右移一个字符 |
| `Ctrl+W`、`Ctrl+U/K` | 删前一个词、删到行首 / 行尾 |
| `Ctrl+X` → `Ctrl+E` | [用 Vim 编辑当前命令](#用-vim-改写还没执行的命令) |

### 可选命令行工具

```sh
sudo apt install bat fzf ripgrep fd-find zoxide direnv libarchive-tools  # Debian / Ubuntu
brew install bat fzf ripgrep fd zoxide direnv lsd tealdeer yazi atuin   # Homebrew
```

| 工具 | 用法 |
|---|---|
| `bat` / `batcat`、`lsd`、`tldr` | 安装后分别接管 `cat`、`ls`、`help`；`command cat 文件` 可绕过别名。`tealdeer` 提供 `tldr` 命令 |
| `fzf`、`zoxide`、`direnv`、`atuin` | 模糊搜索、`z 目录片段` 跳转、按目录加载环境、历史搜索 |
| `yazi`、`rg`、`fd` | 文件管理、搜索正文、搜索文件名。`rg` 包名是 `ripgrep`，部分系统用 `fdfind` 代替 `fd` |

检查已安装的命令用 `whence -p yazi bat batcat tldr lsd fzf rg fd fdfind zoxide direnv atuin`，查别名用 `alias cat ls help`。

### Starship 的 Git 状态

```text
[bruce@thinkbook16p] [ dotfiles] [ main !2+1?3↑1] [ 18:56]    [󱎫 1s320ms]
❯❯
```

上例中 `main` 有 2 项修改、1 项暂存、3 项未跟踪，领先上游 1 次提交。没有变化时只显示 `[ main]`。最右侧耗时达到 500 ms 才显示，`❯❯` 变红表示上一条命令失败。

| 标记 | 含义 |
|---|---|
| `!` / `+` / `?` | 未暂存修改 / 已暂存 / 未跟踪 |
| `✘` / `»` / `T` / `=` | 删除 / 重命名 / 类型变化 / 合并冲突 |
| `$` | stash 条目数 |
| `↑` / `↓` | 与本地记录的上游相比领先 / 落后的提交数；用 `git fetch` 刷新 |

按状态计数，部分暂存的文件可同时出现在 `!` 和 `+`，不能相加当作唯一文件数。查看明细用 `git status -sb`，行级增删用 `git diff --stat` 和 `git diff --cached --stat`。

仅本机换主题：将 `~/.config/starship.toml` 复制为 `~/.config/starship.local.toml`，在 `~/.config/zsh/local.zsh` 写 `export STARSHIP_CONFIG="$HOME/.config/starship.local.toml"` 后重开终端。

### 用 Vim 改写还没执行的命令

输入 `echo before`，先不回车。按 `Ctrl+X` 再按 `Ctrl+E`，在 Vim 里改成 `echo after`，`:wq` 返回 Zsh。确认后才按 Enter 执行；`:q!` 放弃本次编辑。这个功能来自 Zsh 自带的 `edit-command-line`，不需要开启 Vi 模式。优先使用 Vim，缺少时回退到 vi；本机可在 `local.zsh` 设置 `export VISUAL=vim`。

### 解压文件

偶尔解压 tar 包用 `tar -xf archive.tar.gz`。常用多种格式时推荐 `bsdtar`，自动识别 ZIP、tar.gz、tar.xz 和常见 7z 包，不依赖 Zsh。

```sh
sudo apt install libarchive-tools   # Debian / Ubuntu
bsdtar -tf archive.zip             # 先列出内容
mkdir -p unpacked
bsdtar -xf archive.zip -C unpacked # 换成其他压缩包文件名即可
```

### Zsh 运行时文件

| 内容 | 默认路径 | 可覆盖的根目录 |
|---|---|---|
| 历史 | `~/.local/state/zsh/history` | `XDG_STATE_HOME` |
| 补全缓存 | `~/.cache/zsh/.zcompdump-*` | `XDG_CACHE_HOME` |
| 三个独立插件 | `~/.local/share/zsh/plugins/` | `XDG_DATA_HOME` |

旧机器若尚未迁移，新位置不存在时会沿用原有 `~/.zsh_history` 或 `~/.config/zsh/.zsh_history`。安装插件和启动 Shell 时应使用相同的 XDG 变量。用 `print -rl -- "$HISTFILE" "$ZSH_COMPDUMP" "$ZSH_PLUGIN_DIR"` 查看实际路径。历史和运行时文件不加入 chezmoi。

## Vim

见 [Vim 轻量编辑](vim.md#vim-轻量编辑)：文件浏览、编辑、搜索替换、分屏、剪贴板与本机覆盖。

## Kitty

以下是本仓库的实际自定义键位。Kitty 的“窗口”指标签页内的分屏，不是 tmux pane；这些快捷键由 Kitty 处理，即使内部运行 tmux 也会作用于 Kitty。

```text
鼠标选中文字                 自动复制到系统剪贴板
Ctrl+C                       有选区时复制并清除选区；无选区时中断程序
Ctrl+V                       从系统剪贴板粘贴
Ctrl+= / Ctrl+-              增大 / 缩小所有 Kitty 窗口的字号

Ctrl+Shift+Enter             在当前目录新建分屏
Ctrl+Shift+= / Ctrl+Shift+-  在当前目录左右 / 上下分屏
Ctrl+Shift+H/J/K/L           聚焦左 / 下 / 上 / 右分屏
Ctrl+Shift+R                 进入分屏尺寸调整模式，按屏幕提示操作
Ctrl+Shift+C                 关闭当前分屏，不是复制
Ctrl+Shift+Space             循环布局：splits、stack、tall、fat

Ctrl+Shift+T                 在当前目录新建标签页
Ctrl+Shift+W                 关闭整个标签页
Ctrl+Shift+] / Ctrl+Shift+[  下一个 / 上一个标签页
Ctrl+Tab                     回到上次使用的标签页
Ctrl+Shift+1…9               切换到第 1…9 个标签页
Ctrl+Shift+0                 切换到第 10 个标签页
Ctrl+Shift+Right/Left        将当前标签页向后 / 向前移动

Ctrl+Shift+Up/Down           向上 / 向下滚动一行
Ctrl+Shift+PageUp/PageDown   向上 / 向下滚动一页
Ctrl+Shift+Home/End          滚动到历史顶部 / 底部
Ctrl+Shift+F5                重新加载 Kitty 配置
Ctrl+Shift+F1                打开 Kitty 文档
```

`Ctrl+0` 重置字体大小。`Ctrl+Enter` 发送独立的转义序列，是否支持取决于内部应用。

新分屏/标签页使用用户默认 Shell；字体为 0xProto Nerd Font Mono。回滚历史为 10,000 行，底部标签栏显示编号。

## tmux

见 [tmux 会话与分屏](tmux.md#会话与分屏)：前缀 `Ctrl+B`，保留会话、目录分屏、复制历史和插件更新。

## Neovim

见 [Neovim 操作手册](neovim.md)：项目搜索、代码导航、补全、分屏、终端、Git 和插件更新。

## 桌面与其他组件

Debian 13 的系统设置须单独执行。第二条仅适用于使用 LightDM 登录 Sway 的机器，会覆盖系统登录配置并启用服务。

```sh
sh "$(chezmoi source-path)/system/debian/setup-sway.sh"     # 桌面依赖、Fcitx5、用户音频服务
sh "$(chezmoi source-path)/system/debian/setup-lightdm.sh"  # 可选：LightDM + Sway
```

- **Sway**：保留 Fcitx5 启动/软件包，不管理其个人设置。Sway 自行启动 Waybar 和 Mako，对应用户服务通过指向 `/dev/null` 的链接屏蔽。
- **本机桌面差异**：Sway 使用 `~/.config/sway/local`、`outputs` 和 `~/.azotebg`；Niri 使用 `~/.config/niri/local.kdl`。这些文件不受管。Niri/Noctalia 二进制需单独安装；Noctalia 资源为 `~/.face`、`~/Pictures/Wallpapers`。
- **锁屏**：Swayidle 仅息屏/挂起，不自动锁屏；使用 `Super+Ctrl+L` 锁屏，`Super+L` 向右聚焦。配置验证：`sway -C -c ~/.config/sway/config` 或 `niri validate -c ~/.config/niri/config.kdl`。
- **XFCE**：设置默认终端和 xfce4-terminal 的登录 Shell 行为。
- **Zathura**：管理显示、剪贴板和快捷键；应用及文档后端需另行安装，默认文件关联不受管。
- **Neovim 的 OpenCode 集成**：`<leader>ot` / `:OpenCodeToggle` 使用 PATH 中另行安装的 `opencode`；OpenCode 自身配置不由本仓库管理。
- **备份**：Restic 脚本和 units 受管；密码、仓库初始化、磁盘挂载和 timer 启用由本机维护。默认仓库 `/data/Backups/restic`；可在 `~/.config/restic/environment` 覆盖路径。确认挂载、仓库与密码可用后才执行 `systemctl --user enable --now desktop-backup.timer`，密码需另存离线副本；单块本地备份盘不能代替异地副本。
