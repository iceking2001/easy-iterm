# easy-iterm

一份为 macOS + Zsh 用户整理的终端增强工具手册，涵盖常用现代 CLI 工具的安装、配置与日常用法。

## 安装（一键）

```bash
brew install fzf fd ripgrep bat git-delta lsd ncdu duf starship fnm curlie tree chafa
```

---

## 工具一览

| 工具 | 替代 | 简介 |
|------|------|------|
| [fd](#fd) | `find` | 更快的文件查找（fzf 依赖） |
| [ripgrep](#ripgrep-rg) | `grep` | 更快的代码全文搜索（fzf 依赖） |
| [bat](#bat) | `cat` | 语法高亮文件查看器（fzf 预览依赖） |
| [fzf](#fzf) | — | 模糊搜索核心引擎 |
| [lsd](#lsd) | `ls` | 彩色目录列表 |
| [duf](#duf) | `df` | 磁盘挂载点总览 |
| [ncdu](#ncdu) | `du` | 交互式磁盘用量分析 |
| [git-delta](#git-delta) | — | git diff 增强渲染 |
| [starship](#starship) | — | 跨 Shell 提示符 |
| [fnm](#fnm) | `nvm` | Node.js 版本管理 |
| [curlie](#curlie) | `curl` | 友好的 HTTP 客户端 |
| [.zshrc.example](#zsh-配置模板) | — | 脱敏版 Zsh/oh-my-zsh 配置模板 |
| [vscode-settings.example.json](#vs-code-用户设置模板) | — | 脱敏版 VS Code 用户设置模板 |

---

## Zsh 配置模板

`.zshrc.example` 保留可迁移的 oh-my-zsh、Starship、fnm 配置和通用别名；个人路径、内部主机/隧道信息及凭证不纳入版本控制。

首次配置可复制为 `~/.zshrc`；已有配置时请按需对照合并，不要直接覆盖。模板会在文件存在时加载 `~/.zshrc.local`，将本机私有设置和凭证放在那里：

```bash
touch ~/.zshrc.local
chmod 600 ~/.zshrc.local
```

启用模板前，确保已安装 oh-my-zsh、Starship、fnm，以及 `plugins` 列出的插件。

---

## VS Code 用户设置模板

`vscode-settings.example.json` 只保留通用个人偏好和编辑器扩展设置；语言与工具项目配置不放入全局模板。

在 VS Code 中运行 **Preferences: Open User Settings (JSON)**，将模板内容按需合并到用户设置。本仓库的 Trunk 排除规则和 Shell formatter 位于 `.vscode/settings.json`；其他项目专用设置应放在相应项目的 `.vscode/settings.json`。

---

## 配置文件安装位置

| 仓库文件 | 安装/生效位置 | 说明 |
|---|---|---|
| `.zshrc.example` | `~/.zshrc` | 初次配置可复制；已有配置请按需合并，不要覆盖。 |
| 本机私有 Zsh 配置 | `~/.zshrc.local` | 本地自行创建，保存凭证和机器专属设置；模板会在文件存在时加载。 |
| `.oh-my-zsh/custom/fzf.zsh` | `~/.oh-my-zsh/custom/fzf.zsh` | Oh My Zsh 自动加载。 |
| `.oh-my-zsh/custom/scripts/fx-preview.sh` | `~/.oh-my-zsh/custom/scripts/fx-preview.sh` | fzf 预览脚本；安装后需设为可执行。 |
| `.oh-my-zsh/custom/completion.zsh` | `~/.oh-my-zsh/custom/completion.zsh` | 可选；全局 Tab 菜单与 ESC 行为配置。 |
| `.oh-my-zsh/custom/ems.zsh` | `~/.oh-my-zsh/custom/ems.zsh` | AWS MFA/SSM 辅助函数，含 `ems`/`crem` 分组及 SQL 端口转发。 |
| `.oh-my-zsh/custom/vscode.v5.zsh` | `~/.oh-my-zsh/custom/vscode.v5.zsh` | macOS VS Code 窗口全屏函数。 |
| `vscode-settings.example.json` | macOS: `~/Library/Application Support/Code/User/settings.json`；Linux: `~/.config/Code/User/settings.json`；Windows: `%APPDATA%\Code\User\settings.json` | 按需合并到 VS Code 用户设置；不要直接覆盖现有设置。 |
| `.vscode/settings.json` | 仓库内 `.vscode/settings.json` | 仅对本仓库生效，不需要复制到用户设置。 |
| `.trunk/trunk.yaml`、`.trunk/.gitignore`、`.trunk/configs/*` | 仓库内 `.trunk/` | Trunk 项目配置、忽略规则和 ShellCheck/MarkdownLint 配置；保留原目录结构。 |
| `.omp/agent/config.yml` | `~/.omp/agent/config.yml` | OMP 用户级模型角色配置；复制前备份现有文件，勿覆盖本机改动。 |
| `.omp/agent/models.yml` | `~/.omp/agent/models.yml` | OMP 用户级 provider/model 定义；复制前备份现有文件，并先替换示例 endpoint。真实 API key 不入库。 |
| `.omp/mcp.json` | 仓库内 `.omp/mcp.json` | 本仓库启用 `mcp-atlassian`、`ms365`；请在启动 OMP 的环境中设置文件引用的变量，勿提交真实凭证。 |

仓库中的 Zsh 脚本安装示例见 [fzf 安装说明](#fzf)；VS Code 用户设置通过命令面板打开 **Preferences: Open User Settings (JSON)** 后合并。

---

## MCP Token Refresh

### mcp-atlassian

在 [Atlassian API token 管理页](https://id.atlassian.com/manage-profile/security) 创建或更新 API token。`CONFLUENCE_API_TOKEN` 和 `JIRA_API_TOKEN` 使用同一个 token；将新值设置在本机环境变量中，不要提交到仓库。

### ms365

前往 [PDHub](https://pdhub.infosec.trendmicro.com/) 申请访问权限并获取 Tenant ID / Client ID。将所需的 Client Secret 和 ID 设置在本机环境变量中；不要写入或提交真实凭证。

---

## Agent Skills

使用 Vercel Skills CLI 安装常用 Skills。以下命令默认安装到当前项目；要安装到用户级目录，可在每条命令后加 `-g`。

```bash
npx skills add samber/cc-skills-golang
npx skills add imxv/pretty-mermaid-skills
npx skills add obra/superpowers
```

---

## fd

`find` 的现代替代，默认遵循 `.gitignore`、支持隐藏文件。

```bash
brew install fd
```

**常用示例：**

```bash
fd <pattern>                 # 在当前目录递归搜索文件名
fd -e zsh                    # 只搜索 .zsh 文件
fd --hidden --exclude .git   # 包含隐藏文件，排除 .git
fd -t d src                  # 只搜索目录
```

---

## ripgrep (`rg`)

比 `grep` 快数倍的全文搜索工具，自动忽略 `.gitignore`。

```bash
brew install ripgrep
```

**常用示例：**

```bash
rg <pattern>                 # 在当前目录递归搜索
rg -l <pattern>              # 只列出匹配文件名
rg -n --color=always <word>  # 带行号和高亮
rg -t zsh <pattern>          # 只搜索 .zsh 文件
```

---

## bat

`cat` 的替代，带语法高亮、行号与 git 差异标记。

```bash
brew install bat
```

**常用示例：**

```bash
bat <file>                   # 查看文件（自动高亮）
bat -n <file>                # 显示行号
bat --style=plain <file>     # 无装饰，纯内容输出
bat -l json <file>           # 指定语言高亮
```

> `bat` 可作为 `fzf` 的预览命令，仓库脚本 [`.oh-my-zsh/custom/scripts/fx-preview.sh`](.oh-my-zsh/custom/scripts/fx-preview.sh) 已集成。

---

## fzf

模糊搜索引擎，本仓库提供 Zsh 集成配置（`.oh-my-zsh/custom/fzf.zsh`）。

**安装并加载 Zsh 集成：**

```bash
brew install fzf
mkdir -p ~/.oh-my-zsh/custom/scripts
cp .oh-my-zsh/custom/fzf.zsh ~/.oh-my-zsh/custom/fzf.zsh
cp .oh-my-zsh/custom/scripts/fx-preview.sh ~/.oh-my-zsh/custom/scripts/fx-preview.sh
chmod +x ~/.oh-my-zsh/custom/scripts/fx-preview.sh
source ~/.zshrc
```

**快捷键：**

| 快捷键 | 功能 |
|--------|------|
| `Ctrl-T` | 文件选择器，`Enter` 用 vim 打开，`Ctrl-V` 用 VSCode，`Ctrl-O` 在 Finder 中显示 |
| `Alt-C` | 目录跳转，带 `tree` 预览 |
| `Ctrl-R` | 历史命令搜索，`Ctrl-/` 切换预览 |
| `Ctrl-G` | ripgrep 实时全文搜索，跳转到匹配行 |
| `**<Tab>` | 模糊补全触发（`vim **<Tab>`、`cd **<Tab>` 等） |

详见 [`.oh-my-zsh/custom/fzf.zsh`](.oh-my-zsh/custom/fzf.zsh)。

---

## lsd

彩色 `ls` 替代，支持图标与树形视图。已设别名：

```zsh
alias lsd='lsd -l'   # 默认长格式
```

```bash
brew install lsd
```

**常用示例：**

```bash
lsd                  # 长格式列表（别名已默认）
lsd -a               # 含隐藏文件
lsd --tree           # 树形展开
lsd --tree --depth 2 # 限制展开深度
```

---

## duf

`df` 的可读替代，彩色展示所有挂载点的用量。

```bash
brew install duf
```

```bash
duf           # 显示所有挂载点
duf /dev/sda  # 只显示指定设备
```

---

## ncdu

交互式磁盘用量分析，快速定位"谁占了磁盘"。

```bash
brew install ncdu
```

**使用方式：**

```bash
ncdu          # 分析当前目录
ncdu /        # 分析根目录（需要权限）
ncdu ~        # 分析主目录
```

界面内 `d` 删除选中项，`q` 退出。

---

## git-delta

`git diff` / `git log` 的增强渲染，支持语法高亮与行内差异。

```bash
brew install git-delta
```

**常用示例：**

```bash
# 直接 pipe，无需任何配置
git diff | delta
git diff | delta -s          # -s / --side-by-side 并排对比
git show HEAD | delta
git log -p | delta
```

**可选：集成到 ~/.gitconfig（让 git 命令自动使用 delta）**

```ini
[core]
    pager = delta

[interactive]
    diffFilter = delta --color-only

[delta]
    navigate = true
    light = false

[merge]
    conflictstyle = diff3

[diff]
    colorMoved = default
```

---

## starship

跨 Shell 提示符，配置文件位于 `~/.config/starship.toml`（已有定制配置）。

```bash
brew install starship
```

**~/.zshrc 中启用：**

```zsh
eval "$(starship init zsh)"
```

**下载预设主题：**

```bash
# 以 catppuccin-powerline 为例，覆盖写入配置文件
starship preset catppuccin-powerline -o ~/.config/starship.toml
```

**定制项（在 `~/.config/starship.toml` 中修改）：**

```toml
# 切换 Catppuccin 变体：frappe / mocha / macchiato / latte
palette = 'catppuccin_frappe'

# 显示完整路径，不截断到 repo 根目录
[directory]
truncate_to_repo = false
truncation_length = 0
truncation_symbol = ""

# 两行提示符，输入命令始终从新行开始
[line_break]
disabled = false

# 成功提示符改为绿色 $（主题默认为 ❯）
[character]
success_symbol = '[\$](bold fg:green)'
```

详见 [Starship 文档](https://starship.rs/config/) 与 [预设列表](https://starship.rs/presets/)。

---

## fnm

Node.js 版本管理，比 `nvm` 更快（Rust 实现）。

```bash
brew install fnm
```

**~/.zshrc 中启用：**

```zsh
eval "$(fnm env --use-on-cd)"
```

**常用示例：**

```bash
fnm list                 # 列出已安装版本
fnm install 20           # 安装 Node.js 20.x
fnm use 20               # 切换到 Node.js 20
fnm default 20           # 设为默认版本
```

---

## curlie

`curl` 的友好封装，自动格式化 JSON 响应，保留 curl 全部能力。

```bash
brew install curlie
```

**常用示例：**

```bash
curlie https://httpbin.org/get            # GET，自动格式化输出
curlie POST https://api.example.com/data  # POST（类 HTTPie 语法）
curlie -H "Authorization: Bearer <token>" https://api.example.com/me

# 查看等价的原始 curl 命令（调试用）
curlie --curl https://httpbin.org/get
```

> `curlie --curl <args>` 会输出对应的 curl 命令而不执行，方便复制到脚本或 CI。

---

## OMP 模型角色配置

本节记录 `.omp/agent/config.yml` 中 `modelRoles` 与 `task.agentModelOverrides` 的当前取值。价格来自 rdsec endpoint `/model/info`（$/百万 token，输入/输出）。得分为 Artificial Analysis Intelligence Index v5.0.x（取 llmbenchmark.ai 与 llmlearner.com 的数值，给出区间）。“选择理由”为推断，非原始决策依据。

| 角色 | 模型 · effort | 价格 $/M（输入/输出） | AA 得分 | 角色作用 | 选择理由（推断） |
|---|---|---|---|---|---|
| default | claude-haiku-5-5 · auto | 0.10 / 0.50 | 36.5–37 | 主会话默认模型 | 便宜、响应快，适合日常对话和小任务 |
| task | gpt-6.1-terra · xhigh | 1.00 / 5.00 | 51.0–51.4 | 子任务（subagent）执行主力 | 中高档性价比，能胜任多数编码子任务 |
| plan | gpt-6.1-terra · max | 1.00 / 5.00 | 51.0–51.4 | 规划模式的方案制定 | 与 task 同模型，用 max 增加推理深度；成本较高，需复查 |
| slow | gpt-6.2-sol · max | 2.00 / 10.00 | 57.0–57.3 | 深度推理、复杂问题 | 当前最高综合分的可选模型，用于难题 |
| designer | gpt-6.2-sol · xhigh | 2.00 / 10.00 | 57.0–57.3 | 设计类任务 | 与 slow 同模型，仅 effort 降为 xhigh，成本低于 max |
| advisor | gpt-6-luna · high | 0.10 / 0.50 | 28 | 对当前轮次给出审查提示（advisor 功能） | 便宜；但当前 advisor 未启用，角色暂不生效 |
| vision | gpt-6-luna · high | 0.10 / 0.50 | 28 | 读取图片、生成图片描述 | 便宜且支持图片输入；综合分低，但视觉任务不完全依赖综合分（推断） |
| smol | deepseek-flash-gmi · high | endpoint 返回 0（未知） | 未查到（DeepSeek V4.1 Flash 参考 32.0–32.4） | 轻量快速任务 | 快、便宜（endpoint 价格未给出，需确认） |
| tiny | deepseek-flash-gmi · high | 同上 | 同上 | 会话标题、记忆等小任务 | 同 smol，成本优先 |
| commit | deepseek-flash-gmi · high | 同上 | 同上 | 生成 commit 文案 | 同 smol，成本优先 |
| judge | jev-1.14（rdsec-3rd） | 0.042 / 0 | 未公开 | 分类判断（如自动 thinking、工具拦截判断） | 专用判断模型，延迟和成本低 |
| reviewer（override） | gemini-4-hydrogen · xhigh | 1.50 / 7.50 | 54.1 | 代码审查 subagent | 价格低于 sol，综合分略低于 sol（57.0）；选择理由需用真实 diff 验证 |

注意：gemini-4-hydrogen（54.1）综合分低于 gpt-6.2-sol（57.0）；此前引用的 61 分属于 gemini-4-neon，不适用于 hydrogen。
