#!/usr/bin/env bash

# Create content directory structure for CC-OpFlow
#
# This script initializes a content package directory.
#
# Usage: ./create-content.sh [OPTIONS]
#
# OPTIONS:
#   --camp-id ID        Campaign ID
#   --content-id ID     Content ID (e.g., W01-POST-001)
#   --auto-id           Auto-generate content ID
#   --week WXX          Week number for auto-id (default: W01)
#   --type TYPE         Content type for auto-id (POST, THREAD, SHORT)
#   --topic TOPIC       Content topic/title
#   --platform PLAT     Primary platform (twitter, jike, xiaohongshu, blog)
#   --json              Output in JSON format
#   --help, -h          Show help message

set -e

CAMP_ID=""
CONTENT_ID=""
AUTO_ID=false
WEEK="W01"
CONTENT_TYPE="POST"
TOPIC=""
PLATFORM="twitter"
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
        --auto-id)
            AUTO_ID=true
            shift
            ;;
        --week)
            WEEK="$2"
            shift 2
            ;;
        --type)
            CONTENT_TYPE="$2"
            shift 2
            ;;
        --topic)
            TOPIC="$2"
            shift 2
            ;;
        --platform)
            PLATFORM="$2"
            shift 2
            ;;
        --json)
            JSON_MODE=true
            shift
            ;;
        --help|-h)
            cat << 'EOF'
Usage: create-content.sh [OPTIONS]

Create content directory structure for CC-OpFlow.

OPTIONS:
  --camp-id ID        Campaign ID (required)
  --content-id ID     Content ID (e.g., W01-POST-001)
  --auto-id           Auto-generate content ID
  --week WXX          Week number for auto-id (default: W01)
  --type TYPE         Content type for auto-id (POST, THREAD, SHORT)
  --topic TOPIC       Content topic/title
  --platform PLAT     Primary platform (twitter, jike, xiaohongshu, blog)
  --json              Output in JSON format
  --help, -h          Show this help message

STRUCTURE CREATED:
  opflow/campaigns/CAMP-XXX/content/W01-POST-001/
  ├── OUTLINE.md         # Content outline
  ├── DRAFT.md           # Main content
  ├── twitter.md         # Twitter variant
  ├── jike.md            # Jike variant
  ├── REVIEW_LOG.md      # Review records
  └── images/            # Image assets
      └── prompts.md     # Image generation prompts

EXAMPLES:
  # Create with specific ID
  ./create-content.sh --camp-id CAMP-001 --content-id W01-POST-001 --topic "工具推荐"

  # Auto-generate ID
  ./create-content.sh --camp-id CAMP-001 --auto-id --week W02 --type THREAD

EOF
            exit 0
            ;;
        -*)
            echo "ERROR: Unknown option '$1'. Use --help for usage information." >&2
            exit 1
            ;;
        *)
            echo "ERROR: Unexpected argument '$1'. Use --help for usage information." >&2
            exit 1
            ;;
    esac
done

# Validate required arguments
if [[ -z "$CAMP_ID" ]]; then
    echo "ERROR: --camp-id is required" >&2
    exit 1
fi

# Source common functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/op-common.sh"
REPO_ROOT=$(get_repo_root)

# Get campaign directory
CAMP_DIR=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")

# Verify campaign exists
if [[ ! -d "$CAMP_DIR" ]]; then
    echo "ERROR: Campaign directory does not exist: $CAMP_DIR" >&2
    exit 1
fi

# Generate or validate content ID
if [[ -z "$CONTENT_ID" ]]; then
    if $AUTO_ID; then
        CONTENT_ID=$(next_content_id "$CAMP_DIR" "$WEEK" "$CONTENT_TYPE")
    else
        echo "ERROR: --content-id is required (or use --auto-id)" >&2
        exit 1
    fi
fi

# Validate content ID format
validate_content_id "$CONTENT_ID" || exit 1

# Create content directory
CONTENT_DIR="$CAMP_DIR/content/$CONTENT_ID"

if [[ -d "$CONTENT_DIR" ]]; then
    echo "ERROR: Content directory already exists: $CONTENT_DIR" >&2
    exit 1
fi

mkdir -p "$CONTENT_DIR/images"

# Initialize OUTLINE.md placeholder
cat > "$CONTENT_DIR/OUTLINE.md" <<EOF
# 大纲: $CONTENT_ID

**主题**: ${TOPIC:-"To be defined"}
**类型**: $CONTENT_TYPE
**平台**: $PLATFORM
**创建日期**: $(get_beijing_time_full)

---

## 一、内容定位

| 定位项 | 内容 |
|--------|------|
| **目的** | [这篇内容要达成什么目标] |
| **目标读者** | [谁会读这篇内容] |
| **核心价值** | [读者能获得什么] |

---

## 二、大纲结构

### Hook: [引入标题]

**核心句**: "[一句话概括要点]"

### Core Section 1: [小标题]

**核心观点**: [一句话概括]

### Value: [总结标题]

**核心收获**:
1. [收获1]
2. [收获2]
3. [收获3]

### Conclusion: [结尾]

**互动引导**: [鼓励评论/分享的话]

---

## 三、配图清单

| 序号 | 位置 | 类型 | 目的 | 尺寸 |
|------|------|------|------|------|
| #1 | Hook | Hero 图 | 吸引点击 | 16:9 |
| #2 | Value | 总结卡片 | 总结要点 | 1:1 |

