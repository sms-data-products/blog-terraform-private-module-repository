#!/bin/bash

# ==========================================
# GitHub Actions Pinner & Updater
# ==========================================
# Usage:
#   ./pin-github-actions.sh            (Dry Run)
#   ./pin-github-actions.sh --apply    (Live Update)
#   ./pin-github-actions.sh --apply --backup
# ==========================================

# Configuration
WORKFLOW_DIR=".github/workflows"
BACKUP_DIR=".github/workflows-backup-$(date +%Y%m%d_%H%M%S)"

# DEFAULTS
DRY_RUN=true
CREATE_BACKUP=false

# Check arguments
for arg in "$@"; do
    if [ "$arg" = "--apply" ]; then
        DRY_RUN=false
    fi
    if [ "$arg" = "--backup" ]; then
        CREATE_BACKUP=true
    fi
done

# Temp file for caching API results between actions in the same workflow
CACHE_FILE=$(mktemp)
trap 'rm -f "$CACHE_FILE"' EXIT

# Counters
TOTAL_UPDATED=0
TOTAL_UP_TO_DATE=0
TOTAL_FROZEN=0
TOTAL_FAILED=0

# Helper Functions
get_cache() {
    grep -F "${1}:${2}=" "$CACHE_FILE" | head -n1 | cut -d'=' -f2-
}

set_cache() {
    echo "${1}:${2}=${3}" >> "$CACHE_FILE"
}

# Pre-flight Checks
if ! command -v gh &> /dev/null; then
    echo "❌ Error: gh cli not found."
    exit 1
fi

if [ ! -d "$WORKFLOW_DIR" ]; then
    echo "❌ Error: $WORKFLOW_DIR not found."
    exit 1
fi

# Mode Announcement
if [ "$DRY_RUN" = "true" ]; then
    echo "🛡️  SAFE MODE (Dry Run): No files will be modified."
    echo "   (To apply changes, run with --apply)"
else
    if [ "$CREATE_BACKUP" = "true" ]; then
        echo "📦 Creating backup at $BACKUP_DIR..."
        cp -r "$WORKFLOW_DIR" "$BACKUP_DIR"
    else
        echo "⚠️  Live Update Mode (No Backup selected)"
    fi
fi

echo "🔍 Scanning workflows..."
echo "----------------------------------------"

# Matches "uses: owner/repo@version" lines, capturing prefix, action path, and version
REGEX='^([[:space:]-]*uses:[[:space:]]+)([^@]+)@(.*)$'

for file in "$WORKFLOW_DIR"/*.y*ml; do
    [ -e "$file" ] || continue
    echo "📄 Processing $file..."

    temp_file=$(mktemp)
    FILE_CHANGED=false

    # We use a specific read loop to handle files that do not end in a newline
    # If read returns false (EOF) but line is not empty, we flag it.
    while IFS= read -r line || { [ -n "$line" ] && NOTEOL=true; }; do

        # Determine separator: Newline unless we hit EOF without one
        separator="\n"
        [ "$NOTEOL" = "true" ] && separator=""

        if [[ "$line" =~ $REGEX ]]; then
            prefix="${BASH_REMATCH[1]}"
            full_action_path="${BASH_REMATCH[2]}"
            raw_version="${BASH_REMATCH[3]}"

            # Extract owner/repo from full action path, which may include a subdirectory
            api_repo=$(echo "$full_action_path" | cut -d'/' -f1,2)

            # Strip inline comment from version string
            current_version="${raw_version%% *}"

            # SKIP 1: Local/Docker
            if [[ "$full_action_path" == ./* ]] || [[ "$full_action_path" == docker://* ]]; then
                printf "%s$separator" "$line" >> "$temp_file"
                continue
            fi

            # SKIP 2: FREEZE Check
            if [[ "$raw_version" == *"FREEZE"* ]]; then
                echo "   ❄️  Frozen: $full_action_path (Skipping)"
                printf "%s$separator" "$line" >> "$temp_file"
                ((TOTAL_FROZEN++))
                continue
            fi

            # --- RESOLVE LATEST TAG ---
            # Note: We use $api_repo for caching and API calls to avoid 404s
            latest_tag=$(get_cache "TAG" "$api_repo")
            if [ -z "$latest_tag" ]; then
                latest_tag=$(gh api "repos/$api_repo/releases/latest" --jq '.tag_name' 2>/dev/null)
                # Fallback to tags if release not found
                if [ -z "$latest_tag" ]; then
                    latest_tag=$(gh api "repos/$api_repo/tags" --jq '.[0].name' 2>/dev/null)
                fi

                if [ -z "$latest_tag" ]; then
                    echo "   ⚠️  [FAILED] Version not found for $api_repo"
                    printf "%s$separator" "$line" >> "$temp_file"
                    ((TOTAL_FAILED++))
                    continue
                fi
                set_cache "TAG" "$api_repo" "$latest_tag"
            fi

            # --- RESOLVE LATEST SHA ---
            latest_sha=$(get_cache "SHA" "$api_repo")
            if [ -z "$latest_sha" ]; then
                latest_sha=$(gh api "repos/$api_repo/commits/$latest_tag" --jq '.sha' 2>/dev/null)
                if [ -z "$latest_sha" ] || ! [[ "$latest_sha" =~ ^[0-9a-f]{40}$ ]]; then
                    echo "   ⚠️  [FAILED] SHA not found for $api_repo @ $latest_tag"
                    printf "%s$separator" "$line" >> "$temp_file"
                    ((TOTAL_FAILED++))
                    continue
                fi
                set_cache "SHA" "$api_repo" "$latest_sha"
            fi

            # --- COMPARE & UPDATE ---
            if [[ "$current_version" == "$latest_sha" ]]; then
                ((TOTAL_UP_TO_DATE++))
                printf "%s$separator" "$line" >> "$temp_file"
            else
                if [ "$DRY_RUN" = "true" ]; then
                    echo "   [DRY-RUN] Update $full_action_path: $current_version -> $latest_tag"
                    printf "%s$separator" "$line" >> "$temp_file"
                else
                    # Construct new line, preserving indentation and comments
                    new_line="${prefix}${full_action_path}@${latest_sha} # ${latest_tag}"
                    printf "%s$separator" "$new_line" >> "$temp_file"
                    echo "   ✅ Updated $full_action_path to $latest_tag"
                    FILE_CHANGED=true
                fi
                ((TOTAL_UPDATED++))
            fi
        else
            # Non-matching line, just print it back
            printf "%s$separator" "$line" >> "$temp_file"
        fi

        # Reset NOTEOL flag if it was set, break loop if it was the last line
        if [ "$NOTEOL" = "true" ]; then break; fi

    done < "$file"

    # Only replace file if: Not Dry Run AND File actually changed
    if [ "$DRY_RUN" != "true" ] && [ "$FILE_CHANGED" = "true" ]; then
        mv "$temp_file" "$file"
    else
        rm "$temp_file"
    fi

    # Reset NOTEOL var for next file
    unset NOTEOL
done

echo ""
echo "📊 Summary:"
echo "----------------------------------------"
echo "   ✅ Updated:          $TOTAL_UPDATED"
echo "   ❄️  Frozen (Skipped): $TOTAL_FROZEN"
echo "   ✓  Up to Date:        $TOTAL_UP_TO_DATE"
echo "   ❌ Failed:            $TOTAL_FAILED"
echo "----------------------------------------"

if [ "$DRY_RUN" = "true" ]; then
    echo "ℹ️  DRY RUN complete. Run with --apply to apply changes."
fi

exit 0
