#!/usr/bin/env python3
"""LOG hook: records terraform plan/apply/destroy runs to the deploy log (PostToolUse)."""

import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

TERRAFORM_RUN = re.compile(r"\bterraform\s+(plan|apply|destroy)\b")

# Resolve the log from this script's location so it works from any working directory.
LOG_FILE = Path(__file__).resolve().parents[1] / "deploy.log"


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0  # Unparseable input: nothing to log.

    command = (payload.get("tool_input") or {}).get("command") or ""
    if TERRAFORM_RUN.search(command):
        timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
        with LOG_FILE.open("a", encoding="utf-8") as log:
            log.write(f"[{timestamp}] {command}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
