#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# A fork can override it: BASE_URL=https://.../raw/main bash setup.sh
BASE_URL="${BASE_URL:-https://raw.githubusercontent.com/StafLoker/base-repository/main}"

# The kit, read once from manifest.yml (one tab-separated line per file)
MANIFEST=""

# solo, shared (with a colleague), company or open (open source): decides which files the kit installs
PROFILE="${PROFILE:-}"

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }

# The screens share one look: a banner once, a bold title for each question, options in columns
print_banner() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║        Base Repository Setup Script        ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
}
print_title() { echo ""; echo -e "${BOLD}$1${NC}"; echo ""; }
print_option() {
    if [ -n "${3:-}" ]; then
        printf '  %s) %-12s - %s\n' "$1" "$2" "$3"
    else
        printf '  %s) %s\n' "$1" "$2"
    fi
}
print_bullet() { echo "  • $1"; }

# Merge content into an existing file: the existing lines go under the ## Project ## header
# of the new file, or at the end under a new one when the new file has none
merge_file_content() {
    local existing_file="$1"
    local temp_file="$2"
    local merged="${existing_file}.merged"

    if grep -q '^## Project ##$' "$temp_file"; then
        awk -v existing="$existing_file" '
            { print }
            $0 == "## Project ##" { in_header = 1; next }
            in_header && /^#+$/ {
                in_header = 0
                print ""
                while ((getline line < existing) > 0) print line
            }
        ' "$temp_file" > "$merged"
    else
        {
            cat "$temp_file"
            printf '\n#############\n## Project ##\n#############\n\n'
            cat "$existing_file"
        } > "$merged"
    fi

    mv "$merged" "$existing_file"
    rm -f "$temp_file"
    print_success "Merged existing content into: $existing_file"
}

download_file() {
    local file_path="$1"
    local dest_path="$2"
    local url="${BASE_URL}/${file_path}"
    local temp_dest="${dest_path}.download_temp"

    if curl -fsSL "$url" -o "$temp_dest" 2>/dev/null; then
        if [ -f "$dest_path" ]; then
            echo ""
            print_warning "File already exists: $dest_path"
            print_title "What would you like to do?"
            print_option 1 Replace "Delete the existing file and use the new one"
            print_option 2 Merge "Put the new content first, the existing content under ## Project ##"
            print_option 3 Skip "Keep the existing file, do not download"
            echo ""

            while true; do
                read -p "$(echo -e "${BLUE}?${NC} Enter your choice [1-3]: ")" file_choice || exit 1
                case $file_choice in
                    1)
                        mv "$temp_dest" "$dest_path"
                        print_success "Replaced: $dest_path"
                        return 0
                        ;;
                    2)
                        merge_file_content "$dest_path" "$temp_dest"
                        return 0
                        ;;
                    3)
                        rm -f "$temp_dest"
                        print_info "Skipped: $dest_path"
                        return 0
                        ;;
                    *)
                        print_warning "Please enter 1, 2, or 3."
                        ;;
                esac
            done
        else
            mv "$temp_dest" "$dest_path"
            print_success "Downloaded: $dest_path"
            return 0
        fi
    else
        print_error "Failed to download: $file_path"
        rm -f "$temp_dest"
        return 1
    fi
}

ensure_dir() {
    if [ ! -d "$1" ]; then
        mkdir -p "$1"
        print_info "Created directory: $1"
    fi
}

ask_yes_no() {
    local question="$1"
    local default="${2:-n}"
    local prompt

    if [ "$default" = "y" ]; then
        prompt="[Y/n]"
    else
        prompt="[y/N]"
    fi

    while true; do
        read -p "$(echo -e "${BLUE}?${NC} $question $prompt: ")" answer || exit 1
        answer=${answer:-$default}
        case ${answer:0:1} in
            y|Y) return 0 ;;
            n|N) return 1 ;;
            *) print_warning "Please answer yes or no." ;;
        esac
    done
}

# Read the manifest of the kit: one tab-separated line per entry, with the defaults filled in
load_manifest() {
    local text

    if ! command -v yq &> /dev/null; then
        print_error "yq is required to read manifest.yml (https://github.com/mikefarah/yq): brew install yq, or your package manager"
        exit 1
    fi

    if ! text=$(curl -fsSL "${BASE_URL}/manifest.yml"); then
        print_error "Failed to download manifest.yml"
        exit 1
    fi

    MANIFEST=$(yq '.files[] | [.id, .source, (.destination // "-"), (.kind // "adapt"), (.applies // "all"), (.audience // "none"), ((.profiles // ["all"]) | join(","))] | @tsv' <<< "$text")
}

