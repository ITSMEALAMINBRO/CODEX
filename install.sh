#!/bin/bash

clear

if [ -d "/data/data/com.termux/files/usr/" ]; then
    if [ -d "$HOME/.toolx" ]; then
        chmod -R 777 "$HOME/.toolx" 2>/dev/null
        rm -rf "$HOME/.toolx" 2>/dev/null
    fi
else
    if [ -d "$HOME/.toolx" ]; then
        chmod -R 777 "$HOME/.toolx" 2>/dev/null
        rm -rf "$HOME/.toolx" 2>/dev/null
        if [ -d "$HOME/.toolx" ] && command -v sudo >/dev/null 2>&1; then
            sudo chmod -R 777 "$HOME/.toolx" 2>/dev/null
            sudo rm -rf "$HOME/.toolx" 2>/dev/null
        fi
    fi
fi

mkdir -p "$HOME/.CODEX"
mkdir -p "$HOME/.Codex-simu"
mkdir -p "$HOME/.codex"
mkdir -p "$HOME/.codex/def"
mkdir -p "$HOME/.codex/art"

# dx colors
r='\033[1;91m'
p='\033[1;95m'
y='\033[1;93m'
g='\033[1;92m'
n='\033[1;00m'
b='\033[1;94m'
c='\033[1;96m'

# this logic is added by ox-codex-!
if [ -d "/data/data/com.termux/files/usr/" ]; then
    icon="〄"
else
    icon="ଲ"
fi

D='\033[1;92m[\033[1;00m'$icon'\033[1;92m]\033[1;93m'
E='\033[1;92m[\033[1;00m×\033[1;92m]\033[1;91m'
A='\033[1;92m[\033[1;00m+\033[1;92m]\033[1;92m'
C='\033[1;92m[\033[1;00m</>\033[1;92m]\033[92m'
lm='\033[96m▱▱▱▱▱▱▱▱▱▱▱▱\033[0m'$icon'\033[96m▱▱▱▱▱▱▱▱▱▱▱▱\033[1;00m'
dm='\033[93m▱▱▱▱▱▱▱▱▱▱▱▱\033[0m'$icon'\033[93m▱▱▱▱▱▱▱▱▱▱▱▱\033[1;00m'

# dx icon
KER="\uf83c"

if [ -d "/data/data/com.termux/files/usr/" ]; then
    exit_script() {
        clear
        echo
        echo
        echo -e ""
        echo -e "${c}              (\_/)"
        echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
        echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
        echo -e "\n ${g}[${n}${KER}${g}] ${c}Exiting ${g}Codex Banner \033[1;36m"
        echo
        cd "$HOME"
        rm -rf "$HOME/CODEX" >/dev/null 2>&1
        kill -9 $PPID 2>/dev/null
        exit 0
    }
else
    exit_script() {
        trap - SIGINT SIGTSTP EXIT
        clear
        echo
        echo
        echo -e ""
        echo -e "${c}              (\_/)"
        echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
        echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
        echo -e "\n ${g}[${n}${KER}${g}] ${c} ${c}Exiting ${g}Codex Banner \033[1;36m"
        echo
        cd "$HOME"
        rm -rf "$HOME/CODEX" >/dev/null 2>&1
        pkill -P $$ >/dev/null 2>&1
        exec 2>/dev/null
        exit 0
    }
fi

if command -v tput &>/dev/null; then
    echo ""
else
    echo -e " ${C} ${g}Waiting for setup Screen!¡${n}"
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        pkg install ncurses-utils -y >/dev/null 2>&1
    else
        sudo apt install ncurses-bin -y >/dev/null 2>&1 || true
    fi
    clear
fi

if command -v curl &>/dev/null; then
    echo ""
else
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        pkg install curl -y >/dev/null 2>&1
    else
        sudo apt install curl -y >/dev/null 2>&1 || true
    fi
    clear
fi

