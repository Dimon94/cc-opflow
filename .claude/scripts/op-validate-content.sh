#!/usr/bin/env bash

# Validate content for CC-OpFlow
#
# This script validates content against OpFlow constitution rules.
# Checks for anxiety-inducing language, FOMO tactics, and quality standards.
#
# Usage: ./validate-content.sh [CONTENT_PATH] [OPTIONS]
#
# ARGUMENTS:
#   CONTENT_PATH        Path to content file or directory
#
# OPTIONS:
#   --camp-id ID        Campaign ID
#   --content-id ID     Content ID (e.g., W01-POST-001)
#   --strict            Fail on warnings (default: only fail on errors)
#   --json              Output in JSON format
#   --help, -h          Show help message

set -e

CONTENT_PATH=""
CAMP_ID=""
CONTENT_ID=""
STRICT=false
JSON_MODE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --camp-id)
            CAMP_ID="$2"
            shift 2
            ;;
        --content-id)
            CONTENT_ID="$2"
            shift 2
            ;;
        --strict)
            STRICT=true
            shift
            ;;
        --json)
            JSON_MODE=true
            shift
            ;;
        --help|-h)
            cat << 'EOF'
Usage: validate-content.sh [CONTENT_PATH] [OPTIONS]

Validate content against CC-OpFlow constitution rules.

ARGUMENTS:
  CONTENT_PATH        Path to content file or directory

OPTIONS:
  --camp-id ID        Campaign ID
  --content-id ID     Content ID (e.g., W01-POST-001)
  --strict            Fail on warnings (default: only fail on errors)
  --json              Output in JSON format
  --help, -h          Show this help message

VALIDATION RULES (Constitution Article II):
  - No anxiety-inducing language (不看后悔, 弯道超车, etc.)
  - No FOMO tactics (错过就没有了, 最后机会, etc.)
  - No clickbait titles (震惊！, 竟然！, etc.)
  - No exaggerated claims (一夜暴富, 财务自由, etc.)

EXAMPLES:
  # Validate specific file
  ./validate-content.sh ./content/DRAFT.md

  # Validate content package
  ./validate-content.sh --camp-id CAMP-001 --content-id W01-POST-001

  # Strict mode (fail on warnings)
  ./validate-content.sh ./content/DRAFT.md --strict

EOF
            exit 0
            ;;
        -*)
            echo "ERROR: Unknown option '$1'. Use --help for usage information." >&2
            exit 1
            ;;
        *)
            if [[ -z "$CONTENT_PATH" ]]; then
                CONTENT_PATH="$1"
            else
                echo "ERROR: Too many arguments. Use --help for usage information." >&2
                exit 1
            fi
            shift
            ;;
    esac
done

# Source common functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/op-common.sh"
REPO_ROOT=$(get_repo_root)

# Resolve content path
if [[ -z "$CONTENT_PATH" ]]; then
    if [[ -n "$CAMP_ID" && -n "$CONTENT_ID" ]]; then
        CAMP_DIR=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")
        CONTENT_PATH="$CAMP_DIR/content/$CONTENT_ID"
    else
        echo "ERROR: Either CONTENT_PATH or --camp-id + --content-id must be provided" >&2
        exit 1
    fi
fi

# Check if path exists
if [[ ! -e "$CONTENT_PATH" ]]; then
    echo "ERROR: Content path does not exist: $CONTENT_PATH" >&2
    exit 1
fi

# Define forbidden patterns (Constitution Article II)
# Anxiety-inducing language
ANXIETY_PATTERNS=(
    "不看后悔"
    "错过就没有了"
    "最后机会"
    "限时"
    "弯道超车"
    "内卷必备"
    "快速成功"
    "一夜暴富"
    "财务自由"
    "躺赚"
    "被动收入"
)

# Clickbait patterns
CLICKBAIT_PATTERNS=(
    "震惊！"
    "竟然！"
    "居然！"
    "万万没想到"
    "别人都在用"
    "99%的人不知道"
    "必须学会"
    "不学就亏了"
)

# FOMO patterns
FOMO_PATTERNS=(
    "再不.*就晚了"
    "最后.*名额"
    "仅剩.*位"
    "今天.*结束"
    "倒计时"
)

# Initialize counters
ERRORS=0
WARNINGS=0
ERROR_DETAILS=()
WARNING_DETAILS=()