choose_profile() {
    print_title "What kind of project is this?"
    print_option 1 solo "Mine, or made once for someone"
    print_option 2 shared "With a colleague"
    print_option 3 company "Work for a company"
    print_option 4 open "Open source"
    print_option 0 Exit
    echo ""
    while [ -z "$PROFILE" ]; do
        read -p "$(echo -e "${BLUE}?${NC} Choose [0-4]: ")" profile_choice || exit 1
        case $profile_choice in
            1) PROFILE=solo ;;
            2) PROFILE=shared ;;
            3) PROFILE=company ;;
            4) PROFILE=open ;;
            0) print_info "Setup cancelled"; exit 0 ;;
            *) print_warning "Please enter a number from 0 to 4." ;;
        esac
    done
}

# Download the file of one manifest id
install_item() {
    local source dest
    IFS=$'\t' read -r _ source dest _ _ _ profiles <<< "$(awk -F'\t' -v id="$1" '$1 == id' <<< "$MANIFEST")"
    if [[ "$profiles" != "all" && ",$profiles," != *",$PROFILE,"* ]]; then
        print_info "Skipped for a $PROFILE project: $dest"
        return 0
    fi
    ensure_dir "$(dirname "$dest")"
    download_file "$source" "$dest"
    [[ "$dest" == *.sh && -f "$dest" ]] && chmod +x "$dest"
}

setup_git() {
    print_info "Setting up Git configuration..."
    install_item gitignore
    install_item gitattributes
    install_item precommit
}

setup_editor() {
    print_info "Setting up editor configuration..."
    install_item editorconfig
}

# Documents of the project: templates to fill in by hand, or by the agent with init
setup_docs() {
    print_info "Setting up project documents..."
    local id
    for id in agents-md product security contributing changelog whats-new release-notes release-body; do
        install_item "$id"
    done

    if ask_yes_no "Does the project have a user interface (add DESIGN.md)?" "n"; then
        install_item design
    fi
}

# Issue and pull request templates and workflows of one forge: the manifest rows that apply to it
setup_forge() {
    local forge id

    print_title "Which forge hosts the repository?"
    print_option 1 Gitea
    print_option 2 GitHub
    print_option 0 Skip "No forge files"
    echo ""
    while true; do
        read -p "$(echo -e "${BLUE}?${NC} Choose [0-2]: ")" choice || exit 1
        case $choice in
            1) forge=gitea; break ;;
            2) forge=github; break ;;
            0) print_info "Skipping forge files"; return 0 ;;
            *) print_warning "Please enter 0, 1 or 2." ;;
        esac
    done

    print_info "Setting up $forge templates and workflows..."
    for id in $(awk -F'\t' -v f="$forge" '$5 == f { print $1 }' <<< "$MANIFEST"); do
        install_item "$id"
    done

    # The security workflow runs them
    install_item osv-scanner
    install_item security-report
}

setup_language() {
    local choice language

    print_title "Which language is the project in? (for a Makefile with its commands)"
    print_option 1 Go
    print_option 2 "Python (uv)"
    print_option 3 "Node (pnpm)"
    print_option 4 Rust
    print_option 5 "Android (Gradle)"
    print_option 6 "C / C++"
    print_option 0 Skip "No Makefile"
    echo ""
    while true; do
        read -p "$(echo -e "${BLUE}?${NC} Choose [0-6]: ")" choice || exit 1
        case $choice in
            1) language=go; break ;;
            2) language=python; break ;;
            3) language=node; break ;;
            4) language=rust; break ;;
            5) language=android; break ;;
            6) language=c; break ;;
            0) print_info "Skipping the Makefile"; return 0 ;;
            *) print_warning "Please enter a number from 0 to 6." ;;
        esac
    done

    print_info "Setting up the $language Makefile..."
    if [ "$language" = c ]; then
        install_item clang-format
        install_item c-makefile
    else
        install_item "makefile-$language"
    fi

    # The formatters and linters of the language, with the rules of the author
    if [ "$language" = node ]; then
        install_item oxfmt-node
    elif [ "$language" = python ]; then
        install_item ruff-python
    fi
}

get_available_licenses() {
    awk -F'\t' '$1 ~ /^license-/ { sub("license-", "", $1); print $1 }' <<< "$MANIFEST"
}

