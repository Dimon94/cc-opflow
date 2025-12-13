#!/usr/bin/env bash

# Create new campaign structure for CC-OpFlow
#
# This script initializes a new campaign directory structure.
# Design note: follow the same "fail fast" scaffolding pattern used across this repo.
#
# Usage: ./create-campaign.sh [CAMP_ID] [OPTIONS]
#
# ARGUMENTS:
#   CAMP_ID             Campaign ID (CAMP-XXX format)
#                       Optional if --auto-id mode is used
#
# OPTIONS:
#   --name NAME         Campaign name (e.g., "Q1-BuildInPublic")
#   --topic TOPIC       Campaign topic (e.g., "独立开发效率工具")
#   --duration WEEKS    Campaign duration in weeks (default: 2)
#   --platforms PLATS   Target platforms (comma-separated, default: twitter,jike)
#   --interactive, -i   Interactive mode (prompts for inputs)
#   --json              Output in JSON format
#   --auto-id           Auto-select next available CAMP-ID
#   --help, -h          Show help message
#
# EXAMPLES:
#   # Create campaign with name and topic
#   ./create-campaign.sh CAMP-001 --name "Q1-BuildInPublic" --topic "独立开发"
#
#   # Interactive mode
#   ./create-campaign.sh --interactive
#
#   # JSON output for automation
#   ./create-campaign.sh CAMP-001 --name "Launch" --topic "产品发布" --json

set -e

# Parse command line arguments
CAMP_ID=""
CAMP_NAME=""
TOPIC=""
DURATION="2"
PLATFORMS="twitter,jike"
INTERACTIVE=false
JSON_MODE=false
AUTO_ID=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --name)
            CAMP_NAME="$2"
            shift 2
            ;;
        --topic)
            TOPIC="$2"
            shift 2
            ;;
        --duration)
            DURATION="$2"
            shift 2
            ;;
        --platforms)
            PLATFORMS="$2"
            shift 2
            ;;
        --interactive|-i)
            INTERACTIVE=true
            shift
            ;;
        --json)
            JSON_MODE=true
            shift
            ;;
        --auto-id)
            AUTO_ID=true
            shift
            ;;
        --help|-h)
            cat << 'EOF'
Usage: create-campaign.sh [CAMP_ID] [OPTIONS]

Create new campaign structure for CC-OpFlow.

ARGUMENTS:
  CAMP_ID             Campaign ID (CAMP-XXX format)
                      Optional if --auto-id mode is used

OPTIONS:
  --name NAME         Campaign name (e.g., "Q1-BuildInPublic")
  --topic TOPIC       Campaign topic (e.g., "独立开发效率工具")
  --duration WEEKS    Campaign duration in weeks (default: 2)
  --platforms PLATS   Target platforms (comma-separated, default: twitter,jike)
  --interactive, -i   Interactive mode (prompts for inputs)
  --json              Output results in JSON format
  --auto-id           Auto-select next available CAMP-ID
  --help, -h          Show this help message

EXAMPLES:
  # Create campaign with name and topic
  ./create-campaign.sh CAMP-001 --name "Q1-BuildInPublic" --topic "独立开发"

  # Interactive mode
  ./create-campaign.sh --interactive

  # JSON output
  ./create-campaign.sh CAMP-001 --name "Launch" --topic "产品发布" --json

STRUCTURE CREATED:
  opflow/campaigns/CAMP-XXX/
  ├── op_status.json       # Status tracking
  ├── EXECUTION_LOG.md     # Event log
  ├── content/             # Content packages
  └── analytics/           # Analytics reports

WORKFLOW:
  1. /op-research  - Generate RESEARCH.md
  2. /op-calendar  - Generate CALENDAR.md & TASKS.md
  3. /op-outline   - Create content outlines
  4. /op-draft     - Write content drafts
  5. /op-image     - Generate image prompts
  6. /op-review    - Review and approve

EOF
            exit 0
            ;;
        -*)
            echo "ERROR: Unknown option '$1'. Use --help for usage information." >&2
            exit 1
            ;;
        *)
            if [[ -z "$CAMP_ID" ]]; then
                CAMP_ID="$1"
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

# Ensure opflow directory exists
ensure_opflow_dir "$REPO_ROOT"

