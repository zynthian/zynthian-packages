#!/usr/bin/env python3
"""Check the info.yml files of the catalog (all of them, or the ones given as arguments).

The description is basic Markdown (see "Description format" in README.md): HTML with a Markdown equivalent is
rejected, so that a package PR can't bring back the old HTML descriptions.
"""

import glob
import os
import re
import sys

import yaml

REQUIRED = ("title", "icon", "author", "license", "content", "description")
HTML_TAGS = re.compile(r"</?(br|b|strong|i|em|code|p|ul|ol|li|a)\b[^>]*>", re.I)
SHORT_MAX = 120


def check(path):
    errors = []
    try:
        info = yaml.safe_load(open(path, encoding="utf-8"))
    except yaml.YAMLError as err:
        return [f"invalid YAML: {err}"]
    if not isinstance(info, dict):
        return ["not a YAML mapping"]
    errors += [f"missing field '{key}'" for key in REQUIRED if not info.get(key)]
    if "version" in info and not isinstance(info["version"], str):
        errors.append(f"version must be quoted (\"{info['version']}\"): unquoted, YAML reads it as a number")
    icon = info.get("icon")
    if icon and not os.path.isfile(os.path.join(os.path.dirname(path), str(icon))):
        errors.append(f"icon '{icon}' not found")
    desc = info.get("description")
    if isinstance(desc, str):
        tag = HTML_TAGS.search(desc)
        if tag:
            errors.append(f"the description uses HTML ({tag.group(0)}): use Markdown, see \"Description format\" "
                          "in README.md")
        first = desc.strip().split("\n")[0].strip()
        if len(first) > SHORT_MAX:
            errors.append(f"the first line of the description (the short description) has {len(first)} characters, "
                          f"max {SHORT_MAX}")
    elif desc is not None:
        errors.append("the description must be text")
    return errors


def main():
    paths = sys.argv[1:] or sorted(glob.glob("*/*/info.yml"))
    failed = 0
    for path in paths:
        if not os.path.isfile(path):
            continue  # deleted in the PR
        for error in check(path):
            print(f"::error file={path}::{error}")
            failed += 1
    print(f"{len(paths)} info.yml checked, {failed} errors")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