setup_license() {
    if [ "$PROFILE" != "open" ]; then
        print_info "A license is only added to open source projects"
        return 0
    fi

    print_title "Which license?"

    local licenses=($(get_available_licenses))

    local i=1
    for license in "${licenses[@]}"; do
        print_option "$i" "$license"
        ((i++))
    done
    print_option 0 Skip "No license"
    echo ""

    while true; do
        read -p "$(echo -e "${BLUE}?${NC} Choose [0-${#licenses[@]}]: ")" license_choice || exit 1

        if [ "$license_choice" = "0" ]; then
            print_info "Skipping license"
            return 0
        elif [ "$license_choice" -ge 1 ] && [ "$license_choice" -le "${#licenses[@]}" ]; then
            local selected_license="${licenses[$((license_choice-1))]}"
            print_info "Selected: $selected_license"

            download_file "licenses/$selected_license" "LICENSE"

            if [ -f "LICENSE" ]; then
                read -p "$(echo -e "${BLUE}?${NC} Your name or organization: ")" name || exit 1
                read -p "$(echo -e "${BLUE}?${NC} Year (default: $(date +%Y)): ")" year || exit 1
                year=${year:-$(date +%Y)}

                sed -i.bak "s/<year>/$year/g" "LICENSE" 2>/dev/null || sed -i "" "s/<year>/$year/g" "LICENSE"
                sed -i.bak "s/<name>/$name/g" "LICENSE" 2>/dev/null || sed -i "" "s/<name>/$name/g" "LICENSE"
                rm -f "LICENSE.bak"
                print_success "License configured with $name ($year)"
            fi
            return 0
        else
            print_warning "Please enter a number between 0 and ${#licenses[@]}"
        fi
    done
}

template_basic() {
    print_title "Basic template"
    print_bullet "Git configuration (.gitignore, .gitattributes, .pre-commit-config.yaml)"
    print_bullet "Editor configuration (.editorconfig)"
    echo ""

    setup_git
    setup_editor
}

template_standard() {
    print_title "Standard template"
    print_bullet "Git configuration (.gitignore, .gitattributes, .pre-commit-config.yaml)"
    print_bullet "Editor configuration (.editorconfig)"
    print_bullet "Project documents (AGENTS, PRODUCT, SECURITY, CONTRIBUTING, CHANGELOG, WHATS_NEW)"
    print_bullet "Forge templates and workflows (Gitea or GitHub)"
    print_bullet "License (open source projects only)"
    print_bullet "Makefile of the language"
    echo ""

    setup_git
    setup_editor
    setup_docs
    setup_forge
    setup_license

    setup_language
}

template_custom() {
    print_title "Custom template: choose the components"

    if ask_yes_no "Include Git configuration?" "y"; then
        setup_git
    fi

    if ask_yes_no "Include Editor configuration?" "y"; then
        setup_editor
    fi

    setup_language

    if ask_yes_no "Include the project documents (AGENTS, PRODUCT, SECURITY, ...)?" "n"; then
        setup_docs
    fi

    if ask_yes_no "Include the forge templates and workflows?" "n"; then
        setup_forge
    fi

    setup_license
}

# Add the br-init command to the shell, so the script runs without copying its link
install_alias() {
    local rc marker="# base-repository: br-init"

    case "$(basename "${SHELL:-}")" in
        zsh) rc="$HOME/.zshrc" ;;
        bash) rc="$HOME/.bashrc" ;;
        *) print_error "Unsupported shell: ${SHELL:-unknown}. Add the function of the README by hand."; return 1 ;;
    esac

    if grep -qF "$marker" "$rc" 2>/dev/null; then
        print_info "br-init is already in $rc"
        return 0
    fi

    if ask_yes_no "Add the br-init command to $rc?" "y"; then
        {
            echo ""
            echo "$marker"
            echo "br-init() { bash -c \"\$(curl -fsSL \"\${BASE_URL:-https://raw.githubusercontent.com/StafLoker/base-repository/main}/setup.sh\")\" -- \"\$@\"; }"
        } >> "$rc"
        print_success "Added to $rc. Open a new terminal, then run: br-init"
    fi
}

show_menu() {
    print_title "Select a template to install"
    print_option 1 Basic "Git + Editor"
    print_option 2 Standard "Basic + Documents + Forge files + License + Makefile"
    print_option 3 Custom "Choose each part"
    echo ""
}

main() {
    if [ "${1:-}" = "--alias" ]; then
        install_alias
        exit $?
    fi

    if [ ! -w "." ]; then
        print_error "Cannot write to current directory"
        exit 1
    fi

    if ! command -v curl &> /dev/null; then
        print_error "curl is required but not installed"
        exit 1
    fi

    print_banner
    echo ""
    print_info "Current directory: $(pwd)"

    load_manifest
    choose_profile

    if [ $# -eq 1 ]; then
        choice="$1"
    else
        show_menu
        read -p "$(echo -e "${BLUE}?${NC} Choose [1-3]: ")" choice || exit 1
    fi

    case $choice in
        1)
            template_basic
            ;;
        2)
            template_standard
            ;;
        3)
            template_custom
            ;;
        *)
            print_error "Invalid choice"
            exit 1
            ;;
    esac

    echo ""
    print_success "Setup complete!"
    print_title "Next steps"
    print_bullet "Review and customize the downloaded files"
    if [ -f ".pre-commit-config.yaml" ]; then
        print_bullet "Install the hooks: pre-commit install (needs https://pre-commit.com)"
    fi
    if [ -f "LICENSE" ]; then
        print_bullet "Verify LICENSE information is correct"
    fi
    echo ""
}

main "$@"
