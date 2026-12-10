"""Repo-root resolution: $AWTO_CANON_REPO -> git rev-parse -> file-relative (awto-dan#35)."""

from __future__ import annotations

import os
import subprocess
from pathlib import Path

ENV_OVERRIDE = "AWTO_CANON_REPO"


def _resolve() -> Path:
    env = os.environ.get(ENV_OVERRIDE)
    if env:
        p = Path(env).expanduser().resolve()
        if p.is_dir():
            return p
    here = Path(__file__).resolve().parent
    try:
        # local .git read, ~1 ms warm; 0.25 s covers a cold first exec. Expiry -> file-relative.
        out = subprocess.run(["git", "-C", str(here), "rev-parse", "--show-toplevel"],
                             capture_output=True, text=True, timeout=0.25)
        if out.returncode == 0 and out.stdout.strip():
            return Path(out.stdout.strip()).resolve()
    except (OSError, subprocess.SubprocessError):
        pass
    return here.parent


REPO = _resolve()
LOGS = REPO / "tmp" / "logs"