---

**下一步**: 使用 /op-outline 填充详细大纲，或直接 /op-draft 撰写正文

EOF

# Initialize DRAFT.md placeholder
cat > "$CONTENT_DIR/DRAFT.md" <<EOF
# $CONTENT_ID: ${TOPIC:-"To be defined"}

**平台**: $PLATFORM
**状态**: Draft
**创建日期**: $(get_beijing_time_full)

---

[正文内容待撰写]

---

**下一步**: 使用 /op-draft \"$CAMP_ID|$CONTENT_ID\" 生成正文

EOF

# Initialize platform variants
cat > "$CONTENT_DIR/twitter.md" <<EOF
# Twitter Thread: $CONTENT_ID

**状态**: Pending
**字数限制**: 280/tweet

---

🧵 1/X
[Thread 内容待生成]

---

**下一步**: 使用 /op-draft 后会自动生成 Twitter 变体

EOF

cat > "$CONTENT_DIR/jike.md" <<EOF
# 即刻: $CONTENT_ID

**状态**: Pending
**字数限制**: 1000

---

[即刻内容待生成]

---

**下一步**: 使用 /op-draft 后会自动生成即刻变体

EOF

# Initialize REVIEW_LOG.md
cat > "$CONTENT_DIR/REVIEW_LOG.md" <<EOF
# Review Log: $CONTENT_ID

**创建日期**: $(get_beijing_time_full)

## Reviews

[暂无审核记录]

---

**下一步**: 使用 /op-review \"$CAMP_ID|$CONTENT_ID\" 进行内容审核

EOF

# Initialize images/prompts.md
cat > "$CONTENT_DIR/images/prompts.md" <<EOF
# Image Prompts: $CONTENT_ID

**创建日期**: $(get_beijing_time_full)
**视觉风格参考**: opflow/VISUAL_STYLE.md

## Image #1: Hero

**位置**: Hook 部分
**目的**: 吸引点击，传达主题
**尺寸**: 16:9

### Prompt

\`\`\`
[待生成]
\`\`\`

### Negative Prompt

\`\`\`
[待生成]
\`\`\`

---

## Image #2: Summary Card

**位置**: Value 部分
**目的**: Key takeaways 可视化
**尺寸**: 1:1

### Prompt

\`\`\`
[待生成]
\`\`\`

---

**下一步**: 使用 /op-image \"$CAMP_ID|$CONTENT_ID\" 生成配图提示词

EOF

# Update op_status.json total_planned count
CURRENT_PLANNED=$(get_op_status_field "$CAMP_DIR" "content_stats.total_planned")
if [[ -z "$CURRENT_PLANNED" || "$CURRENT_PLANNED" == "null" ]]; then
    CURRENT_PLANNED=0
fi
NEW_PLANNED=$((CURRENT_PLANNED + 1))

python3 - "$CAMP_DIR/op_status.json" "$NEW_PLANNED" "$(get_beijing_time_iso)" <<'PY'
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
new_planned = int(sys.argv[2])
timestamp = sys.argv[3]

data = json.loads(status_path.read_text(encoding="utf-8"))

if "content_stats" not in data:
    data["content_stats"] = {}
data["content_stats"]["total_planned"] = new_planned
data["updated_at"] = timestamp

status_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY

# Log event
log_op_event "$CAMP_DIR" "Created content package: $CONTENT_ID (topic: ${TOPIC:-"To be defined"})"

# Output results
if $JSON_MODE; then
    cat <<EOF
{
  "success": true,
  "camp_id": "$CAMP_ID",
  "content_id": "$CONTENT_ID",
  "content_dir": "$CONTENT_DIR",
  "topic": "${TOPIC:-""}",
  "platform": "$PLATFORM",
  "content_type": "$CONTENT_TYPE",
  "total_planned": $NEW_PLANNED,
  "created_at": "$(get_beijing_time_iso)"
}
EOF
else
    echo ""
    echo "✅ Content package created successfully!"
    echo ""
    echo "Campaign ID:    $CAMP_ID"
    echo "Content ID:     $CONTENT_ID"
    echo "Directory:      $CONTENT_DIR"
    if [[ -n "$TOPIC" ]]; then
        echo "Topic:          $TOPIC"
    fi
    echo "Platform:       $PLATFORM"
    echo "Type:           $CONTENT_TYPE"
    echo ""
    echo "Created files:"
    echo "  - OUTLINE.md     (大纲模板)"
    echo "  - DRAFT.md       (正文模板)"
    echo "  - twitter.md     (Twitter 变体)"
    echo "  - jike.md        (即刻变体)"
    echo "  - REVIEW_LOG.md  (审核记录)"
    echo "  - images/prompts.md (配图提示词)"
    echo ""
    echo "Next Steps:"
    echo "  1. Run /op-outline \"$CAMP_ID|$CONTENT_ID\" to generate detailed outline"
    echo "  2. Run /op-draft \"$CAMP_ID|$CONTENT_ID\" to write content"
    echo "  3. Run /op-image \"$CAMP_ID|$CONTENT_ID\" to generate image prompts"
    echo "  4. Run /op-review \"$CAMP_ID|$CONTENT_ID\" to review content"
fi

exit 0
