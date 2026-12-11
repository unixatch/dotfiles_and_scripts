shitty_webm_vid() {
    local esc="\033["
    local BOLD="$esc""4m"
    local NORMAL="$esc""0m"

    [[ -z $1 || $1 =~ --help|-h ]] && {
        echo creates a shitty webm vid from \
             an mp4 using ffmpeg inside the current directory.
        echo
        echo -e "Add ${BOLD}1$NORMAL before adding \
                 the name of file to show its streams"
        return 1
    }

# ----------------------------------------------

    [[ $1 == 1 ]] && {
        ffprobe -show_streams "$2"
        return
    }

    ffmpeg \
        -y \
        -hide_banner \
        -i "$1" \
        -speed 5 \
        -fs 10000000 \
        -b:v 2M -b:a 192k \
        -c:v libvpx -c:a libvorbis \
            "${1//\.[a-z]*/\.webm}"
}
shitty_GIF() {
    local esc="\033["
    local BOLD="$esc""4m"
    local NORMAL="$esc""0m"

    [[ -z $1 || $1 =~ --help|-h ]] && {
        echo Creates a shitty GIF from an mp4 using \
             ffmpeg inside the current directory.
        echo
        echo -e "Add ${BOLD}1$NORMAL before adding \
                 the name of file to show its streams"
        return 1
    }

# ----------------------------------------------

    [[ $1 == 1 ]] && {
        ffprobe -show_streams "$2"
        return
    }

    ffmpeg \
        -y \
        -hide_banner \
        -i "$1" \
        -r 30 \
        -fs 10000000 \
        "${1//\.[a-z]*/\.gif}"
}
compareImgs() {
    magick "$1" "$2" -append SidebySideImg.png
    termux-open SidebySideImg.png
}
showwavespic() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "showwavespic <file> [immagine]"
        echo
        return 1
    }
    local outfile="out.png"
    [[ ! -z "$2" ]] && outfile="$2"

    ffmpeg \
        -i "$1" \
        -lavfi "showwavespic=\
                s=1920x1080:\
                colors=white|gray" \
        "$outfile"
}
showwaves() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "showwaves <file> [video]"
        echo
        return 1
    }
    local outfile="out.mp4"
    [[ ! -z "$2" ]] && outfile="$2"

    ffmpeg \
        -i "$1" \
        -filter_complex "[0]showwaves=\
                         s=1920x1080:\
                         mode=cline:\
                         colors=white|gray" \
        -c:v libx264 \
        -b:v 4M \
        -preset ultrafast \
        -c:a copy "$outfile"
}

