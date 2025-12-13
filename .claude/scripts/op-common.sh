#!/usr/bin/env bash
# Common functions and variables for CC-OpFlow scripts
# Design note: shared utilities for all CC-OpFlow scripts

# =============================================================================
# Beijing Time Functions (统一北京时间格式)
# =============================================================================

# Get current Beijing time in standard format (YYYY-MM-DD HH:MM:SS)
get_beijing_time() {
    TZ='Asia/Shanghai' date '+%Y-%m-%d %H:%M:%S (%a)'
}

# Get Beijing time in ISO format (for JSON/log files)
get_beijing_time_iso() {
    TZ='Asia/Shanghai' date '+%Y-%m-%dT%H:%M:%S+08:00'
}

# Get Beijing time with Chinese day of week
get_beijing_time_full() {
    TZ='Asia/Shanghai' date '+%Y年%m月%d日 星期%u %H:%M:%S' | \
        sed 's/星期1/星期一/' | sed 's/星期2/星期二/' | \
        sed 's/星期3/星期三/' | sed 's/星期4/星期四/' | \
        sed 's/星期5/星期五/' | sed 's/星期6/星期六/' | \
        sed 's/星期7/星期日/'
}

# Get today's date in YYYYMMDD format
get_today_date() {
    TZ='Asia/Shanghai' date '+%Y%m%d'
}

# Get current week number in format W01, W02, etc.
get_week_number() {
    local start_date="${1:-$(get_today_date)}"
    TZ='Asia/Shanghai' date -j -f '%Y%m%d' "$start_date" '+W%V' 2>/dev/null || \
        TZ='Asia/Shanghai' date '+W%V'
}

# =============================================================================
# Repository and Path Functions
# =============================================================================

# Get repository root, with fallback for non-git repositories
get_repo_root() {
    if git rev-parse --show-toplevel >/dev/null 2>&1; then
        git rev-parse --show-toplevel
    else
        local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        (cd "$script_dir/../../.." && pwd)
    fi
}

# Get opflow workspace directory
get_opflow_dir() {
    local repo_root="${1:-$(get_repo_root)}"
    echo "$repo_root/opflow"
}

# Get campaigns directory
get_campaigns_dir() {
    local repo_root="${1:-$(get_repo_root)}"
    echo "$repo_root/opflow/campaigns"
}

# Get campaign directory by ID
get_campaign_dir() {
    local repo_root="$1"
    local camp_id="$2"
    echo "$repo_root/opflow/campaigns/$camp_id"
}

# Check if we have git available
has_git() {
    git rev-parse --show-toplevel >/dev/null 2>&1
}

# =============================================================================
# Campaign ID Management
# =============================================================================

# Validate campaign ID format
# Args: $1 - campaign ID to validate
# Returns: 0 if valid, 1 if invalid
validate_camp_id() {
    local camp_id="$1"

    if [[ -z "$camp_id" ]]; then
        echo "ERROR: Campaign ID cannot be empty" >&2
        return 1
    fi

    # Format: CAMP-XXX or CAMP-YYYYMMDD-XXX
    if [[ ! "$camp_id" =~ ^CAMP-[0-9A-Za-z]+(-[0-9A-Za-z]+)?$ ]]; then
        echo "ERROR: Invalid campaign ID format: $camp_id" >&2
        echo "Expected format: CAMP-XXX or CAMP-YYYYMMDD-XXX (e.g., CAMP-001 or CAMP-20251212-001)" >&2
        return 1
    fi

    return 0
}

