"""The skills part of the `lint` check (ci/lint.sh runs it): every skill, a top-level directory with a SKILL.md (what
sync-skills.sh and sync-skills.ps1 copy), must open its SKILL.md with YAML front matter -- a `---` line, YAML, a `---`
line -- whose `name` is the directory's name and whose `description` is a non-empty string: agents find a skill by its
name and pick it by its description. Both also keep to the Agent Skills specification's limits
(https://agentskills.io/specification), which agents other than Claude Code may enforce by skipping the skill: a
`name` of at most 64 lowercase letters, digits and single hyphens, and a `description` of at most 1024 characters. Run
from the repository's root, with PyYAML importable:
    python3 ci/skill-front-matter.py
"""

import pathlib
import re
import sys

import yaml

NAME_MAX = 64
NAME = re.compile(r"[a-z0-9]+(-[a-z0-9]+)*")
DESCRIPTION_MAX = 1024


def problems(skill_md: pathlib.Path) -> list[str]:
    lines = skill_md.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0].strip() != "---":
        return ["does not start with a `---` front matter line"]
    end = next((i for i, line in enumerate(lines[1:], 1) if line.strip() == "---"), None)
    if end is None:
        return ["has no closing `---` front matter line"]
    try:
        front = yaml.safe_load("\n".join(lines[1:end]))
    except yaml.YAMLError as error:
        return [f"front matter is not valid YAML: {error}"]
    if not isinstance(front, dict):
        return ["front matter is not a YAML mapping"]
    found = []
    folder = skill_md.parent.name
    name = front.get("name")
    if name != folder:
        found.append(f"`name` is {name!r}, not the folder's name {folder!r}")
    if not isinstance(name, str) or len(name) > NAME_MAX or not NAME.fullmatch(name):
        found.append(f"`name` {name!r} is not 1-{NAME_MAX} lowercase letters, digits and single hyphens")
    description = front.get("description")
    if not isinstance(description, str) or not description.strip():
        found.append("`description` is missing or empty")
    elif len(description) > DESCRIPTION_MAX:
        found.append(f"`description` is {len(description)} characters, over the limit of {DESCRIPTION_MAX}")
    return found


def main() -> int:
    skills = sorted(path / "SKILL.md" for path in pathlib.Path(".").iterdir() if (path / "SKILL.md").is_file())
    if not skills:
        print("ci/skill-front-matter.py: no skill found (a top-level directory with a SKILL.md)", file=sys.stderr)
        return 1
    failed = 0
    for skill_md in skills:
        found = problems(skill_md)
        for problem in found:
            print(f"{skill_md.as_posix()}: {problem}", file=sys.stderr)
        if found:
            failed += 1
        else:
            print(f"{skill_md.as_posix()}: name and description")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
