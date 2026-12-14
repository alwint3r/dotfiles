#!/usr/bin/env bash
set -euo pipefail

skill_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cli=${PLAYWRIGHT_CLI:-playwright-cli}

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

if (( $# > 1 )) || [[ $# == 1 && $1 != --examples-only ]]; then
  fail "usage: $0 [--examples-only]"
fi

# Check documented shell blocks without executing any example.
python3 - "$skill_root" <<'PY'
from pathlib import Path
import re
import subprocess
import sys

root = Path(sys.argv[1])
files = [root / "SKILL.md", *sorted((root / "references").glob("*.md"))]
command = re.compile(r"^\s*playwright-cli\s+-s=(\S+)\s+(\S+)(?:\s+(.*))?$")
prerequisite = re.compile(r"^# Requires open session: (\S+)$")
errors = []

for path in files:
    lines = path.read_text().splitlines()
    start = None
    for lineno, line in enumerate(lines, 1):
        location = f"{path}:{lineno}"
        if start is None:
            if line == "```bash":
                start = lineno
                sessions = {}
            continue
        if line == "```":
            block = "\n".join(lines[start:lineno - 1])
            syntax = subprocess.run(["bash", "-n"], input=block, text=True)
            if syntax.returncode:
                errors.append(f"{path}:{start}: invalid Bash syntax")
            if 'run-code "' in block and "`" in block:
                errors.append(f"{location}: single-quote JavaScript containing backticks")
            for session, entry in sessions.items():
                if entry != "existing":
                    errors.append(f"{location}: missing close or detach for {session}")
            start = None
            continue

        required = prerequisite.match(line)
        if required:
            sessions[required.group(1)] = "existing"
            continue

        match = command.match(line)
        if not match:
            if line.startswith("playwright-cli "):
                if "--help" in line or line in {"playwright-cli --version", "playwright-cli list"}:
                    continue
                errors.append(f"{location}: use a named session")
            continue

        session, action, arguments = match.groups()
        arguments = arguments or ""
        if action in {"open", "attach"}:
            if session in sessions:
                errors.append(f"{location}: session {session} is already in use")
            if action == "open" and ("--extension" in arguments or "--attach" in arguments):
                errors.append(f"{location}: use attach for an existing browser")
            sessions[session] = action
        elif session not in sessions:
            errors.append(f"{location}: {action} needs an open session: {session}")
        elif action in {"close", "detach"}:
            expected = "open" if action == "close" else "attach"
            if sessions.pop(session) != expected:
                errors.append(f"{location}: {action} requires {expected}")

        if action == "video-stop" and arguments and not arguments.startswith("#"):
            errors.append(f"{location}: video-stop takes no arguments")
        if action in {"cookie-list", "network"}:
            errors.append(f"{location}: prohibited or obsolete command: {action}")
    if start is not None:
        errors.append(f"{path}:{start}: unterminated Bash block")

if errors:
    print("\n".join(errors), file=sys.stderr)
    raise SystemExit(1)
PY

printf 'Playwright example syntax and session checks passed.\n'
if [[ ${1:-} == --examples-only ]]; then
  exit 0
fi

command -v "$cli" >/dev/null 2>&1 || fail "$cli is not installed"
version=$("$cli" --version 2>&1) || fail "could not read $cli version"
printf 'Validating Playwright CLI contract against version %s\n' "$version"

main_help=$("$cli" --help 2>&1)
for command_name in open attach close detach goto snapshot click fill run-code state-save state-load requests tracing-start tracing-stop video-start video-stop; do
  grep -Eq "(^|[[:space:]])${command_name}([[:space:]]|$)" <<<"$main_help" \
    || fail "required command is unavailable: $command_name"
done

open_help=$("$cli" open --help 2>&1)
attach_help=$("$cli" attach --help 2>&1)
video_start_help=$("$cli" video-start --help 2>&1)
video_stop_help=$("$cli" video-stop --help 2>&1)

grep -q -- '--extension' <<<"$attach_help" || fail 'attach does not support --extension'
if grep -q -- '--extension' <<<"$open_help"; then
  fail 'unexpected contract change: open now advertises --extension; review the skill before updating it'
fi
grep -q '\[filename\]' <<<"$video_start_help" || fail 'video-start does not accept the output filename'
if grep -q '\[filename\]' <<<"$video_stop_help"; then
  fail 'unexpected contract change: video-stop now accepts a filename; review the skill before updating it'
fi

umask 077
workdir=$(mktemp -d "${TMPDIR:-/tmp}/playwright-skill-contract.XXXXXX")
session="skill-contract-$(date +%s)-$$-$RANDOM"
state_file="$workdir/empty-state.json"
video_file="$workdir/contract.webm"

cleanup() {
  "$cli" -s="$session" close >/dev/null 2>&1 || true
  rm -rf "$workdir"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '{"cookies":[],"origins":[]}\n' >"$state_file"

# Keep generated snapshots and artifacts out of the caller's repository.
cd "$workdir"
"$cli" -s="$session" open about:blank >/dev/null
"$cli" -s="$session" state-load "$state_file" >/dev/null
"$cli" -s="$session" tracing-start >/dev/null
"$cli" -s="$session" tracing-stop >/dev/null
"$cli" -s="$session" video-start "$video_file" >/dev/null
"$cli" -s="$session" video-stop >/dev/null
"$cli" -s="$session" requests >/dev/null
"$cli" -s="$session" close >/dev/null

printf 'Playwright CLI command contract passed.\n'
