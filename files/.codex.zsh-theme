
unsetopt NOTIFY
set +m

# GitHub Repository Detection
codex_git_prompt() {
    command git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

    local branch
    local remote

    branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null)

    if [[ -z "$branch" ]]; then
        branch=$(command git rev-parse --short HEAD 2>/dev/null)
    fi

    remote=$(command git config --get-regexp '^remote\..*\.url$' 2>/dev/null)

    if [[ "$remote" == *github.com* && -n "$branch" ]]; then
        printf ' %%{\033[1;97m%%}[ %s]%%{\033[0m%%}' "$branch"
    fi
}

PROMPT="
%{$fg_bold[cyan]%}┏━━T━I━M━E━━┓┏━━D━A━T━E━━┓
%{$fg_bold[cyan]%}┣━[%{$fg_bold[blue]%}%D{%I:%M %p}%{$fg_bold[cyan]%}]━━[%{$fg_bold[yellow]%}%D{%a %b %d}%{$fg_bold[cyan]%}]
%{$fg_bold[cyan]%}┣━[%{$fg_bold[green]%}%{$fg_bold[cyan]%}] %(5~|%-1~/…/%2~|%4~)\$(codex_git_prompt)
%{$fg_bold[cyan]%}┗━%{$fg_bold[yellow]%}❯%{$fg_bold[blue]%}Mr %{$fg_bold[green]%}BANNERX%{$fg_bold[cyan]%}━❯%{$reset_color%}"

ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg_bold[blue]%}["
ZSH_THEME_GIT_PROMPT_SUFFIX="] %{$reset_color%}"

setopt PROMPT_SUBST
bindkey '^R' reset-prompt

command_not_found_handler() {
    local random_number=$(( (RANDOM + SECONDS) % 4 ))
    local g="\033[1;92m"
    local c="\033[1;96m"
    local n="\033[0m"
    local r="\033[1;91m"
    local y="\033[1;93m"

    echo
    case $random_number in
        0)
            echo -e "                     ${g}Headache...*${n}"
            echo -e "${c}                (\_/)${n}"
            echo -e "${c}                (${n}*—*${c})${n}"
            echo -e "${c}               ⊂(___)づ${n}"
            ;;
        1)
            echo -e "                     ${r}Not found...*${n}"
            echo -e "${c}                (\_/)${n}"
            echo -e "${c}                (${n}ᘫ_ᘫ${c})${n}"
            echo -e "${c}               ⊂(___)づ${n}"
            ;;
        2)
            echo -e "                     ${y}Confused...*${n}"
            echo -e "${c}                (\_/)${n}"
            echo -e "${c}                (${n}O_O${c})${n}"
            echo -e "${c}               ⊂(___)づ${n}"
            ;;
        3)
            echo -e "                     ${c}Thinking...*${n}"
            echo -e "${c}                (\_/)${n}"
            echo -e "${c}                (${n}-_-${c})${n}"
            echo -e "${c}               ⊂(___)づ${n}"
            ;;
    esac
    echo

    local c_green=$'\033[1;92m'
    local c_blue=$'\033[1;94m'
    local c_red=$'\033[1;91m'
    local c_cyan=$'\033[1;96m'
    local c_reset=$'\033[0m'
    local c_pink=$'\033[1;95m'
    local c_yellow=$'\033[1;93m'

    local output=""

    if [[ -x /data/data/com.termux/files/usr/libexec/termux/command-not-found ]]; then
        output=$(/data/data/com.termux/files/usr/libexec/termux/command-not-found "$1" 2>&1)
    elif [[ -x /usr/lib/command-not-found ]]; then
        output=$(/usr/lib/command-not-found -- "$1" 2>&1)
    elif [[ -x /usr/share/command-not-found/command-not-found ]]; then
        output=$(/usr/share/command-not-found/command-not-found -- "$1" 2>&1)
    else
        output="simu: command not found: $1"
    fi

    echo "$output" | sed -E \
        -e "s/\b([0-9]+)\b/${c_pink}\1${c_reset}/g" \
        -e "s/\b([Cc]ommand)\b/${c_green}\1${c_reset}/g" \
        -e "s/\b([Ii]n)\b/${c_green}\1${c_reset}/g" \
        -e "s/\b([Pp]kg)\b/${c_blue}\1${c_reset}/g" \
        -e "s/\b([Ii]nstall)\b/${c_yellow}\1${c_reset}/g" \
        -e "s/\b([Ii]nstalled)\b/${c_yellow}\1${c_reset}/g" \
        -e "s/\b([Ff]ound)\b/${c_red}\1${c_reset}/g" \
        -e "s/\b([Ss]udo)\b/${c_pink}\1${c_reset}/g" \
        -e "s/\b([Pp]rogram)\b/${c_green}\1${c_reset}/g" \
        -e "s/\b([Pp]ackage)\b/${c_cyan}\1${c_reset}/g" >&2

    return 127
}

exit() {
    if [[ "$1" == "x" ]]; then
        local g="\033[32m"
        local c="\033[36m"
        local y="\033[33m"
        local n="\033[0m"

        echo
        echo -e "                      .  ${g}ᶻ 𝗓 𐰁 .ᐟ...${n}"
        echo -e "${c}                (\_/) .${n}"
        echo -e "${c}                (${y}-_-${c})."
        echo -e "${c}               ⊂(___)づ${n}"
        echo
        sleep 1.5
        builtin exit
    else
        local g="\033[32m"
        local c="\033[36m"
        local y="\033[33m"
        local n="\033[0m"

        echo
        echo -e "                      .  ${g}ᶻ 𝗓 𐰁 .ᐟ...${n}"
        echo -e "${c}                (\_/) .${n}"
        echo -e "${c}                (${y}-_-${c})."
        echo -e "${c}               ⊂(___)づ${n}"
        echo
        builtin exit "$@"
    fi
}

preexec() {
    timer=$(date +%s)
}

precmd() {
    if [ "$timer" ]; then
        now=$(date +%s)
        elapsed=$((now - timer))

        hours=$((elapsed / 3600))
        minutes=$(( (elapsed % 3600) / 60 ))
        seconds=$((elapsed % 60))

        if [[ $hours -gt 0 ]]; then
            elapsed_str="%F{blue}Run time:%f %F{cyan}${hours}%f h %F{cyan}${minutes}%f m"
        elif [[ $minutes -gt 0 ]]; then
            elapsed_str="%F{blue}Run time:%f %F{cyan}${minutes}%f m %F{cyan}${seconds}%f s"
        else
            elapsed_str="%F{blue}Run time:%f %F{cyan}${seconds}%f s"
        fi

        export RPROMPT="%F{green}[]%f ${elapsed_str}"
        unset timer
    fi
}
