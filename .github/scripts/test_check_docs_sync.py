#!/usr/bin/env python3
"""Unit tests for the documentation synchronization checker."""

from __future__ import annotations

import importlib.util
import tempfile
import unittest
from pathlib import Path


MODULE_PATH = Path(__file__).with_name("check_docs_sync.py")
SPEC = importlib.util.spec_from_file_location("check_docs_sync", MODULE_PATH)
assert SPEC and SPEC.loader
CHECKER = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CHECKER)


def manifest() -> dict:
    return {
        "version": 1,
        "documentation": {
            "raw_base_url": "https://raw.githubusercontent.com/o/r/main"
        },
        "mappings": [
            {
                "kind": "rule",
                "starter": "AGENTS.md",
                "documentation": "foundations/agentic-sdd.md",
            }
        ],
    }


class SyncCheckerTests(unittest.TestCase):
    def test_missing_starter_file_fails(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            with self.assertRaisesRegex(CHECKER.SyncCheckError, "missing starter"):
                CHECKER.validate_starter_files(manifest(), Path(directory))

    def test_missing_documentation_file_fails(self) -> None:
        with self.assertRaisesRegex(
            CHECKER.SyncCheckError, "missing documentation"
        ):
            CHECKER.validate_documentation_files(manifest(), lambda _url: 404)

    def test_rule_change_without_manifest_update_fails(self) -> None:
        with self.assertRaisesRegex(
            CHECKER.SyncCheckError, "without updating"
        ):
            CHECKER.validate_manifest_updated(
                manifest(), {"AGENTS.md"}, "sync-manifest.json"
            )

    def test_rule_change_with_manifest_update_passes(self) -> None:
        CHECKER.validate_manifest_updated(
            manifest(), {"AGENTS.md", "sync-manifest.json"}, "sync-manifest.json"
        )


if __name__ == "__main__":
    unittest.main()
