#!/usr/bin/env bash
set -euo pipefail

ready=0
feature_directory=""

usage() {
    echo "Usage: validate-sdd.sh [--ready] <feature-directory>"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --ready) ready=1; shift ;;
        -h|--help) usage; exit 0 ;;
        -*)
            echo "Unknown argument: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ -n "$feature_directory" ]]; then
                echo "Only one feature directory may be supplied." >&2
                exit 2
            fi
            feature_directory="$1"
            shift
            ;;
    esac
done

if [[ -z "$feature_directory" ]]; then
    usage >&2
    exit 2
fi
if [[ ! -d "$feature_directory" ]]; then
    echo "Feature directory does not exist: $feature_directory" >&2
    exit 1
fi

errors=()
required_files=(requirements.md sdd.md implementation-plan.md test-evidence.md)

add_error() {
    errors+=("$1")
}

require_heading() {
    local file="$1"
    local heading="$2"
    if ! grep -Fqx -- "$heading" "$feature_directory/$file"; then
        add_error "$file is missing heading: $heading"
    fi
}

for file in "${required_files[@]}"; do
    if [[ ! -f "$feature_directory/$file" ]]; then
        add_error "Missing required file: $file"
    fi
done

if [[ "${#errors[@]}" -eq 0 ]]; then
    require_heading requirements.md "## Problem"
    require_heading requirements.md "## Desired outcome"
    require_heading requirements.md "## Scope"
    require_heading requirements.md "## Acceptance criteria"
    require_heading requirements.md "## Constraints and protected boundaries"
    require_heading requirements.md "## Approval"

    require_heading sdd.md "## Proposed design"
    require_heading sdd.md "## Technical contracts"
    require_heading sdd.md "## Security and privacy"
    require_heading sdd.md "## Test strategy"
    require_heading sdd.md "## Risks"

    require_heading implementation-plan.md "## Do not modify"
    require_heading implementation-plan.md "## Slices"
    require_heading implementation-plan.md "## Required checks"
    require_heading implementation-plan.md "## Rollout and rollback"

    require_heading test-evidence.md "## Acceptance-criterion evidence"
    require_heading test-evidence.md "## Executed checks"
    require_heading test-evidence.md "## Unrun checks"
    require_heading test-evidence.md "## Residual risks and limitations"
    require_heading test-evidence.md "## Human-review summary"
fi

if [[ "$ready" -eq 1 && "${#errors[@]}" -eq 0 ]]; then
    requirements="$feature_directory/requirements.md"
    sdd="$feature_directory/sdd.md"
    plan="$feature_directory/implementation-plan.md"
    evidence="$feature_directory/test-evidence.md"

    grep -Eq '^- Status: approved[[:space:]]*$' "$requirements" ||
        add_error "requirements.md must contain exactly '- Status: approved'."
    grep -Eq '^- Gate: ready-for-human[[:space:]]*$' "$evidence" ||
        add_error "test-evidence.md must contain exactly '- Gate: ready-for-human'."

    if grep -Eqi '(^|[^[:alnum:]_])(TBD|TODO)($|[^[:alnum:]_])|\{\{[A-Z0-9_]+\}\}' "$requirements" "$sdd" "$plan" "$evidence"; then
        add_error "Required documents still contain TBD, TODO, or template placeholders."
    fi
    if grep -Eq '^- \[ \] AC-[0-9]+:' "$requirements"; then
        add_error "One or more acceptance criteria remain unchecked."
    fi
    if grep -Eq '^- \[ \] ' "$plan"; then
        add_error "One or more required checks remain unchecked."
    fi
    if grep -Eqi '\|[[:space:]]*(not-run|failed)[[:space:]]*\|' "$evidence"; then
        add_error "Test evidence contains a not-run or failed result."
    fi
    if ! grep -Eq '\|[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]]*\|.+\|[[:space:]]*0[[:space:]]*\|[[:space:]]*pass(ed)?[[:space:]]*\|' "$evidence"; then
        add_error "Test evidence must record at least one passed command with exit code 0."
    fi
fi

if [[ "${#errors[@]}" -gt 0 ]]; then
    echo "SDD validation failed:" >&2
    printf -- '- %s\n' "${errors[@]}" >&2
    exit 1
fi

if [[ "$ready" -eq 1 ]]; then
    echo "PASS: ready-for-human gate is valid for $feature_directory"
else
    echo "PASS: document structure is valid for $feature_directory"
fi
