# 配置维护与排错

[新机器安装](../README.md) · [tmux](tmux.md) · [Neovim](neovim.md) · [Vim](vim.md) · [其他工具](usage.md)

## 从旧版配置升级

适用于已经初始化过 `Brucewahaha/dotfiles` 的电脑。只需在每台机器上迁移一次。保留现有终端，先检查两处是否有本机改动：

```sh
repo="$(chezmoi source-path)"
git -C "$repo" status -sb
chezmoi status
chezmoi diff
```

若 Git 有未提交修改，先保存并提交需要共享的内容。若家目录有独有修改，先备份，或把本机专用设置移到 [本机覆盖文件](../README.md#只在本机生效的改动)。尤其检查 `~/.zshrc` 里的 PATH 和工具初始化，`~/.config/nvim/` 中直接编辑过的 Lua，以及 `~/.tmux.conf`。旧 `.zshrc` 不应在 `local.zsh` 中整份重新加载。

启用 Zsh 的电脑需要 Git 和 Zsh。若尚未安装 Starship，准备 `curl` 和 `tar`，选自动安装即可。启用 Neovim 的电脑先确认 `nvim --version` 为 0.11+。使用近期版本的 chezmoi，本仓库已用 2.70.2 验证多选模板。

```sh
chezmoi update --apply=false   # 先更新已有源码，暂不覆盖家目录
chezmoi init --prompt          # 重新生成本机配置，选择 custom、桌面和组件
chezmoi diff                   # 确认文件和插件脚本
chezmoi apply --verbose        # 完整部署；init --prompt 本身不会下载插件
chezmoi status
```

- `custom` 会把旧 `enable_*` 转成多选默认项。检查桌面和勾选项；无桌面选 `core`。想用原来的选择也可以将第二步换成 `chezmoi init`，首次出现预设问题时选 `custom`。`server` 只含 Zsh、tmux、Vim。
- 想自动安装自动建议、语法高亮、Starship 和 TPM，最后一项输入 `y`。若选 `no`，需要时手动执行 `~/.config/zsh/bootstrap-zsh.sh`、`~/.local/bin/bootstrap-tmux` 中对应的命令。旧 `installZshTools` 已停用，其他 CLI 工具由系统包管理器维护。
- 旧 LightDM 设置不再随 `apply` 部署。升级个人配置不需要重跑 `system/debian` 的系统安装脚本。
- Zsh：新版不再下载 OMZ 和 Zimfw。即使旧安装卡在 `modules/ohmyzsh not found`，也不用修复它。完整安装的两个旧插件可从 `~/.local/share/zim/modules/` 复用，缺少的分别浅克隆，网络失败各最多尝试三次。`exec zsh -l` 后运行 `dotfiles-check`；旧 `.zimrc` 和 `zim` 目录不再加载，不用先删除。
- tmux：有旧会话时在对应服务内执行 `tmux source-file ~/.tmux.conf`，新前缀为 `Ctrl+B`。Vim 重新打开即可。
- Neovim：关闭旧实例，重新打开，等 Lazy 安装完毕，执行 `:Lazy restore` 对齐仓库锁文件后重启。如果有本机插件版本修改，先备份 `lazy-lock.json`。不要用 `:Lazy update` 代替还原。

如果拉取时提示冲突，先在源码仓库解决冲突再继续；不必删除原仓库或用 `--force` 覆盖。迁移后的日常更新见[在其他机器更新](#在其他机器更新)。

## 先判断改哪里

| 目的 | 操作 |
|---|---|
| 只改当前机器的偏好 | 写入 [本机覆盖文件](../README.md#只在本机生效的改动)，不要 `chezmoi add` |
| 让所有机器共享 | `chezmoi edit --apply ~/.vimrc`，检查后提交、推送 |
| 已直接改了家目录里的受管文件 | `chezmoi diff ~/.vimrc` 检查，确认要保留后 `chezmoi re-add ~/.vimrc` |
| 给这台机器增加或取消组件 | `chezmoi init --prompt` → `custom` → 选桌面和组件 → `chezmoi diff` → `chezmoi apply` |
| 拉取别人或其他机器的修改 | `chezmoi update`，或按下文分步预览 |

`chezmoi status` 比较家目录和源码渲染出的目标；`git status` 比较源码和本地提交。一个为空不代表另一个也为空。`apply` 的方向是**源码 → 家目录**，`re-add` 是**家目录 → 源码**，两者都不会自动推送到远端。

## 首次接管已有机器

先安装 [README](../README.md) 中的基础依赖和 chezmoi。将原有 `.zshrc` 里独有的 PATH、工具初始化与个人别名放入 `~/.config/zsh/env.local.zsh` 或 `local.zsh`，避免新入口跳过它们。已有配置可先备份再接管。

```sh
chezmoi init --prompt Brucewahaha/dotfiles  # 已有源码仓库时可省略仓库名
chezmoi managed                             # 检查哪些路径在管理范围内
chezmoi diff                                # 看清覆盖内容与将要运行的脚本
chezmoi apply --dry-run --verbose           # 仅预演
chezmoi apply
chezmoi status
```

`server` 适合远程终端；已有 GNOME/KDE 等桌面可选 `desktop`；只想要 Vim 与 tmux 则选 `custom` → `core`。`installPlugins` 默认关闭；打开后 Zsh/tmux 的安装脚本会自动运行，Zsh 脚本也会补装 Starship。脚本首次启用或内容变化时执行，删除插件后可用下表的命令手动修复。

## 安装验收

`chezmoi status` 无输出表示受管路径没有差异，不代表软件已安装。只检查选中的组件：

| 检查 | 操作与预期 |
|---|---|
| 选择是否保存 | `grep -E '^(components|installPlugins)' ~/.config/chezmoi/chezmoi.toml`；确认含 `zsh` 和 `installPlugins = true` |
| 自动安装脚本是否被选中 | `chezmoi managed --include=scripts` 应列出对应的 `bootstrap_zsh.sh` 或 `bootstrap_tmux.sh`，不代表每次都会重新执行 |
| Zsh 与提示符 | `exec zsh -l` 后执行 `dotfiles-check`，全部 `[OK]`；`sleep 1` 后提示符应显示耗时。找不到检查命令时核对 `echo "$ZDOTDIR"` 及是否已应用新版 `core.zsh` |
| tmux | `tmux new -As work` 后执行 `tmux show -gv prefix` 和 `tmux showw -gv mode-keys`，预期 `C-b` 和 `vi`。`tmux list-keys -T prefix I` 可检查 TPM 安装键 |
| Vim | `vim` 打开后 `:echo $MYVIMRC` 指向 `~/.vimrc`，`:set number?` 显示 `number` |
| Neovim | `:Lazy` 确认没有安装失败，`:checkhealth` 核对需要的工具，`Space sf` 应打开文件搜索 |

## 修改并推送共享配置

示例：修改各台机器共用的 tmux 键位。

```sh
chezmoi edit --apply ~/.tmux.conf
repo="$(chezmoi source-path)"
git -C "$repo" status --short
git -C "$repo" diff -- dot_tmux.conf
git -C "$repo" add -- dot_tmux.conf
git -C "$repo" diff --cached
git -C "$repo" commit -m '调整 tmux 键位'
git -C "$repo" push
```

若已在源码目录编辑，运行 `chezmoi diff ~/.tmux.conf` 和 `chezmoi apply ~/.tmux.conf` 即可。`git diff` 默认不显示未跟踪文件，新增文件要检查 `status` 和暂存后的差异。模板请直接改源码，避免把本机渲染结果写死。已有 tmux 会话按 `Ctrl+B` → `R` 重载。

## 在其他机器更新

日常一条命令：`chezmoi update`，拉取后立即应用。若本机有未保存的共享修改，先按上一节处理。想先看远端变化时，用下面这组命令**代替**直接更新：

```sh
repo="$(chezmoi source-path)"
git -C "$repo" status -sb
git -C "$repo" fetch origin
git -C "$repo" log --oneline HEAD..origin/main
chezmoi update --apply=false
# 若提示配置模板已变化，先运行 chezmoi init；想重新选择则加 --prompt
chezmoi diff
chezmoi apply
chezmoi status
```

已有提交是否同步：`git -C "$repo" rev-list --left-right --count HEAD...origin/main`。获取最新远端信息后，左数是本地独有提交数，右数是远端独有提交数；`0 0` 不包含尚未提交的修改。

## 软件、插件与配置分别更新

| 对象 | 安装或修复 | 更新与生效 |
|---|---|---|
| chezmoi / Vim / tmux / Starship | 系统包管理器或 [README 安装命令](../README.md) | 用原安装方式更新；Vim 重开，tmux 配置用前缀 `R` 重载，Starship 改主题后下一个提示符生效 |
| Zsh 自动建议与语法高亮 | `~/.config/zsh/bootstrap-zsh.sh` | `~/.config/zsh/bootstrap-zsh.sh --update`，然后 `exec zsh -l` |
| TPM / tmux 插件 | `~/.local/bin/bootstrap-tmux` | 脚本加 `--update` 更新 TPM；前缀 `U` 更新插件，`I` 安装缺少的插件 |
| Neovim 插件 | 首次打开自动安装；`:Lazy install` 补缺 | `:Lazy update` 升级；`:Lazy restore` 按锁文件还原，重开 Neovim |
| Neovim 语言工具 | `:Mason` 或 `:MasonInstall lua-language-server stylua` | `:Mason` 查看可更新项，`:TSUpdate` 更新 Treesitter 解析器 |

Neovim 需要 0.11+；Debian/Ubuntu 系统包较旧时先查 `nvim --version`。项目搜索依赖 `ripgrep`，原生扩展编译需要 `make` 和 C 编译器。已有 Homebrew 的机器可以用 `brew install neovim ripgrep fd`。更新后想共享插件版本，执行 `chezmoi re-add ~/.config/nvim/lazy-lock.json`，再提交 `dot_config/nvim/lazy-lock.json`。直接从其他机器更新了锁文件后，在 Neovim 中执行 `:Lazy restore`。

## 回退与常见问题

- **刚改错了家目录文件**：先看 `chezmoi diff ~/.vimrc`；确认本机修改可以丢弃，再 `chezmoi apply ~/.vimrc`。若改坏的是仓库源码，先恢复源码。
- **恢复某次提交中的单个文件**：`repo="$(chezmoi source-path)"`，运行 `git -C "$repo" log --oneline -- dot_vimrc` 找到正确版本。确认不需要当前未提交的文件内容后，执行 `git -C "$repo" restore --source=提交号 -- dot_vimrc`，检查 `chezmoi diff ~/.vimrc` 再部署。
- **想停用配置**：从本机 `custom` 多选取消。已有文件、插件与应用会留下；例如停用 Zsh 后，原 `~/.zshenv` 仍可能设置 `ZDOTDIR`。`chezmoi forget` 会改动共享源码，不适合仅停用一台机器。
- **配置没生效**：`chezmoi managed` 查范围，`chezmoi source-path ~/.vimrc` 查实际源文件，再检查本机覆盖。新 Shell 中查 `echo "$ZDOTDIR"` 和 `dotfiles-check`。插件目录丢失时手动执行上表安装脚本。
- **SSH 里提示 unknown terminal**：在目标机检查 `infocmp "$TERM"`。用 `tmux-256color` 时 Debian/Ubuntu 可安装 `ncurses-term`；不便安装时可在启动 tmux 的机器上用 `~/.tmux.local.conf` 设置 `set -g default-terminal 'screen-256color'` 并新建窗格。
- **本机差异不清楚**：`chezmoi diff` 可能包含私人内容，分享前只截取相关键位或错误。`chezmoi doctor` 可检查安装环境。
