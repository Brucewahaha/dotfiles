# Neovim 操作手册

[首页](../README.md) · [维护与迁移](maintenance.md) · [tmux](tmux.md) · [Vim](vim.md)

**速查**：先按 `Esc` 回普通模式。`Space sf` 找文件，`Space sg` 搜项目，`Space Space` 切 Buffer，`Space sk` 查键位。`Space` 是空格；`Space sf` 表示依次按空格、`s`、`f`。按前缀后停顿可看 Which Key。

[安装](#安装与插件) · [常用操作](#日常操作普通模式leader-是空格) · [配置入口](#配置入口) · [编辑与补全](#与-emacs--evil-共用的编辑习惯) · [代码导航](#代码导航与诊断) · [故障排查](#更新与故障排查)

## 安装与插件

需要 **Neovim 0.11+**；在 `custom` 中勾选 `nvim` 即可独立部署 `~/.config/nvim`，不依赖 Vim 组件，也无需另拆仓库。

先装 Git、Neovim、ripgrep 和 C 编译工具，推荐 `fd` 与 Nerd Font。首次启动需要联网下载插件，语言工具按需安装。旧机器见[迁移说明](maintenance.md#从旧版配置升级)。

```sh
nvim --version
rg --version
chezmoi apply ~/.config/nvim     # 已初始化且已启用 nvim
nvim                            # 首次等待 Lazy 安装，结束后重启
```

在 Neovim 中输入 `:Mason` 查看工具。例如 Lua 开发运行 `:MasonInstall lua-language-server stylua`，Python 可用 `:MasonInstall pyright ruff`。安装后重启 Neovim，让配置重新检测命令。终端里用 `nvim -R "$(chezmoi source-path)/docs/neovim.md"` 随时只读查阅这份手册。

```text
chezmoi      管理 Lua 配置和 lazy-lock.json
Lazy         管理 Neovim 插件，首次启动安装；:Lazy sync 重试或同步
Mason        管理 LSP、formatter、linter；:MasonInstall <tool> 按需安装
Treesitter   管理基础 parser；:TSInstall <language> 安装其他语言
```

运行时、缓存和下载内容位于 `~/.local/share/nvim/`、`~/.local/state/nvim/`，不加入仓库。语言运行时需另行安装。排错使用 `:checkhealth`、`:LspInfo`、`:ConformInfo`。

## 日常操作（普通模式，Leader 是空格）

**从打开项目到提交**：进入项目目录执行 `nvim` → `Space sf` 选文件 → `i` 编辑 → `jj` 回普通模式 → `Space f` 按需格式化 → `:w` 保存 → `Space gg` 检查差异。`:q` 关闭当前窗口，`:qa` 退出全部，未保存时按提示处理。

| 快捷键 | 用途 |
|---|---|
| `Space x` | 关闭当前 Buffer，保留分屏。别的窗口仍在显示它时只从本窗口移出；最后一份有改动时先确认是否丢弃。要保存请先 `:w` |
| `Alt+O` / `Space w` | 按提示字母选择窗口；仅一个其他候选时直接跳过去 |
| `` Ctrl+` `` / `Space tf` | 打开或聚焦 1 号终端，再按 Ctrl 加反引号回到编辑区，保留终端面板。终端不传此组合时先按两次 Esc，再按 `Space tf` |
| `Space tt` | 隐藏或重新显示同一个终端 |
| `Space u` | 切换撤销树。`j/k` 选择历史，`?` 查看帮助，`q` 关闭 |
| `Space mn` / `Space mp` | 给当前词或选区的下一处 / 上一处匹配添加光标 |
| `Space ms` / `Space ma` | 跳过匹配 / 给全部匹配添加光标 |
| `Space gg` | 打开 Fugitive 状态面板；`=` 展开差异，`s` 暂存，`u` 取消暂存，`cc` 编辑提交信息，`gq` 关闭 |
| `Space gd` / `Space gl` | 与 Git 暂存区左右对比 / 最近 100 条提交。原 `Space h…` 仍处理单个改动块 |
| `Space sf` / `Space sg` / `Space sw` | 项目文件名 / 正文 / 当前词或选区。正文搜索需要 `rg`（ripgrep） |
| `Space ss` / `Space sp` | LSP 工作区符号 / Telescope 选择器列表（原 `Space ss`） |
| `Space /` / `Space s/` | 当前 Buffer 模糊搜索 / 在已打开文件中 grep |

多点编辑示例：光标放在 `foo` 上，按 `Space ma` → `ciw` → 输入 `bar` → `Esc` 完成替换，再按 `Esc` 回到单光标。只改当前文件中的文本匹配；跨文件语义重命名用 `grn`。

项目搜索从当前文件向上找最近的 `.git`、`.hg`、`pyproject.toml`、`package.json`、`Cargo.toml`、`go.mod` 或 `Makefile`，找不到时用当前工作目录，不改变 `:pwd`。

重新打开普通文件会恢复上次光标位置。文件达到 2 MiB、5 万行或某行超过 2 万字节时，自动使用 `bigfile` 文件类型，减少 Treesitter、LSP、补全、诊断与缩进线开销；只影响当前 Buffer。`:set ft?` 可查看当前类型。

## 文件树、窗口和搜索

| 快捷键 | 操作 |
|---|---|
| `Space e` / `Ctrl+E` / `\` | 显示隐藏 Neo-tree / 切换焦点 / 定位当前文件 |
| 树内 `h` / `l` / `H` | 上级目录 / 打开 / 切换隐藏文件 |
| 树内 `a` / `r` / `d` | 新建 / 重命名 / 删除文件；区别于只关闭 Buffer 的 `Space x` |
| `Ctrl+W v` / `Ctrl+W s` | 右侧 / 下方分屏 |
| `Ctrl+H/J/K/L` | 切换左、下、上、右窗口 |
| `Ctrl+W q` / `Ctrl+W o` | 关当前窗口 / 只保留当前窗口 |
| `[b` / `]b` / `Space Space` | 上一 Buffer / 下一 Buffer / 按名称选择 |
| `Space s.` / `Space sr` / `Space sn` | 最近文件 / 恢复上次搜索 / 搜 Neovim 配置文件 |
| `Space sk` / `Space sh` / `Space sc` | 查快捷键 / 帮助 / 命令 |
| `s` / `S` | Flash 字符跳转 / 按 Treesitter 语法范围选择 |

Telescope 内输入关键词，`Ctrl+N/P` 选候选，Enter 打开，`Ctrl+V` 垂直分屏打开，`Ctrl+X` 水平分屏打开，Esc 回普通模式后再按 Esc 关闭。`Space /` 能查未保存的正文，`Space sg` 搜磁盘文件。

## 配置入口

`init.lua` 只安排加载顺序。`lua/core/options.lua` 管选项，`autocmds.lua` 管自动行为，`keymaps.lua` 管通用键位，`lazy.lua` 加载两个插件目录。`lua/core/plugins/` 按功能拆分（如 `search.lua`、`lsp.lua`、`completion.lua`、`editor.lua`、`windows.lua`、`git.lua`）。`lua/custom/` 放个人编辑习惯、终端和 AI 集成。最后加载本机的 `local.lua`。

## 与 Emacs / Evil 共用的编辑习惯

保留空格 Leader：`Space f` 手动格式化，`Space a` 全选，`Space e` 开关文件树。普通保存不触发 Conform 格式化。滚动上下各留 5 行，Tab 仍显示，行尾空格不加点。

| 场景 | 按键 | 操作 |
|---|---|---|
| 插入 | `Ctrl+A/E`、`Ctrl+B/F`、`Ctrl+P/N` | 行首/行尾、左右、上下；弹出补全时 `Ctrl+P/N` 选上一项/下一项 |
| 插入 | `Ctrl+D`、`Alt+Backspace` | 删除右侧字符、向左删词 |
| 插入 | `Tab`、`Alt+Enter` | 确认补全；无候选时 `Tab` 优先跳到下一模板占位，否则正常缩进 |
| 插入 | `Enter`、`Shift+Tab` | 换行、退一级缩进；`jj` 仍退出插入模式 |
| 普通、插入、可视 | `Alt+↑/↓` | 上下移动当前行或选区，保留缩进 |
| 普通 | `Alt+N/P` 或 `]d` / `[d` | 下一条/上一条诊断 |
| 普通 | `Ctrl+E` | 在 Neo-tree 与编辑窗口间切换焦点 |
| LSP 普通 | `gd`、`gD`、`gr`、`gh`、`Alt+,` | 定义、分屏查看定义、查引用、悬浮文档、跳回 |

普通关键词输入 2 个字符后，补全菜单延迟约 200 ms 显示；`Ctrl+Space` 手动触发。`gr` 也是 `grr`、`grd`、`grn` 等快捷键的前缀，单按 `gr` 会等待约 300 ms。`Ctrl+E` 在插入模式始终到行尾；`Ctrl+D` 退缩进改用 `Shift+Tab`。

## 代码导航与诊断

| 按键 | 用途 |
|---|---|
| `gd` / `gr` / `gri` / `grt` | 定义 / 引用 / 实现 / 类型定义 |
| `gO` / `gW` | 当前文件 / 工作区符号 |
| `grn` / `gra` | 语义重命名 / 代码操作 |
| `Ctrl+O` / `Ctrl+I` | 跳转历史后退 / 前进 |
| `Space sd` / `Space q` | 搜索诊断 / 当前窗口的位置列表 |
| `Space th` | 切换行内提示，需服务器支持 |
| `Ctrl+/` 或 `Ctrl+_` | 普通或可视模式注释 / 取消注释 |
| `]c` / `[c`、`Space hp` | 下一个 / 上一个 Git 修改块、预览差异 |
| `Space hs` / `Space hb` | 暂存修改块 / 查看当前行提交 |

**可选工具**：检测到 Go 时启用 DAP 调试配置，`Space b` 断点，`F5` 启动或继续，`F1/F2/F3` 进入、单步、跳出，`F7` 切换调试界面。需另装 `opencode` 才能用 `Space ot` 开关 OpenCode 终端；`Space oa` 提问，`Space os` 选择操作。

## 更新与故障排查

- 其他机器拉取新配置后运行 `:Lazy restore`，按仓库锁文件还原插件；`:Lazy install` 仅补缺。需要升级到更新版本才用 `:Lazy update`。
- 找不到命令或 LSP 没启动：`:checkhealth`、`:checkhealth vim.lsp`、`:Mason`。格式化未生效：`:ConformInfo`。普通保存默认不执行格式化。
- 大文件缺少高亮时用 `:set ft?` 检查是否触发 `bigfile`。查键位实际来源用 `:verbose nmap <Space>sf` 或 `:verbose imap <Tab>`。
- 本机偏好写入 `~/.config/nvim/local.lua`，如 `vim.opt.scrolloff = 8`。共享设置才修改仓库。升级后如需共享新插件版本：

```sh
chezmoi re-add ~/.config/nvim/lazy-lock.json
```
