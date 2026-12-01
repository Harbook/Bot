#!/usr/bin/env bash
# Harbook Bot - Workflow Validation Script
# Validates all reusable workflows and composite actions in the repository.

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

# Check if actionlint is installed
check_actionlint() {
    if ! command -v actionlint &> /dev/null; then
        log_error "actionlint is not installed."
        log_info "Install it with: brew install actionlint"
        log_info "Or download from: https://github.com/rhysd/actionlint/releases"
        exit 1
    fi
    log_success "actionlint found: $(actionlint --version)"
}

# Validate reusable workflows
validate_workflows() {
    log_info "Validating reusable workflows..."

    local workflows=(
        ".github/workflows/code-quality.yml"
        ".github/workflows/security-scan.yml"
        ".github/workflows/auto-fix.yml"
        ".github/workflows/test-runner.yml"
        ".github/workflows/documentation.yml"
        ".github/workflows/release.yml"
        ".github/workflows/dependency-update.yml"
        ".github/workflows/infrastructure-scan.yml"
    )

    local has_errors=false

    for workflow in "${workflows[@]}"; do
        if [ -f "$workflow" ]; then
            log_info "Checking: $workflow"
            if actionlint "$workflow"; then
                log_success "  Valid: $workflow"
            else
                log_error "  Invalid: $workflow"
                has_errors=true
            fi
        else
            log_warning "  File not found: $workflow"
        fi
    done

    if [ "$has_errors" = true ]; then
        log_error "Some workflows have validation errors!"
        return 1
    fi

    log_success "All workflows are valid!"
}

# Validate composite actions
validate_actions() {
    log_info "Validating composite actions..."

    local has_errors=false

    for action_file in .github/actions/*/action.yml; do
        if [ -f "$action_file" ]; then
            log_info "Checking: $action_file"
            if python3 -c "import yaml; yaml.safe_load(open('$action_file'))" 2>/dev/null; then
                log_success "  Valid YAML: $action_file"
            else
                log_error "  Invalid YAML: $action_file"
                has_errors=true
            fi
        fi
    done

    if [ "$has_errors" = true ]; then
        log_error "Some composite actions have validation errors!"
        return 1
    fi

    log_success "All composite actions are valid!"
}

# Validate configuration files
validate_configs() {
    log_info "Validating configuration files..."

    local has_errors=false

    # Validate TOML
    if [ -f "config/ruff.toml" ]; then
        log_info "Checking: config/ruff.toml"
        if python3 -c "import toml; toml.load('config/ruff.toml')" 2>/dev/null; then
            log_success "  Valid TOML: config/ruff.toml"
        else
            log_error "  Invalid TOML: config/ruff.toml"
            has_errors=true
        fi
    fi

    # Validate YAML
    for yaml_file in config/trivy.yaml config/security-rules.yaml; do
        if [ -f "$yaml_file" ]; then
            log_info "Checking: $yaml_file"
            if python3 -c "import yaml; yaml.safe_load(open('$yaml_file'))" 2>/dev/null; then
                log_success "  Valid YAML: $yaml_file"
            else
                log_error "  Invalid YAML: $yaml_file"
                has_errors=true
            fi
        fi
    done

    # Validate JSON
    for json_file in config/renovate.json; do
        if [ -f "$json_file" ]; then
            log_info "Checking: $json_file"
            if python3 -c "import json; json.load(open('$json_file'))" 2>/dev/null; then
                log_success "  Valid JSON: $json_file"
            else
                log_error "  Invalid JSON: $json_file"
                has_errors=true
            fi
        fi
    done

    if [ "$has_errors" = true ]; then
        log_error "Some configuration files have validation errors!"
        return 1
    fi

    log_success "All configuration files are valid!"
}

# Main execution
main() {
    echo ""
    echo "========================================="
    echo " Harbook Bot - Workflow Validation"
    echo "========================================="
    echo ""

    check_actionlint
    validate_workflows
    validate_actions
    validate_configs

    echo ""
    echo "========================================="
    log_success "All validations passed!"
    echo "========================================="
}

main "$@"