# Get next available campaign ID
next_available_camp_id() {
    local repo_root="${1:-$(get_repo_root)}"
    local campaigns_dir="$repo_root/opflow/campaigns"
    local used_numbers="" width=3 candidate=1

    mkdir -p "$campaigns_dir"

    local nullglob_state
    nullglob_state=$(shopt -p nullglob)
    shopt -s nullglob

    for path in "$campaigns_dir"/CAMP-*; do
        [[ -d "$path" ]] || continue
        local name=$(basename "$path")
        [[ "$name" =~ ^CAMP-([0-9]+)$ ]] || continue
        local value=$((10#${BASH_REMATCH[1]}))
        used_numbers+=" $value"
    done

    eval "$nullglob_state"

    while [[ " $used_numbers " == *" $candidate "* ]]; do
        candidate=$((candidate + 1))
    done

    printf "CAMP-%0*d\n" "$width" "$candidate"
}

# Check if campaign ID is already in use
camp_id_in_use() {
    local repo_root="$1"
    local camp_id="$2"
    local camp_dir
    camp_dir=$(get_campaign_dir "$repo_root" "$camp_id")
    [[ -d "$camp_dir" ]]
}

# Get current campaign ID from environment or latest
get_current_camp_id() {
    # First check if OPFLOW_CAMP_ID environment variable is set
    if [[ -n "${OPFLOW_CAMP_ID:-}" ]]; then
        echo "$OPFLOW_CAMP_ID"
        return
    fi

    # For non-env workflows, try to find the latest campaign directory
    local repo_root=$(get_repo_root)
    local campaigns_dir="$repo_root/opflow/campaigns"

    if [[ -d "$campaigns_dir" ]]; then
        local latest_camp=""
        local highest=0

        for dir in "$campaigns_dir"/CAMP-*; do
            if [[ -d "$dir" ]]; then
                local dirname=$(basename "$dir")
                if [[ "$dirname" =~ ^CAMP-([0-9]+) ]]; then
                    local number="${BASH_REMATCH[1]}"
                    number=$((10#$number))
                    if [[ "$number" -gt "$highest" ]]; then
                        highest=$number
                        latest_camp="$dirname"
                    fi
                fi
            fi
        done

        if [[ -n "$latest_camp" ]]; then
            echo "$latest_camp"
            return
        fi
    fi

    echo ""  # No campaign ID found
}

# =============================================================================
# Content ID Management
# =============================================================================

# Validate content ID format
# Format: W01-POST-001, W02-THREAD-002, etc.
validate_content_id() {
    local content_id="$1"

    if [[ -z "$content_id" ]]; then
        echo "ERROR: Content ID cannot be empty" >&2
        return 1
    fi

    # Format: WXX-TYPE-XXX
    if [[ ! "$content_id" =~ ^W[0-9]{2}-(POST|THREAD|SHORT)-[0-9]{3}$ ]]; then
        echo "ERROR: Invalid content ID format: $content_id" >&2
        echo "Expected format: WXX-TYPE-XXX (e.g., W01-POST-001, W02-THREAD-002)" >&2
        return 1
    fi

    return 0
}

# Get content directory
get_content_dir() {
    local camp_dir="$1"
    local content_id="$2"
    echo "$camp_dir/content/$content_id"
}

# Get next content ID for a week
# Args: $1 - campaign dir, $2 - week (W01, W02), $3 - type (POST, THREAD, SHORT)
next_content_id() {
    local camp_dir="$1"
    local week="${2:-W01}"
    local content_type="${3:-POST}"
    local content_dir="$camp_dir/content"
    local candidate=1

    mkdir -p "$content_dir"

    local nullglob_state
    nullglob_state=$(shopt -p nullglob)
    shopt -s nullglob

    for path in "$content_dir"/${week}-${content_type}-*; do
        [[ -d "$path" ]] || continue
        local name=$(basename "$path")
        [[ "$name" =~ ^${week}-${content_type}-([0-9]{3})$ ]] || continue
        local value=$((10#${BASH_REMATCH[1]}))
        if [[ "$value" -ge "$candidate" ]]; then
            candidate=$((value + 1))
        fi
    done

    eval "$nullglob_state"

    printf "%s-%s-%03d\n" "$week" "$content_type" "$candidate"
}

# =============================================================================
# Directory Structure Functions
# =============================================================================

# Ensure opflow directory structure exists
ensure_opflow_dir() {
    local repo_root="$1"
    local opflow_dir="$repo_root/opflow"

    mkdir -p "$opflow_dir/campaigns"
}

# Create campaign directory structure
create_campaign_structure() {
    local camp_id="$1"
    local repo_root=$(get_repo_root)
    local camp_dir=$(get_campaign_dir "$repo_root" "$camp_id")

    mkdir -p "$camp_dir"/{content,analytics}

    echo "$camp_dir"
}

# Create content directory structure
create_content_structure() {
    local camp_dir="$1"
    local content_id="$2"
    local content_dir="$camp_dir/content/$content_id"

    mkdir -p "$content_dir/images"

    echo "$content_dir"
}

# =============================================================================
# Status File Functions
# =============================================================================

# Update op_status.json
# Args: $1 - camp_dir, $2 - field, $3 - value
update_op_status() {
    local camp_dir="$1"
    local field="$2"
    local value="$3"
    local status_file="$camp_dir/op_status.json"

    if [[ ! -f "$status_file" ]]; then
        echo "ERROR: Status file not found: $status_file" >&2
        return 1
    fi

    # Use Python for reliable JSON manipulation
    python3 - "$status_file" "$field" "$value" <<'PY'
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
field = sys.argv[2]
value = sys.argv[3]

data = json.loads(status_path.read_text(encoding="utf-8"))

# Handle nested fields like "content_stats.outline_done"
keys = field.split(".")
target = data
for key in keys[:-1]:
    target = target.setdefault(key, {})

# Try to convert to int if it's a number
try:
    value = int(value)
except ValueError:
    pass

target[keys[-1]] = value
data["updated_at"] = sys.argv[4] if len(sys.argv) > 4 else data.get("updated_at")

status_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
}

# Update updated_at timestamp in op_status.json
touch_op_status() {
    local camp_dir="$1"
    local status_file="$camp_dir/op_status.json"

    if [[ -f "$status_file" ]]; then
        local timestamp=$(get_beijing_time_iso)
        python3 - "$status_file" "$timestamp" <<'PY'
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
timestamp = sys.argv[2]

data = json.loads(status_path.read_text(encoding="utf-8"))
data["updated_at"] = timestamp

status_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
    fi
}

# Get field from op_status.json
get_op_status_field() {
    local camp_dir="$1"
    local field="$2"
    local status_file="$camp_dir/op_status.json"

    if [[ ! -f "$status_file" ]]; then
        echo ""
        return
    fi

    python3 - "$status_file" "$field" <<'PY'
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
field = sys.argv[2]

data = json.loads(status_path.read_text(encoding="utf-8"))

keys = field.split(".")
target = data
for key in keys:
    if isinstance(target, dict) and key in target:
        target = target[key]
    else:
        target = None
        break

if target is not None:
    print(target if not isinstance(target, (dict, list)) else json.dumps(target))
PY
}

# =============================================================================
# Event Logging Functions
# =============================================================================

# Log event to campaign execution log
# Args: $1 - camp_dir, $2 - event message
log_op_event() {
    local camp_dir="$1"
    local message="$2"
    local log_file="$camp_dir/EXECUTION_LOG.md"

    if [[ ! -f "$log_file" ]]; then
        # Initialize log file
        cat > "$log_file" <<EOF
# Execution Log

## Events

EOF
    fi

    echo "" >> "$log_file"
    echo "### $(get_beijing_time)" >> "$log_file"
    echo "$message" >> "$log_file"
}

# =============================================================================
# Utility Functions
# =============================================================================

# Convert arbitrary text to a lowercase slug
slugify() {
    local input="$1"
    if [[ -z "$input" ]]; then
        echo ""
        return
    fi

    local slug
    slug=$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')
    slug=$(printf '%s' "$slug" | sed 's/[^a-z0-9]/-/g')
    slug=$(echo "$slug" | sed 's/-\{2,\}/-/g; s/^-//; s/-$//')

    echo "$slug"
}

# Check if file exists and display status
check_file() {
    [[ -f "$1" ]] && echo "  ✓ $2" || echo "  ✗ $2"
}

# Check if directory exists and is not empty
check_dir() {
    [[ -d "$1" && -n $(ls -A "$1" 2>/dev/null) ]] && echo "  ✓ $2" || echo "  ✗ $2"
}

# Color output helpers
color_red() { echo -e "\033[0;31m$1\033[0m"; }
color_green() { echo -e "\033[0;32m$1\033[0m"; }
color_yellow() { echo -e "\033[0;33m$1\033[0m"; }
color_blue() { echo -e "\033[0;34m$1\033[0m"; }
color_bold() { echo -e "\033[1m$1\033[0m"; }

# =============================================================================
# Paths Helper
# =============================================================================

# Get all campaign paths for current context
# Outputs shell variables for sourcing with eval
get_campaign_paths() {
    local repo_root=$(get_repo_root)
    local camp_id=$(get_current_camp_id)
    local has_git_repo="false"

    if has_git; then
        has_git_repo="true"
    fi

    local camp_dir=$(get_campaign_dir "$repo_root" "$camp_id")

    cat <<EOF
REPO_ROOT='$repo_root'
CAMP_ID='$camp_id'
HAS_GIT='$has_git_repo'
OPFLOW_DIR='$repo_root/opflow'
CAMP_DIR='$camp_dir'
RESEARCH_FILE='$camp_dir/RESEARCH.md'
STRATEGY_FILE='$camp_dir/STRATEGY.md'
CALENDAR_FILE='$camp_dir/CALENDAR.md'
TASKS_FILE='$camp_dir/TASKS.md'
CONTENT_DIR='$camp_dir/content'
ANALYTICS_DIR='$camp_dir/analytics'
LOG_FILE='$camp_dir/EXECUTION_LOG.md'
STATUS_FILE='$camp_dir/op_status.json'
BRAND_VOICE_FILE='$repo_root/opflow/BRAND_VOICE.md'
WRITING_STYLE_FILE='$repo_root/opflow/WRITING_STYLE.md'
VISUAL_STYLE_FILE='$repo_root/opflow/VISUAL_STYLE.md'
EOF
}

# =============================================================================
# Platform Helpers
# =============================================================================

# Get platform-specific character limits
get_platform_char_limit() {
    local platform="$1"
    case "$platform" in
        twitter)
            echo "280"
            ;;
        jike)
            echo "1000"
            ;;
        xiaohongshu)
            echo "1000"
            ;;
        blog)
            echo "10000"
            ;;
        *)
            echo "1000"
            ;;
    esac
}

# Get platform-specific image ratios
get_platform_image_ratio() {
    local platform="$1"
    case "$platform" in
        twitter)
            echo "16:9"
            ;;
        jike)
            echo "16:9|4:3|1:1"
            ;;
        xiaohongshu)
            echo "3:4|1:1"
            ;;
        blog)
            echo "16:9"
            ;;
        *)
            echo "16:9"
            ;;
    esac
}
