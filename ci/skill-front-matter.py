"""The skills part of the `lint` check (ci/lint.sh runs it): every skill, a top-level directory with a SKILL.md (what
sync-skills.ps1 copies), must open its SKILL.md with YAML front matter -- a `---` line, YAML, a `---` line -- whose
`name` is the directory's name and whose `description` is a non-empty string: agents find a skill by its name and pick
it by its description. Run from the repository's root, with PyYAML importable:
    python3 ci/skill-front-matter.py
"""

import pathlib
import sys

import yaml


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
    if front.get("name") != folder:
        found.append(f"`name` is {front.get('name')!r}, not the folder's name {folder!r}")
    description = front.get("description")
    if not isinstance(description, str) or not description.strip():
        found.append("`description` is missing or empty")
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
