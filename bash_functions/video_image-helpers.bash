lv() {
    # Shows how many video there are
    # in the current folder
    shopt -s nullglob
    local videoFiles=(*.webm *.mp4 *.mkv)
    shopt -u nullglob

    echo Video files: ${#videoFiles[@]}
}
la() {
    # Shows how many audio files there are
    # in the current folder
    shopt -s nullglob
    local audioFiles=(*.opus *.mp3 *.flac *.wav)
    shopt -u nullglob

    echo Audio files: ${#audioFiles[@]}
}
showVideoMetadataInFile() {
    ! command -v exiftool &>/dev/null && {
        printf '\e[31m%s\e[0m\n' "exiftool program is required"
        return 127
    }
    (( ! $# )) || [[ $* =~ --help|-h ]] && {
        printf '%s\n' \
               "Usage: showVideoMetadataInFile [d|D|t|description|duration|title] <filename>" \
               "    purl|page-url: shows the page's URL" \
               "    d|description: shows the description;" \
               "    D|duration:    shows the duration;" \
               "    t|title:       shows the title + artist;"
        return 1
    }

    local keyword paging="false"
    # shellcheck disable=2016
    case "$1" in
        purl|page-url) keyword='$Purl' ;;
        D|duration)    keyword='$Duration' ;;
        t|title)       keyword='$Title [$Artist]' ;;
        d|description) keyword='$Description'; paging="true" ;;
    esac
    $paging && {
        exiftool -printFormat "$keyword" "$2" | eval "$PAGER"
        return
    }
    exiftool -printFormat "$keyword" "$2"
}
listVideoFilesBySize() {
    local direction
    case "$1" in
        -) direction="-" ;;
        +) direction="+" ;;
    esac
    local GLOBSORT="${direction:=-}size"

    # Gets the filenames inside the current folder
    shopt -s nullglob
    local videoFiles=(*.webm *.mp4 *.mkv)
    shopt -u nullglob
    printf '%s\n' "${videoFiles[@]}"
}

