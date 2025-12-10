#!/usr/bin/env zsh

#===============================================================================
# PYENV SETUP SCRIPT FOR ARCH LINUX - ZSH EDITION
# "I use Arch btw" - Every Arch user, always
#
# Features:
#   - Arrow key menu navigation (because mice are for GUIs)
#   - Automatic shell configuration with backup to /tmp
#   - Python project auto-detection in git repositories
#   - Multiple Python implementation support (CPython, PyPy, etc.)
#   - Senior dev approved error handling (junior devs: take notes)
#===============================================================================

# Enable zsh modules - because we're not savages using bash
zmodload zsh/curses 2>/dev/null || true
zmodload zsh/datetime
zmodload zsh/stat
zmodload zsh/system
zmodload zsh/terminfo
zmodload zsh/parameter

setopt NO_BEEP              # We're not in the 80s anymore
setopt EXTENDED_GLOB        # Senior dev power move
setopt NULL_GLOB            # Don't throw tantrums over missing files
setopt PIPE_FAIL            # Actually catch pipe failures like a professional
setopt LOCAL_OPTIONS        # Keep our options to ourselves
setopt LOCAL_TRAPS          # Same with traps

readonly SCRIPT_VERSION="2.0.0-arch-btw"
readonly SCRIPT_NAME="${0:t}"

#===============================================================================
# COLORS AND FORMATTING
# Because we're not animals staring at monochrome terminals
# (Unless you're into that retro aesthetic, no judgment)
#===============================================================================

typeset -A colors
colors=(
    red       $'\033[0;31m'
    green     $'\033[0;32m'
    yellow    $'\033[1;33m'
    blue      $'\033[0;34m'
    cyan      $'\033[0;36m'
    magenta   $'\033[0;35m'
    bold      $'\033[1m'
    dim       $'\033[2m'
    italic    $'\033[3m'
    underline $'\033[4m'
    blink     $'\033[5m'    # Please never use this
    reset     $'\033[0m'
)

# Short aliases because typing is hard
readonly RED=${colors[red]}
readonly GREEN=${colors[green]}
readonly YELLOW=${colors[yellow]}
readonly BLUE=${colors[blue]}
readonly CYAN=${colors[cyan]}
readonly MAGENTA=${colors[magenta]}
readonly BOLD=${colors[bold]}
readonly DIM=${colors[dim]}
readonly ITALIC=${colors[italic]}
readonly NC=${colors[reset]}

#===============================================================================
# CONFIGURATION PATHS
# Where the magic happens (and by magic, I mean config files)
#===============================================================================

readonly BASHRC="${HOME}/.bashrc"
readonly BASH_PROFILE="${HOME}/.bash_profile"
readonly ZSHRC="${HOME}/.zshrc"
readonly FISH_CONFIG="${HOME}/.config/fish/config.fish"
readonly PYENV_ROOT="${PYENV_ROOT:-${HOME}/.pyenv}"
readonly BACKUP_DIR="/tmp/pyenv-setup-backups-${USER}"
readonly CONFIG_MARKER="# >>> pyenv-setup managed block >>>"
readonly CONFIG_MARKER_END="# <<< pyenv-setup managed block <<<"

# Arch-specific paths (because we read the wiki)
readonly PACMAN_PYENV="/usr/bin/pyenv"

#===============================================================================
# ARCH LINUX WISDOM & DEV HUMOR
# Because coding without humor is just typing
#===============================================================================

typeset -a ARCH_WISDOM
ARCH_WISDOM=(
    "Remember: The Arch Wiki knows all, sees all."
    "If it's not in the wiki, it doesn't exist."
    "btw, I use Arch"
    "Have you tried reading the wiki?"
    "Pacman goes nom nom nom on your packages"
    "systemd: because init scripts were too simple"
    "AUR: where trust is just a -Syu away"
    "Rolling release: living dangerously, one update at a time"
    "Minimal install: 3 days later, you have a browser"
    "Arch: because Ubuntu was too easy"
)

typeset -a JUNIOR_VS_SENIOR
JUNIOR_VS_SENIOR=(
    "Junior: 'It works on my machine!' | Senior: 'Here's the Docker config.'"
    "Junior: 'I'll fix it later' | Senior: *writes TODO that stays for 5 years*"
    "Junior: 'What's a man page?' | Senior: *sighs in RTFM*"
    "Junior: Uses 47 npm packages | Senior: 'We have that in stdlib'"
    "Junior: 'Stack Overflow said...' | Senior: 'The source code says...'"
    "Junior: Commits 'fixed stuff' | Senior: Commits 'fixed stuff (attempt #47)'"
    "Junior: 'Python 2 still works!' | Senior: *visible pain*"
    "Junior: 'What's a virtual env?' | Senior: *pyenv intensifies*"
    "Junior: 'I'll just use global pip' | Senior: *clutches pearls*"
    "Junior: 'Requirements.txt is fine' | Senior: 'poetry.lock or gtfo'"
)

typeset -a LOADING_MESSAGES
LOADING_MESSAGES=(
    "Consulting the Arch Wiki..."
    "Summoning pacman..."
    "Reticulating splines..."
    "Compiling excuses..."
    "Blaming the intern..."
    "Mass-producing virtual environments..."
    "Interpreting the Python..."
    "Converting coffee to code..."
    "Deprecating Python 2 (again)..."
    "Searching Stack Overflow..."
)

get_random_wisdom() {
    print -r -- "${ARCH_WISDOM[RANDOM % ${#ARCH_WISDOM[@]} + 1]}"
}

get_random_humor() {
    print -r -- "${JUNIOR_VS_SENIOR[RANDOM % ${#JUNIOR_VS_SENIOR[@]} + 1]}"
}

get_loading_message() {
    print -r -- "${LOADING_MESSAGES[RANDOM % ${#LOADING_MESSAGES[@]} + 1]}"
}

#===============================================================================
# UTILITY FUNCTIONS
# The boring but necessary stuff that makes everything work
#===============================================================================

print_header() {
    clear
    print -P "%F{cyan}%B"
    cat << 'EOF'
   ╔═══════════════════════════════════════════════════════════════════════════╗
   ║                                                                           ║
   ║      ██████╗ ██╗   ██╗███████╗███╗   ██╗██╗   ██╗                         ║
   ║      ██╔══██╗╚██╗ ██╔╝██╔════╝████╗  ██║██║   ██║                         ║
   ║      ██████╔╝ ╚████╔╝ █████╗  ██╔██╗ ██║██║   ██║  ⚡ ZSH Edition ⚡       ║
   ║      ██╔═══╝   ╚██╔╝  ██╔══╝  ██║╚██╗██║╚██╗ ██╔╝                         ║
   ║      ██║        ██║   ███████╗██║ ╚████║ ╚████╔╝   "I use Arch btw"       ║
   ║      ╚═╝        ╚═╝   ╚══════╝╚═╝  ╚═══╝  ╚═══╝                           ║
   ║                                                                           ║
   ╚═══════════════════════════════════════════════════════════════════════════╝
EOF
    print -P "%f%b"
    print ""
    print -P "   %F{dim}Version ${SCRIPT_VERSION}%f"
    print -P "   %F{dim}${ITALIC}$(get_random_wisdom)%f"
    print ""
}

