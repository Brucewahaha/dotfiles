# Vim 操作手册

[安装与组件选择](../README.md) · [日常维护](maintenance.md) · [tmux](tmux.md) · [Neovim](neovim.md)

## 只部署 Vim

Debian / Ubuntu 示例，其他系统的包名见 README。前两行用于新机器；已经初始化过的机器直接从 `chezmoi init --prompt` 重新选择即可。

```sh
sudo apt update && sudo apt install vim git
chezmoi init --prompt Brucewahaha/dotfiles
# Profile: custom → Desktop: core → Components: 只勾选 vim
chezmoi diff
chezmoi apply
```

未安装 chezmoi 时先看 [README](../README.md)。菜单中 `j/k` 或方向键移动，空格勾选，Enter 确认。已有机器要保留其他组件时不要取消它们。建议使用完整 Vim 8.2+；`vim-tiny` 缺少部分功能。

## Vim 轻量编辑

适合改配置、查日志和写小脚本。只需要 [`.vimrc`](../dot_vimrc)，使用 Vim 自带的语法、文件类型规则和 netrw。开发项目、LSP 或多光标编辑用 [Neovim](neovim.md)。

```sh
vim ~/.config/zsh/local.zsh    # 打开或新建文件
vim +42 script.sh             # 从第 42 行开始
vim -R app.log                # 以只读选项打开
vim -d old.conf new.conf      # 对比两个文件；[c / ]c 跳转差异
vim -O a.txt b.txt            # 并排打开
```

首次操作：按 `i` 输入 → `jj` 或 `Esc` 回普通模式 → 输入 `:wq` 并回车。下面除特别说明外均为普通模式，`Space` 是空格键。

| 操作 | 按键或命令 |
|---|---|
| 保存、退出、保存退出、放弃修改退出 | `:w`、`:q`、`:wq`、`:q!` |
| 插入、行末追加、下一行新建 | `i`、`A`、`o` |
| 行首非空字符、行尾、文件首尾 | `^`、`$`、`gg` / `G` |
| 到指定行、回到上个跳转位置 | `42G`、`Ctrl+O` |
| 选字符 / 选整行 / 全选 | `v` / `V` / `Space a` |
| 可视模式连续退缩进 / 加缩进 | `<` / `>`，操作后保留选区 |
| 复制行、删除行、粘贴、撤销、重做 | `yy`、`dd`、`p`、`u`、`Ctrl+R` |
| 查找、下一个、上一个、清除高亮 | `/关键词`、`n`、`N`、`Ctrl+N`；搜索有大写时区分大小写 |
| 全文逐项确认替换 | `:%s/旧词/新词/gc`；`y` 替换、`n` 跳过、`q` 停止 |
| 浏览当前文件所在目录 | `Space e`，netrw 中 Enter 打开，`-` 上级，`Ctrl+O` 跳回 |
| 查看 Buffer、上一份 / 下一份 | `:ls`、`[b` / `]b`；未保存时先 `:w` |
| 向右 / 下分屏、切换焦点、关闭分屏 | `Ctrl+W v` / `Ctrl+W s`、`Ctrl+W h/j/k/l`、`Ctrl+W q` |
| 插入模式：行首 / 尾、左 / 右 | `Ctrl+A/E`、`Ctrl+B/F`；tmux 内发送 `Ctrl+B` 需按两次 |
| 插入模式：退一级缩进、关键词补全 | `Shift+Tab`、`Ctrl+N/P` |

普通文件会借助 `~/.viminfo` 恢复上次光标位置。默认 4 格空格，文件类型规则可以覆盖它，例如 Makefile 的命令行仍使用 Tab。用 `:set ft? et? sw? ts?` 查看当前值。

### 本机调整与排错

只在本机修改时编辑 `~/.vimrc.local`，例如：

```vim
set norelativenumber
set mouse=
```

重开 Vim 或运行 `:source ~/.vimrc`。用 `:verbose set relativenumber?` 或 `:verbose nmap <Space>e` 查看是谁最后修改了设置。

`yy` / `p` 始终可以使用 Vim 寄存器。`:echo has('clipboard')` 返回 `1` 时，可用 `"+y` / `"+p` 操作系统剪贴板。没有该能力时，优先用 [tmux 复制模式](tmux.md#从历史输出复制)或终端自带复制。新版 Vim 的 OSC 52 还需要终端链路支持，不能假定能读取本机剪贴板。
