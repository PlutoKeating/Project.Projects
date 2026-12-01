#!/usr/bin/env bash
# 按 Project.Projects 的目录规范新建一个项目。
#
# 用法：
#   new-project.sh <目录> [--profile code|research|bare] [--no-commit]
#
# 例：
#   new-project.sh ~/Project.Foo
#   new-project.sh ./weekly-report --profile research
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$REPO_ROOT/templates/AGENTS.project.md"

profile="code"
commit=1
target=""

while [ $# -gt 0 ]; do
	case "$1" in
		--profile) profile="${2:-}"; shift 2 ;;
		--no-commit) commit=0; shift ;;
		-h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*) target="$1"; shift ;;
	esac
done

if [ -z "$target" ]; then
	printf '缺少目标目录。用法：new-project.sh <目录> [--profile code|research|bare]\n' >&2
	exit 1
fi

case "$profile" in
	code|research|bare) ;;
	*) printf '未知 profile：%s（可选 code / research / bare）\n' "$profile" >&2; exit 1 ;;
esac

target="${target/#\~/$HOME}"
name="$(basename "$target")"

if [ -e "$target" ] && [ -n "$(ls -A "$target" 2>/dev/null)" ]; then
	printf '目录已存在且非空：%s\n' "$target" >&2
	printf '已有项目请用 adopt-project.sh，或换一个目录名。\n' >&2
	exit 1
fi

mkdir -p "$target"
cd "$target"

# 全部 profile 共有的骨架
mkdir -p docs/decisions scripts/oneoff
touch docs/decisions/.gitkeep scripts/oneoff/.gitkeep
cat > docs/ARCHITECTURE.md <<'EOF'
# 架构

## 这个系统由哪些部分组成

## 各部分怎么连接

## 关键取舍

写清楚为什么这样分，比写清楚分成哪几块更有用。
EOF

tree_rows='| `docs/` | 架构、决策记录、指南 | 长期 |
| `scripts/` | 可运行的开发脚本 | 长期 |'
case "$profile" in
	code)
		mkdir -p src tests ops
		tree_rows+=$'\n| `src/` | 产品代码 | 长期 |'
		tree_rows+=$'\n| `tests/` | 与 src 平行的测试 | 长期 |'
		tree_rows+=$'\n| `ops/` | 部署、CI、环境模板 | 长期 |'
		;;
	research)
		mkdir -p notes data/raw data/derived reports
		touch notes/.gitkeep data/derived/.gitkeep
		tree_rows+=$'\n| `notes/` | 笔记、纪要 | 半长期 |'
		tree_rows+=$'\n| `data/` | 数据集，raw 不提交 | 随数据版本 |'
		tree_rows+=$'\n| `reports/` | 对外报告与图表 | 长期 |'
		;;
	bare) ;;
esac

cat > .gitignore <<'EOF'
# 临时产物
tmp/

# 本地环境
.env
.DS_Store

# 依赖与构建（按语言追加）
node_modules/
.venv/
target/
dist/
build/

# 数据：原始材料不进仓库，衍生结果可重跑
data/raw/
EOF

cat > README.md <<EOF
# $name

一句话说清这个项目解决什么问题、给谁用。

## 快速开始

\`\`\`bash
\`\`\`

## 目录

| 目录 | 装什么 |
|---|---|
| \`docs/\` | 架构、决策、指南 |
| \`scripts/\` | 开发脚本 |

完整规范见 [PROJECT_LAYOUT](https://github.com/PlutoKeating/Project.Projects/blob/main/docs/PROJECT_LAYOUT.md)。
EOF

NAME="$name" \
DESCRIPTION="待补充：这个仓库解决什么问题、给谁用、典型用例是什么。" \
COMMANDS="- 安装：
- 验证：
- 本地运行：" \
TREE="$tree_rows" \
DOCS="- 架构：\`docs/ARCHITECTURE.md\`
- 决策记录：\`docs/decisions/\`" \
python3 - "$TEMPLATE" AGENTS.md <<'PY'
import os, sys
src, dst = sys.argv[1], sys.argv[2]
text = open(src, encoding="utf-8").read()
for key, value in (
    ("{{NAME}}", os.environ["NAME"]),
    ("{{DESCRIPTION}}", os.environ["DESCRIPTION"]),
    ("{{COMMANDS}}", os.environ["COMMANDS"]),
    ("{{DOCS}}", os.environ["DOCS"]),
    ("{{TREE}}", os.environ["TREE"]),
):
    text = text.replace(key, value)
open(dst, "w", encoding="utf-8").write(text)
PY

git init -q -b main
git add -A
if [ "$commit" = 1 ]; then
	git commit -q -m "初始化项目骨架：按 PROJECT_LAYOUT 建立目录与项目卡"
fi

printf '\n已建立 %s（profile: %s）\n\n' "$target" "$profile"
printf '下一步：\n'
printf '  1. 打开 AGENTS.md，补齐「这个仓库是什么」「命令」「本地硬约束」\n'
printf '  2. 打开 README.md，写一句这个项目解决什么问题\n'
printf '  3. 布局检查：%s/bin/adopt-project.sh %s --report\n' "$REPO_ROOT" "$target"