trap exit_script SIGINT SIGTSTP

start() {
    clear
    tput civis 2>/dev/null
    L='\e[38;5;154m'
    C='\e[38;5;51m'
    G='\e[38;5;245m'
    N='\e[0m'
    W=$(tput cols 2>/dev/null || echo 80)

    type() {
        local text="$1" color="$2"
        local col=$(((W-${#text})/2))
        ((col<0)) && col=0
        tput cup "$3" "$col"
        for ((i=0;i<${#text};i++)); do
            printf "${color}%s${N}" "${text:i:1}"
            sleep 0.025
        done
    }

    type "WELCOME TO CODEX" "$L" 0
    type "Your Journey Begins Here" "$C" 2
    type "Preparing your terminal experience..." "$G" 3
    type "PLEASE WAIT..." "$G" 5
    sleep 2
    tput cnorm 2>/dev/null
    clear
}

start

IS_TERMUX=0
[[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *com.termux* ]] && IS_TERMUX=1

if ! command -v apt-get >/dev/null 2>&1; then
    echo -e "${E} Error: apt-get not found. Only Termux/Debian/Ubuntu/Kali supported.${n}"
    exit 1
fi

SUDO=""
if ((IS_TERMUX == 0)) && ((EUID != 0)); then
    if ! command -v sudo >/dev/null 2>&1; then
        echo -e "${E} Error: run as root or install sudo.${n}"
        exit 1
    fi
    sudo -v || exit 1
    SUDO="sudo -n"
fi

pm(){
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get -y \
        -o Acquire::Retries=3 \
        -o Dpkg::Options::=--force-confold \
        -o Dpkg::Options::=--force-confdef "$@"
}

export GIT_TERMINAL_PROMPT=0
export PATH="$HOME/.local/bin:$PATH"

tmp=$(mktemp -d) || exit 1
pid=""

kill_tree(){
    local t=$1 s l c f
    for s in /proc/[0-9]*/stat; do
        read -r l <"$s" 2>/dev/null || continue
        c=${s#/proc/}
        c=${c%/stat}
        f=(${l##*) })
        [[ ${f[1]} == "$t" ]] && kill_tree "$c"
    done
    kill -TERM "$t" 2>/dev/null
}

stop_job(){
    [[ -n "$pid" ]] || return 0
    kill_tree "$pid"
    wait "$pid" 2>/dev/null
    pid=""
}

cleanup(){
    stop_job
    tput cnorm 2>/dev/null
    command rm -rf "$tmp" 2>/dev/null
    return 0
}

trap cleanup EXIT
trap 'echo; exit 130' INT
trap 'echo; exit 143' TERM
trap '' TSTP

installed(){
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'ok installed'
}

available(){
    apt-cache show "$1" >/dev/null 2>&1
}

run_job(){
    local label=$1 pos=0 dir=1 i rc bar
    shift

    if command -v lolcat >/dev/null 2>&1; then
        printf '%s\n' "Installing ${label}" | lolcat -a -d 15 2>/dev/null || \
            echo -e "${A} ${b}Installing ${g}${label}${n}"
    else
        echo -e "${A} ${b}Installing ${g}${label}${n}"
    fi

    "$@" </dev/null >"$tmp/log" 2>&1 &
    pid=$!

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

        sleep 0.1 2>/dev/null || read -t 0.1 2>/dev/null

        ((pos+=dir))
        if ((pos >= 7)); then
            dir=-1
        elif ((pos <= 0)); then
            dir=1
        fi
    done

    wait "$pid" 2>/dev/null
    rc=$?
    pid=""

    bar=""

    if ((rc == 0)); then
        for ((i=0; i<10; i++)); do
            bar+="${g}▰${n}"
        done
        printf '\r\033[2K %b[%b%s%b] %b | %binstalled%b\n' \
            "$g" "$n" "$label" "$g" "$bar" "$g" "$n"
        return 0
    fi

    for ((i=0; i<10; i++)); do
        bar+="${c}▱${n}"
    done

    printf '\r\033[2K %b[%b%s%b] %b | %bFAIL%b\n' \
        "$g" "$n" "$label" "$g" "$bar" "$r" "$n"

    if [[ -s "$tmp/log" ]]; then
        echo -e "${E} last log lines:${n}"
        tail -n 5 "$tmp/log" | sed 's/^/    /'
    fi

    return "$rc"
}

spin(){
    local action_type=$1
    shift

    case "$action_type" in
        "purge_legacy")
            if [ -d "/data/data/com.termux/files/usr/" ]; then
                [ -d "$HOME/.toolx" ] && {
                    chmod -R 777 "$HOME/.toolx" 2>/dev/null
                    rm -rf "$HOME/.toolx" 2>/dev/null
                }
            else
                [ -d "$HOME/.toolx" ] && {
                    chmod -R 777 "$HOME/.toolx" 2>/dev/null
                    rm -rf "$HOME/.toolx" 2>/dev/null
                    if [ -d "$HOME/.toolx" ] && command -v sudo >/dev/null 2>&1; then
                        sudo chmod -R 777 "$HOME/.toolx" 2>/dev/null
                        sudo rm -rf "$HOME/.toolx" 2>/dev/null
                    fi
                }
            fi
            ;;

        "update")
            local i
            for i in 1 2 3; do
                pm update && return 0
                sleep 2
            done
            return 1
            ;;

        "upgrade")
            local i
            for i in 1 2 3; do
                pm update --fix-missing || true
                pm upgrade --fix-missing && return 0
                sleep 2
            done
            return 1
            ;;

        "pkg")
            local w=$1
            installed "$w" && return 0

            if ! available "$w"; then
                return 0
            fi

            run_job "$w" pm install --fix-missing "$w"
            ;;

        "lolcat")
            command -v lolcat >/dev/null 2>&1 && return 0

            if ((IS_TERMUX == 0)) && available lolcat; then
                run_job "lolcat" pm install lolcat && return 0
            fi

            local py
            py=$(command -v python3 || command -v python)

            if [[ -n "$py" ]]; then
                run_job "lolcat" "$py" -m pip install --break-system-packages lolcat 2>/dev/null || \
                run_job "lolcat" "$py" -m pip install lolcat 2>/dev/null || true
            fi

            if ! command -v lolcat >/dev/null 2>&1 && command -v gem >/dev/null 2>&1; then
                run_job "lolcat" $SUDO gem install lolcat 2>/dev/null || true
            fi

            command -v lolcat >/dev/null 2>&1 && return 0
            return 0
            ;;

        "git_clone")
            local repo_url=$1 target_dir=$2
            [[ -d "$target_dir" ]] && return 0
            run_job "$(basename "$target_dir")" git clone --depth 1 "$repo_url" "$target_dir"
            ;;
    esac
}

setup_termux_paths() {
    mkdir -p "$HOME/.codex"

    ox="$HOME/.termux"
    mkdir -p "$ox"

    dx="$ox/font.ttf"
    simu="$ox/colors.properties"

    [ ! -f "$dx" ] && cp "$HOME/CODEX/files/font.ttf" "$ox"
    [ ! -f "$simu" ] && cp "$HOME/CODEX/files/colors.properties" "$ox"

    mkdir -p "$HOME/.codex/def"
    mkdir -p "$HOME/.codex/art"

    def="$HOME/.codex/def"
    art="$HOME/.codex/art"

    [ ! -f "$def" ] && cp "$HOME/CODEX/files/font.ttf" "$def"
    [ ! -f "$def" ] && cp "$HOME/CODEX/files/colors.properties" "$def"
    [ ! -f "$art" ] && cp "$HOME/CODEX/files/art/art1" "$art"
    [ ! -f "$art" ] && cp "$HOME/CODEX/files/art/art2" "$art"

    mv "$HOME/CODEX/files/uninstall" "$HOME/.codex/" && chmod +x "$HOME/.codex/uninstall"
    mv "$HOME/CODEX/files/codex" "$HOME/.codex/" && chmod +x "$HOME/.codex/codex"
    mv "$HOME/CODEX/files/bname" "$HOME/.codex/" && chmod +x "$HOME/.codex/bname"
    mv "$HOME/CODEX/files/dev" "$HOME/.codex/" && chmod +x "$HOME/.codex/dev"

    mv "$HOME/CODEX/files/help" "$HOME/.codex/" && chmod +x "$HOME/.codex/help"

    chsh -s zsh >/dev/null 2>&1 &
    termux-reload-settings
}

setup_linux_paths() {
    mkdir -p "$HOME/.codex/def"
    mkdir -p "$HOME/.codex/art"

    def1="$HOME/.codex/def"
    art1="$HOME/.codex/art"

    [ ! -f "$def1" ] && cp "$HOME/CODEX/files/font.ttf" "$def1"
    [ ! -f "$art1" ] && cp "$HOME/CODEX/files/art/art1" "$art1"
    [ ! -f "$art1" ] && cp "$HOME/CODEX/files/art/art2" "$art1"

    su=""
    [ "$(id -u)" -ne 0 ] && su="sudo"

    mkdir -p "$HOME/.codex"
    mkdir -p "$HOME/.local/share/fonts"

    cp "$HOME/CODEX/files/font.ttf" "$HOME/.local/share/fonts/"

    command -v fc-cache >/dev/null 2>&1 || \
        $su apt-get install -y fontconfig >/dev/null 2>&1 </dev/null

    command -v fc-cache >/dev/null 2>&1 && \
        fc-cache -f >/dev/null 2>&1


    mv "$HOME/CODEX/files/uninstall" "$HOME/.codex/" && \
        chmod +x "$HOME/.codex/uninstall"

    mv "$HOME/CODEX/files/codex" "$HOME/.codex/" && \
        chmod +x "$HOME/.codex/codex"

    mv "$HOME/CODEX/files/bname" "$HOME/.codex/" && \
        chmod +x "$HOME/.codex/bname"

    mv "$HOME/CODEX/files/dev" "$HOME/.codex/" && \
        chmod +x "$HOME/.codex/dev"

    mv "$HOME/CODEX/files/help" "$HOME/.codex/" && \
        chmod +x "$HOME/.codex/help"

}

dxnetcheck() {
    clear
    echo
    echo -e "                     ${g}Uhu"
    echo -e "${c}                        (\_/)"
    echo -e "                        (${y}^_^${c})"
    echo -e "                       ⊂(___)づ"
    echo
    echo -e "                ${g}╔════════════════╗"
    echo -e "                ${g}║ ${n}</>  ${c}CODEX-X${g}   ║"
    echo -e "                ${g}╚════════════════╝"
    echo -e "  ${g}╔════════════════════════════════════════════╗"
    echo -e "  ${g}║  ${y} Checking Your Internet Connection¡ ${g}      ║"
    echo -e "  ${g}╚════════════════════════════════════════════╝${n}"

    while true; do
        curl --silent --head --fail https://github.com > /dev/null

        if [ "$?" != 0 ]; then
            echo -e "              ${g}╔══════════════════╗"
            echo -e "              ${g}║${C} ${r}No Internet ${g}║"
            echo -e "              ${g}╚══════════════════╝"
            sleep 2.5
        else
            break
        fi
    done

    clear
}

donotchange() {
    clear
    echo
    echo
    echo -e ""
    echo -e "${c}              (\_/)"
    echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
    echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
    echo
    echo -e " ${A} ${c}Please Enter Your ${g}Banner Name${c}"
    echo

    while true; do
        read -p "$(echo -e "${c}${A}──[Enter Your Name]────► ${n}")" name
        echo

        if [[ -z "$name" ]]; then
            echo -e " ${E} ${r}Name cannot be empty!${c}"
            echo
            continue
        fi

        if [[ ! "$name" =~ ^[a-zA-Z0-9[:space:]-]+$ ]]; then
            echo -e " ${E} ${r}Invalid Input! No fancy fonts or symbols.\n ${E} ${r}Use letters, numbers, hyphens & spaces only.${c}"
            echo
            continue
        fi

        name="${name^^}"
        name="${name// /-}"
        len=${#name}

        if [[ $len -ge 1 && $len -le 8 ]]; then
            break
        else
            echo -e " ${E} ${r}Name must be between ${g}1 and 8${r} characters.\n ${y}Current length is: ${g}$len${c}"
            echo
        fi
    done

    if [ -d "/data/data/com.termux/files/usr/" ]; then
        _P="${PREFIX:-/data/data/com.termux/files/usr}"

        for _f in motd motd.sh; do
            [ -f "$_P/etc/$_f" ] && \
                mv -f "$_P/etc/$_f" "$HOME/.CODEX/$_f" 2>/dev/null
        done

        D1="$HOME/.termux"
    else
        D1="$HOME/.CODEX"
    fi

    mkdir -p "$D1"

    USERNAME_FILE="$D1/usernames.txt"
    INPUT_FILE="$HOME/CODEX/files/.zshrc"
    THEME_INPUT="$HOME/CODEX/files/.codex.zsh-theme"
    OUTPUT_ZSHRC="$HOME/.zshrc"
    OUTPUT_THEME="$HOME/.oh-my-zsh/themes/codex.zsh-theme"
    TEMP_FILE="$HOME/temp.zshrc"

    sed "s/DX-SIMU/$name/g" "$INPUT_FILE" > "$TEMP_FILE" &&
    sed "s/DX-SIMU/$name/g" "$THEME_INPUT" > "$OUTPUT_THEME"

    if [[ $? -eq 0 ]]; then
        mv "$TEMP_FILE" "$OUTPUT_ZSHRC"
        echo "$name" > "$USERNAME_FILE"

        clear
        echo
        echo
        echo -e "               ${g}Hey ${y}$name"
        echo -e "${c}              (\_/)"
        echo -e "              (${y}^ω^${c})     ${g}I'm Dx-Simu${c}"
        echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
        echo
        echo -e " ${A} ${c}Your Banner created ${g}Successfully¡${c}"
        echo
        sleep 1
    else
        echo
        echo -e " ${E} ${r}Error occurred while processing the file."
        sleep 1
        rm -f "$TEMP_FILE"
    fi

    clear
}

banner() {
    clear

    local lines=(
        "╔══╗─╔═══╗╔═╗─╔╗╔═╗─╔╗╔═══╗╔═══╗╔═╗╔═╗"
        "║╔╗║─║╔═╗║║║╚╗║║║║╚╗║║║╔══╝║╔═╗║╚╗╚╝╔╝"
        "║╚╝╚╗║║─║║║╔╗╚╝║║╔╗╚╝║║╚══╗║╚═╝║─╚╗╔╝"
        "║╔═╗║║╚═╝║║║╚╗║║║║╚╗║║║╔══╝║╔╗╔╝─╔╝╚╗"
        "║╚═╝║║╔═╗║║║─║║║║║─║║║║╚══╗║║║╚╗╔╝╔╗╚╗"
        "╚═══╝╚╝─╚╝╚╝─╚═╝╚╝─╚═╝╚═══╝╚╝╚═╝╚═╝╚═╝"
    )

    local term_width
    local max_width
    local left_padding

    term_width=$(tput cols 2>/dev/null)
    term_width=${term_width:-80}
    max_width=0

    for line in "${lines[@]}"; do
        (( ${#line} > max_width )) && max_width=${#line}
    done

    left_padding=$(( (term_width - max_width) / 2 ))
    (( left_padding < 0 )) && left_padding=0

    for line in "${lines[@]}"; do
        printf "%${left_padding}s%s\n" "" "$line"
    done | lolcat

    echo
}

setupx() {
    dxnetcheck
    banner

    center_text() {
        local text="$1"
        local clean_text
        local text_width
        local padding
        local terminal_width

        terminal_width=$(tput cols 2>/dev/null || echo 80)
        clean_text=$(printf "%b" "$text" | sed $'s/\033\\[[0-9;]*m//g')
        text_width=${#clean_text}
        padding=$(( (terminal_width - text_width) / 2 ))
        ((padding < 0)) && padding=0

        printf "%*s%b\n" "$padding" "" "$text"
    }

    center_text "${C} ${y}Detected System Setup¡"
    center_text "${lm}"
    center_text "${A} ${g}Updating Package..¡"
    center_text "${dm}"
    center_text "${A} ${g}Wait a few minutes.${n}"
    center_text "${lm}"

    spin "purge_legacy"

    $SUDO dpkg --configure -a >/dev/null 2>&1 </dev/null

    run_job 'Update pkgs' spin update || \
        echo -e "${E} Update failed. Check internet/mirror.${n}"

    run_job 'Upgrade pkgs' spin upgrade || \
        echo -e "${D} Upgrade skipped, continuing.${n}"

    command -v tput >/dev/null 2>&1 || {
        if ((IS_TERMUX)); then
            spin "pkg" ncurses-utils
        else
            spin "pkg" ncurses-bin
        fi
    }

    if ((IS_TERMUX)); then
        packages=(
            git
            python
            ncurses-utils
            figlet
            termux-api
            lsd
            zsh
            ruby
            eza
        )
    else
        packages=(
            git
            python3
            python3-pip
            ncurses-bin
            figlet
            lsd
            zsh
            ruby
            eza
        )
    fi

    for w in "${packages[@]}"; do
        installed "$w" && continue

        spin "pkg" "$w" || {
            pm update >/dev/null 2>&1 </dev/null
            spin "pkg" "$w" || true
        }
    done

    hash -r

    # Install lolcat for the loading animation.
    spin "lolcat"

    mkdir -p "$HOME/.codex"

    spin "git_clone" \
        "https://github.com/ohmyzsh/ohmyzsh.git" \
        "$HOME/.oh-my-zsh" || true

    if [[ -d "$HOME/.oh-my-zsh" ]]; then
        spin "git_clone" \
            "https://github.com/zsh-users/zsh-autosuggestions" \
            "$HOME/.oh-my-zsh/plugins/zsh-autosuggestions" \
            || true

        spin "git_clone" \
            "https://github.com/zsh-users/zsh-syntax-highlighting.git" \
            "$HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting" \
            || true
    fi

    if [ -d "$HOME/CODEX" ]; then
        sleep 2
        clear
        banner
        echo -e " ${A} ${p}Updating Completed...!¡"
        echo -e " ${dm}"

        clear
        banner

        echo -e " ${C} ${c}Package Setup Your System..${n}"
        echo
        echo -e " ${A} ${g}Wait a few minutes.${n}"

        if [ -d "/data/data/com.termux/files/usr/" ]; then
            setup_termux_paths
        else
            setup_linux_paths
        fi

        donotchange

        clear
        banner

        echo -e " ${C} ${c}Type ${g}exit ${c} then ${g}enter ${c}Now Open Your Terminal${n}"
        echo
        sleep 3

        cd "$HOME"
        rm -rf "$HOME/CODEX"
        kill -9 $PPID 2>/dev/null
        exit 0
    else
        clear
        banner
        echo -e " ${E} ${r}Tools Not Exits Your Terminal.."
        echo
        echo
        sleep 3
        exit 1
    fi
}

setupx
