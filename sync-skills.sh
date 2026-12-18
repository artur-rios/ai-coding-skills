#!/bin/sh
# Mirrors the skills in this repository into the skill folders of your agents, on Linux and macOS (and Git Bash on
# Windows). sync-skills.ps1 is its twin for Windows PowerShell and PowerShell 7: the same options, .env and manifest,
# the same behaviour -- change both together.
#
# A skill is a top-level directory containing a SKILL.md; everything else in the repository is ignored. For each
# target folder the script:
#   1. copies every skill, replacing an older copy (a copy that is already identical is left alone);
#   2. removes the skills this repository used to ship but no longer does (renamed or merged ones), so they stop
#      competing for the same requests. Only a skill this repository shipped is removed -- its name is in the
#      target's manifest or in this repository's git history -- and only if its folder still holds a SKILL.md;
#      skills from other sources in the same folder are never touched;
#   3. writes .ai-coding-skills.manifest there, listing what it installed.
#
# The targets are the `<NAME>_SKILLS=<folder>` lines of .env (see .env.example). Without a .env they are:
#   CLAUDE_SKILLS=~/.claude/skills    Claude Code
#   AGENTS_SKILLS=~/.agents/skills    Codex, Gemini CLI, opencode and the other agents that read the shared folder
set -eu
# No pathname expansion, except where a loop turns it back on: names read from files are never globbed.
set -f

usage() {
  cat <<'EOF'
Usage: ./sync-skills.sh [--update] [--dry-run] [--target <NAME>]... [--env-file <path>]

Copies every skill in this repository to the agents' skill folders.

  --update           first fast-forward this clone from its upstream branch
                     (git pull --ff-only), then sync what it pulled
  --dry-run          show what would be copied and removed, change nothing
  --target <NAME>    sync only this target, e.g. --target CLAUDE_SKILLS
                     (repeatable; default: every target)
  --env-file <path>  read the targets from this file (default: .env next to
                     this script; without one, ~/.claude/skills and
                     ~/.agents/skills)
  -h, --help         show this help
EOF
}

die() {
  printf 'sync-skills.sh: %s\n' "$*" >&2
  exit 1
}

warn() {
  printf 'warning: %s\n' "$*" >&2
}

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
env_file="$script_dir/.env"
env_file_given=0
update=0
dry_run=0
targets=''
# Lives in each target folder. Agents only load directories that contain a SKILL.md, so a plain file next to them is
# never mistaken for a skill.
manifest_name='.ai-coding-skills.manifest'

while [ $# -gt 0 ]; do
  case $1 in
    --update) update=1 ;;
    --dry-run | --what-if) dry_run=1 ;;
    --target)
      [ $# -ge 2 ] || die '--target needs a name, e.g. --target CLAUDE_SKILLS'
      targets="$targets $2"
      shift
      ;;
    --target=*) targets="$targets ${1#*=}" ;;
    --env-file)
      [ $# -ge 2 ] || die '--env-file needs a path'
      env_file=$2
      env_file_given=1
      shift
      ;;
    --env-file=*)
      env_file=${1#*=}
      env_file_given=1
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
  shift
done

# A skill name, as the Agent Skills specification allows it: lowercase letters, digits and single hyphens. Anything
# else read from a manifest is ignored, so a damaged manifest can never point the removal outside the target folder.
is_skill_name() {
  case $1 in
    '' | -* | *- | *--* | *[!a-z0-9-]*) return 1 ;;
    *) return 0 ;;
  esac
}

# --update: pull, then hand over to the freshly pulled copy of this script, which may have changed.
if [ "$update" -eq 1 ]; then
  command -v git >/dev/null 2>&1 || die '--update needs git'
  status=$(git -C "$script_dir" status --porcelain --untracked-files=no) || die "--update needs a git clone: $script_dir is not one"
  [ -z "$status" ] || die "--update refuses to pull into a clone with uncommitted changes: $script_dir"
  if [ "$dry_run" -eq 1 ]; then
    echo "Would update $script_dir (git pull --ff-only)."
  else
    echo "Updating $script_dir (git pull --ff-only)..."
    git -C "$script_dir" pull --ff-only --quiet || die "git pull --ff-only failed in $script_dir"
    set --
    if [ "$env_file_given" -eq 1 ]; then
      set -- --env-file "$env_file"
    fi
    for key in $targets; do
      set -- "$@" --target "$key"
    done
    exec sh "$script_dir/sync-skills.sh" "$@"
  fi
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' INT TERM

