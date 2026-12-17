# 使用与快捷键

部署、插件和本机覆盖见 [README](../README.md)。[更新与排错](maintenance.md) · [Vim](vim.md) · [tmux](tmux.md) · [Zsh](#zsh) · [Kitty](#kitty) · [Neovim](neovim.md) · [桌面与备份](#桌面与其他组件)

## 日常维护

```sh
chezmoi update                  # 拉取并应用更新，可能触发已启用的插件脚本
chezmoi status                  # 查看本机与受管配置的差异
chezmoi diff                    # 预览变更
chezmoi apply                   # 应用选中配置
chezmoi re-add <target-path>     # 将本机修改写回源码
chezmoi forget <target-path>     # 退出管理，保留本机文件
```

按路径 apply 前，仍须启用对应组件，例如 `chezmoi apply ~/.vimrc`。

## Zsh

首次安装、让每次登录自动加载、检查默认 Shell 和 tmux 排错，见 [Zsh 安装与自动加载](../README.md#zsh-安装与自动加载)。

Zsh 入口是 `~/.zshenv` 和 `~/.config/zsh/.zshrc`。Zimfw 按 `~/.config/zsh/.zimrc` 管理模块，只加载 OMZ 来源的四个插件及必要函数，不启动 OMZ 框架。增加模块后运行 `zimfw install`，调整加载顺序后运行 `zimfw build`，再 `exec zsh`。

Starship 读取 `~/.config/starship.toml`。第一行以橘黄色的 `用户名@主机名` 开头，`$time` 显示时钟，`$fill` 把 `$cmd_duration` 推到右端；`min_time = 500` 只显示耗时至少半秒的命令。第二行的 `❯❯` 按退出状态变色。若想仅本机换主题，在 `local.zsh` 里设置 `export STARSHIP_CONFIG="$HOME/.config/starship.local.toml"`，再创建相应文件。

手动安装或更新（需先选择并部署 Zsh）：

```sh
~/.config/zsh/bootstrap-zsh.sh           # 补装 Starship、Zimfw 和模块，生成 init.zsh
~/.config/zsh/bootstrap-zsh.sh --update  # 同时更新现有 Git 仓库
```

`Ctrl+R` 搜历史（优先 Atuin），`Ctrl+X Ctrl+E` 用 `$VISUAL` / `$EDITOR` 编辑当前命令。命令行插入模式用 `Ctrl+A/E` 到行首/行尾，`Ctrl+W` 删前一个词，`Ctrl+U/K` 删到行首/行尾。`Esc` 进入 Vi 命令模式，`i` 返回插入模式。

`ll` 列出详细信息，`cl` 清屏。安装 `lsd`、`bat`、`tldr` 后分别增强 `ls`、`cat`、`help`；`command cat 文件` 可以绕过别名。`z 目录片段` 使用 zoxide，`gst` 查看 Git 状态，`extract 文件名` 解压。查实际命令来源用 `whence -v 命令名`。

### Zsh 运行时文件

| 内容 | 默认路径 | 可覆盖的根目录 |
|---|---|---|
| 历史 | `~/.local/state/zsh/history` | `XDG_STATE_HOME` |
| 补全缓存 | `~/.cache/zsh/.zcompdump-*` | `XDG_CACHE_HOME` |
| Zimfw、插件及生成的 init.zsh | `~/.local/share/zim/` | `XDG_DATA_HOME` |

旧机器若尚未迁移，新位置不存在时会沿用原有 `~/.zsh_history` 或 `~/.config/zsh/.zsh_history`。安装插件和启动 Shell 时应使用相同的 XDG 变量。用 `print -rl -- "$HISTFILE" "$ZSH_COMPDUMP" "$ZIM_HOME"` 查看实际路径。历史和运行时文件不加入 chezmoi。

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

- **Sway**：Debian 13 的桌面依赖、LightDM 分开安装，命令见 README。保留 Fcitx5 启动/软件包，不管理其个人设置。Sway 自行启动 Waybar 和 Mako，对应用户服务通过指向 `/dev/null` 的链接屏蔽。
- **本机桌面差异**：Sway 使用 `~/.config/sway/local`、`outputs` 和 `~/.azotebg`；Niri 使用 `~/.config/niri/local.kdl`。这些文件不受管。Niri/Noctalia 二进制需单独安装；Noctalia 资源为 `~/.face`、`~/Pictures/Wallpapers`。
- **锁屏**：Swayidle 仅息屏/挂起，不自动锁屏；使用 `Super+Ctrl+L` 锁屏，`Super+L` 向右聚焦。配置验证：`sway -C -c ~/.config/sway/config` 或 `niri validate -c ~/.config/niri/config.kdl`。
- **XFCE**：设置默认终端和 xfce4-terminal 的登录 Shell 行为。
- **Zathura**：管理显示、剪贴板和快捷键；应用及文档后端需另行安装，默认文件关联不受管。
- **Neovim 的 OpenCode 集成**：`<leader>ot` / `:OpenCodeToggle` 使用 PATH 中另行安装的 `opencode`；OpenCode 自身配置不由本仓库管理。
- **备份**：Restic 脚本和 units 受管；密码、仓库初始化、磁盘挂载和 timer 启用由本机维护。默认仓库 `/data/Backups/restic`；可在 `~/.config/restic/environment` 覆盖路径。确认挂载、仓库与密码可用后才执行 `systemctl --user enable --now desktop-backup.timer`，密码需另存离线副本；单块本地备份盘不能代替异地副本。
