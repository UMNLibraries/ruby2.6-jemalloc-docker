"""
Cloned from https://some-natalie.dev/blog/bump-deps-in-dockerfiles/, thanks Natalie!
"""

import json
import os
import re
import urllib.request
from pathlib import Path
from urllib.parse import urlparse


def _github_latest(repo: str) -> str:
    """Return the latest release tag_name for a GitHub repo (e.g. 'v2.333.0')."""
    data = json.loads(_fetch(f"https://api.github.com/repos/{repo}/releases/latest"))
    return data["tag_name"]


def _fetch(url: str) -> bytes:
    headers = {
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "github-actions-dependencies-updater",
    }
    token = os.environ.get("GITHUB_TOKEN")
    if urlparse(url).hostname == "api.github.com" and token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(
        url,
        headers=headers,
    )
    with urllib.request.urlopen(req) as resp:
        return resp.read()


def get_latest_versions() -> dict[str, str]:
    """
    Fetch and return the latest version string for each tracked ARG.
    """
    return {
        "JEMALLOC_VERSION": _github_latest("jemalloc/jemalloc").lstrip("v"),
    }


def update_dockerfile(path: Path, latest: dict[str, str]) -> list[tuple[str, str, str]]:
    """
    Rewrite ARG version lines in a single Dockerfile.

    Only updates ARGs that are already present in the file; never adds new
    ones.

    Returns a list of (arg_name, old_version, new_version) for each change
    made.
    """
    content = path.read_text()
    changes: list[tuple[str, str, str]] = []

    for arg, new_version in latest.items():
        pattern = re.compile(rf"^(ARG {arg}=)(\S+)", re.MULTILINE)
        match = pattern.search(content)
        if match is None:
            continue  # ARG not present in this file — skip
        old_version = match.group(2)
        if old_version == new_version:  # up to date
            continue
        content = pattern.sub(rf"\g<1>{new_version}", content)
        changes.append((arg, old_version, new_version))

    if changes:
        path.write_text(content)

    return changes


def main() -> None:
    print("Fetching latest versions...")
    latest = get_latest_versions()
    for arg, version in latest.items():
        print(f"\t{arg}: {version}")

    any_changes = False

    changes = update_dockerfile(Path("Dockerfile"), latest)
    if changes:
        any_changes = True
        for arg, old, new in changes:
            print(f"Dockerfile: {arg}  {old} -> {new}")
    else:
        print("Dockerfile is up to date")

    if any_changes:
        print("Dependencies updated. Open a pull request and assign review to @foo.")
    else:
        print("All dependencies are up to date. Close this issue.")


if __name__ == "__main__":
    main()
