#!/usr/bin/env bash

# Mark content task as complete in CC-OpFlow
#
# This script updates content status and op_status.json statistics.
#
# Usage: ./mark-content-complete.sh [OPTIONS]
#
# OPTIONS:
#   --camp-id ID        Campaign ID
#   --content-id ID     Content ID (e.g., W01-POST-001)
#   --phase PHASE       Phase to mark complete (outline, draft, image, review, published)
#   --json              Output in JSON format
#   --help, -h          Show help message

set -e

CAMP_ID=""
CONTENT_ID=""
PHASE=""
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
        --phase)
            PHASE="$2"
            shift 2
            ;;
        --json)
            JSON_MODE=true
            shift
            ;;
        --help|-h)
            cat << 'EOF'
Usage: mark-content-complete.sh [OPTIONS]

Mark content task as complete in CC-OpFlow.

OPTIONS:
  --camp-id ID        Campaign ID
  --content-id ID     Content ID (e.g., W01-POST-001)
  --phase PHASE       Phase to mark complete (outline, draft, image, review, published)
  --json              Output in JSON format
  --help, -h          Show this help message

PHASES:
  outline     - Content outline completed (OUTLINE.md exists)
  draft       - Content draft completed (DRAFT.md exists)
  image       - Image prompts completed (images/prompts.md exists)
  review      - Review passed (REVIEW_LOG.md shows approval)
  published   - Content published to platforms

EXAMPLES:
  # Mark outline complete
  ./mark-content-complete.sh --camp-id CAMP-001 --content-id W01-POST-001 --phase outline

  # Mark review passed
  ./mark-content-complete.sh --camp-id CAMP-001 --content-id W01-POST-001 --phase review

  # JSON output
  ./mark-content-complete.sh --camp-id CAMP-001 --content-id W01-POST-001 --phase draft --json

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

if [[ -z "$CONTENT_ID" ]]; then
    echo "ERROR: --content-id is required" >&2
    exit 1
fi

if [[ -z "$PHASE" ]]; then
    echo "ERROR: --phase is required" >&2
    exit 1
fi

# Validate phase
case "$PHASE" in
    outline|draft|image|review|published)
        ;;
    *)
        echo "ERROR: Invalid phase '$PHASE'. Must be: outline, draft, image, review, or published" >&2
        exit 1
        ;;
esac

# Source common functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/op-common.sh"
REPO_ROOT=$(get_repo_root)

# Get paths
CAMP_DIR=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")
CONTENT_DIR="$CAMP_DIR/content/$CONTENT_ID"
STATUS_FILE="$CAMP_DIR/op_status.json"

# Verify campaign exists
if [[ ! -d "$CAMP_DIR" ]]; then
    echo "ERROR: Campaign directory does not exist: $CAMP_DIR" >&2
    exit 1
fi

# Verify content directory exists
if [[ ! -d "$CONTENT_DIR" ]]; then
    echo "ERROR: Content directory does not exist: $CONTENT_DIR" >&2
    exit 1
fi

# Verify status file exists
if [[ ! -f "$STATUS_FILE" ]]; then
    echo "ERROR: Status file does not exist: $STATUS_FILE" >&2
    exit 1
fi

# Map phase to stat field
STAT_FIELD=""
case "$PHASE" in
    outline)
        STAT_FIELD="outline_done"
        ;;
    draft)
        STAT_FIELD="draft_done"
        ;;
    image)
        STAT_FIELD="image_done"
        ;;
    review)
        STAT_FIELD="review_passed"
        ;;
    published)
        STAT_FIELD="published"
        ;;
esac

# Get current count and increment
CURRENT_COUNT=$(get_op_status_field "$CAMP_DIR" "content_stats.$STAT_FIELD")
if [[ -z "$CURRENT_COUNT" || "$CURRENT_COUNT" == "null" ]]; then
    CURRENT_COUNT=0
fi
NEW_COUNT=$((CURRENT_COUNT + 1))

# Update status file
python3 - "$STATUS_FILE" "$STAT_FIELD" "$NEW_COUNT" "$(get_beijing_time_iso)" <<'PY'
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
stat_field = sys.argv[2]
new_count = int(sys.argv[3])
timestamp = sys.argv[4]

data = json.loads(status_path.read_text(encoding="utf-8"))

# Update content_stats
if "content_stats" not in data:
    data["content_stats"] = {}
data["content_stats"][stat_field] = new_count

# Update timestamp
data["updated_at"] = timestamp

status_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY

# Log event
log_op_event "$CAMP_DIR" "Content $CONTENT_ID: $PHASE completed (count: $NEW_COUNT)"

# Update TASKS.md if it exists
TASKS_FILE="$CAMP_DIR/TASKS.md"
if [[ -f "$TASKS_FILE" ]]; then
    # Try to mark the corresponding task as complete
    # Pattern: "- [ ] W01-POST-001: outline" -> "- [x] W01-POST-001: outline"
    sed -i.bak "s/- \[ \] $CONTENT_ID.*$PHASE/- [x] $CONTENT_ID: $PHASE/" "$TASKS_FILE" 2>/dev/null || true
    rm -f "$TASKS_FILE.bak"
fi

# Output results
if $JSON_MODE; then
    cat <<EOF
{
  "success": true,
  "camp_id": "$CAMP_ID",
  "content_id": "$CONTENT_ID",
  "phase": "$PHASE",
  "stat_field": "$STAT_FIELD",
  "previous_count": $CURRENT_COUNT,
  "new_count": $NEW_COUNT,
  "timestamp": "$(get_beijing_time_iso)"
}
EOF
else
    echo ""
    echo "✅ Content phase marked complete!"
    echo ""
    echo "Campaign ID:    $CAMP_ID"
    echo "Content ID:     $CONTENT_ID"
    echo "Phase:          $PHASE"
    echo "New Count:      $NEW_COUNT"
    echo ""

    # Show next phase suggestion
    case "$PHASE" in
        outline)
            echo "Next: Run /op-draft \"$CAMP_ID|$CONTENT_ID\" to write draft"
            ;;
        draft)
            echo "Next: Run /op-image \"$CAMP_ID|$CONTENT_ID\" to generate image prompts"
            ;;
        image)
            echo "Next: Run /op-review \"$CAMP_ID|$CONTENT_ID\" to review content"
            ;;
        review)
            echo "Next: Publish content to platforms, then mark as published"
            ;;
        published)
            echo "Content published! Track analytics in analytics/ANALYTICS_REPORT.md"
            ;;
    esac
fi

exit 0
