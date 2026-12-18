# sly-claude

A Claude Code plugin that makes replies short, shaped by the question and free of filler. It is for anyone who wants Claude Code to answer what was asked and stop there.

## Install

```
claude plugin marketplace add SlyOtis/sly-claude
claude plugin install sly-claude@sly-claude
```

Start a new session. The rule is loaded when the session starts and the hook runs on every reply.

The hook needs `bash` and `jq` on the path.

## What it contains

| Part | File | What it does |
|------|------|--------------|
| The rule | [rules/answers.md](rules/answers.md) | Says how a reply is shaped and formatted. Loaded into every session. |
| The hook | [hooks/stop_check.sh](hooks/stop_check.sh) | Reads the last line of each reply and sends the reply back when it offers unasked help or tells history. |
| The wiring | [hooks/hooks.json](hooks/hooks.json) | Loads the rule on `SessionStart` and runs the hook on `Stop`. |

## The rule

1. A yes or no question gets `Yes` or `No`.
2. Asked whether something is done, the status comes first in bold, then what remains.
3. A reply that lists or asks has bold headers and numbered points, and questions sit last under their own header.
4. Nothing is volunteered: no next step, no recommendation, no restating the ask.
5. A question is put to you only after the code, the repo's `.claude/` files and its commits are checked.
6. How something works is answered from the code, with file and line.
7. A file or a running task named in a reply is a link with the file name as its text.

## The hook

A reply is sent back to be rewritten when its last line contains one of these:

```
want me to, should I, let me know if, feel free to, I assume, from memory,
formerly, legacy, used to be, replaces the, the old, renamed from, previously,
```

A repo that carries its own `.claude/hooks/stop_check.sh` is left to that copy.

## Install by hand

1. Copy the two files:

```
mkdir -p ~/.claude/rules ~/.claude/hooks
curl -fsSL https://raw.githubusercontent.com/SlyOtis/sly-claude/main/rules/answers.md -o ~/.claude/rules/answers.md
curl -fsSL https://raw.githubusercontent.com/SlyOtis/sly-claude/main/hooks/stop_check.sh -o ~/.claude/hooks/stop_check.sh
chmod +x ~/.claude/hooks/stop_check.sh
```

2. Add the hook to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "$HOME/.claude/hooks/stop_check.sh", "timeout": 10 }
        ]
      }
    ]
  }
}
```

Claude Code loads every file in `~/.claude/rules/` by itself, so the rule needs no entry.

## Uninstall

```
claude plugin uninstall sly-claude@sly-claude
claude plugin marketplace remove sly-claude
```
