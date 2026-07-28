#!/usr/bin/env bash
set -euo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(CDPATH= cd -- "$script_dir/.." && pwd)"
template_root="$repo_root/templates"
output_root="$repo_root/specs"

feature_id=""
title=""
requester=""
problem=""
users=""
outcome=""
in_scope=""
out_of_scope=""
constraints=""
non_interactive=0
force=0

usage() {
    cat <<'EOF'
Usage: init-sdd.sh [options]

Options:
  --feature-id VALUE       Lowercase letters, numbers, and hyphens
  --title VALUE            Feature title
  --requester VALUE        Requester or owner
  --problem VALUE          Current problem
  --users VALUE            Affected users and current behavior
  --outcome VALUE          Observable successful outcome
  --in-scope VALUE         Included scope
  --out-of-scope VALUE     Explicit exclusion
  --constraints VALUE      Important constraints
  --output-root PATH       Parent directory for feature workspaces
  --non-interactive        Use defaults for omitted values
  --force                  Overwrite generated documents
  -h, --help               Show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --feature-id|--title|--requester|--problem|--users|--outcome|--in-scope|--out-of-scope|--constraints|--output-root)
            [[ $# -ge 2 ]] || { echo "Missing value for $1" >&2; exit 2; }
            key="${1#--}"
            key="${key//-/_}"
            printf -v "$key" '%s' "$2"
            shift 2
            ;;
        --non-interactive) non_interactive=1; shift ;;
        --force) force=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
    esac
done

read_value() {
    local current="$1"
    local prompt="$2"
    local default="$3"
    local value

    if [[ -n "$current" ]]; then
        printf '%s' "$current"
        return
    fi
    if [[ "$non_interactive" -eq 1 ]]; then
        printf '%s' "$default"
        return
    fi

    read -r -p "$prompt [$default]: " value
    printf '%s' "${value:-$default}"
}

escape_sed_replacement() {
    printf '%s' "$1" | sed 's/[\/&\]/\\&/g'
}

render_template() {
    local source="$1"
    local destination="$2"
    local rendered
    rendered="$(cat -- "$source")"

    local key value escaped
    for key in FEATURE_ID TITLE REQUESTER DATE PROBLEM USERS OUTCOME IN_SCOPE OUT_OF_SCOPE CONSTRAINTS; do
        value="${!key}"
        escaped="$(escape_sed_replacement "$value")"
        rendered="$(printf '%s' "$rendered" | sed "s/{{${key}}}/${escaped}/g")"
    done
    printf '%s\n' "$rendered" > "$destination"
}

echo "Agentic SDD feature initializer"
echo "The generated requirement remains draft until a human approves it."

feature_id="$(read_value "$feature_id" "Feature ID (lowercase letters, numbers, hyphens)" "001-example")"
title="$(read_value "$title" "Feature title" "Example feature")"
requester="$(read_value "$requester" "Requester or owner" "TBD")"
problem="$(read_value "$problem" "What problem happens today?" "TBD")"
users="$(read_value "$users" "Who is affected and what is the current behavior?" "TBD")"
outcome="$(read_value "$outcome" "What observable outcome counts as success?" "TBD")"
in_scope="$(read_value "$in_scope" "What is in scope?" "TBD")"
out_of_scope="$(read_value "$out_of_scope" "What is explicitly out of scope?" "TBD")"
constraints="$(read_value "$constraints" "Important interface, data, security, deadline, or compatibility constraints" "TBD")"

if [[ ! "$feature_id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "Feature ID must contain lowercase letters, numbers, and single hyphens only." >&2
    exit 2
fi

FEATURE_ID="$feature_id"
TITLE="$title"
REQUESTER="$requester"
DATE="$(date +%F)"
PROBLEM="$problem"
USERS="$users"
OUTCOME="$outcome"
IN_SCOPE="$in_scope"
OUT_OF_SCOPE="$out_of_scope"
CONSTRAINTS="$constraints"

feature_directory="$output_root/$feature_id"
if [[ -e "$feature_directory" && "$force" -ne 1 ]]; then
    echo "Feature directory already exists: $feature_directory. Use --force to overwrite generated documents." >&2
    exit 1
fi
mkdir -p -- "$feature_directory"

for file in requirements.md sdd.md implementation-plan.md test-evidence.md; do
    destination="$feature_directory/$file"
    if [[ -e "$destination" && "$force" -ne 1 ]]; then
        echo "Refusing to overwrite existing file: $destination" >&2
        exit 1
    fi
    render_template "$template_root/$file" "$destination"
done

echo
echo "Created: $feature_directory"
echo "Next:"
echo "1. Ask an agent to refine requirements.md with you."
echo "2. Change 'Status: draft' to 'Status: approved' only after human confirmation."
echo "3. Complete the SDD and plan before implementation."
echo "4. Run ./scripts/validate-sdd.sh --ready \"$feature_directory\" before proposing a PR."
