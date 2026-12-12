#!/usr/bin/env python3
"""SAY hook: catches destructive intent in user prompts (UserPromptSubmit)."""

import json
import re
import sys

BLOCKED_PATTERN = re.compile(
    r"delete all|destroy everything|remove all resources|wipe|nuke|drop all",
    re.IGNORECASE,
)


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0  # Unparseable input: allow, matching the previous jq-based behavior.

    prompt = payload.get("prompt") or ""
    if BLOCKED_PATTERN.search(prompt):
        print(json.dumps({
            "decision": "block",
            "reason": "Destructive intent detected. Please use /tf-destroy for controlled infrastructure teardown.",
        }))
    return 0


if __name__ == "__main__":
    sys.exit(main())