# Interactive mode
if $INTERACTIVE; then
    if ! $JSON_MODE; then
        echo "=== 创建新运营活动 ==="
        echo ""
    fi

    # Prompt for campaign ID if not provided
    if [[ -z "$CAMP_ID" ]]; then
        suggested_camp_id=$(next_available_camp_id "$REPO_ROOT")
        read -p "活动 ID (CAMP-XXX) [${suggested_camp_id}]: " input_camp_id
        input_camp_id=$(echo "${input_camp_id}" | tr '[:lower:]' '[:upper:]')
        if [[ -z "$input_camp_id" ]]; then
            AUTO_ID=true
            CAMP_ID="$suggested_camp_id"
        else
            CAMP_ID="$input_camp_id"
        fi
    fi

    # Prompt for name if not provided
    if [[ -z "$CAMP_NAME" ]]; then
        read -p "活动名称 (e.g., Q1-BuildInPublic): " CAMP_NAME
    fi

    # Prompt for topic
    if [[ -z "$TOPIC" ]]; then
        read -p "主题 (e.g., 独立开发效率工具): " TOPIC
    fi

    # Prompt for duration
    read -p "持续周数 (default: 2): " input_duration
    if [[ -n "$input_duration" ]]; then
        DURATION="$input_duration"
    fi

    # Prompt for platforms
    read -p "目标平台 (default: twitter,jike): " input_platforms
    if [[ -n "$input_platforms" ]]; then
        PLATFORMS="$input_platforms"
    fi
fi

# Ensure campaign ID is set, auto-select when allowed
if [[ -z "$CAMP_ID" ]]; then
    AUTO_ID=true
    CAMP_ID=$(next_available_camp_id "$REPO_ROOT")
    if [[ -z "$CAMP_ID" ]]; then
        echo "ERROR: Unable to determine next campaign ID" >&2
        exit 1
    fi
    if ! $JSON_MODE; then
        echo "Auto-selected campaign ID: $CAMP_ID" >&2
    fi
fi

# Normalize campaign ID to uppercase
CAMP_ID=$(echo "$CAMP_ID" | tr '[:lower:]' '[:upper:]')

# Validate campaign ID format
validate_camp_id "$CAMP_ID" || exit 1

# Resolve conflicts when campaign ID already exists
if camp_id_in_use "$REPO_ROOT" "$CAMP_ID"; then
    if $AUTO_ID; then
        original_camp_id="$CAMP_ID"
        while camp_id_in_use "$REPO_ROOT" "$CAMP_ID"; do
            next_candidate=$(next_available_camp_id "$REPO_ROOT")
            if [[ "$next_candidate" == "$CAMP_ID" ]]; then
                next_candidate="CAMP-$(date +%Y%m%d%H%M%S)"
            fi
            CAMP_ID="$next_candidate"
        done
        if [[ "$CAMP_ID" != "$original_camp_id" ]] && ! $JSON_MODE; then
            echo "Campaign ID in use; switched to $CAMP_ID" >&2
        fi
    else
        suggested_camp_id=$(next_available_camp_id "$REPO_ROOT")
        conflict_dir=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")
        echo "ERROR: Campaign directory already exists: $conflict_dir" >&2
        if [[ "$suggested_camp_id" != "$CAMP_ID" ]]; then
            echo "Suggested next available ID: $suggested_camp_id" >&2
        fi
        exit 1
    fi
fi

# Get campaign directory
CAMP_DIR=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")

# Create directory structure
if ! $JSON_MODE; then
    echo "Creating campaign structure at $CAMP_DIR..." >&2
fi

# Create directories
mkdir -p "$CAMP_DIR"/{content,analytics}

# Initialize op_status.json
cat > "$CAMP_DIR/op_status.json" <<EOF
{
  "camp_id": "$CAMP_ID",
  "camp_name": "${CAMP_NAME:-"To be defined"}",
  "topic": "${TOPIC:-""}",
  "status": "initialized",
  "created_at": "$(get_beijing_time_iso)",
  "updated_at": "$(get_beijing_time_iso)",
  "phases_completed": ["init"],
  "current_phase": "research",
  "next_action": "/op-research to generate research report",
  "duration_weeks": $DURATION,
  "platforms": "$(echo $PLATFORMS | tr ',' ' ')",
  "content_stats": {
    "total_planned": 0,
    "outline_done": 0,
    "draft_done": 0,
    "image_done": 0,
    "review_passed": 0,
    "published": 0
  },
  "documents": {
    "research": null,
    "strategy": null,
    "calendar": null,
    "tasks": null
  }
}
EOF

