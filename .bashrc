# =============================================================================
# Bash Prompt Configuration
# =============================================================================

# --- Load Git prompt helper --------------------------------------------------

# Try Homebrew and standard Linux installation paths.
for f in \
    /opt/homebrew/etc/bash_completion.d/git-prompt.sh \
    /usr/local/etc/bash_completion.d/git-prompt.sh \
    /usr/share/git/completion/git-prompt.sh \
    /usr/share/git-core/contrib/completion/git-prompt.sh \
    /etc/bash_completion.d/git-prompt; do

    if [ -f "$f" ]; then
        source "$f"
        break
    fi
done


# --- Colors ------------------------------------------------------------------

BOLD='\[\e[1m\]'
RESET='\[\e[0m\]'

GREEN='\[\e[32m\]'
CYAN81='\[\e[38;5;81m\]'

BRIGHT_MAGENTA='\[\e[95m\]'
LAVENDER141='\[\e[38;5;141m\]'
FADED_MAGENTA='\[\e[35m\]'


# --- Git status configuration ------------------------------------------------

# Git status indicators:
#
#   *   Unstaged changes or untracked files
#   +   Staged changes
#   *+  Both
#
# Disable the native dirty-state indicators because we generate our own
# combined indicators below.

export GIT_PS1_SHOWDIRTYSTATE=
export GIT_PS1_SHOWUNTRACKEDFILES=


# --- Git prompt segment ------------------------------------------------------

git_prompt_segment() {
    local branch status line flags
    local unstaged=0
    local staged=0

    # Use Git's native prompt helper when available.
    # This preserves detached HEAD, rebase, merge, and other Git states.
    if declare -F __git_ps1 >/dev/null; then
        branch=$(__git_ps1 '%s')
    else
        # Fallback when the native Git prompt helper is unavailable.
        branch=$(git symbolic-ref --short -q HEAD 2>/dev/null) ||
            branch=$(git rev-parse --short HEAD 2>/dev/null) ||
            return
    fi

    # Outside a Git repository, display nothing.
    [[ -n "$branch" ]] || return

    # Read the working tree and index status in one Git invocation.
    status=$(git --no-optional-locks status \
        --porcelain=v1 \
        --untracked-files=normal \
        2>/dev/null) || status=""

    # Git porcelain status uses two status columns:
    #
    #   X = index (staged) status
    #   Y = working tree (unstaged) status
    #
    #   ?? = untracked file

    while IFS= read -r line; do
        [[ -n "$line" ]] || continue

        if [[ "${line:0:2}" == "??" ]]; then
            unstaged=1
            continue
        fi

        [[ "${line:0:1}" != " " ]] && staged=1
        [[ "${line:1:1}" != " " ]] && unstaged=1

        # No need to inspect additional files once both states are found.
        if (( unstaged && staged )); then
            break
        fi
    done <<< "$status"

    # Assemble the status indicators.
    flags=""

    (( unstaged )) && flags+="*"
    (( staged ))   && flags+="+"

    # Only insert a space when status indicators exist.
    printf ' (%s%s)' "$branch" "${flags:+ $flags}"
}


# --- Final prompt ------------------------------------------------------------

PS1="${BOLD}${GREEN}\u${RESET} "
PS1+="${CYAN81}\w${RESET}"
PS1+="${BRIGHT_MAGENTA}"'$(git_prompt_segment)'"${RESET}"
PS1+='\$ '

# =============================================================================
# Aliases
# =============================================================================
alias python=python3
