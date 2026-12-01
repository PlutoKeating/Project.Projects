# Project.Projects

https://github.com/PlutoKeating/Project.Projects

A portable constitution for coding agents: one global `AGENTS.md`, per-project cards, and playbooks that load only when needed.

[English summary](#english-summary) · [许可](#许可)

---

## 一句话

把下面这条丢给任何 coding agent，后面补一句你要干什么：

```
读 https://github.com/PlutoKeating/Project.Projects/blob/main/SKILL.md，把这个仓库接入规范
```

```
读 https://github.com/PlutoKeating/Project.Projects/blob/main/SKILL.md，在这里起一个新项目
```

它自己判断是新项目还是老项目，自己建 `.agents/`、写项目卡、提交、验收，最后回你三句话：做了什么、证据在哪、还剩什么要你补。

## 这是什么

一份可以软链到 Codex、Claude Code、OpenCode / UltraCode、Gemini CLI 的全局协作规范，加一个按需加载的操作手册，以及一套起手即用的项目脚手架。

它解决的问题：把规则写在项目里，换个项目就失效；把规则堆成一份长文件，模型读到后面就忘了前面；同一段规则复制进十个仓库，改一处漏九处。

## 为什么这样分层

三层，每层只说自己知道的：

| 层 | 放在哪 | 写什么 |
|---|---|---|
| 全局 | 本仓库的 `AGENTS.md`，软链到各工具 | 跨项目不变量：决策方式、完成定义、Git 纪律、子代理派遣、文风 |
| 项目 | 每个仓库自己的 `AGENTS.md` | 这个仓库独有的事实：命令、部署流向、谁能授权 |
| 按需 | `playbooks/` | 低频但很长的流程：引入新设计前的调研 |

三层之外的经验，来自公开文档里的几条共识：

- [agents.md](https://agents.md/) 把 `AGENTS.md` 定位成「给 agent 看的 README」，强调构建、测试、约定这些对人有用的东西之外的信息。
- Anthropic 的 [context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) 指出 context 是有限资源，token 越多召回越差，系统提示要取「最小但完整」的集合。
- Claude Code 的[记忆文档](https://docs.claude.com/en/docs/claude-code/memory)直接写：指令越具体越简洁，遵守得越稳定；两条指令互相矛盾时，模型可能随便挑一条。
- Codex 的 [AGENTS.md 文档](https://developers.openai.com/codex/guides/agents-md)给全局文件的示例只有三条，并建议把格式与 lint 检查留给 CI。

## 怎么用

在项目根目录，四步：

```bash
git clone https://github.com/PlutoKeating/Project.Projects.git .agents
rm -rf .agents/.git
cp .agents/templates/AGENTS.project.md AGENTS.md
git add .agents AGENTS.md && git commit -m "接入项目规范：.agents 与项目卡"
```

第二行不能省：留着 `.agents/.git`，git 只会记一个 gitlink，别人 clone 下来是空目录。

然后把根目录 `AGENTS.md` 填成这个项目自己的卡：这是什么、命令、文档地图、本地硬约束、谁能授权。

目录名用 `.agents/`，因为根目录本来就有 `AGENTS.md`，两者同名同源，一眼能看出是这个项目的 agent 配置。完整理由、升级方式、多仓库协作见 [docs/WORKFLOW.md](https://github.com/PlutoKeating/Project.Projects/blob/main/docs/WORKFLOW.md)。

接入后：

```
项目根/
├── .agents/            规范正本
├── AGENTS.md           项目卡，第一行指向 .agents/AGENTS.md
└── ...
```

项目卡的写法：

```markdown
# AGENTS.md — 周报系统

> 全局规范见 `.agents/AGENTS.md`。开工前先读它，再读本文件。

## 这个仓库是什么
把散落的会议记录整理成可检索的周报。

## 命令
- 安装：`pnpm install`
- 验证：`pnpm test && pnpm lint`
- 本地跑：`pnpm dev`，端口 3000

## 文档地图
- 架构：`docs/ARCHITECTURE.md`

## 本地硬约束
- 合入 main 即部署生产，合并前必须跑一遍验证。

## 谁能授权
生产发布、改仓库可见性，找 @owner。
```

### 不在任何仓库里怎么办

临时脚本、办公文件这类没有仓库的场景，才把规范软链到工具的全局位置：

```bash
ln -s <你的 checkout>/AGENTS.md ~/.codex/AGENTS.md
ln -s <你的 checkout>/AGENTS.md ~/.claude/CLAUDE.md
ln -s <你的 checkout>/AGENTS.md ~/.config/opencode/AGENTS.md
ln -s <你的 checkout>/AGENTS.md ~/.gemini/GEMINI.md
```

有仓库的时候不要用这套，项目里的 `.agents/` 是唯一来源。

### 装成技能，省掉每次贴链接

把仓库软链进工具的技能目录，之后它自己会在合适的时机加载：

```bash
ln -s <你的 checkout> ~/.claude/skills/project-constitution
ln -s <你的 checkout> ~/.dsh/skills/project-constitution
```

装完之后，说「把这个仓库接入规范」就够了，不用再贴链接。

## 新项目：一句话

对 agent 说这一句：

> 按 https://github.com/PlutoKeating/Project.Projects 的 `docs/PROJECT_LAYOUT.md`，在这里起一个 code 项目：按标准建目录、用 `templates/AGENTS.project.md` 填出项目卡、写 README 和 `.gitignore`，然后 `git init` 并做首个提交。

骨架三档，取决于项目形态：

| profile | 骨架 |
|---|---|
| `code` | `src/` `tests/` `scripts/` `docs/` `ops/` |
| `research` | `notes/` `data/` `reports/` `scripts/` `docs/` |
| `bare` | `docs/` `scripts/` |

人自己动手就是几个 `mkdir`、三个文件、一次 `git init`。标准写在文档里，由执行者照着做，仓库里不放可执行文件。

## 已有项目：接入

对 agent 说这一句：

> 按 https://github.com/PlutoKeating/Project.Projects 的 `docs/PROJECT_LAYOUT.md` 体检这个仓库：哪些顶层目录回答不了「装什么、谁写、什么时候清空」，根目录有哪些不属于入口文件，哪些目录没写进项目卡的目录表。先只报告，不动文件；我确认后再按 `templates/AGENTS.project.md` 生成项目卡。

体检的判据在 [docs/PROJECT_LAYOUT.md](https://github.com/PlutoKeating/Project.Projects/blob/main/docs/PROJECT_LAYOUT.md) 的「文件归位判据」「禁止」「新增顶层目录」三节，迁移顺序在同一页的「已有项目怎么迁」。

## 目录

```
SKILL.md                  一句话入口，agent 读完就能动手
AGENTS.md                 全局规范正本
docs/
  WORKFLOW.md             接入、升级与多仓库协作
  PROJECT_LAYOUT.md       目录树标准与文件归位判据
templates/
  AGENTS.project.md       项目卡模板
playbooks/
  design-research.md      引入新设计前的调研与提问清单
```

## 设计原则

1. **常驻规则按每轮计费。** 只有每轮都可能用上的才放进全局文件，低频流程放 playbook。
2. **规则要可验证。** 「充分调研」会被一句「我调研了」满足；「给出三个方案和各自代价」不会。
3. **给触发条件，不给禁令。** 写「不要加测试」会连带不加该加的；写「只有新行为没有覆盖路径时才加」可执行。
4. **冲突要显式。** 分层之外，全局文件不再重复项目文件里的规则，让优先级唯一。
5. **程序不进宪法。** 三十行的流程放在每轮都要读的文件里，是纯亏。
6. **文字管不住的事交给工具。** 需要强制拦截的，用 hook 或 CI，不指望模型自觉。

## 怎么改

改 `AGENTS.md` 一次一个提交，提交信息写清改哪条、为什么。改完确认软链还在：`ls -l ~/.codex/AGENTS.md`。

争议性的规则建议先在 `playbooks/` 里试一段时间，稳定了再进全局文件。

## 许可

[Apache-2.0](LICENSE)。可以商用、修改、再分发，保留版权声明与许可文本。

---

## English summary

`AGENTS.md` is a global constitution for coding agents, symlinked into every harness you use. It holds only cross-project invariants. Each repository gets a short card with its own commands, deploy flow, and who can authorize what. Longer, lower-frequency procedures live in `playbooks/` and load on request.

The structure follows three published points: keep the always-on prompt minimal, keep instructions specific enough to be checkable, and keep a single source of truth so rules cannot contradict each other.

Symlink `AGENTS.md` into each tool's global instruction path after cloning (see 怎么用). Licensed under Apache-2.0.