# Function to check content
check_content() {
    local file="$1"
    local content
    content=$(cat "$file" 2>/dev/null || echo "")

    # Skip if file has @skip-tone-check marker
    if echo "$content" | grep -q "@skip-tone-check"; then
        return
    fi

    local filename=$(basename "$file")

    # Check anxiety patterns (ERROR level)
    for pattern in "${ANXIETY_PATTERNS[@]}"; do
        if echo "$content" | grep -q "$pattern"; then
            ERRORS=$((ERRORS + 1))
            ERROR_DETAILS+=("$filename: Found forbidden phrase '$pattern' (Constitution Article II)")
        fi
    done

    # Check clickbait patterns (ERROR level)
    for pattern in "${CLICKBAIT_PATTERNS[@]}"; do
        if echo "$content" | grep -q "$pattern"; then
            ERRORS=$((ERRORS + 1))
            ERROR_DETAILS+=("$filename: Found clickbait phrase '$pattern' (Constitution Article II)")
        fi
    done

    # Check FOMO patterns (WARNING level)
    for pattern in "${FOMO_PATTERNS[@]}"; do
        if echo "$content" | grep -qE "$pattern"; then
            WARNINGS=$((WARNINGS + 1))
            WARNING_DETAILS+=("$filename: Found potential FOMO phrase matching '$pattern'")
        fi
    done

    # Check for placeholder markers (WARNING level)
    if echo "$content" | grep -qE "\[TODO\]|\[待填充\]|\[placeholder\]"; then
        WARNINGS=$((WARNINGS + 1))
        WARNING_DETAILS+=("$filename: Found placeholder markers")
    fi

    # Check for empty sections (WARNING level)
    if echo "$content" | grep -qE "^##.*$" && echo "$content" | grep -qE "^##[^#]*$\n*$"; then
        WARNINGS=$((WARNINGS + 1))
        WARNING_DETAILS+=("$filename: Found empty sections")
    fi
}

# Process files
FILES_CHECKED=0

if [[ -d "$CONTENT_PATH" ]]; then
    # Check all markdown files in directory
    while IFS= read -r -d '' file; do
        check_content "$file"
        FILES_CHECKED=$((FILES_CHECKED + 1))
    done < <(find "$CONTENT_PATH" -name "*.md" -type f -print0)
else
    # Check single file
    check_content "$CONTENT_PATH"
    FILES_CHECKED=1
fi

# Determine result
RESULT="PASS"
if [[ $ERRORS -gt 0 ]]; then
    RESULT="FAIL"
elif [[ $WARNINGS -gt 0 && $STRICT == true ]]; then
    RESULT="FAIL"
elif [[ $WARNINGS -gt 0 ]]; then
    RESULT="WARN"
fi

# Output results
if $JSON_MODE; then
    # Convert arrays to JSON
    ERROR_JSON="[]"
    WARNING_JSON="[]"

    if [[ ${#ERROR_DETAILS[@]} -gt 0 ]]; then
        ERROR_JSON=$(printf '%s\n' "${ERROR_DETAILS[@]}" | python3 -c "import sys,json; print(json.dumps([line.strip() for line in sys.stdin.readlines()]))")
    fi

    if [[ ${#WARNING_DETAILS[@]} -gt 0 ]]; then
        WARNING_JSON=$(printf '%s\n' "${WARNING_DETAILS[@]}" | python3 -c "import sys,json; print(json.dumps([line.strip() for line in sys.stdin.readlines()]))")
    fi

    cat <<EOF
{
  "result": "$RESULT",
  "files_checked": $FILES_CHECKED,
  "errors": $ERRORS,
  "warnings": $WARNINGS,
  "error_details": $ERROR_JSON,
  "warning_details": $WARNING_JSON,
  "content_path": "$CONTENT_PATH"
}
EOF
else
    echo "=== Content Validation Report ==="
    echo ""
    echo "Path:           $CONTENT_PATH"
    echo "Files Checked:  $FILES_CHECKED"
    echo "Result:         $RESULT"
    echo ""

    if [[ $ERRORS -gt 0 ]]; then
        echo "❌ ERRORS ($ERRORS):"
        for detail in "${ERROR_DETAILS[@]}"; do
            echo "   - $detail"
        done
        echo ""
    fi

    if [[ $WARNINGS -gt 0 ]]; then
        echo "⚠️  WARNINGS ($WARNINGS):"
        for detail in "${WARNING_DETAILS[@]}"; do
            echo "   - $detail"
        done
        echo ""
    fi

    if [[ "$RESULT" == "PASS" ]]; then
        echo "✅ All checks passed!"
    elif [[ "$RESULT" == "WARN" ]]; then
        echo "⚠️  Passed with warnings. Review recommended."
    else
        echo "❌ Validation failed. Please fix errors before proceeding."
        echo ""
        echo "Reference: .claude/constitution/op-constitution.md Article II"
    fi
fi

# Exit with appropriate code
if [[ "$RESULT" == "FAIL" ]]; then
    exit 1
fi

exit 0