print_status() {
    print -P "  %F{green}[✓]%f $1"
}

print_warning() {
    print -P "  %F{yellow}[!]%f $1"
}

print_error() {
    print -P "  %F{red}[✗]%f $1"
}

print_info() {
    print -P "  %F{blue}[i]%f $1"
}

print_debug() {
    # Senior dev trick: debug messages that actually help
    [[ -n "${DEBUG:-}" ]] && print -P "  %F{magenta}[DEBUG]%f $1"
}

print_section() {
    print ""
    print -P "  %B%F{magenta}━━━ $1 ━━━%f%b"
    print ""
}

print_humor() {
    print ""
    print -P "  %F{dim}${ITALIC}💡 $(get_random_humor)%f"
    print ""
}

press_enter() {
    print ""
    print -P "  %F{dim}Press Enter to continue (or contemplate your life choices)...%f"
    read -r
}

confirm_action() {
    local prompt="$1"
    local default="${2:-n}"
    local response
    
    print ""
    if [[ "$default" == "y" ]]; then
        print -nP "  %F{yellow}$prompt [Y/n]:%f "
    else
        print -nP "  %F{yellow}$prompt [y/N]:%f "
    fi
    
    read -r response
    response="${response:-$default}"
    
    [[ "$response" =~ ^[Yy]$ ]]
}

# Create timestamp for backups - senior dev style (ISO 8601 because we're civilized)
get_timestamp() {
    strftime "%Y%m%d_%H%M%S" $EPOCHSECONDS
}

#===============================================================================
# ARROW KEY MENU SYSTEM
# Because clicking is for people who haven't discovered the terminal
#===============================================================================

# Hide cursor helper
cursor_hide() {
    echoti civis 2>/dev/null || print -n '\033[?25l'
}

# Show cursor helper
cursor_show() {
    echoti cnorm 2>/dev/null || print -n '\033[?25h'
}

# Single selection menu with arrow key navigation
# Usage: select_option "Option 1" "Option 2" "Option 3"
# Returns: selected index (0-based) via $?
select_option() {
    local -a options=("$@")
    local selected=0
    local num_options=${#options[@]}
    local key
    local escape_seq
    
    cursor_hide
    
    # Save cursor position
    print -n '\033[s'
    
    while true; do
        # Restore cursor position
        print -n '\033[u'
        
        # Display options
        for i in {1..$num_options}; do
            # Clear line
            print -n '\033[2K'
            
            if (( i - 1 == selected )); then
                print -P "    %F{green}%B▶ ${options[$i]}%f%b"
            else
                print -P "      %F{dim}${options[$i]}%f"
            fi
        done
        
        # Read single character
        read -rsk1 key
        
        case "$key" in
            $'\e')  # Escape sequence
                read -rsk2 -t 0.1 escape_seq 2>/dev/null || true
                case "$escape_seq" in
                    '[A'|'OA')  # Up arrow
                        (( selected-- ))
                        (( selected < 0 )) && selected=$(( num_options - 1 ))
                        ;;
                    '[B'|'OB')  # Down arrow
                        (( selected++ ))
                        (( selected >= num_options )) && selected=0
                        ;;
                esac
                ;;
            $'\n'|'')  # Enter key
                cursor_show
                return $selected
                ;;
            'k'|'K')  # Vim up
                (( selected-- ))
                (( selected < 0 )) && selected=$(( num_options - 1 ))
                ;;
            'j'|'J')  # Vim down
                (( selected++ ))
                (( selected >= num_options )) && selected=0
                ;;
            'q'|'Q')  # Quit
                cursor_show
                return 255
                ;;
        esac
    done
}

# Multi-selection menu with space to toggle
# Arguments: array name for options, array name for selections (will be modified)
select_multiple() {
    local opts_name=$1 sel_name=$2
    local current=0 key escape_seq
    
    # Use (P) parameter expansion for indirection (zsh way)
    local -a opts=("${(@P)opts_name}")
    local -a sel=("${(@P)sel_name}")
    local num_options=${#opts}
    
    cursor_hide
    print -n '\033[s'
    
    while true; do
        print -n '\033[u'
        
        for i in {1..$num_options}; do
            print -n '\033[2K'
            local check=" "
            (( sel[i] )) && check="${GREEN}✓${NC}"
            
            if (( i - 1 == current )); then
                print -P "    %F{green}%B▶%f%b [${check}] %B${opts[i]}%b"
            else
                print -P "      [${check}] %F{dim}${opts[i]}%f"
            fi
        done
        
        print -n '\033[2K\n\033[2K'
        print -P "    %F{dim}[↑↓/jk] Navigate  [Space] Toggle  [Enter] Confirm  [a] All  [n] None%f"
        
        read -rsk1 key
        
        case "$key" in
            $'\e')
                read -rsk2 -t 0.1 escape_seq 2>/dev/null || true
                case "$escape_seq" in
                    '[A'|'OA') (( current = current ? current - 1 : num_options - 1 )) ;;
                    '[B'|'OB') (( current = (current + 1) % num_options )) ;;
                esac ;;
            ' ') (( sel[current + 1] = !sel[current + 1] )) ;;
            $'\n'|'')
                set -A "$sel_name" "${sel[@]}"  # Write back using set -A
                cursor_show
                return 0 ;;
            'a'|'A') for i in {1..$num_options}; do sel[i]=1; done ;;
            'n'|'N') for i in {1..$num_options}; do sel[i]=0; done ;;
            'k'|'K') (( current = current ? current - 1 : num_options - 1 )) ;;
            'j'|'J') (( current = (current + 1) % num_options )) ;;
        esac
    done
}

# Text input with prompt
get_input() {
    local prompt="$1"
    local default="${2:-}"
    local result
    
    print ""
    if [[ -n "$default" ]]; then
        print -nP "  %F{cyan}$prompt%f [%F{dim}$default%f]: "
    else
        print -nP "  %F{cyan}$prompt%f: "
    fi
    
    read -r result
    print -r -- "${result:-$default}"
}

