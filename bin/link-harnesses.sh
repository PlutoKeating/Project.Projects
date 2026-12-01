#!/usr/bin/env bash
# 把本仓库的 AGENTS.md 软链到各 coding agent 的全局指令位置。
# 目标位置已有普通文件时，先备份为 <name>.bak.<日期>，再建软链。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CANONICAL="$REPO_ROOT/AGENTS.md"
STAMP="$(date +%Y%m%d)"

if [ ! -f "$CANONICAL" ]; then
	printf '找不到 %s\n' "$CANONICAL" >&2
	exit 1
fi

link() {
	local target="$1"
	mkdir -p "$(dirname "$target")"
	if [ -L "$target" ]; then
		if [ "$(readlink -f "$target")" = "$(readlink -f "$CANONICAL")" ]; then
			printf 'ok        %s\n' "$target"
			return
		fi
		rm "$target"
		printf 'relinked  %s\n' "$target"
	elif [ -e "$target" ]; then
		mv "$target" "$target.bak.$STAMP"
		printf 'backed up %s -> %s\n' "$target" "$target.bak.$STAMP"
	fi
	ln -s "$CANONICAL" "$target"
	printf 'linked    %s\n' "$target"
}

link "$HOME/.codex/AGENTS.md"
link "$HOME/.claude/CLAUDE.md"
# OpenCode 与 UltraCode 共用同一份全局配置
link "$HOME/.config/opencode/AGENTS.md"
link "$HOME/.gemini/GEMINI.md"

printf '\n完成。改 %s，所有工具同时生效。\n' "$CANONICAL"
