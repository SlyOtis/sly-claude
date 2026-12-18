#!/usr/bin/env bash
# Stop hook: sends a reply back when it offers unasked help or tells history.
set -uo pipefail

input=$(cat)
IFS=$'\t' read -r active cwd transcript < <(jq -r '[.stop_hook_active // false, .cwd // ".", .transcript_path // ""] | @tsv' <<<"$input" 2>/dev/null)
[ "${active:-true}" = "true" ] && exit 0

# A repo that carries its own copy of this hook answers for itself.
hooks=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) && [ "$hooks" != "$repo/.claude/hooks" ] && [ -x "$repo/.claude/hooks/${0##*/}" ] && exit 0

# The reply comes with the hook input; the transcript is the fallback and may not be written yet.
reply=$(jq -r '.last_assistant_message // empty' <<<"$input" 2>/dev/null | tail -1)
[ -z "$reply" ] && [ -f "$transcript" ] && reply=$(jq -r 'select(.type == "assistant") | .message.content | select(type == "array") | .[] | select(.type == "text") | .text' "$transcript" 2>/dev/null | tail -1)

found=$(grep -oiE '\b(want me to|should I|let me know if|feel free to|I assume|from memory|formerly|legacy|used to be|replaces the|the old|renamed from)\b|\bpreviously,' <<<"$reply" | sort -fu | paste -sd, -)
[ -z "$found" ] && exit 0

echo "STOP HOOK: the reply contains: $found. Rewrite it without them: the current state, not history, and no help that was not asked for." >&2
exit 2
