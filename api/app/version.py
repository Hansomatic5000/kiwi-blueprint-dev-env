from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class BuildInfo:
    version: str
    commit: str


def get_build_info() -> BuildInfo:
    # prefer CI-provided values, fallback to sensible defaults
    version = os.getenv("HUMAN_ID_VERSION", "0.0.0")
    commit = os.getenv("GIT_SHA", "dev")
    return BuildInfo(version=version, commit=commit)
