#!/usr/bin/env bash

# Bash-only builtin versions
alias clear='printf "\e[H\e[2J\e[3J"'
alias cls='
    printf "%b%s\n\n%s\n" \
        "\e[H\e[2J\e[3J" \
        "$( ls --color=always -C -S )" \
        "$(
            [[ -d .git/ ]] && {
                git -c "color.status=always" s
            } || printf "\e[A"
        )"
'
alias   cd="builtin pushd >/dev/null" p="popd >/dev/null"
alias jobs="jobs -l" rm="trash" rmdir="trash"

# Typos
alias   c="cls"   l="ls"   cl="cls" \
      cld="cls" clw="cls" cim="vim" \
      giy="git" got="git"
# shellcheck disable=2139
alias git="LESS='$LESS --quit-if-one-screen' git"

# Config likes
alias showAllFunctions='compgen -c | $PAGER' \
                  ping="ping -c 5"
alias ls="
    ls \
        --human-readable \
        --group-directories-first \
        --classify --time-style=long-iso \
        --sort=size --reverse \
"
alias grep="grep --color=always --perl-regexp" \
     shred="shred --zero"                      \
     which="command -V"                        \
      wget="wget --adjust-extension --convert-links"
alias wget-local="
    'wget' \
        --adjust-extension \
        --convert-links \
        --page-requisites \
"
alias   du="du --human-readable" \
      open="termux-open"         \
      pwsh="proot-distro login debian"
# Enable colors always for tree
alias terminfo='$PAGER ~/terminfo.txt'                       \
          tree="tree -C"                                     \
          ncdu="ncdu --extended --show-percent --color dark" \
            ip="ip -c=always"                                \
           ips="ip -brief -all address"
alias diff="
    diff \
        --color=always \
        --unified \
        --text \
        --report-identical-files \
"
# Download with metadata, at 1080p
# with a normal filename for yt-dlp
alias yt-dlp="
    'yt-dlp' \
        --ignore-errors \
        --output '%(title)s [%(uploader)s].%(ext)s' \
        --embed-metadata --write-automatic-subs --embed-subs \
        --format-sort='width:1920,height:1080,fps:30' \
        --sponsorblock-remove sponsor,selfpromo,interaction \
        --sleep-subtitles 0.6 --sleep-requests 0.6 \
        --sleep-interval 0.2 --max-sleep-interval 0.5 \
        --concurrent-fragments 8 \
"
# Best audio format for yt-dlp
alias yt-dlp-audio="
    yt-dlp \
        --output '%(title)s.%(ext)s' \
        --no-sponsorblock \
        --no-write-automatic-subs --no-embed-subs \
        --format-sort='' \
        --format='bestaudio/best' \
        --extract-audio \
        --audio-format opus \
        --audio-quality 0 \
"
alias ffprobe="ffprobe -hide_banner" \
       ffmpeg="ffmpeg  -hide_banner" \
       ffplay="ffplay  -hide_banner" \
         qalc="qalc    --color     "
# Open vim with tabs for each file
alias vim="vim  -p -X " \
     view="view -p    " \
     wine="wine-stable"
alias bat="
    bat \
        --chop-long-lines \
        --map-syntax '*.conf:ini' \
"
alias uni-search="
    uni \
        --format '%(char l:auto)%(wide_padding)%(name t)' \
        --pager search \
"
alias updatePackageLock="npm install --package-lock-only"

