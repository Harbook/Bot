#!/usr/bin/env bash

# Harbook Bot - Repository Setup Script
# This script sets up a new repository to use Harbook Bot

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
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

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if ! command -v git &> /dev/null; then
        log_error "Git is not installed. Please install Git first."
        exit 1
    fi
    
    if ! command -v gh &> /dev/null; then
        log_warning "GitHub CLI (gh) is not installed. Some features may not work."
        log_warning "Install from: https://cli.github.com/"
    fi
    
    log_success "Prerequisites check completed"
}

# Display usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Setup a repository to use Harbook Bot.

Options:
    -l, --language LANG     Programming language (python, javascript, typescript, go, rust, java, csharp, php, ruby)
    -r, --repo-name NAME    Repository name (default: current directory name)
    -o, --org ORG           GitHub organization (default: Harbook)
    -s, --skip-secrets      Skip adding secrets (if already configured)
    -h, --help              Show this help message

Examples:
    $0 --language python --repo-name my-service
    $0 -l javascript -r frontend-app -o MyOrg
    $0 -l go --skip-secrets

EOF
    exit 0
}

# Parse arguments
LANGUAGE=""
REPO_NAME=$(basename "$(pwd)")
ORG="Harbook"
SKIP_SECRETS=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -l|--language)
            LANGUAGE="$2"
            shift 2
            ;;
        -r|--repo-name)
            REPO_NAME="$2"
            shift 2
            ;;
        -o|--org)
            ORG="$2"
            shift 2
            ;;
        -s|--skip-secrets)
            SKIP_SECRETS=true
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
validate_language() {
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
}

# Create workflow file
create_workflow() {
    log_info "Creating workflow file..."
    
    mkdir -p .github/workflows
    
    cat > .github/workflows/harbook-bot.yml << EOF
name: Harbook Bot Integration

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  code-quality:
    name: Code Quality
    uses: ${ORG}/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: ${LANGUAGE}
    secrets:
      HARBOOK_APP_ID: \${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: \${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  security-scan:
    name: Security Scan
    uses: ${ORG}/Harbook-Bot/.github/workflows/security-scan.yml@main
    with:
      dockerfile-path: "Dockerfile"
      scan-image: true
      image-name: "${REPO_NAME}"

  auto-fix:
    name: Auto Fix
    uses: ${ORG}/Harbook-Bot/.github/workflows/auto-fix.yml@main
    with:
      language: ${LANGUAGE}
    secrets:
      HARBOOK_APP_ID: \${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: \${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  tests:
    name: Run Tests
    uses: ${ORG}/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: ${LANGUAGE}
EOF
    
    log_success "Workflow file created: .github/workflows/harbook-bot.yml"
}

# Copy configuration files
copy_configs() {
    log_info "Copying configuration files..."
    
    # Copy .editorconfig
    if [[ ! -f .editorconfig ]]; then
        curl -s "https://raw.githubusercontent.com/${ORG}/Harbook-Bot/main/.editorconfig" -o .editorconfig
        log_success "Copied .editorconfig"
    else
        log_warning ".editorconfig already exists, skipping"
    fi
    
    # Copy language-specific configs
    case $LANGUAGE in
        python)
            if [[ ! -f .ruff.toml ]]; then
                curl -s "https://raw.githubusercontent.com/${ORG}/Harbook-Bot/main/config/ruff.toml" -o .ruff.toml
                log_success "Copied ruff.toml"
            fi
            ;;
        javascript|typescript)
            if [[ ! -f eslint.config.js ]]; then
                curl -s "https://raw.githubusercontent.com/${ORG}/Harbook-Bot/main/config/eslint.config.js" -o eslint.config.js
                log_success "Copied eslint.config.js"
            fi
            if [[ ! -f prettier.config.js ]]; then
                curl -s "https://raw.githubusercontent.com/${ORG}/Harbook-Bot/main/config/prettier.config.js" -o prettier.config.js
                log_success "Copied prettier.config.js"
            fi
            ;;
    esac
}

# Add secrets
add_secrets() {
    if [[ "$SKIP_SECRETS" == "true" ]]; then
        log_warning "Skipping secrets setup (--skip-secrets flag)"
        return
    fi
    
    if ! command -v gh &> /dev/null; then
        log_warning "GitHub CLI not available. Please add secrets manually:"
        log_info "1. Go to: https://github.com/${ORG}/${REPO_NAME}/settings/secrets/actions"
        log_info "2. Add HARBOOK_APP_ID"
        log_info "3. Add HARBOOK_APP_PRIVATE_KEY"
        return
    fi
    
    log_info "Adding secrets to repository..."
    
    # Check if secrets already exist
    if gh secret list 2>/dev/null | grep -q "HARBOOK_APP_ID"; then
        log_warning "HARBOOK_APP_ID already exists"
    else
        read -rp "Enter HARBOOK_APP_ID: " APP_ID
        echo "$APP_ID" | gh secret set HARBOOK_APP_ID
        log_success "Added HARBOOK_APP_ID"
    fi
    
    if gh secret list 2>/dev/null | grep -q "HARBOOK_APP_PRIVATE_KEY"; then
        log_warning "HARBOOK_APP_PRIVATE_KEY already exists"
    else
        read -rp "Enter path to private key file (.pem): " KEY_PATH
        if [[ -f "$KEY_PATH" ]]; then
            gh secret set HARBOOK_APP_PRIVATE_KEY < "$KEY_PATH"
            log_success "Added HARBOOK_APP_PRIVATE_KEY"
        else
            log_error "Private key file not found: $KEY_PATH"
        fi
    fi
}

# Create initial commit
create_commit() {
    log_info "Creating initial commit..."
    
    git add .github/workflows/harbook-bot.yml
    git add .editorconfig 2>/dev/null || true
    
    case $LANGUAGE in
        python)
            git add .ruff.toml 2>/dev/null || true
            ;;
        javascript|typescript)
            git add eslint.config.js prettier.config.js 2>/dev/null || true
            ;;
    esac
    
    git commit -m "chore: setup Harbook Bot integration" || log_warning "No changes to commit"
    
    log_success "Initial commit created"
}

# Display summary
display_summary() {
    cat << EOF

${GREEN}=========================================${NC}
${GREEN}Harbook Bot Setup Complete!${NC}
${GREEN}=========================================${NC}

Repository: ${ORG}/${REPO_NAME}
Language: ${LANGUAGE}

Next Steps:
1. Push changes: git push origin main
2. Create a test PR to see the bot in action
3. Monitor Actions: https://github.com/${ORG}/${REPO_NAME}/actions

Documentation: https://github.com/${ORG}/Harbook-Bot/wiki

EOF
}

# Main execution
main() {
    log_info "Starting Harbook Bot setup for ${REPO_NAME}..."
    
    check_prerequisites
    validate_language
    create_workflow
    copy_configs
    add_secrets
    create_commit
    display_summary
}

main "$@"