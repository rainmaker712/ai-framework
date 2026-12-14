"""scripts/hooks/guard-bash.sh 테스트."""

import json
import subprocess
from pathlib import Path

import pytest

GUARD = Path(__file__).parent / "hooks" / "guard-bash.sh"


def run_guard(command: str) -> int:
    payload = json.dumps({"tool_name": "Bash", "tool_input": {"command": command}})
    return subprocess.run(["bash", str(GUARD)], input=payload, capture_output=True, text=True).returncode


@pytest.mark.parametrize("command", [
    "rm -rf /tmp/x",
    "rm  -r  -f x",
    "rm -fr x",
    '"rm" -rf x',
    "rm --recursive --force x",
    "cd build && rm -rf .",
    "git push origin main --force",
    "git push -f",
    "git push origin +main",
    "git reset --hard HEAD~1",
    "git clean -fd",
    "git checkout -- .",
    "git restore .",
    'psql -c "drop table users"',
    "TRUNCATE TABLE ledger",
])
def test_blocks_destructive(command):
    assert run_guard(command) == 2


@pytest.mark.parametrize("command", [
    "ls -la",
    "rm file.txt",
    "rm -r build",
    "git push origin feat-x",
    "git push --force-with-lease",
    "git checkout main",
    "git checkout main && ls .",
    "grep -rf pats .",
    "echo perform",
])
def test_allows_ordinary(command):
    assert run_guard(command) == 0


def test_ignores_input_without_command():
    r = subprocess.run(["bash", str(GUARD)], input="{}", capture_output=True, text=True)
    assert r.returncode == 0
