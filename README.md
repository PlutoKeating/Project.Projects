# Project.Projects

A portable constitution for coding agents: one global `AGENTS.md`, per-project cards, and playbooks that load only when needed.

[English summary](#english-summary) · [许可](#许可)

---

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

```bash
git clone https://github.com/PlutoKeating/Project.Projects.git ~/Project.Projects
~/Project.Projects/bin/link-harnesses.sh
```

脚本把各工具的全局位置软链到本仓库的 `AGENTS.md`，已存在的普通文件会先备份。

| 工具 | 全局位置 |
|---|---|
| Codex | `~/.codex/AGENTS.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| OpenCode / UltraCode | `~/.config/opencode/AGENTS.md` |
| Gemini CLI | `~/.gemini/GEMINI.md` |

然后给每个项目写它自己的 `AGENTS.md`，只写这个项目独有的东西。示例：

```markdown
# AGENTS.md

## 这个仓库是什么
把散落的会议记录整理成可检索的周报。

## 命令
- 安装：`pnpm install`
- 验证：`pnpm test && pnpm lint`
- 本地跑：`pnpm dev`，端口 3000

## 文档地图
- 架构：`docs/ARCHITECTURE.md`
- 接口：`docs/API.md`

## 本地硬约束
- 合入 main 即部署生产，合并前必须跑一遍验证。
- 数据库迁移要手工执行，构建不会跑。

## 谁能授权
生产发布、改仓库可见性，找 @owner。
```

## 新项目：一句话起手

```bash
~/Project.Projects/bin/new-project.sh ~/Project.Foo                    # 代码项目
~/Project.Projects/bin/new-project.sh ./周报 --profile research        # 调研、论文、课程
~/Project.Projects/bin/new-project.sh ./方案 --profile bare            # 只有文档
```

建出来的是：目录骨架、填好名字的项目卡、README、`.gitignore`、首个提交。三个 profile 只决定起手建哪些目录：

| profile | 骨架 |
|---|---|
| `code` | `src/` `tests/` `scripts/` `docs/` `ops/` |
| `research` | `notes/` `data/` `reports/` `scripts/` `docs/` |
| `bare` | `docs/` `scripts/` |

给 agent 的一句话：

> 按 Project.Projects 的规范开一个新项目：`~/Project.Projects/bin/new-project.sh ~/Project.Foo --profile code`，然后补齐 AGENTS.md 里的命令和 README 的那句话。

## 已有项目：接入与体检

```bash
cd ~/some-repo
~/Project.Projects/bin/adopt-project.sh --report    # 只报不改
~/Project.Projects/bin/adopt-project.sh             # 生成项目卡
```

脚本识别技术栈，把检测到的安装、验证、运行命令填进项目卡，同时报出三类布局问题：回答不了「装什么、谁写、何时清空」的桶目录、根目录下的散文件、没写进目录表的顶层目录。

它只读现有文件，不移动、不删除任何东西。改造由你决定，一次移动一类，一次提交。

## 目录规范

顶层每个目录都要能回答三个问题：装什么、谁往里写、什么时候清空。完整判据、文件归位表、禁止清单、迁移步骤见 [docs/PROJECT_LAYOUT.md](docs/PROJECT_LAYOUT.md)。

## 目录

```
AGENTS.md                 全局规范正本
docs/
  PROJECT_LAYOUT.md       目录树标准与文件归位判据
templates/
  AGENTS.project.md       项目卡模板
playbooks/
  design-research.md      引入新设计前的调研与提问清单
bin/
  link-harnesses.sh       建立各工具软链
  new-project.sh          按规范新建项目
  adopt-project.sh        接入已有项目并体检布局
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

Run `bin/link-harnesses.sh` after cloning to wire it into Codex, Claude Code, OpenCode / UltraCode, and Gemini CLI. Licensed under Apache-2.0.
