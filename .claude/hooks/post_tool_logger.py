#!/usr/bin/env python3
"""LOG hook: records every terraform apply to the deploy log (PostToolUse)."""

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

LOG_FILE = Path(".claude/deploy.log")


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0  # Unparseable input: nothing to log.

    command = (payload.get("tool_input") or {}).get("command") or ""
    if "terraform apply" in command:
        timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
        with LOG_FILE.open("a", encoding="utf-8") as log:
            log.write(f"[{timestamp}] terraform apply executed\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
