# tmux 操作手册

[首页](../README.md) · [维护与迁移](maintenance.md) · [Neovim](neovim.md) · [Vim](vim.md)

**速查**：`Ctrl+B` 松开再按 `v` 左右分屏、`-` 上下分屏、`h/j/k/l` 切换、`z` 放大、`d` 离开。忘记按键时用 `Ctrl+B` → `?`。

[首次使用](#首次使用) · [会话与分屏](#会话与分屏) · [复制和搜索](#从历史输出复制) · [插件与本机设置](#插件与本机设置) · [常见问题](#常见问题)

## 首次使用

建议 tmux 3.2+。安装命令见 [README](../README.md)，例如 Debian/Ubuntu 用 `sudo apt install git tmux`。`server`、`desktop`、`sway`、`niri` 均含 tmux 配置；`custom` 中可单独勾选 `tmux`。已有旧配置先看[升级步骤](maintenance.md#从旧版配置升级)。

```sh
tmux -V
chezmoi apply ~/.tmux.conf ~/.local/bin/bootstrap-tmux   # 已初始化且启用了 tmux
~/.local/bin/bootstrap-tmux                             # 可选；未自动安装插件时执行
tmux new -As work
```

想同时看手册和工作区？在 tmux 中按前缀再按 `v`，在新窗格运行 `less "$(chezmoi source-path)/docs/tmux.md"`。用 `/` 搜索，`q` 退出阅读。

## 会话与分屏

**会话**保存一组窗口；每个**窗口**可分成多个**窗格**，各自运行一个 Shell 或程序。SSH 断开后，只要远端 tmux 服务仍在运行，就可以重新连接。重启机器后不会恢复进程。

```sh
tmux new -As work       # 没有 work 则创建；已有则接入。在 tmux 外执行
tmux ls                 # 查看会话
tmux attach -t work     # 重新连接
```

前缀是 **Ctrl+B**：先同时按下并松开，再按后续键。比如 `前缀 v` 是 `Ctrl+B` → `v`。窗口、窗格从 1 编号，关闭窗口后自动重新编号。

| 前缀后按 | 操作 |
|---|---|
| `d` / `s` / `$` | 离开并保持运行 / 选择会话 / 重命名会话 |
| `c` / `,` | 在当前目录新建窗口 / 重命名窗口 |
| `n` / `p` / `b` / 数字 | 下一窗口 / 上一窗口 / 最近两个窗口切换 / 按编号选择 |
| `v` 或 `%` | 左右分屏，沿用当前目录 |
| `-` 或 `"` | 上下分屏，沿用当前目录 |
| `h j k l` 或方向键 | 焦点向左、下、上、右；原 `l` 的上次窗口功能改用 `b` |
| `H J K L` | 沿对应方向调整 5 格；短时间内可连续按，不必重复前缀 |
| `z` / `Space` / `q` | 放大或还原窗格 / 循环布局 / 显示窗格编号后按数字跳转 |
| `x` / `&` | 确认后关闭窗格 / 窗口，里面的程序也会受影响 |
| `[` / `]` / `=` | 进入复制模式 / 粘贴最近一次复制 / 选择历史缓冲区 |
| `R` / `?` / `:` | 重新加载配置 / 查看全部绑定 / 输入 tmux 命令 |
| `Ctrl+B` | 向窗格内的程序发送一次 Ctrl+B |

**实用流程**：进入项目目录 → `tmux new -As work` → `vim app.conf` → `前缀 v` → 在右边查看日志 → `前缀 h` 回左边修改 → `前缀 z` 放大和还原 → `前缀 d` 离开。下次用 `tmux attach -t work` 继续。

### 从历史输出复制

1. `前缀 [` 进入 Vi 复制模式，`h/j/k/l` 移动，`g/G` 到开头或末尾，`?错误词` 向上搜索，`n` 继续。
2. `v` 开始选择，移动到终点，`y` 复制并退出；取消用 `q`。
3. 到目标窗格按 `前缀 ]` 粘贴。也可以用 `tmux show-buffer` 查看最近复制内容。

每个新窗格保留最多 50,000 行历史。复制缓冲区属于 tmux 服务，不保证同步到桌面剪贴板。若有 `wl-copy`，在对应 Wayland 桌面上可执行 `tmux save-buffer - | wl-copy`；macOS 用 `tmux save-buffer - | pbcopy`。SSH 远端程序访问的是远端环境。

### 多项目与日志

在外部 Shell 用 `tmux new -As 项目名` 分别进入不同项目；在 tmux 里面用 `前缀 s` 选会话，避免嵌套。外部 Shell 也可创建后台会话、确认窗格编号、导出最近的日志：

```sh
tmux new-session -d -s build -c "$PWD"       # 首次创建，使用当前目录
tmux list-panes -a -F '#S:#I.#P #{pane_current_path}'
tmux capture-pane -p -S -200 -t build:1.1 > build.log
tmux attach -t build
```

目标格式是 `会话:窗口.窗格`。`capture-pane` 导出当前屏幕和最多 200 行回滚内容，不会持续追踪新输出。

### 插件与本机设置

基础操作无需 TPM。启用插件后，TPM 管理 tmux-sensible 和 Catppuccin Mocha；相关声明见 [`.tmux.conf`](../dot_tmux.conf)。

```sh
~/.local/bin/bootstrap-tmux           # 安装 TPM 和缺少的插件
~/.local/bin/bootstrap-tmux --update  # 同时更新 TPM 本身
tmux source-file ~/.tmux.conf          # 已有会话时重载；否则下次启动自动读取
```

TPM 加载后，`前缀 I` 安装缺失插件，`前缀 U` 选择更新插件。若使用原始 Git 仓库目录，源码中的 `executable_bootstrap-tmux` 要经 chezmoi 部署后才是上面的可执行命令。

本机调整写入 `~/.tmux.local.conf`，在公共设置之后、TPM 之前加载。例如慢速 SSH 连接出现方向键乱码或 Alt 组合键失效时，可以增加等待时间：

```tmux
set -s escape-time 100
set -g history-limit 10000
```

已有会话用 `前缀 R` 重载；历史容量和默认终端等选项主要影响新窗格。排错时在 tmux 内检查：

```sh
tmux show -gv prefix           # C-b
tmux showw -gv mode-keys       # vi
tmux list-keys -T prefix v     # 查看实际分屏动作
tmux show-messages             # 最近的配置错误等消息
```

## 常见问题

- **关窗口还是离开？** `前缀 d` 保留程序；`exit` 退出当前 Shell，最后一个窗格退出时会话通常也结束。
- **按键被哪层处理？** Kitty 的 `Ctrl+Shift+…` 在外层生效；tmux 操作先按 `Ctrl+B`；Neovim 操作用空格 Leader。要让编辑器收到 `Ctrl+B`，连续按两次 `Ctrl+B`。
- **想临时交换窗格？** `前缀 {` / `前缀 }` 把当前窗格和前一个 / 后一个交换；`前缀 !` 将当前窗格拆为独立窗口。
- **改了配置没反应？** 先 `chezmoi diff ~/.tmux.conf`，再部署和重载。旧前缀无法使用时在窗格内执行 `tmux source-file ~/.tmux.conf`。无需 `kill-server`，它会结束所有会话。
