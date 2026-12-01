#!/usr/bin/env bash
# 把已有的仓库接进 Project.Projects 的规范：生成项目卡，并报告布局问题。
#
# 用法：
#   adopt-project.sh [目录] [--report] [--force]
#
#   --report  只报告，不写文件
#   --force   已存在 AGENTS.md 时覆盖
#
# 这个脚本只读现有文件，绝不移动或删除任何东西。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$REPO_ROOT/templates/AGENTS.project.md"

target="."
report_only=0
force=0

while [ $# -gt 0 ]; do
	case "$1" in
		--report) report_only=1; shift ;;
		--force) force=1; shift ;;
		-h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*) target="$1"; shift ;;
	esac
done

cd "$target"
root="$(pwd)"
name="$(basename "$root")"

have() { [ -e "$1" ]; }

# ---------- 检测命令 ----------
install_cmd=""
verify_cmd=""
run_cmd=""
stack=""

if have package.json; then
	pm="npm"
	have pnpm-lock.yaml && pm="pnpm"
	have yarn.lock && pm="yarn"
	have bun.lockb && pm="bun"
	stack="$pm + package.json"
	install_cmd="$pm install"
	verify_cmd="$pm test"
	run_cmd="$pm run dev"
elif have Cargo.toml; then
	stack="Rust / Cargo"
	install_cmd="cargo fetch"
	verify_cmd="cargo test"
	run_cmd="cargo run"
elif have go.mod; then
	stack="Go modules"
	install_cmd="go mod download"
	verify_cmd="go test ./..."
	run_cmd="go run ."
elif have pyproject.toml || have requirements.txt || have setup.py; then
	stack="Python"
	install_cmd="python3 -m pip install -r requirements.txt"
	verify_cmd="pytest"
	run_cmd="python3 -m <模块名>"
elif have Makefile; then
	stack="Makefile"
	verify_cmd="make test"
	run_cmd="make"
else
	stack="未识别（没有 package.json / Cargo.toml / go.mod / pyproject.toml / Makefile）"
fi

# ---------- 检测文档 ----------
doc_lines=""
have docs/ARCHITECTURE.md && doc_lines+="- 架构：\`docs/ARCHITECTURE.md\`"$'\n'
have docs/API.md && doc_lines+="- 接口：\`docs/API.md\`"$'\n'
have docs/decisions && doc_lines+="- 决策记录：\`docs/decisions/\`"$'\n'
have README.md && doc_lines+="- 总览：\`README.md\`"$'\n'
[ -z "$doc_lines" ] && doc_lines="- 还没有文档。先写 \`docs/ARCHITECTURE.md\`。"

# ---------- 布局检查 ----------
entry_allow='^(README|AGENTS|CLAUDE|LICENSE|NOTICE|CHANGELOG|CONTRIBUTING|CODE_OF_CONDUCT|SECURITY|Makefile|Dockerfile|docker-compose|compose|package|pnpm|yarn|bun|tsconfig|vite\.config|pyproject|requirements|setup|go\.mod|go\.sum|Cargo|rust-toolchain|\.gitignore|\.gitattributes|\.editorconfig|\.env\.example|\.prettier|\.eslint|\.nvmrc|\.python-version|\.tool-versions|renovate|\.dockerignore)'
bucket_re='^(misc|new|old|temp|tmp2|backup|backups|archive|stuff|其他|杂项|存档|未分类)$'

stray_root=""
buckets=""
undocumented=""

for f in $(find . -maxdepth 1 -type f -printf '%f\n' | sort); do
	printf '%s' "$f" | grep -qE "$entry_allow" || stray_root+="  $f"$'\n'
done

for d in $(find . -maxdepth 1 -type d ! -name '.' ! -name '.*' -printf '%f\n' | sort); do
	case "$d" in
		node_modules|target|dist|build|.venv|venv) continue ;;
	esac
	if printf '%s' "$d" | grep -qiE "$bucket_re"; then
		buckets+="  $d"$'\n'
	fi
	if have AGENTS.md; then
		grep -q -- "$d" AGENTS.md 2>/dev/null || undocumented+="  $d"$'\n'
	fi
done

# ---------- 输出 ----------
printf '仓库：%s\n' "$root"
printf '栈：%s\n\n' "$stack"

printf '检测到的命令\n'
printf '  install  %s\n' "${install_cmd:-（未识别）}"
printf '  verify   %s\n' "${verify_cmd:-（未识别）}"
printf '  run      %s\n' "${run_cmd:-（未识别）}"
printf '\n'

printf '布局检查\n'
[ -n "$buckets" ] && printf '  桶目录（回答不了装什么、谁写、何时清空）：\n%s' "$buckets"
[ -n "$stray_root" ] && printf '  根目录非入口文件：\n%s' "$stray_root"
[ -n "$undocumented" ] && printf '  顶层目录未写进 AGENTS.md 的目录表：\n%s' "$undocumented"
if [ -z "$buckets" ] && [ -z "$stray_root" ] && [ -z "$undocumented" ]; then
	printf '  没有发现明显问题。\n'
fi
printf '\n'

if [ "$report_only" = 1 ]; then
	printf '（--report 模式，未写入任何文件）\n'
	exit 0
fi

if have AGENTS.md && [ "$force" = 0 ]; then
	printf '已存在 AGENTS.md，未改动。要覆盖用 --force。\n'
	exit 0
fi

[ -f "$TEMPLATE" ] || { printf '找不到模板 %s\n' "$TEMPLATE" >&2; exit 1; }

# 用实际存在的顶层目录预填目录表
tree_rows='| `docs/` | 架构、决策记录、指南 | 长期 |
| `scripts/` | 可运行的开发脚本 | 长期 |'
for d in $(find . -maxdepth 1 -type d ! -name '.' ! -name '.*' -printf '%f\n' | sort); do
	case "$d" in
		docs|scripts|node_modules|target|dist|build|.venv|venv) continue ;;
	esac
	tree_rows+=$'\n| `'"$d"'/` | 待补充 | 待补充 |'
done

NAME="$name" \
DESCRIPTION="待补充：这个仓库解决什么问题、给谁用、典型用例是什么。" \
COMMANDS="- 安装：\`${install_cmd:-}\`
- 验证：\`${verify_cmd:-}\`
- 本地运行：\`${run_cmd:-}\`" \
DOCS="$doc_lines" \
TREE="$tree_rows" \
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

printf '已写入 AGENTS.md。接着做三件事：\n'
printf '  1. 补「这个仓库是什么」和「本地硬约束」\n'
printf '  2. 把顶层目录写进目录表\n'
printf '  3. git add AGENTS.md && git commit -m "接入项目规范：新增项目卡"\n'
