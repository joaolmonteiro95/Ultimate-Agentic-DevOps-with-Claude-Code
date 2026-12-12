#!/usr/bin/env python3
"""DO hook: blocks dangerous Bash commands before they execute (PreToolUse)."""

import json
import re
import sys

BLOCKED_PATTERN = re.compile(
    r"terraform destroy|terraform apply.*-auto-approve|aws s3 rm|aws s3 rb"
)


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0  # Unparseable input: allow, matching the previous jq-based behavior.

    command = (payload.get("tool_input") or {}).get("command") or ""
    if BLOCKED_PATTERN.search(command):
        print(json.dumps({
            "decision": "block",
            "reason": "Destructive command detected. Use /tf-destroy or /tf-apply commands for safety.",
        }))
    return 0


if __name__ == "__main__":
    sys.exit(main())
