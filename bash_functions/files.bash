diffLines() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "diffLines <line[,line2]> <line3[,line4]> <file>"
        echo
        return 1
    }
    local regex='[0-9],[0-9]'
    local singleLineRegex='[0-9]'
    [[ ! $1 =~ $regex ]] \
    && [[ ! $1 =~ $singleLineRegex ]] && {
        echo -e "\e[91mWrong format: \"$1\"\e[0m"
        return 1
    }
    [[ ! $2 =~ $regex ]] \
    && [[ ! $2 =~ $singleLineRegex ]] && {
        echo -e "\e[91mWrong format: \"$2\"\e[0m"
        return 1
    }
    [[ ! -f $3 ]] && {
        echo -e "\e[33mActual file needed\e[0m"
        return 1
    }
    deltaOutput=${ delta <(sed -n "$1p" "$3") <(sed -n "$2p" "$3"); }
    [[ -z $deltaOutput ]] && {
        echo "They're the same picture"
        return
    }
    echo "$deltaOutput"
}
showMarkdownOffline() {
    [[ -z "$*" || "$*" =~ --help|-h ]] && {
        echo "showMarkdownOffline [--browser|-b] <file.md>"
        return 1
    }
    local listOfArgs=("$@")
    for (( i = 0; i < "$#"; i++ )) ;{
        local arg="${listOfArgs[i]}"
        case "$arg" in
            --browser|-b)
                local destination=(
                    "--output"
                    "$TMPDIR/github_markdowns.html"
                )
                unset "listOfArgs[$i]"
            ;;
            *) ;;
        esac
    }

    [[ -n "${destination[*]}" ]] && {
        local pandocOutput
        pandocOutput="${
            pandoc \
                --from gfm \
                --standalone \
                "${listOfArgs[@]}" \
                "${destination[@]}"
        }"
        termux-open "${destination[1]}"
        return
    }
    local pandocOutput
    pandocOutput="${
        pandoc \
            --from gfm \
            --standalone \
            --to ansi \
            "${listOfArgs[@]}"
    }"
    echo "$pandocOutput" | less -R
}
listArchiveContents() {
    ! command -v 7z &>/dev/null && {
        printf '\e[31m%s\e[0m\n' "7z program is required"
        return 127
    }
    local usage='listArchiveContents <file>'
    [[ -z "$*" ]] && { echo "$usage"; return 1; }

    local arg
    for arg ;do
        case "$arg" in
            -h|--help) echo "$usage"; return ;;
            *) [[ -e $arg ]] && local file="$arg" ;;
        esac
    done
    [[ -z $file ]] && {
        echo $'\e[90mNo file provided...\e[0m'
        return 2
    }
    7z l "$file" | less
}
showJSON() {
    [[ -z $* ]] && {
        printf '%s\n' "showJSON [-h|--help] <file|json>" \
                  "Shows json in a pretty format"
        return 1
    }
    [[ -e $1 ]] && {
        python -m json "$1"
        return
    }
    printf '%s' "$1" | python -m json
}

