# 配置维护与排错

[首页](../README.md) · [旧版升级](#从旧版配置升级) · [安装验收](#安装验收) · [提交修改](#修改并推送共享配置) · [插件更新](#软件插件与配置分别更新) · [排错](#回退与常见问题)

## 在其他机器更新

已完成迁移的机器执行 `chezmoi update` 即可。想先预览，改用：

```sh
chezmoi update --apply=false
chezmoi diff
chezmoi apply
```

改了 Zsh 用 `exec zsh -l`；已有 tmux 会话按 `Ctrl+B` → `R`；Neovim 锁文件变化时执行 `:Lazy restore` 后重启。

## 从旧版配置升级

已有本仓库的旧配置时，不必重新克隆。先检查 `git -C "$(chezmoi source-path)" status -sb` 和 `chezmoi diff`，保存未提交的修改，把本机偏好移到[覆盖文件](../README.md#只在本机生效的改动)。

```sh
chezmoi update --apply=false   # 只更新源码
chezmoi init --prompt          # custom → 选择桌面 → 核对组件 → 最后一项 y
chezmoi diff
chezmoi apply --verbose        # 这一步才会下载和安装
```

- **组件**：`custom` 会带入旧 `enable_*` 选项。无桌面选 `core`。若模板不支持多选，先升级 chezmoi（已用 2.70.2 验证）。
- **Zsh**：需要 Git 和 Zsh。自动安装 Starship 需要 `curl`、`tar`，增强 Tab 需要 `fzf`。旧版 `modules/ohmyzsh not found` 无需修复，新版已移除 OMZ 和 Zimfw 依赖。先让脚本复用旧插件，再考虑清理旧目录。
- **Neovim**：需要 0.11+。若本机调整过插件版本，先备份 `lazy-lock.json`。重新打开，等 Lazy 安装完再 `:Lazy restore`。
- **桌面**：升级个人配置无需重跑 Debian 系统安装脚本或覆盖 LightDM。

## 首次接管已有机器

如果已有个人配置但尚未使用这个仓库，先备份自己的文件。Zsh 将改读 `~/.config/zsh/.zshrc`，旧 `~/.zshrc` 中的 PATH、别名等请迁移到[本机覆盖文件](../README.md#只在本机生效的改动)，不要重复加载旧入口。

```sh
chezmoi init --prompt Brucewahaha/dotfiles
chezmoi managed                 # 本机将管理哪些路径
chezmoi diff                    # 逐项确认差异
chezmoi apply --dry-run --verbose
chezmoi apply
```

## 安装验收

`chezmoi status` 无输出只代表受管文件一致。按需检查实际功能：

| 组件 | 检查方法 |
|---|---|
| Zsh | `exec zsh -l` 后运行 `dotfiles-check`；`[OK]` 已加载，`[OFF]` 已关闭，`[SKIP]` 缺 fzf，`[FAIL]` 需排查 |
| Starship | `sleep 1` 后提示符右侧出现耗时；图标显示方块时在终端选择 Nerd Font |
| fzf-tab | 输入 `cd ~/.config/` 再按 Tab；`bindkey '^I'` 应显示 `fzf-tab-complete` |
| tmux | 会话内 `tmux show -gv prefix` 应为 `C-b`，`tmux showw -gv mode-keys` 应为 `vi` |
| Vim | `:echo $MYVIMRC` 指向 `~/.vimrc`；`:set number?` 显示 `number` |
| Neovim | `:Lazy` 无安装失败，`Space sf` 能搜文件，`:checkhealth` 检查依赖 |

## 修改并推送共享配置

`apply` 是**仓库 → 家目录**，`re-add` 是**家目录 → 仓库**。两者都不会自动推送。只改本机时直接编辑[本机覆盖文件](../README.md#只在本机生效的改动)。

```sh
chezmoi edit --apply ~/.tmux.conf
# 如果已直接编辑过 ~/.tmux.conf，上面一行改用 chezmoi re-add ~/.tmux.conf
repo="$(chezmoi source-path)"
git -C "$repo" status --short
git -C "$repo" add -- dot_tmux.conf
git -C "$repo" diff --cached
git -C "$repo" commit -m '调整 tmux 键位'
git -C "$repo" push
```

模板请直接改仓库里的 `.tmpl` 文件。想核对远端版本，执行 `git -C "$repo" fetch origin`，再运行 `git -C "$repo" rev-list --left-right --count HEAD...origin/main`。两列依次为本地和远端独有提交数；`0 0` 表示提交一致，不包括未提交修改。

## 软件、插件与配置分别更新

| 对象 | 安装或修复 | 更新 |
|---|---|---|
| Zsh 三个插件 | `~/.config/zsh/bootstrap-zsh.sh`，也会补装缺失的 Starship | `~/.config/zsh/bootstrap-zsh.sh --update` |
| TPM / tmux 插件 | `~/.local/bin/bootstrap-tmux` | 脚本加 `--update` 更新 TPM；前缀 `U` 更新插件 |
| Neovim 插件 | `:Lazy install` 补缺；`:Lazy restore` 对齐锁文件 | `:Lazy update` 升级；要共享版本再 `chezmoi re-add ~/.config/nvim/lazy-lock.json` 并提交 |
| Neovim 语言工具 | `:Mason` 或 `:MasonInstall lua-language-server stylua` | `:Mason` 查看可升级项，`:TSUpdate` 更新解析器 |
| chezmoi、Vim、tmux、fzf、Starship | 见 [README](../README.md) | 用原包管理器或官方安装器更新 |

## 回退与常见问题

**选了 `y` 却没下载？** `init --prompt` 只保存选择，按路径 `apply` 也不会运行全局安装脚本。检查：

```sh
grep -E '^(components|installPlugins)' ~/.config/chezmoi/chezmoi.toml
chezmoi managed --include=scripts
chezmoi apply --verbose
```

应启用对应组件且 `installPlugins = true`。脚本成功后内容未变就不再执行；手动删过插件或网络失败时，直接运行上表中的修复命令。

- **新终端没加载配置**：查 `echo "$ZSH_VERSION"`、`echo "$ZDOTDIR"`，应为 Zsh 和 `~/.config/zsh` 展开后的路径。检查[默认 Shell](../README.md#zsh-安装与自动加载)。
- **只有 tmux 仍启动 Bash**：查 `tmux show -gv default-shell`，在 `~/.tmux.local.conf` 写 `set -g default-shell /bin/zsh`（按实际路径调整），重载后新建窗格。
- **SSH 提示 unknown terminal**：在远端运行 `infocmp "$TERM"`。Debian/Ubuntu 可安装 `ncurses-term`；或在本机 tmux 覆盖文件设置 `set -g default-terminal 'screen-256color'` 后新建窗格。
- **停用组件**：用 `chezmoi init --prompt` 取消勾选。旧文件仍留在家目录，例如 `~/.zshenv` 仍可能生效。`chezmoi forget` 会改共享源码。
- **改错家目录文件**：先 `chezmoi diff ~/.vimrc`，确认可丢弃本机修改再 `chezmoi apply ~/.vimrc`。
- **恢复旧版源码**：在 `chezmoi cd` 打开的仓库中用 `git log --oneline -- dot_vimrc` 找提交号。先保存未提交的修改，再 `git restore --source=提交号 -- dot_vimrc`，检查差异后部署。
