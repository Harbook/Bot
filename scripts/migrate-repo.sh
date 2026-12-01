#!/usr/bin/env bash
# Harbook Bot - Repository Migration Script
# Migrates an existing repository from standalone CI to Harbook Bot integration.

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Display usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Migrate an existing repository to use Harbook Bot.

Options:
  -l, --language LANG     Programming language (python, javascript, typescript, go, rust, java, csharp, php, ruby)
  -d, --dry-run           Show what would be done without making changes
  -b, --backup            Backup existing workflows before migration
  -h, --help              Show this help message

Examples:
  $0 --language python
  $0 -l javascript --dry-run
  $0 -l go --backup

EOF
    exit 0
}

# Parse arguments
LANGUAGE=""
DRY_RUN=false
BACKUP=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -l|--language)
            LANGUAGE="$2"
            shift 2
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -b|--backup)
            BACKUP=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            log_error "Unknown option: $1"
            usage
            ;;
    esac
done

# Validate language
if [[ -z "$LANGUAGE" ]]; then
    log_error "Language is required. Use -l or --language option."
    exit 1
fi

case $LANGUAGE in
    python|javascript|typescript|go|rust|java|csharp|php|ruby)
        log_success "Language validated: $LANGUAGE"
        ;;
    *)
        log_error "Unsupported language: $LANGUAGE"
        log_error "Supported languages: python, javascript, typescript, go, rust, java, csharp, php, ruby"
        exit 1
        ;;
esac

# Detect existing workflows
detect_existing_workflows() {
    log_info "Detecting existing workflows..."

    local existing_workflows=()

    if [ -d ".github/workflows" ]; then
        for wf in .github/workflows/*.yml .github/workflows/*.yaml; do
            if [ -f "$wf" ]; then
                existing_workflows+=("$wf")
                log_info "  Found: $wf"
            fi
        done
    fi

    if [ ${#existing_workflows[@]} -eq 0 ]; then
        log_info "  No existing workflows found."
    else
        log_warning "  Found ${#existing_workflows[@]} existing workflow(s)."
    fi

    EXISTING_WORKFLOWS=("${existing_workflows[@]}")
}

# Backup existing workflows
backup_workflows() {
    if [[ "$BACKUP" != "true" ]]; then
        return
    fi

    if [ ${#EXISTING_WORKFLOWS[@]} -eq 0 ]; then
        log_info "No workflows to backup."
        return
    fi

    local backup_dir=".github/workflows/backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup_dir"

    for wf in "${EXISTING_WORKFLOWS[@]}"; do
        if [[ "$DRY_RUN" == "true" ]]; then
            log_info "[DRY RUN] Would backup: $wf -> $backup_dir/$(basename "$wf")"
        else
            cp "$wf" "$backup_dir/$(basename "$wf")"
            log_success "Backed up: $wf -> $backup_dir/$(basename "$wf")"
        fi
    done

    BACKUP_DIR="$backup_dir"
}

# Create Harbook Bot workflow
create_harbook_workflow() {
    log_info "Creating Harbook Bot workflow..."

    local workflow_content="name: Harbook Bot Integration

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

concurrency:
  group: \${{ github.workflow }}-\${{ github.ref }}
  cancel-in-progress: true

jobs:
  code-quality:
    name: Code Quality
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: ${LANGUAGE}
    secrets:
      HARBOOK_APP_ID: \${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: \${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  security-scan:
    name: Security Scan
    uses: Harbook/Harbook-Bot/.github/workflows/security-scan.yml@main
    with:
      dockerfile-path: \"Dockerfile\"
      scan-image: true
      image-name: \"\${{ github.event.repository.name }}\"

  auto-fix:
    name: Auto Fix
    uses: Harbook/Harbook-Bot/.github/workflows/auto-fix.yml@main
    with:
      language: ${LANGUAGE}
    secrets:
      HARBOOK_APP_ID: \${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: \${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  tests:
    name: Run Tests
    needs: [code-quality]
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: ${LANGUAGE}
"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_info "[DRY RUN] Would create: .github/workflows/harbook-bot.yml"
        echo "$workflow_content"
    else
        mkdir -p .github/workflows
        echo "$workflow_content" > .github/workflows/harbook-bot.yml
        log_success "Created: .github/workflows/harbook-bot.yml"
    fi
}

# Disable old workflows (rename to .bak)
disable_old_workflows() {
    if [ ${#EXISTING_WORKFLOWS[@]} -eq 0 ]; then
        return
    fi

    log_info "Disabling old workflows..."

    for wf in "${EXISTING_WORKFLOWS[@]}"; do
        local basename_wf
        basename_wf=$(basename "$wf")

        # Skip if it's already the harbook-bot workflow
        if [[ "$basename_wf" == "harbook-bot.yml" || "$basename_wf" == "harbook-bot.yaml" ]]; then
            continue
        fi

        if [[ "$DRY_RUN" == "true" ]]; then
            log_info "[DRY RUN] Would disable: $wf -> ${wf}.bak"
        else
            mv "$wf" "${wf}.bak"
            log_success "Disabled: $wf -> ${wf}.bak"
        fi
    done
}

# Display summary
display_summary() {
    cat << EOF

${GREEN}=========================================${NC}
${GREEN}Migration Complete!${NC}
${GREEN}=========================================${NC}

Repository: $(basename "$(pwd)")
Language: ${LANGUAGE}
Dry Run: ${DRY_RUN}
Backup: ${BACKUP}

Next Steps:
1. Verify the new workflow: cat .github/workflows/harbook-bot.yml
2. Ensure secrets are configured:
   - HARBOOK_APP_ID
   - HARBOOK_APP_PRIVATE_KEY
3. Commit and push changes:
   git add .github/workflows/
   git commit -m "chore: migrate to Harbook Bot [Harbook Bot]"
   git push origin main
4. Open a test PR to verify the bot works
5. Monitor Actions: https://github.com/Harbook/$(basename "$(pwd)")/actions

${YELLOW}Important:${NC}
- Old workflows have been renamed to .bak (not deleted)
- You can restore them by removing the .bak extension
- Remove .bak files once you confirm Harbook Bot works correctly

EOF
}

# Main execution
main() {
    echo ""
    echo "========================================="
    echo " Harbook Bot - Repository Migration"
    echo "========================================="
    echo ""

    if [[ "$DRY_RUN" == "true" ]]; then
        log_warning "DRY RUN MODE - No changes will be made"
        echo ""
    fi

    detect_existing_workflows
    backup_workflows
    create_harbook_workflow
    disable_old_workflows
    display_summary
}

main "$@"