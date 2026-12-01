# 工作流：规范跟着项目走

规范必须以项目为单位存在。每个仓库在根目录携带一份 `.agents/`，clone 下来就能用，不依赖任何人的家目录。

## 为什么是 `.agents/`

| 候选 | 问题 |
|---|---|
| `.claude/`、`.cursor/`、`.opencode/` | 都是厂商私有目录，把跨工具的规范塞进去，等于声明它只服务某一家 |
| `.ai/`、`.agent/` | 没有对应文件，和根目录的 `AGENTS.md` 对不上号 |
| `vendor/` | 那是第三方代码的位置，这份规范是项目自己的政策 |
| **`.agents/`** | 与 `AGENTS.md` 同名同源，跨厂商中性，`agents` 生态里已有共识 |

它还有个实际好处：`.agents/` 和根目录的 `AGENTS.md` 一起看就是一句话——「这个项目的 agent 配置都在这儿」。

## 接入：三步

在项目根目录执行：

```bash
git clone https://github.com/PlutoKeating/Project.Projects.git .agents
```

然后把项目卡写出来。以 `.agents/templates/AGENTS.project.md` 为底，填成根目录的 `AGENTS.md`，第一行留一句指针：

```markdown
# AGENTS.md — 项目名

> 全局规范见 `.agents/AGENTS.md`。开工前先读它，再读本文件。
```

最后提交：

```bash
git add .agents AGENTS.md
git commit -m "接入项目规范：.agents 与项目卡"
```

接入后的仓库长这样：

```
项目根/
├── .agents/            规范正本，从上游 clone
│   ├── AGENTS.md
│   ├── docs/
│   ├── templates/
│   └── playbooks/
├── AGENTS.md           项目卡，第一行指向 .agents/AGENTS.md
├── README.md
├── docs/
└── src/
```

## 为什么不软链

根目录的 `AGENTS.md` 用文件，内容是项目卡加一行指针。

软链在 Linux 和 macOS 上没问题，但 Windows 默认要开发者模式或管理员权限才能建软链，clone 下来会变成一个普通文本文件，里面只有目标路径。仓库一旦跨平台传播，软链就是隐患。

指针那一行的代价是多一次 `read`，换来的是每个平台都成立。

## 升级

规范更新后，在项目里拉一次：

```bash
git -C .agents pull --ff-only
git add .agents
git commit -m "升级项目规范到 $(git -C .agents rev-parse --short HEAD)"
```

提交信息里带上游 commit，回头能查出这个项目当时用的是哪一版。

## 多个仓库

两份选择，按团队规模挑：

**各仓库各存一份。** 简单，规范变更随项目评审，缺点是升级要逐个仓库做。

**用 submodule 引用同一个上游。** 适合仓库多、想统一升级的团队：

```bash
git submodule add https://github.com/PlutoKeating/Project.Projects.git .agents
```

代价：别人 clone 时要加 `--recurse-submodules`，忘了就是个空目录。仓库少的时候不值得。

## 什么时候才需要家目录软链

只有一种情况：工作不在任何 git 仓库里——临时脚本、办公文件、调研草稿。

那时把规范软链到各工具的全局位置：

```bash
ln -s <你的 Project.Projects 路径>/AGENTS.md ~/.codex/AGENTS.md
ln -s <你的 Project.Projects 路径>/AGENTS.md ~/.claude/CLAUDE.md
ln -s <你的 Project.Projects 路径>/AGENTS.md ~/.config/opencode/AGENTS.md
ln -s <你的 Project.Projects 路径>/AGENTS.md ~/.gemini/GEMINI.md
```

有仓库的时候不要用这套，项目里的 `.agents/` 才是唯一来源。

## 检查清单

接入完，确认四件事：

- [ ] `.agents/AGENTS.md` 存在，能打开
- [ ] 根目录 `AGENTS.md` 第一行指向它
- [ ] 项目卡里「这个仓库是什么」「命令」「谁能授权」都有内容
- [ ] 项目卡的目录表和实际顶层目录一致

## 这条规则本身

`.agents/` 是项目的一部分，不该出现在 `.gitignore` 里。它要跟着代码一起提交、一起评审、一起回滚。

反过来，任何「只在某个人机器上存在」的规范副本都是错的：别人 clone 之后拿不到，等于没有。
