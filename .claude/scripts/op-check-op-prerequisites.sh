#!/usr/bin/env bash

# Check prerequisites for CC-OpFlow operations
#
# This script validates the environment and returns path information.
# Design note: follow the same "fail fast" prerequisites pattern used across this repo.
#
# Usage: ./check-op-prerequisites.sh [OPTIONS]
#
# OPTIONS:
#   --camp-id ID        Check specific campaign
#   --check-ssot        Check project-level SSOT files
#   --json              Output in JSON format
#   --help, -h          Show help message

set -e

CAMP_ID=""
CHECK_SSOT=false
JSON_MODE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --camp-id)
            CAMP_ID="$2"
            shift 2
            ;;
        --check-ssot)
            CHECK_SSOT=true
            shift
            ;;
        --json)
            JSON_MODE=true
            shift
            ;;
        --help|-h)
            cat << 'EOF'
Usage: check-op-prerequisites.sh [OPTIONS]

Check prerequisites for CC-OpFlow operations.

OPTIONS:
  --camp-id ID        Check specific campaign
  --check-ssot        Check project-level SSOT files
  --json              Output in JSON format
  --help, -h          Show this help message

EXAMPLES:
  # Check general prerequisites
  ./check-op-prerequisites.sh --json

  # Check specific campaign
  ./check-op-prerequisites.sh --camp-id CAMP-001 --json

  # Check SSOT files
  ./check-op-prerequisites.sh --check-ssot

OUTPUT (JSON):
  {
    "REPO_ROOT": "/path/to/repo",
    "OPFLOW_DIR": "/path/to/repo/opflow",
    "CAMP_ID": "CAMP-001",
    "CAMP_DIR": "/path/to/repo/opflow/campaigns/CAMP-001",
    "HAS_GIT": "true",
    "SSOT_STATUS": {
      "brand_voice": true,
      "writing_style": true,
      "visual_style": false
    }
  }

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

# Source common functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/op-common.sh"
REPO_ROOT=$(get_repo_root)

# Get or validate campaign ID
if [[ -z "$CAMP_ID" ]]; then
    CAMP_ID=$(get_current_camp_id)
fi

# Check git availability
HAS_GIT="false"
if has_git; then
    HAS_GIT="true"
fi

# Get paths
OPFLOW_DIR=$(get_opflow_dir "$REPO_ROOT")
CAMP_DIR=""
CAMP_EXISTS="false"

if [[ -n "$CAMP_ID" ]]; then
    CAMP_DIR=$(get_campaign_dir "$REPO_ROOT" "$CAMP_ID")
    if [[ -d "$CAMP_DIR" ]]; then
        CAMP_EXISTS="true"
    fi
fi

# Check SSOT files
BRAND_VOICE_EXISTS="false"
WRITING_STYLE_EXISTS="false"
VISUAL_STYLE_EXISTS="false"

if [[ -f "$OPFLOW_DIR/BRAND_VOICE.md" ]]; then
    BRAND_VOICE_EXISTS="true"
fi
if [[ -f "$OPFLOW_DIR/WRITING_STYLE.md" ]]; then
    WRITING_STYLE_EXISTS="true"
fi
if [[ -f "$OPFLOW_DIR/VISUAL_STYLE.md" ]]; then
    VISUAL_STYLE_EXISTS="true"
fi

# Output results
if $JSON_MODE; then
    cat <<EOF
{
  "REPO_ROOT": "$REPO_ROOT",
  "OPFLOW_DIR": "$OPFLOW_DIR",
  "CAMP_ID": "${CAMP_ID:-""}",
  "CAMP_DIR": "${CAMP_DIR:-""}",
  "CAMP_EXISTS": $CAMP_EXISTS,
  "HAS_GIT": $HAS_GIT,
  "SSOT_STATUS": {
    "brand_voice": $BRAND_VOICE_EXISTS,
    "writing_style": $WRITING_STYLE_EXISTS,
    "visual_style": $VISUAL_STYLE_EXISTS
  }
}
EOF
else
    echo "=== CC-OpFlow Prerequisites Check ==="
    echo ""
    echo "Repository Root:   $REPO_ROOT"
    echo "OpFlow Directory:  $OPFLOW_DIR"
    echo "Git Available:     $HAS_GIT"
    echo ""

    if [[ -n "$CAMP_ID" ]]; then
        echo "Campaign ID:       $CAMP_ID"
        echo "Campaign Directory: ${CAMP_DIR:-"N/A"}"
        echo "Campaign Exists:   $CAMP_EXISTS"
        echo ""
    fi

    if $CHECK_SSOT; then
        echo "=== Project-Level SSOT Files ==="
        echo ""
        if [[ "$BRAND_VOICE_EXISTS" == "true" ]]; then
            echo "  ✓ BRAND_VOICE.md"
        else
            echo "  ✗ BRAND_VOICE.md (run /op-brand to create)"
        fi
        if [[ "$WRITING_STYLE_EXISTS" == "true" ]]; then
            echo "  ✓ WRITING_STYLE.md"
        else
            echo "  ✗ WRITING_STYLE.md (run /op-style to create)"
        fi
        if [[ "$VISUAL_STYLE_EXISTS" == "true" ]]; then
            echo "  ✓ VISUAL_STYLE.md"
        else
            echo "  ✗ VISUAL_STYLE.md (run /op-visual to create)"
        fi
        echo ""
    fi
fi

# Return appropriate exit code
if $CHECK_SSOT; then
    if [[ "$BRAND_VOICE_EXISTS" == "false" || "$WRITING_STYLE_EXISTS" == "false" || "$VISUAL_STYLE_EXISTS" == "false" ]]; then
        exit 1
    fi
fi

exit 0
