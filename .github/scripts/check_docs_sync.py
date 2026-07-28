#!/usr/bin/env python3
"""Validate starter-to-documentation mappings without comparing semantics."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path, PurePosixPath
from typing import Callable, Iterable


class SyncCheckError(RuntimeError):
    """A manifest or synchronization contract failed."""


def load_manifest(path: Path) -> dict:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise SyncCheckError(f"cannot read manifest {path}: {exc}") from exc

    if data.get("version") != 1:
        raise SyncCheckError("manifest version must be 1")
    if not isinstance(data.get("mappings"), list) or not data["mappings"]:
        raise SyncCheckError("manifest mappings must be a non-empty list")
    return data


def normalized_relative_path(value: str, field: str) -> str:
    path = PurePosixPath(value)
    if path.is_absolute() or ".." in path.parts or value != path.as_posix():
        raise SyncCheckError(f"{field} must be a normalized relative path: {value}")
    return value


def validate_mapping_contract(manifest: dict) -> None:
    seen_starter: set[str] = set()
    for index, mapping in enumerate(manifest["mappings"]):
        if mapping.get("kind") not in {"rule", "template"}:
            raise SyncCheckError(f"mapping {index} has unsupported kind")
        starter = normalized_relative_path(mapping.get("starter", ""), "starter")
        normalized_relative_path(mapping.get("documentation", ""), "documentation")
        if starter in seen_starter:
            raise SyncCheckError(f"duplicate starter mapping: {starter}")
        seen_starter.add(starter)


def validate_starter_files(manifest: dict, repository_root: Path) -> None:
    missing = [
        mapping["starter"]
        for mapping in manifest["mappings"]
        if not (repository_root / mapping["starter"]).is_file()
    ]
    if missing:
        raise SyncCheckError("missing starter files: " + ", ".join(missing))


def default_fetch(url: str) -> int:
    request = urllib.request.Request(
        url,
        headers={"User-Agent": "agentic-sdd-starter-sync-check/1"},
        method="GET",
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return response.status
    except urllib.error.HTTPError as exc:
        return exc.code
    except urllib.error.URLError as exc:
        raise SyncCheckError(f"documentation request failed for {url}: {exc}") from exc


def validate_documentation_files(
    manifest: dict, fetch: Callable[[str], int] = default_fetch
) -> None:
    documentation = manifest.get("documentation", {})
    raw_base = documentation.get("raw_base_url", "").rstrip("/")
    if not raw_base.startswith("https://raw.githubusercontent.com/"):
        raise SyncCheckError("documentation.raw_base_url must use raw.githubusercontent.com")

    failures: list[str] = []
    for path in sorted(
        {mapping["documentation"] for mapping in manifest["mappings"]}
    ):
        status = fetch(f"{raw_base}/{path}")
        if not 200 <= status < 400:
            failures.append(f"{path} (HTTP {status})")
    if failures:
        raise SyncCheckError(
            "missing documentation files: " + ", ".join(failures)
        )


def changed_files(repository_root: Path, base_sha: str, head_sha: str) -> set[str]:
    result = subprocess.run(
        ["git", "diff", "--name-only", f"{base_sha}...{head_sha}"],
        cwd=repository_root,
        check=False,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    if result.returncode != 0:
        raise SyncCheckError(f"git diff failed: {result.stderr.strip()}")
    return {
        PurePosixPath(line.strip()).as_posix()
        for line in result.stdout.splitlines()
        if line.strip()
    }


def validate_manifest_updated(
    manifest: dict, changed: Iterable[str], manifest_path: str
) -> None:
    changed_set = set(changed)
    tracked = {mapping["starter"] for mapping in manifest["mappings"]}
    changed_tracked = sorted(tracked & changed_set)
    if changed_tracked and manifest_path not in changed_set:
        raise SyncCheckError(
            "starter rules/templates changed without updating "
            f"{manifest_path}: {', '.join(changed_tracked)}"
        )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Check starter/documentation path synchronization."
    )
    parser.add_argument("--manifest", default="sync-manifest.json")
    parser.add_argument("--base-sha")
    parser.add_argument("--head-sha")
    parser.add_argument(
        "--skip-remote",
        action="store_true",
        help="Skip raw documentation URL checks for local unit tests.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    repository_root = Path.cwd().resolve()
    manifest_file = (repository_root / args.manifest).resolve()
    try:
        manifest = load_manifest(manifest_file)
        validate_mapping_contract(manifest)
        validate_starter_files(manifest, repository_root)
        if not args.skip_remote:
            validate_documentation_files(manifest)

        if bool(args.base_sha) != bool(args.head_sha):
            raise SyncCheckError("--base-sha and --head-sha must be provided together")
        if args.base_sha and args.head_sha:
            changed = changed_files(repository_root, args.base_sha, args.head_sha)
            validate_manifest_updated(manifest, changed, args.manifest)
    except SyncCheckError as exc:
        print(f"sync check failed: {exc}", file=sys.stderr)
        return 1

    print(
        "sync check passed: "
        f"{len(manifest['mappings'])} starter mappings validated"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