#===============================================================================
# PYENV DETECTION
# Where we figure out if you've already seen the light
#===============================================================================

check_pyenv_installed() {
    # Check PATH first (the civilized way)
    if (( $+commands[pyenv] )); then
        return 0
    fi
    
    # Check home directory pyenv installation
    [[ -x "${HOME}/.pyenv/bin/pyenv" ]] && return 0
    
    # Check user local bin
    [[ -x "${HOME}/.local/bin/pyenv" ]] && return 0
    
    # Check system installation (pacman - the Arch way)
    [[ -x "${PACMAN_PYENV}" ]] && return 0
    
    # Check common binary locations (for the adventurous)
    local bin_paths=(
        "${HOME}/bin/pyenv"
        "${HOME}/.bin/pyenv"
        "/usr/local/bin/pyenv"
    )
    
    for path in $bin_paths; do
        [[ -x "$path" ]] && return 0
    done
    
    return 1
}

get_pyenv_location() {
    if (( $+commands[pyenv] )); then
        print -r -- "${commands[pyenv]}"
        return
    fi
    
    local paths=(
        "${HOME}/.pyenv/bin/pyenv"
        "${HOME}/.local/bin/pyenv"
        "${PACMAN_PYENV}"
        "${HOME}/bin/pyenv"
        "/usr/local/bin/pyenv"
    )
    
    for path in $paths; do
        if [[ -x "$path" ]]; then
            print -r -- "$path"
            return
        fi
    done
}

get_pyenv_version() {
    local pyenv_cmd
    
    if (( $+commands[pyenv] )); then
        pyenv --version 2>/dev/null | head -1 || print "unknown"
        return
    fi
    
    pyenv_cmd=$(get_pyenv_location)
    if [[ -n "$pyenv_cmd" ]]; then
        "$pyenv_cmd" --version 2>/dev/null | head -1 || print "unknown"
    else
        print "not installed"
    fi
}

init_pyenv_for_script() {
    if (( $+commands[pyenv] )); then
        return 0
    fi
    
    if [[ -d "${HOME}/.pyenv" ]]; then
        export PYENV_ROOT="${HOME}/.pyenv"
        path=("${PYENV_ROOT}/bin" $path)
        if (( $+commands[pyenv] )); then
            eval "$(pyenv init -)" 2>/dev/null || true
            return 0
        fi
    fi
    
    if [[ -x "${PACMAN_PYENV}" ]]; then
        path=("/usr/bin" $path)
        eval "$(pyenv init -)" 2>/dev/null || true
        return 0
    fi
    
    return 1
}

#===============================================================================
# SHELL CONFIGURATION GENERATORS
# Where we inject our tentacles into your precious dotfiles
#===============================================================================

generate_bash_config() {
    cat << 'BASH_PYENV_CONFIG'

# >>> pyenv-setup managed block >>>
# Added by pyenv-setup script - "I use Arch btw"
# WARNING: Removing this block may cause existential Python crises
# Documentation: Read the Arch Wiki (obviously)

# Initialize pyenv (because global pip is a sin)
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv &>/dev/null && eval "$(pyenv init -)"

# Python project auto-detection in git repositories
# Senior dev feature: automatically nags you about missing .python-version
__pyenv_detect_python_project() {
    local git_root
    
    # Check if we're in a git repository
    if ! git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
        unset __PYENV_PROJECT_ROOT
        return
    fi
    
    # Skip if already notified for this project (we're not THAT annoying)
    [[ "${__PYENV_PROJECT_ROOT:-}" == "$git_root" ]] && return
    
    # Check if .python-version exists (pyenv handles this automatically)
    if [[ -f "$git_root/.python-version" ]]; then
        export __PYENV_PROJECT_ROOT="$git_root"
        return
    fi
    
    # Detect Python project indicators
    local python_indicators=(
        "pyproject.toml"
        "setup.py"
        "setup.cfg"
        "requirements.txt"
        "Pipfile"
        "poetry.lock"
        "tox.ini"
        "manage.py"
        "conda.yaml"
        "environment.yml"
    )
    
    for indicator in "${python_indicators[@]}"; do
        if [[ -f "$git_root/$indicator" ]]; then
            echo -e "\033[0;34m[pyenv]\033[0m 🐍 Python project detected: \033[1m$(basename "$git_root")\033[0m"
            echo -e "        No .python-version file found."
            echo -e "        Junior move! Run: \033[1;33mpyenv local <version>\033[0m"
            echo ""
            export __PYENV_PROJECT_ROOT="$git_root"
            return
        fi
    done
    
    # Check for Python files in root
    if compgen -G "$git_root/*.py" > /dev/null 2>&1; then
        echo -e "\033[0;34m[pyenv]\033[0m 🐍 Python files detected in: \033[1m$(basename "$git_root")\033[0m"
        echo -e "        Consider: \033[1;33mpyenv local <version>\033[0m"
        echo ""
        export __PYENV_PROJECT_ROOT="$git_root"
    fi
}

# Override cd to trigger project detection (senior dev approved)
cd() {
    builtin cd "$@" || return
    __pyenv_detect_python_project
}

pushd() {
    builtin pushd "$@" || return
    __pyenv_detect_python_project
}

popd() {
    builtin popd "$@" || return
    __pyenv_detect_python_project
}

# Check on shell startup
__pyenv_detect_python_project

# <<< pyenv-setup managed block <<<
BASH_PYENV_CONFIG
}

