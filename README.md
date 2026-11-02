# Dotfiles

使用 [chezmoi](https://www.chezmoi.io/) 按需管理个人配置。Vim 与 Neovim 独立选择；Code/VS Code、OpenCode 和输入法个人配置不受管。

## 部署与选择

新机器（先安装 chezmoi）：

```sh
chezmoi init --prompt <repository-url>
chezmoi diff
chezmoi apply
```

已有机器重新选择组件：

```sh
chezmoi init --prompt
chezmoi diff
chezmoi apply
```

- **组件默认全部不选**：Zsh、tmux、Vim、Neovim、Kitty、Zathura、XFCE Terminal、LightDM、备份。
- 桌面 profile：`core`（默认，无桌面）、`sway`、`niri`、`all`。桌面不会自动启用独立组件。
- 选择保存在本机 `~/.config/chezmoi/chezmoi.toml` 的 `[data]` 中：`enable_zsh`、`enable_tmux` 等开关及 `desktopProfile`。
- 旧配置没有 `enable_*` 时默认不管理相应组件，需要重新选择；取消选择不会删除已有文件或卸载软件。

### 插件安装

`installPlugins` 默认关闭；开启后，完整 apply 会为选中的 **Zsh/tmux** 安装缺失依赖及插件，可能联网并请求 sudo。交互终端可认证，无人值守需要免交互权限。

- Zsh：Git、Zsh、Oh My Zsh、Powerlevel10k、自动建议与语法高亮。
- tmux：Git、tmux、TPM 及 `.tmux.conf` 声明的插件。
- `installZshTools`：另行选择安装 bat、lsd、tldr、fzf、zoxide、yazi、ripgrep、fd、direnv、atuin；自动执行需同时开启 Zsh 和 `installPlugins`。

安装脚本首次启用或内容变更后执行，成功后普通 apply 不重复执行；失败可再次 apply 重试。Neovim 插件由 Lazy 管理；其他组件不自动安装应用。

## 日常维护

```sh
chezmoi update                  # 拉取并应用更新，可能触发已启用的插件脚本
chezmoi status                  # 查看本机与受管配置的差异
chezmoi diff                    # 预览变更
chezmoi apply                   # 应用选中配置
chezmoi re-add <target-path>     # 将本机修改写回源码
chezmoi forget <target-path>     # 退出管理，保留本机文件
```

按路径 apply 前，仍须启用对应组件，例如 `chezmoi apply ~/.vimrc`。选择 Zsh 后 `chezmoi cd` 使用交互式 zsh；尚未安装 Zsh 时用普通 `cd`。

## Zsh 与 Vim

Zsh 入口是 `~/.zshenv` 和 `~/.config/zsh/.zshrc`；本机 PATH、私有别名与凭据写入未受管的 `~/.config/zsh/local.zsh`。主题配置 `~/.p10k.zsh` 受管，运行 `p10k configure` 后可用 `chezmoi re-add ~/.p10k.zsh` 保存。

手动安装或更新（需先选择并部署 Zsh）：

```sh
~/.config/zsh/bootstrap-zsh.sh core          # 框架、主题、插件
~/.config/zsh/bootstrap-zsh.sh tools         # 可选 CLI 工具
~/.config/zsh/bootstrap-zsh.sh all --update  # 安装全部，并更新 Git 依赖
```

原版 Vim 仅管理 `~/.vimrc`，是无第三方插件的轻量配置。不管理 `.viminfo`、`.vim/.netrwhist` 等历史，不自动安装 Vim。

常用编辑：`jj` 退出插入模式；`/关键词` 搜索，`n` / `N` 下一个 / 上一个匹配；`:w` 保存、`:q` 退出、`:wq` 保存退出、`:q!` 放弃修改。Zsh 中 `Ctrl+R` 搜索历史（有 Atuin 时使用 Atuin），`Ctrl+X Ctrl+E` 用 Vim 编辑当前命令。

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

注意：配置内 `Ctrl+Shift+0` 同时声明了字体重置和跳到第 10 个标签页，**后者覆盖前者**；当前不能用它重置字体。本轮仅记录现状，没有更改键位。`Ctrl+Enter` 发送独立的转义序列，是否支持取决于内部应用，不等同于普通 Enter。

新分屏/标签页默认运行 `/usr/bin/zsh --login`；需安装该路径的 Zsh 及 0xProto Nerd Font Mono。回滚历史为 10,000 行，底部标签栏显示编号。动态主题文件不受管；修改受管配置后用 `chezmoi re-add ~/.config/kitty/kitty.conf` 保存。

## tmux

前缀键为默认 **`Ctrl+B`**。“前缀 → 按键”表示先按 `Ctrl+B`，松开后再按后面的键。

```sh
tmux new -s work                # 新建命名会话
tmux ls                         # 列出会话
tmux attach -t work             # 回到会话
tmux source-file ~/.tmux.conf   # 重新加载配置
```

```text
前缀 → d           离开会话，程序继续运行
前缀 → s           选择会话
前缀 → c           新建窗口
前缀 → n / p       下一个 / 上一个窗口
前缀 → 数字        切换窗口，编号从 1 开始
前缀 → ,           重命名当前窗口

前缀 → % / "       左右 / 上下分屏
前缀 → 方向键      切换 pane（窗格）
前缀 → z           放大 / 还原当前 pane
前缀 → x           关闭当前 pane，需确认

前缀 → [           进入复制模式，滚动查看历史；q 退出
前缀 → ]           粘贴 tmux 缓冲区，不等同于系统剪贴板
前缀 → Ctrl+B      将 Ctrl+B 发送给 pane 内程序
前缀 → ?           查看当前完整键位表
前缀 → I（大写）   安装 TPM 声明的插件
前缀 → U（大写）   选择更新 TPM 插件
```

已启用鼠标；滚轮可查看历史。窗口和 pane 从 1 编号，窗口关闭后自动重新编号。复制模式的选择/复制键取决于当前 `mode-keys`，可用 `tmux show-window-options -g mode-keys` 查看。

手动安装插件或更新 TPM：

```sh
~/.local/bin/bootstrap-tmux
~/.local/bin/bootstrap-tmux --update
```

TPM 插件位于未受管的 `~/.tmux/plugins/`；前缀 → `I`（大写）安装声明的插件，前缀 → `U`（大写）选择更新插件。脚本的 `--update` 更新 TPM 自身并安装缺失插件，不等同于更新所有已安装插件。

> 若已有 tmux server 使用旧的 Ctrl+Space，重载配置即可恢复 Ctrl+B；也可在 tmux 命令行输入 `source-file ~/.tmux.conf`。这只重载本机文件，需先将新配置部署到该文件。

## Neovim

需要 **Neovim 0.11+**；`enable_nvim` 独立控制 `~/.config/nvim`，不依赖 Vim 组件，也无需另拆仓库。

```text
chezmoi      管理 Lua 配置和 lazy-lock.json
Lazy         管理 Neovim 插件，首次启动安装；:Lazy sync 重试或同步
Mason        管理 LSP、formatter、linter；:MasonInstall <tool> 按需安装
Treesitter   管理基础 parser；:TSInstall <language> 安装其他语言
```

运行时、缓存和下载内容位于 `~/.local/share/nvim/`、`~/.local/state/nvim/`，不加入仓库。语言运行时需另行安装。排错使用 `:checkhealth`、`:LspInfo`、`:ConformInfo`。

执行 `:Lazy update` 后，如需保留插件版本变更：

```sh
chezmoi re-add ~/.config/nvim/lazy-lock.json
```

## 桌面与其他组件

- **Sway**：选 `sway`/`all`，完整安装另需选择 Kitty、LightDM。`~/.local/bin/bootstrap-sway-debian` **仅支持 Debian 13**，会安装桌面依赖、修改服务、LightDM 和 UFW；必须显式执行。SSH 下跳过 UFW 修改，本地执行前确认已有显示管理器和防火墙策略。桌面保留 Fcitx5 启动/软件包，不管理其个人设置。
- **本机桌面差异**：Sway 使用 `~/.config/sway/local`、`outputs` 和 `~/.azotebg`；Niri 使用 `~/.config/niri/local.kdl`。这些文件不受管。Niri/Noctalia 二进制需单独安装；Noctalia 资源为 `~/.face`、`~/Pictures/Wallpapers`。
- **安全提醒**：Swayidle 仅息屏/挂起，不自动锁屏；离开前使用 `Super+L`。配置验证：`sway -C -c ~/.config/sway/config` 或 `niri validate -c ~/.config/niri/config.kdl`。
- **XFCE**：仅设置默认终端和 xfce4-terminal 的 zsh 登录命令，不是完整桌面配置。
- **Zathura**：管理显示、剪贴板和快捷键；应用及文档后端需另行安装，默认文件关联不受管。
- **Neovim 的 OpenCode 集成**：仍保留 `<leader>ot` / `:OpenCodeToggle`，使用另行安装的 `~/.opencode/bin/opencode`（Windows 为 `.exe`）；OpenCode 自身配置不再由本仓库管理。
- **备份**：Restic 脚本和 units 受管；密码、仓库初始化、磁盘挂载和 timer 启用由本机维护。默认仓库 `/data/Backups/restic`；可在 `~/.config/restic/environment` 覆盖路径。确认挂载、仓库与密码可用后才执行 `systemctl --user enable --now desktop-backup.timer`，密码需另存离线副本；单块本地备份盘不能代替异地副本。