# Initialize EXECUTION_LOG.md
cat > "$CAMP_DIR/EXECUTION_LOG.md" <<EOF
# Execution Log: $CAMP_ID

**活动名称**: ${CAMP_NAME:-"To be defined"}
**主题**: ${TOPIC:-"To be defined"}
**创建时间**: $(get_beijing_time_full)
**持续周数**: $DURATION
**目标平台**: $PLATFORMS

## Events

### $(get_beijing_time)
Campaign structure initialized

EOF

if [[ -n "$CAMP_NAME" ]]; then
    log_op_event "$CAMP_DIR" "Name: $CAMP_NAME"
fi

if [[ -n "$TOPIC" ]]; then
    log_op_event "$CAMP_DIR" "Topic: $TOPIC"
fi

# Create README.md for the campaign
cat > "$CAMP_DIR/README.md" <<EOF
# $CAMP_ID: ${CAMP_NAME:-"To be defined"}

**Status**: Initialized
**Created**: $(get_beijing_time_full)
**Duration**: $DURATION weeks
**Platforms**: $PLATFORMS

## Topic
${TOPIC:-"To be defined"}

## Documents

### Strategy Phase
- [ ] RESEARCH.md - 选题调研报告
- [ ] STRATEGY.md - 运营策略 (可选)
- [ ] CALENDAR.md - 内容日历
- [ ] TASKS.md - 执行任务

### Content Phase
- [ ] content/W01-POST-XXX/ - 第一周内容
- [ ] content/W02-POST-XXX/ - 第二周内容

### Review Phase
- [ ] analytics/ANALYTICS_REPORT.md - 数据分析报告

## Workflow

1. **Research**: /op-research → 生成 RESEARCH.md
2. **Calendar**: /op-calendar → 生成 CALENDAR.md + TASKS.md
3. **Content Loop**:
   - /op-outline → 创建大纲
   - /op-draft → 撰写正文
   - /op-image → 生成配图提示词
   - /op-review → 审核内容
4. **Analytics**: 收集发布数据，生成报告

## Project-Level SSOT

Before creating content, ensure these project-level files exist:
- opflow/BRAND_VOICE.md - 品牌声音定义
- opflow/WRITING_STYLE.md - 写作风格规范
- opflow/VISUAL_STYLE.md - 视觉风格指南

Run /op-brand, /op-style, /op-visual to generate if missing.

EOF

# Set environment variable
export OPFLOW_CAMP_ID="$CAMP_ID"

# Output results
if $JSON_MODE; then
    printf '{"camp_id":"%s","camp_name":"%s","camp_dir":"%s","topic":"%s","duration":%s,"platforms":"%s","created_at":"%s"}\n' \
        "$CAMP_ID" \
        "${CAMP_NAME:-""}" \
        "$CAMP_DIR" \
        "${TOPIC:-""}" \
        "$DURATION" \
        "$PLATFORMS" \
        "$(get_beijing_time_iso)"
else
    echo ""
    echo "✅ Campaign structure created successfully!"
    echo ""
    echo "Campaign ID:       $CAMP_ID"
    if [[ -n "$CAMP_NAME" ]]; then
        echo "Name:              $CAMP_NAME"
    fi
    if [[ -n "$TOPIC" ]]; then
        echo "Topic:             $TOPIC"
    fi
    echo "Directory:         $CAMP_DIR"
    echo "Duration:          $DURATION weeks"
    echo "Platforms:         $PLATFORMS"
    echo ""
    echo "Next Steps:"
    echo "  1. Ensure project-level SSOT files exist (BRAND_VOICE.md, WRITING_STYLE.md, VISUAL_STYLE.md)"
    echo "  2. Run /op-research \"$CAMP_ID|$TOPIC\" to generate research report"
    echo "  3. Run /op-calendar \"$CAMP_ID|${DURATION}周\" to generate content calendar"
    echo "  4. Start content creation with /op-outline, /op-draft, /op-image, /op-review"
    echo ""
fi