generate_zsh_config() {
    cat << 'ZSH_PYENV_CONFIG'

# >>> pyenv-setup managed block >>>
# Added by pyenv-setup script - "I use Arch btw"
# This is ZSH, so we're automatically cooler than bash users
# Pro tip: zsh has arrays that start at 1, bash starts at 0. Choose wisely.

# Initialize pyenv (the proper way)
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
(( $+commands[pyenv] )) && eval "$(pyenv init -)"

# Python project auto-detection in git repositories
# Uses zsh's superior hook system (bash users in shambles)
__pyenv_detect_python_project() {
    local git_root
    
    if ! git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
        unset __PYENV_PROJECT_ROOT
        return
    fi
    
    [[ "${__PYENV_PROJECT_ROOT:-}" == "$git_root" ]] && return
    
    if [[ -f "$git_root/.python-version" ]]; then
        export __PYENV_PROJECT_ROOT="$git_root"
        return
    fi
    
    local python_indicators=(
        "pyproject.toml" "setup.py" "setup.cfg" "requirements.txt"
        "Pipfile" "poetry.lock" "tox.ini" "manage.py"
        "conda.yaml" "environment.yml"
    )
    
    for indicator in $python_indicators; do
        if [[ -f "$git_root/$indicator" ]]; then
            print -P "%F{blue}[pyenv]%f 🐍 Python project detected: %B$(basename "$git_root")%b"
            print -P "        No .python-version file found."
            print -P "        Junior move! Run: %F{yellow}%Bpyenv local <version>%b%f"
            print ""
            export __PYENV_PROJECT_ROOT="$git_root"
            return
        fi
    done
    
    # zsh glob magic (bash could never)
    if [[ -n "$git_root"/*.py(#qN) ]]; then
        print -P "%F{blue}[pyenv]%f 🐍 Python files detected in: %B$(basename "$git_root")%b"
        print -P "        Consider: %F{yellow}%Bpyenv local <version>%b%f"
        print ""
        export __PYENV_PROJECT_ROOT="$git_root"
    fi
}

# Hook into directory changes using zsh's chpwd hook (the elegant way)
autoload -Uz add-zsh-hook
add-zsh-hook chpwd __pyenv_detect_python_project

# Check on shell startup
__pyenv_detect_python_project

# <<< pyenv-setup managed block <<<
ZSH_PYENV_CONFIG
}

generate_fish_config() {
    cat << 'FISH_PYENV_CONFIG'

# >>> pyenv-setup managed block >>>
# Added by pyenv-setup script - "I use Arch btw"
# Fish: for people who think bash syntax is too boring
# Also, fish is technically not POSIX compliant and we love it

# Initialize pyenv
set -gx PYENV_ROOT $HOME/.pyenv
if test -d $PYENV_ROOT/bin
    fish_add_path $PYENV_ROOT/bin
end
if type -q pyenv
    pyenv init - | source
end

# Python project auto-detection in git repositories
function __pyenv_detect_python_project --on-variable PWD
    set -l git_root (git rev-parse --show-toplevel 2>/dev/null)
    
    if test -z "$git_root"
        set -e __PYENV_PROJECT_ROOT
        return
    end
    
    if test "$__PYENV_PROJECT_ROOT" = "$git_root"
        return
    end
    
    if test -f "$git_root/.python-version"
        set -gx __PYENV_PROJECT_ROOT $git_root
        return
    end
    
    set -l indicators pyproject.toml setup.py setup.cfg requirements.txt Pipfile poetry.lock tox.ini manage.py conda.yaml environment.yml
    
    for indicator in $indicators
        if test -f "$git_root/$indicator"
            set_color blue
            echo -n "[pyenv]"
            set_color normal
            echo " 🐍 Python project detected: "(set_color --bold)(basename $git_root)(set_color normal)
            echo "        No .python-version file found."
            echo -n "        Junior move! Run: "
            set_color yellow --bold
            echo -n "pyenv local <version>"
            set_color normal
            echo
            echo
            set -gx __PYENV_PROJECT_ROOT $git_root
            return
        end
    end
    
    if count $git_root/*.py >/dev/null 2>&1
        set_color blue
        echo -n "[pyenv]"
        set_color normal
        echo " 🐍 Python files detected in: "(set_color --bold)(basename $git_root)(set_color normal)
        echo -n "        Consider: "
        set_color yellow --bold
        echo "pyenv local <version>"
        set_color normal
        echo
        set -gx __PYENV_PROJECT_ROOT $git_root
    end
end

# Check on shell startup
__pyenv_detect_python_project

# <<< pyenv-setup managed block <<<
FISH_PYENV_CONFIG
}

#===============================================================================
# SHELL CONFIGURATION FUNCTIONS
# The part where we carefully modify your dotfiles (with backups, we're not monsters)
#===============================================================================

check_shell_configured() {
    local config_file="$1"
    
    if [[ -f "$config_file" ]]; then
        grep -q "${CONFIG_MARKER}" "$config_file" 2>/dev/null
        return $?
    fi
    return 1
}

ensure_backup_dir() {
    if [[ ! -d "${BACKUP_DIR}" ]]; then
        mkdir -p "${BACKUP_DIR}" || {
            print_error "Failed to create backup directory: ${BACKUP_DIR}"
            print_error "Junior dev moment: check your /tmp permissions"
            return 1
        }
        chmod 700 "${BACKUP_DIR}"
    fi
    return 0
}

backup_config_file() {
    local config_file="$1"
    
    ensure_backup_dir || return 1
    
    if [[ -f "$config_file" ]]; then
        local filename="${config_file:t}"
        local backup="${BACKUP_DIR}/${filename}.bak.$(get_timestamp)"
        cp "$config_file" "$backup" && print -r -- "$backup"
    fi
}

remove_existing_config() {
    local config_file="$1"
    
    if [[ ! -f "$config_file" ]]; then
        return 0
    fi
    
    if ! grep -q "${CONFIG_MARKER}" "$config_file"; then
        return 0
    fi
    
    # Create backup first (senior dev protocol)
    backup_config_file "$config_file" >/dev/null
    
    # Remove the managed block using sed
    # This is the senior dev way - juniors would use 47 lines of Python for this
    sed -i "/${CONFIG_MARKER}/,/${CONFIG_MARKER_END}/d" "$config_file"
}

setup_shells() {
    print_header
    print_section "Shell Configuration"
    
    print_info "Backups will be saved to: ${BOLD}${BACKUP_DIR}${NC}"
    print ""
    
    # Detect available shells using zsh's built-in command lookup
    local -a shell_names=()
    local -a shell_types=()
    local -a shell_selected=()
    
    if (( $+commands[bash] )); then
        shell_names+=("Bash  →  ${BASHRC}")
        shell_types+=("bash")
        if check_shell_configured "${BASHRC}"; then
            shell_selected+=(0)  # Already configured
        else
            shell_selected+=(1)
        fi
    fi
    
    if (( $+commands[zsh] )); then
        shell_names+=("Zsh   →  ${ZSHRC}  ${BOLD}(recommended for Arch chads)${NC}")
        shell_types+=("zsh")
        if check_shell_configured "${ZSHRC}"; then
            shell_selected+=(0)
        else
            shell_selected+=(1)
        fi
    fi
    
    if (( $+commands[fish] )); then
        shell_names+=("Fish  →  ${FISH_CONFIG}")
        shell_types+=("fish")
        if check_shell_configured "${FISH_CONFIG}"; then
            shell_selected+=(0)
        else
            shell_selected+=(1)
        fi
    fi
    
    if (( ${#shell_names[@]} == 0 )); then
        print_error "No supported shells found (bash, zsh, or fish)"
        print_error "This is a strange system... are you running this in a container?"
        press_enter
        return 1
    fi
    
    # Show status of each shell
    print_info "Detected shells:"
    print ""
    for i in {1..${#shell_types[@]}}; do
        local config_file
        case "${shell_types[$i]}" in
            bash) config_file="${BASHRC}" ;;
            zsh)  config_file="${ZSHRC}" ;;
            fish) config_file="${FISH_CONFIG}" ;;
        esac
        
        if check_shell_configured "$config_file"; then
            print -P "    %F{green}●%f ${(C)shell_types[$i]} - %F{green}already configured%f ✓"
        else
            print -P "    %F{yellow}○%f ${(C)shell_types[$i]} - %F{yellow}not configured%f"
        fi
    done
    
    print ""
    print -P "  %F{dim}Select shells to configure:%f"
    print -P "  %F{dim}(Already configured shells will be updated with fresh config)%f"
    print ""
    
    print -n '\033[s'
    
    select_multiple shell_names shell_selected
    
    print_header
    print_section "Applying Configuration"
    
    local configured_count=0
    local updated_count=0
    
    for i in {1..${#shell_types[@]}}; do
        if (( shell_selected[$i] == 1 )); then
            local shell_type="${shell_types[$i]}"
            local config_file
            local config_content
            
            case "$shell_type" in
                bash)
                    config_file="${BASHRC}"
                    config_content=$(generate_bash_config)
                    ;;
                zsh)
                    config_file="${ZSHRC}"
                    config_content=$(generate_zsh_config)
                    ;;
                fish)
                    config_file="${FISH_CONFIG}"
                    config_content=$(generate_fish_config)
                    # Create fish config directory if it doesn't exist
                    mkdir -p "${FISH_CONFIG:h}"
                    ;;
            esac
            
            local was_configured=false
            if check_shell_configured "$config_file"; then
                was_configured=true
            fi
            
            # Backup existing config
            if [[ -f "$config_file" ]]; then
                local backup
                backup=$(backup_config_file "$config_file")
                if [[ -n "$backup" ]]; then
                    print_info "Backed up: ${backup:t}"
                fi
            fi
            
            # Remove existing pyenv config block if present
            if $was_configured; then
                remove_existing_config "$config_file"
                print_info "${(C)shell_type}: Updating existing configuration..."
                (( updated_count++ ))
            else
                print_info "${(C)shell_type}: Adding new configuration..."
                (( configured_count++ ))
            fi
            
            # Append configuration
            print -r -- "$config_content" >> "$config_file"
            print_status "${(C)shell_type} configured successfully"
        fi
    done
    
    print ""
    
    if (( configured_count > 0 || updated_count > 0 )); then
        print_status "Configuration complete!"
        print_info "New: ${configured_count} | Updated: ${updated_count}"
        print ""
        print_info "To apply changes, restart your shell or run:"
        print ""
        
        for i in {1..${#shell_types[@]}}; do
            if (( shell_selected[$i] == 1 )); then
                case "${shell_types[$i]}" in
                    bash) print -P "    %F{cyan}source ~/.bashrc%f" ;;
                    zsh)  print -P "    %F{cyan}source ~/.zshrc%f" ;;
                    fish) print -P "    %F{cyan}source ~/.config/fish/config.fish%f" ;;
                esac
            fi
        done
        
        print_humor
    else
        print_warning "No shells were selected for configuration"
        print_info "That's okay, we don't judge... much"
    fi
    
    print_info "Backups saved in: ${BACKUP_DIR}"
    
    press_enter
}

#===============================================================================
# INSTALLATION FUNCTIONS
# Where pacman does the heavy lifting
#===============================================================================

install_pyenv() {
    print_header
    print_section "Install pyenv"
    
    if check_pyenv_installed; then
        local location
        location=$(get_pyenv_location)
        
        print_warning "pyenv is already installed! (Good job, you're ahead of the curve)"
        print_info "Location: ${location}"
        print_info "Version: $(get_pyenv_version)"
        print ""
        
        print -P "  %F{dim}What would you like to do?%f"
        print ""
        print -n '\033[s'
        
        local options=(
            "Reinstall pyenv (pacman -S style)"
            "Go back to main menu"
        )
        
        select_option "${options[@]}"
        local choice=$?
        
        if (( choice == 1 )) || (( choice == 255 )); then
            return
        fi
    fi
    
    print_header
    print_section "Installing pyenv via pacman"
    
    print_info "This will install the following packages:"
    print_info "(Reading from the sacred texts of the Arch Wiki...)"
    print ""
    print -P "    %F{cyan}•%f pyenv          - The Python version manager"
    print -P "    %F{cyan}•%f base-devel     - Build tools (for compiling Python)"
    print -P "    %F{cyan}•%f openssl        - Because security matters"
    print -P "    %F{cyan}•%f zlib           - Compression library"
    print -P "    %F{cyan}•%f xz             - More compression"
    print -P "    %F{cyan}•%f tk             - For tkinter GUIs"
    print -P "    %F{cyan}•%f sqlite         - Database support"
    print -P "    %F{cyan}•%f readline       - For REPL goodness"
    print -P "    %F{cyan}•%f bzip2          - Even more compression"
    print -P "    %F{cyan}•%f libffi         - Foreign function interface"
    print ""
    
    if ! confirm_action "Proceed with installation? (sudo required)" "y"; then
        print_warning "Installation cancelled"
        print_info "$(get_random_wisdom)"
        press_enter
        return
    fi
    
    print ""
    print_info "$(get_loading_message)"
    print ""
    
    # The actual installation - let pacman do its thing
    if sudo pacman -S --needed --noconfirm \
        pyenv \
        base-devel \
        openssl \
        zlib \
        xz \
        tk \
        sqlite \
        readline \
        bzip2 \
        libffi; then
        
        print ""
        print_status "pyenv installed successfully! 🎉"
        print_info "Version: $(get_pyenv_version)"
        print ""
        print_info "Now proceeding to shell configuration..."
        print_info "(Because an uninitialized pyenv is like an unread Arch Wiki page)"
        sleep 2
        
        # Automatically run shell setup after installation
        setup_shells
    else
        print ""
        print_error "Installation failed! 😱"
        print_error "Check the error messages above for details"
        print_info "Common fixes:"
        print -P "    %F{cyan}•%f Run: sudo pacman -Syu (update first)"
        print -P "    %F{cyan}•%f Check: /etc/pacman.conf for mirror issues"
        print -P "    %F{cyan}•%f Read: the Arch Wiki (obviously)"
        press_enter
    fi
}

#===============================================================================
# PYTHON VERSION MANAGEMENT
# The whole point of pyenv, really
#===============================================================================

# Python implementation types with descriptions
typeset -A PYTHON_IMPLS
PYTHON_IMPLS=(
    cpython    "CPython (Standard Python - what 99% of people want)"
    pypy       "PyPy (JIT-compiled, faster for long-running code)"
    anaconda   "Anaconda (Data science bundle - thicc but useful)"
    miniconda  "Miniconda (Minimal conda - for the minimalists)"
    stackless  "Stackless (Microthreads - for the concurrency nerds)"
)

# Python implementation categories for pyenv install --list filtering
typeset -A PYTHON_PATTERNS
PYTHON_PATTERNS=(
    cpython    '^[[:space:]]*[0-9]+\.[0-9]+\.[0-9]+$'
    pypy       '^[[:space:]]*pypy3'
    anaconda   '^[[:space:]]*anaconda3'
    miniconda  '^[[:space:]]*miniconda3'
    stackless  '^[[:space:]]*stackless-3'
)

list_installed_versions() {
    if ! init_pyenv_for_script; then
        return 1
    fi
    
    pyenv versions 2>/dev/null || print "  (none installed)"
}

select_python_implementation() {
    print_header
    print_section "Select Python Implementation"
    
    print_info "Choose your Python flavor:"
    print_info "(Senior dev tip: CPython is usually what you want)"
    print ""
    print -P "    %F{green}•%f %BCPython%b    - The official implementation. Boring but reliable."
    print -P "    %F{blue}•%f %BPyPy%b       - Up to 4x faster for long-running programs."
    print -P "    %F{magenta}•%f %BAnaconda%b  - Comes with 1500+ packages. Data scientists love it."
    print -P "    %F{cyan}•%f %BMiniconda%b - Minimal conda. For those who like to suffer... er, customize."
    print -P "    %F{yellow}•%f %BStackless%b - Microthreads for concurrent programming wizards."
    print ""
    print_humor
    print ""
    
    print -n '\033[s'
    
    local options=(
        "CPython (Recommended for most users)"
        "PyPy (Speed demon mode)"
        "Anaconda (Data science starter pack)"
        "Miniconda (Minimalist data science)"
        "Stackless (I know what I'm doing)"
        "← Back to menu"
    )
    
    select_option "${options[@]}"
    local choice=$?
    
    case $choice in
        0) print "cpython" ;;
        1) print "pypy" ;;
        2) print "anaconda" ;;
        3) print "miniconda" ;;
        4) print "stackless" ;;
        *) print "" ;;
    esac
}

install_python_version() {
    print_header
    print_section "Install Python Version"
    
    if ! check_pyenv_installed; then
        print_error "pyenv is not installed!"
        print_info "Please install pyenv first from the main menu"
        print_info "Junior dev mistake #47: trying to run before you can walk"
        press_enter
        return
    fi
    
    if ! init_pyenv_for_script; then
        print_error "Failed to initialize pyenv"
        print_error "This shouldn't happen... did you read the wiki?"
        press_enter
        return
    fi
    
    # Select implementation type first
    local impl_type
    impl_type=$(select_python_implementation)
    
    [[ -z "$impl_type" ]] && return
    
    print_header
    print_section "Available ${(C)impl_type} Versions"
    
    print_info "$(get_loading_message)"
    print ""
    
    # Get available versions for the selected implementation
    local pattern="${PYTHON_PATTERNS[$impl_type]}"
    local versions
    
    versions=$(pyenv install --list 2>/dev/null | \
               grep -E "$pattern" | \
               sed 's/^[[:space:]]*//' | \
               tail -20)
    
    if [[ -z "$versions" ]]; then
        print_error "Could not fetch ${impl_type} versions"
        print_info "Check your internet connection (or blame DNS)"
        press_enter
        return
    fi
    
    # Convert to array (zsh style - arrays start at 1, like civilized people)
    local -a ver_array
    ver_array=("${(@f)versions}")
    ver_array+=("← Back to menu")
    
    print -P "  %F{dim}Select version to install (newest at bottom):%f"
    print ""
    print -n '\033[s'
    
    select_option "${ver_array[@]}"
    local choice=$?
    
    if (( choice == ${#ver_array[@]} - 1 )) || (( choice == 255 )); then
        return
    fi
    
    # zsh arrays are 1-indexed, but select_option returns 0-indexed
    local selected_version="${ver_array[choice + 1]}"
    
    print_header
    print_section "Installing ${selected_version}"
    
    print_warning "This may take 5-15 minutes (or 30+ for Anaconda)"
    print_info "pyenv compiles Python from source because we're not casuals"
    print_info "$(get_loading_message)"
    print ""
    
    # Show a fun progress indicator
    local start_time=$EPOCHSECONDS
    
    if pyenv install "$selected_version"; then
        local elapsed=$(( EPOCHSECONDS - start_time ))
        print ""
        print_status "${selected_version} installed successfully! 🐍🎉"
        print_info "Compilation time: ${elapsed} seconds"
        
        if (( elapsed < 60 )); then
            print_info "Wow, that was fast! Nice hardware."
        elif (( elapsed > 600 )); then
            print_info "That took a while... time for a coffee break next time."
        fi
        
        print ""
        print -P "  %F{dim}Would you like to set this as the global Python version?%f"
        print ""
        print -n '\033[s'
        
        local options=("Yes, set as global" "No, keep current global")
        select_option "${options[@]}"
        
        if (( $? == 0 )); then
            pyenv global "$selected_version"
            print ""
            print_status "Global Python version set to ${selected_version}"
            print_info "All new terminals will use this version"
        fi
    else
        print ""
        print_error "Installation failed! 💥"
        print_info "Common issues:"
        print -P "    %F{cyan}•%f Missing build dependencies (run pacman -S base-devel)"
        print -P "    %F{cyan}•%f Network issues during download"
        print -P "    %F{cyan}•%f Disk space (Python compilation needs ~1GB)"
        print ""
        print_info "Check the error messages above for specifics"
    fi
    
    press_enter
}

set_global_python() {
    print_header
    print_section "Set Global Python Version"
    
    if ! init_pyenv_for_script; then
        print_error "pyenv is not initialized"
        press_enter
        return
    fi
    
    local installed
    installed=$(pyenv versions --bare 2>/dev/null)
    
    if [[ -z "$installed" ]]; then
        print_warning "No Python versions installed"
        print_info "Install a Python version first (it's kind of the point)"
        press_enter
        return
    fi
    
    local current_global
    current_global=$(pyenv global 2>/dev/null || print "system")
    
    print_info "Current global version: ${BOLD}${current_global}${NC}"
    print ""
    
    local -a ver_array
    ver_array=("${(@f)installed}")
    ver_array+=("system (use system Python)")
    ver_array+=("← Cancel")
    
    print -P "  %F{dim}Select version to set as global:%f"
    print ""
    print -n '\033[s'
    
    select_option "${ver_array[@]}"
    local choice=$?
    
    if (( choice == ${#ver_array[@]} - 1 )) || (( choice == 255 )); then
        return
    fi
    
    local selected="${ver_array[choice + 1]}"
    selected="${selected%% *}"  # Remove any description
    
    pyenv global "$selected"
    print ""
    print_status "Global version set to: ${selected}"
    
    press_enter
}

set_local_python() {
    print_header
    print_section "Set Local Python Version"
    
    if ! init_pyenv_for_script; then
        print_error "pyenv is not initialized"
        press_enter
        return
    fi
    
    print_info "Current directory: ${BOLD}${PWD}${NC}"
    print ""
    
    if [[ -f ".python-version" ]]; then
        print_info "Existing .python-version: ${BOLD}$(<.python-version)${NC}"
    else
        print_warning "No .python-version file (that's why we're here!)"
    fi
    print ""
    
    local installed
    installed=$(pyenv versions --bare 2>/dev/null)
    
    if [[ -z "$installed" ]]; then
        print_warning "No Python versions installed"
        press_enter
        return
    fi
    
    local -a ver_array
    ver_array=("${(@f)installed}")
    ver_array+=("← Cancel")
    
    print -P "  %F{dim}Select version for this directory:%f"
    print ""
    print -n '\033[s'
    
    select_option "${ver_array[@]}"
    local choice=$?
    
    if (( choice == ${#ver_array[@]} - 1 )) || (( choice == 255 )); then
        return
    fi
    
    local selected="${ver_array[choice + 1]}"
    
    pyenv local "$selected"
    print ""
    print_status "Local version set to: ${selected}"
    print_info "Created: .python-version"
    print_info "Pro tip: commit this file to your repo!"
    
    press_enter
}

uninstall_python_version() {
    print_header
    print_section "Uninstall Python Version"
    
    if ! init_pyenv_for_script; then
        print_error "pyenv is not initialized"
        press_enter
        return
    fi
    
    local installed
    installed=$(pyenv versions --bare 2>/dev/null)
    
    if [[ -z "$installed" ]]; then
        print_warning "No Python versions installed"
        print_info "Nothing to uninstall. Clean slate!"
        press_enter
        return
    fi
    
    local -a ver_array
    ver_array=("${(@f)installed}")
    ver_array+=("← Cancel")
    
    print -P "  %F{dim}Select version to uninstall:%f"
    print ""
    print -n '\033[s'
    
    select_option "${ver_array[@]}"
    local choice=$?
    
    if (( choice == ${#ver_array[@]} - 1 )) || (( choice == 255 )); then
        return
    fi
    
    local selected="${ver_array[choice + 1]}"
    
    print ""
    print_warning "This will remove Python ${selected} and ALL packages installed in it"
    print_warning "There is no undo (well, you can reinstall, but still...)"
    
    if confirm_action "Are you REALLY sure you want to uninstall Python ${selected}?" "n"; then
        print ""
        print_info "$(get_loading_message)"
        pyenv uninstall -f "$selected"
        print_status "Python ${selected} has been uninstalled"
        print_info "The disk space is free! Do what you will with it."
    else
        print_info "Uninstall cancelled. Your Python lives another day."
    fi
    
    press_enter
}

manage_python_versions() {
    while true; do
        print_header
        print_section "Manage Python Versions"
        
        if ! check_pyenv_installed; then
            print_error "pyenv is not installed"
            print_info "Install it first from the main menu"
            press_enter
            return
        fi
        
        init_pyenv_for_script 2>/dev/null || true
        
        print_info "Installed Python versions:"
        print ""
        list_installed_versions | sed 's/^/    /'
        print ""
        
        local options=(
            "Install new Python version (CPython, PyPy, Anaconda, etc.)"
            "Set global Python version"
            "Set local Python version (for current directory)"
            "Uninstall Python version"
            "← Back to main menu"
        )
        
        print -n '\033[s'
        
        select_option "${options[@]}"
        local choice=$?
        
        case $choice in
            0) install_python_version ;;
            1) set_global_python ;;
            2) set_local_python ;;
            3) uninstall_python_version ;;
            4|255) return ;;
        esac
    done
}

#===============================================================================
# REMOVE CONFIGURATION
# For when you want to pretend this never happened
#===============================================================================

remove_shell_config() {
    print_header
    print_section "Remove pyenv Configuration"
    
    print_warning "This will remove pyenv configuration from your shell config files"
    print_info "pyenv itself will NOT be uninstalled (use pacman -R pyenv for that)"
    print_info "Backups will be saved to: ${BACKUP_DIR}"
    print ""
    
    # Check which shells have configuration
    local has_config=false
    
    if check_shell_configured "${BASHRC}"; then
        print -P "    %F{green}●%f Bash configuration found"
        has_config=true
    fi
    
    if check_shell_configured "${ZSHRC}"; then
        print -P "    %F{green}●%f Zsh configuration found"
        has_config=true
    fi
    
    if check_shell_configured "${FISH_CONFIG}"; then
        print -P "    %F{green}●%f Fish configuration found"
        has_config=true
    fi
    
    if [[ "$has_config" == "false" ]]; then
        print_info "No pyenv configuration found in any shell config files"
        print_info "Either already clean or never configured. Nice!"
        press_enter
        return
    fi
    
    print ""
    
    if ! confirm_action "Remove pyenv configuration from all shell config files?" "n"; then
        print_info "Operation cancelled. Your configs remain intact."
        press_enter
        return
    fi
    
    print_header
    print_section "Removing Configuration"
    
    local removed_count=0
    
    # Remove from bash
    if check_shell_configured "${BASHRC}"; then
        local backup
        backup=$(backup_config_file "${BASHRC}")
        print_info "Backed up: ${backup:t}"
        remove_existing_config "${BASHRC}"
        print_status "Removed from ${BASHRC}"
        (( removed_count++ ))
    fi
    
    # Remove from zsh
    if check_shell_configured "${ZSHRC}"; then
        local backup
        backup=$(backup_config_file "${ZSHRC}")
        print_info "Backed up: ${backup:t}"
        remove_existing_config "${ZSHRC}"
        print_status "Removed from ${ZSHRC}"
        (( removed_count++ ))
    fi
    
    # Remove from fish
    if check_shell_configured "${FISH_CONFIG}"; then
        local backup
        backup=$(backup_config_file "${FISH_CONFIG}")
        print_info "Backed up: ${backup:t}"
        remove_existing_config "${FISH_CONFIG}"
        print_status "Removed from ${FISH_CONFIG}"
        (( removed_count++ ))
    fi
    
    print ""
    print_status "Removed configuration from ${removed_count} file(s)"
    print_info "Backups saved in: ${BACKUP_DIR}"
    print_info "Restart your shell for changes to take effect"
    
    press_enter
}

#===============================================================================
# STATUS DISPLAY
# For the curious and the paranoid
#===============================================================================

show_status() {
    print_header
    print_section "Installation Status"
    
    # Check pyenv installation
    if check_pyenv_installed; then
        print_status "pyenv is installed ✓"
        print_info "Location: $(get_pyenv_location)"
        print_info "Version: $(get_pyenv_version)"
        
        init_pyenv_for_script 2>/dev/null || true
        
        if (( $+commands[pyenv] )); then
            print ""
            print_info "Global Python version:"
            print -P "    %B$(pyenv global 2>/dev/null || print 'not set')%b"
            
            print ""
            print_info "Installed Python versions:"
            pyenv versions 2>/dev/null | sed 's/^/    /' || print "    (none)"
        fi
    else
        print_warning "pyenv is not installed"
        print_info "Use the install option from the main menu"
    fi
    
    print ""
    print_section "Shell Configuration Status"
    
    # Check bash
    if (( $+commands[bash] )); then
        if check_shell_configured "${BASHRC}"; then
            print_status "Bash: configured ✓"
        else
            print_warning "Bash: not configured"
        fi
    else
        print -P "  %F{dim}[−]%f Bash: not installed"
    fi
    
    # Check zsh
    if (( $+commands[zsh] )); then
        if check_shell_configured "${ZSHRC}"; then
            print_status "Zsh: configured ✓"
        else
            print_warning "Zsh: not configured"
        fi
    else
        print -P "  %F{dim}[−]%f Zsh: not installed"
    fi
    
    # Check fish
    if (( $+commands[fish] )); then
        if check_shell_configured "${FISH_CONFIG}"; then
            print_status "Fish: configured ✓"
        else
            print_warning "Fish: not configured"
        fi
    else
        print -P "  %F{dim}[−]%f Fish: not installed"
    fi
    
    print ""
    print_section "Backup Location"
    print_info "Backups are stored in: ${BACKUP_DIR}"
    
    if [[ -d "${BACKUP_DIR}" ]]; then
        local backup_count
        backup_count=$(ls -1 "${BACKUP_DIR}" 2>/dev/null | wc -l)
        print_info "Number of backups: ${backup_count}"
    else
        print_info "No backups created yet"
    fi
    
    print_humor
    
    press_enter
}

#===============================================================================
# MAIN MENU
# The hub of all operations
#===============================================================================

main_menu() {
    while true; do
        print_header
        
        # Quick status line
        print -P "  %F{dim}Quick Status:%f"
        if check_pyenv_installed; then
            print -P "    %F{green}●%f pyenv: %F{green}installed%f ($(get_pyenv_version))"
        else
            print -P "    %F{red}●%f pyenv: %F{red}not installed%f"
        fi
        
        local configured=0
        local total=0
        
        (( $+commands[bash] )) && { (( total++ )); check_shell_configured "${BASHRC}" && (( configured++ )); }
        (( $+commands[zsh] )) && { (( total++ )); check_shell_configured "${ZSHRC}" && (( configured++ )); }
        (( $+commands[fish] )) && { (( total++ )); check_shell_configured "${FISH_CONFIG}" && (( configured++ )); }
        
        if (( configured == total && total > 0 )); then
            print -P "    %F{green}●%f Shells: %F{green}all configured%f (${configured}/${total})"
        elif (( configured > 0 )); then
            print -P "    %F{yellow}●%f Shells: %F{yellow}partially configured%f (${configured}/${total})"
        else
            print -P "    %F{red}●%f Shells: %F{red}not configured%f"
        fi
        
        print ""
        print -P "  %B━━━ Main Menu ━━━%b"
        print -P "  %F{dim}Use ↑↓ arrows (or j/k) to navigate, Enter to select%f"
        print ""
        
        print -n '\033[s'
        
        local options=(
            "🔧 Install pyenv (via pacman)"
            "🐚 Setup shell configuration (bash, zsh, fish)"
            "🐍 Manage Python versions (CPython, PyPy, Anaconda...)"
            "📊 View detailed status"
            "🗑️  Remove pyenv shell configuration"
            "🚪 Exit"
        )
        
        select_option "${options[@]}"
        local choice=$?
        
        case $choice in
            0) install_pyenv ;;
            1) setup_shells ;;
            2) manage_python_versions ;;
            3) show_status ;;
            4) remove_shell_config ;;
            5|255)
                clear
                print -P "%F{green}%BGoodbye!%b%f 👋"
                print ""
                print -P "%F{dim}$(get_random_wisdom)%f"
                print ""
                exit 0
                ;;
        esac
    done
}

#===============================================================================
# ENTRY POINT
# Where the magic begins
#===============================================================================

check_requirements() {
    # Check for zsh (we should be running in it, but let's be sure)
    if [[ -z "${ZSH_VERSION:-}" ]]; then
        print "Error: This script requires zsh"
        print "You're running: ${SHELL:-unknown}"
        print "Run with: zsh ${0}"
        exit 1
    fi
    
    # Check for interactive terminal
    if [[ ! -t 0 ]] || [[ ! -t 1 ]]; then
        print "Error: This script requires an interactive terminal"
        print "Junior dev tip: don't pipe this script"
        exit 1
    fi
    
    # Check for Arch Linux
    if [[ ! -f /etc/arch-release ]]; then
        print -P "%F{yellow}⚠ Warning: This script is designed for Arch Linux%f"
        print -P "%F{yellow}  Some features may not work correctly on other distributions%f"
        print -P "%F{yellow}  (But hey, you do you)%f"
        print ""
        print -n "Continue anyway? (y/N): "
        read -r response
        if [[ ! "$response" =~ ^[Yy]$ ]]; then
            print "Wise choice. Go install Arch first."
            exit 0
        fi
    fi
    
    # Check for required commands
    local required_cmds=(sed grep git)
    for cmd in $required_cmds; do
        if (( ! $+commands[$cmd] )); then
            print "Error: Required command '$cmd' not found"
            print "Install it with: sudo pacman -S $cmd"
            exit 1
        fi
    done
}

cleanup() {
    # Restore cursor visibility
    cursor_show 2>/dev/null || true
}

main() {
    # Set up cleanup trap
    trap cleanup EXIT
    trap 'print ""; cleanup; exit 130' INT
    trap 'print ""; cleanup; exit 143' TERM
    
    check_requirements
    main_menu
}

# Let's go!
main "$@"