# The targets, one `NAME<tab>folder` line each.
tab=$(printf '\t')
target_list="$work/targets"
: >"$target_list"
if [ -f "$env_file" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line=$(printf '%s' "$line" | tr -d '\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    case $line in '' | '#'*) continue ;; esac
    case $line in *=*) ;; *) continue ;; esac
    key=$(printf '%s' "${line%%=*}" | sed 's/[[:space:]]*$//')
    value=$(printf '%s' "${line#*=}" | sed 's/^[[:space:]]*//')
    case $value in
      \"*\")
        value=${value#\"}
        value=${value%\"}
        ;;
      \'*\')
        value=${value#\'}
        value=${value%\'}
        ;;
    esac
    case $key in *_SKILLS) printf '%s\t%s\n' "$key" "$value" >>"$target_list" ;; esac
  done <"$env_file"
elif [ "$env_file_given" -eq 1 ]; then
  die "env file not found: $env_file"
else
  echo "No .env next to the script: using the default targets."
  printf 'CLAUDE_SKILLS\t~/.claude/skills\nAGENTS_SKILLS\t~/.agents/skills\n' >"$target_list"
fi

for key in $targets; do
  if ! grep -q "^$key$tab" "$target_list"; then
    warn "$key is not a target (see .env.example) - skipping."
  fi
done

skills=''
set +f
for dir in "$script_dir"/*/; do
  [ -f "${dir}SKILL.md" ] || continue
  skills="$skills $(basename "$dir")"
done
set -f
[ -n "$skills" ] || die "no skills found in $script_dir (a skill is a directory containing SKILL.md)"

# Every skill name that has ever had a SKILL.md at the top of this repository, on any branch.
historic=''
if ! command -v git >/dev/null 2>&1; then
  warn 'git not found: retired skills are detected from the manifests only.'
elif paths=$(git -C "$script_dir" log --all --name-only --format= -- '*/SKILL.md' 2>/dev/null); then
  historic=$(printf '%s\n' "$paths" | grep -E '^[^/]+/SKILL\.md$' | cut -d/ -f1 | sort -u | tr '\n' ' ')
else
  warn 'could not read the git history: retired skills are detected from the manifests only.'
fi

count=0
for name in $skills; do
  count=$((count + 1))
done
echo "Skills found ($count):$skills"
[ "$dry_run" -eq 0 ] || echo "Dry run: nothing is changed."

sync_target() {
  key=$1
  root=$2

  echo ""
  echo "-> $key : $root"
  [ "$dry_run" -eq 1 ] || mkdir -p "$root"

  for name in $skills; do
    source="$script_dir/$name"
    destination="$root/$name"
    if [ -d "$destination" ] && [ ! -L "$destination" ] && diff -r "$source" "$destination" >/dev/null 2>&1; then
      echo "   = $name (unchanged)"
      continue
    fi
    if [ "$dry_run" -eq 0 ]; then
      rm -rf "$destination"
      cp -R "$source" "$destination"
    fi
    echo "   + $name"
  done

  # Retired = shipped by this repository once (manifest or git history), not shipped now.
  manifest="$root/$manifest_name"
  shipped="$historic"
  if [ -f "$manifest" ]; then
    shipped="$shipped $(tr -d '\r' <"$manifest" | grep -v '^[[:space:]]*#' | tr '\n' ' ' || true)"
  fi
  for name in $(printf '%s\n' $shipped | sort -u); do
    is_skill_name "$name" || continue
    case " $skills " in *" $name "*) continue ;; esac
    # Only a directory that still looks like a skill is removed.
    [ -f "$root/$name/SKILL.md" ] || continue
    [ "$dry_run" -eq 1 ] || rm -rf "${root:?}/$name"
    echo "   - $name (no longer in this repository)"
  done

  if [ "$dry_run" -eq 0 ]; then
    {
      echo "# Skills installed by $script_dir/sync-skills.sh. Do not edit;"
      echo '# the next sync uses this list to remove skills the repository no longer ships.'
      printf '%s\n' $skills
    } >"$manifest"
  fi
}

failed=0
while IFS="$tab" read -r key value <&3; do
  if [ -n "$targets" ]; then
    case " $targets " in *" $key "*) ;; *) continue ;; esac
  fi
  if [ -z "$value" ]; then
    warn "$key is empty in $env_file - skipping."
    continue
  fi
  case $value in
    '~') value=$HOME ;;
    '~/'*) value="$HOME/${value#"~/"}" ;;
  esac
  case $value in
    /*) ;;
    *)
      warn "$key=$value is not an absolute path on this system - skipping."
      continue
      ;;
  esac
  # In a subshell, with -e on: a failed copy stops this target, then the next one is tried. (-e would be ignored
  # inside the subshell if it were run as an `if` condition.)
  set +e
  (
    set -e
    sync_target "$key" "$value"
  )
  status=$?
  set -e
  if [ "$status" -ne 0 ]; then
    warn "$key failed: $value"
    failed=1
  fi
done 3<"$target_list"

echo ""
if [ "$failed" -eq 1 ]; then
  die 'done, with errors.'
fi
echo "Done."
