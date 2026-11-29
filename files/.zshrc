
ZSH_THEME="codex"

export TERM="xterm-256color"
export COLORTERM="truecolor"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

if [ -d "/data/data/com.termux/files/usr/" ]; then
    export ZSH=$HOME/.oh-my-zsh
    CODEX_DIR="$HOME/.codex"
    D1="$HOME/.termux"
    PLUGINS_DIR="/data/data/com.termux/files/home/.oh-my-zsh/plugins"
    alias rdx='termux-reload-settings'
else
    export ZSH=$HOME/.oh-my-zsh
    CODEX_DIR="$HOME/.codex"
    D1="$HOME/.CODEX"
    PLUGINS_DIR="$HOME/.oh-my-zsh/plugins"
    alias rdx='source ~/.zshrc 2>/dev/null'
fi

plugins=(git)

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
    source "$ZSH/oh-my-zsh.sh" >/dev/null 2>&1
fi

if [ -f "$PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ]; then
    source "$PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" >/dev/null 2>&1
fi

if [ -f "$PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh" ]; then
    source "$PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh" >/dev/null 2>&1
fi

if command -v lsd >/dev/null 2>&1; then
    alias la='lsd -l --blocks size,name --color always | column -c $(tput cols)'
    alias ls='lsd -l --blocks size,name --color always'
    alias lt='lsd --tree --blocks size,name --color always --icon always'
fi

[ -f "$CODEX_DIR/uninstall" ] && alias uninstall="$CODEX_DIR/uninstall"
[ -f "$CODEX_DIR/dev" ] && alias dev="$CODEX_DIR/dev"
[ -f "$CODEX_DIR/codex" ] && alias codex="$CODEX_DIR/codex"
[ -f "$CODEX_DIR/dev" ] && alias report="$CODEX_DIR/dev"
[ -f "$CODEX_DIR/bname" ] && alias bname="$CODEX_DIR/bname"
[ -f "$CODEX_DIR/help" ] && alias help="$CODEX_DIR/help"

r='\033[91m'
y='\033[1;93m'
g='\033[1;92m'
n='\033[0m'
b='\033[1;94m'
c='\033[1;96m'

E='\033[1;92m[\033[1;00m×\033[1;92m]\033[1;91m'
A='\033[1;92m[\033[1;00m+\033[1;92m]\033[1;92m'

THRESHOLD=100

check_disk_usage() {
    local threshold=${1:-$THRESHOLD}
    local total_size
    local used_size
    local disk_usage

    total_size=$(df -h "$HOME" | awk 'NR==2 {print $2}')
    used_size=$(df -h "$HOME" | awk 'NR==2 {print $3}')
    disk_usage=$(df "$HOME" | awk 'NR==2 {print $5}' | sed 's/%//g')

    if [ -z "$disk_usage" ]; then
        disk_usage=0
    fi

    if [ "$disk_usage" -ge "$threshold" ]; then
        echo -e " ${g}[${n}${g}] ${r}WARN: ${c}Disk Full ${g}${disk_usage}% ${c}| ${c}U${g}${used_size} ${c}of ${c}T${g}${total_size}"
    else
        echo -e " ${g}[${n}${g}] ${c}Disk usage: ${g}${disk_usage}% ${c}| ${c}U${g}${used_size} ${c}of ${c}T${g}${total_size}"
    fi
}

banner() {
    command clear

    local lines=(
        "╔══╗─╔═══╗╔═╗─╔╗╔═╗─╔╗╔═══╗╔═══╗╔═╗╔═╗"
        "║╔╗║─║╔═╗║║║╚╗║║║║╚╗║║║╔══╝║╔═╗║╚╗╚╝╔╝"
        "║╚╝╚╗║║─║║║╔╗╚╝║║╔╗╚╝║║╚══╗║╚═╝║─╚╗╔╝"
        "║╔═╗║║╚═╝║║║╚╗║║║║╚╗║║║╔══╝║╔╗╔╝─╔╝╚╗"
        "║╚═╝║║╔═╗║║║─║║║║║─║║║║╚══╗║║║╚╗╔╝╔╗╚╗"
        "╚═══╝╚╝─╚╝╚╝─╚═╝╚╝─╚═╝╚═══╝╚╝╚═╝╚═╝╚═╝"
    )

    local term_width
    local max_width=0
    local left_padding

    term_width=$(tput cols 2>/dev/null)
    term_width=${term_width:-80}

    for line in "${lines[@]}"; do
        (( ${#line} > max_width )) && max_width=${#line}
    done

    left_padding=$(( (term_width - max_width) / 2 ))

    (( left_padding < 0 )) && left_padding=0

    for line in "${lines[@]}"; do
        printf "%*s%s\n" "$left_padding" "" "$line"
    done | lolcat

    echo
}

spin() {
    local label="Updating Tools"
    local pos=0 dir=1 i bar

    while kill -0 "$pid" 2>/dev/null; do
        bar=""

        for ((i=0; i<10; i++)); do
            if ((i >= pos && i < pos+3)); then
                bar+="${g}▰${n}"
            else
                bar+="${c}▱${n}"
            fi
        done

        printf '\r\033[2K %b[%b%s%b] %b' \
            "$g" "$n" "$label" "$g" "$bar"

        sleep 0.1 2>/dev/null

        ((pos+=dir))

        if ((pos >= 7)); then
            dir=-1
        elif ((pos <= 0)); then
            dir=1
        fi
    done

    wait "$pid" 2>/dev/null
    local rc=$?

    bar=""

    if ((rc == 0)); then
        for ((i=0; i<10; i++)); do
            bar+="${g}▰${n}"
        done

        printf '\r\033[2K %b[%b%s%b] %b | %bupdated%b\n' \
            "$g" "$n" "$label" "$g" "$bar" "$g" "$n"
    else
        for ((i=0; i<10; i++)); do
            bar+="${c}▱${n}"
        done

        printf '\r\033[2K %b[%b%s%b] %b | %bFAIL%b\n' \
            "$g" "$n" "$label" "$g" "$bar" "$r" "$n"
    fi
}

CODEX_REPO="https://github.com/Alpha-Codex369/CODEX.git"
mkdir -p "$D1"
UPDATE_LOG="$HOME/.codex_update_id.txt"

udp() {
    if ! command -v git >/dev/null 2>&1; then
        return 0
    fi

    local latest_id=""
    local current_id=""
    local latest_version=""
    local installed_id=""

    latest_id=$(git ls-remote "$CODEX_REPO" HEAD 2>/dev/null | awk '{print $1}')

    if [ -z "$latest_id" ]; then
        return 0
    fi

    if [ -f "$UPDATE_LOG" ]; then
        current_id=$(cat "$UPDATE_LOG" 2>/dev/null | tr -d '[:space:]')
    fi

    if [ -z "$current_id" ] && [ -d "$HOME/CODEX/.git" ]; then
        installed_id=$(git -C "$HOME/CODEX" rev-parse HEAD 2>/dev/null | tr -d '[:space:]')
        current_id="$installed_id"
    fi

    if [ -z "$current_id" ]; then
        echo "$latest_id" > "$UPDATE_LOG"
        return 0
    fi

    if [ "$current_id" = "$latest_id" ]; then
        return 0
    fi

    latest_version=$(curl -fsSL --connect-timeout 5 \
        "https://raw.githubusercontent.com/Alpha-Codex369/CODEX/HEAD/version" \
        2>/dev/null | head -n 1 | tr -d '[:space:]')

    if [ -z "$latest_version" ]; then
        latest_version="Unknown"
    fi

    banner

    echo -e " ${A} ${c}Update Available${n}"
    echo -e " ${c}New Version:${n} ${g}${latest_version}${n}"
    echo

    printf " ${y}Do you want to update now? ${c}[Y/n]${n} "

    local answer=""
    read -r answer

    case "$answer" in

        Y|y)
            echo
            echo -e " ${A} ${g}Starting update...${n}"
            sleep 1

            cd "$HOME" || return 1

            rm -rf "$HOME/CODEX"

            git clone "$CODEX_REPO" "$HOME/CODEX" >/dev/null 2>&1 &
            pid=$!

            spin

            if [ ! -d "$HOME/CODEX" ]; then
                echo
                echo -e " ${E} ${r}Update download failed.${n}"
                sleep 2
                command clear
                draw_dashboard
                return 1
            fi

            cd "$HOME/CODEX" || return 1

            echo
            echo -e " ${A} ${g}Installing update...${n}"

            if bash install.sh; then

                echo "$latest_id" > "$UPDATE_LOG"

                echo
                echo -e " ${A} ${g}Update completed successfully.${n}"
                sleep 2

                command clear
                draw_dashboard

            else

                echo
                echo -e " ${E} ${r}Update installation failed.${n}"
                sleep 2

                command clear
                draw_dashboard

                return 1
            fi
            ;;

        N|n|"")
            command clear
            draw_dashboard
            ;;

        *)
            command clear
            draw_dashboard
            ;;
    esac

    return 0
}

load() {
    command clear

    echo -e "${r}●${n}"
    sleep 0.2

    command clear

    echo -e "${r}●${y}●${n}"
    sleep 0.2

    command clear

    echo -e "${r}●${y}●${b}●${n}"
    sleep 0.2
}

PUT() {
    echo -en "\033[${1};${2}H"
}

HIDECURSOR() {
    echo -en "\033[?25l"
}

NORM() {
    printf "\033(B\033[?12l\033[?25h"
}

draw_dashboard() {
    local data=$(check_disk_usage)
    local widths=$(stty size 2>/dev/null | awk '{print $2}')

    if [ -z "$widths" ] || [ "$widths" -lt 10 ]; then
        widths=$(tput cols 2>/dev/null || echo 80)
    fi

    local width=$widths
    local var=$((width - 2))
    local center=$(( (width - 16) / 2 + 2 ))

    if [ $center -lt 1 ]; then
        center=1
    fi

    local var2=$(printf '═%.0s' $(seq 1 $var))
    local var3=$(printf ' %.0s' $(seq 1 $var))

    local prefix="${TERMINAL}${r}●${y}●${b}●${n}"
    local clean_prefix=$(echo -e "$prefix" | sed 's/\x1b\[[0-9;]*m//g')
    local prefix_len=${#clean_prefix}

    local clean_data=$(echo -e "${data}" | sed 's/\x1b\[[0-9;]*m//g')
    local data_len=${#clean_data}

    local data_start=$(((width - data_len) / 2))
    local padding=$((data_start - prefix_len))

    if [ $padding -lt 0 ]; then
        padding=0
    fi

    local spaces=$(printf '%*s' $padding "")

    # Get current CODEX version from GitHub
    local CODEX_VERSION
    CODEX_VERSION=$(curl -fsSL --connect-timeout 5 \
        "https://raw.githubusercontent.com/Alpha-Codex369/CODEX/HEAD/version" \
        2>/dev/null | head -n 1 | tr -d '[:space:]')

    [ -z "$CODEX_VERSION" ] && CODEX_VERSION="Unknown"

    PUT 1 1
    echo -e "${prefix}${spaces}${data}${c}"

    PUT 2 1
    echo -e "\033[36;1m╔${var2}╗\033[0m"

    for ((i=3; i<=10; i++)); do
        PUT $i 1
        echo -e "\033[36;1m║${var3}║\033[0m"
    done

    PUT 11 1
    echo -e "\033[36;1m╚${var2}╝\033[0m"

    PUT 4 1

    if command -v simu >/dev/null 2>&1; then
        if command -v codecat >/dev/null 2>&1; then
            simu -w $width "BAN, X" | \
                python3 "$(command -v codecat)" 2>/dev/null || \
                simu -w $width "BAN, X" | \
                codecat -random 2>/dev/null || \
                simu -w $width "BAN, X"
        else
            simu -w $width "BAN, X"
        fi
    fi

    PUT 2 1
    echo -e "\033[36;1m╔${var2}╗\033[0m"

    for ((i=3; i<=10; i++)); do
        PUT $i 1
        printf "\033[36;1m║\033[0m"

        PUT $i $width
        printf "\033[36;1m║\033[0m"
    done

    PUT 11 1
    echo -e "\033[36;1m╚${var2}╝\033[0m"

    PUT 10 ${center}
    echo -e "\e[1;32m[\e[0m\uf489\e[1;32m] \e[1;36mCODEX \e[1;36m${CODEX_VERSION}\e[0m"

    PUT 12 1

    NORM
}

smart_clear() {
    if [ "$1" = "n" ]; then
        command clear
    else
        command clear
        draw_dashboard
    fi
}

alias clear='smart_clear'

HIDECURSOR
load
command clear
draw_dashboard
udp
