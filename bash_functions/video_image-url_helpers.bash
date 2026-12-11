dumpYoutubePlaylistUrls() (
    case "$1" in
        "")
            echo "dumpYoutubePlaylistUrls [-f <filename>] <url>"
            return 1
        ;;
        "-f")
            local filename="$2"
            exec 1>>"$filename"
        ;;
    esac

    local index=0
    while read -r line ;do
        # Prints m3u compatible song titles
        ! (( index & 1 )) && {
            echo "#EXTINF:,$line"

            # Shows progress, kinda on stderr
            echo "$line" >&2
            ((index++))
            continue
        }

        # Prints urls
        echo "$line"
        ((index++))
    done < <(
        yt-dlp \
            --no-warnings \
            --skip-download \
            --print "title" \
            --print "original_url" \
            "${
                # Getting the url
                [[ "$filename" ]] && {
                    echo "$3"
                    return
                }
                echo "$1";
            }"
    )
)
showTitle() {
    ! command -v yt-dlp &>/dev/null && {
        printf '\e[31m%s\e[0m\n' "yt-dlp program is required"
        return 127
    }
    [[ -z $* ]] && {
        printf '\e[31m%s\e[0m\n' "URL missing"
        return 1
    }
    printf "\e[90m%s\e[0m\r" "Getting the title..."
    local ytDlpOutput
    ytDlpOutput="${
        'yt-dlp' \
            --print '%(title)s [%(uploader)s]' \
            --simulate "$1"
    }"
    printf '%s\n' "$ytDlpOutput"
}
showVideoDescription() {
    ! command -v yt-dlp &>/dev/null && {
        printf '\e[31m%s\e[0m\n' "yt-dlp program is required"
        return 127
    }
    [[ -z $* ]] && {
        printf '\e[31m%s\e[0m\n' "URL missing"
        return 1
    }
    printf "\e[90m%s\e[0m\r" "Getting the description..."
    local ytDlpOutput
    ytDlpOutput="${
        'yt-dlp' \
            --print description \
            --simulate "$1"
    }"
    # Prints - equal to the amount of COLUMNS
    printf -- '-%.0s' {0..74}; echo
    printf '%s\n' "$ytDlpOutput"
    printf -- '-%.0s' {0..74}; echo
}

