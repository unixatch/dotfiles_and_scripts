#!/usr/bin/env bash

# Meant to be sourced
(( sourcedOnce )) && [[ $1 == "auto" ]] && { 
    unset sourcedOnce
    return
}

# Sourcing files
[[ -d "${sourcePath:=$PWD/bash_functions}" || $1 != "auto" ]] && {
    sourcedOnce=1
    # Makes it possible to pass a custom path
    if [[ $1 != "auto" && -d $1 ]] ;then
        sourcePath="$1"
        pushd "$sourcePath" >/dev/null || chdirExitCode=$?
    else
        pushd ./bash_functions/ >/dev/null || chdirExitCode=$?
    fi
    for sourceFile in "$sourcePath"/*.bash ;{
        # No valid files inside, skip
        [[ $sourceFile == "$sourcePath/*.bash" ]] && break

        # shellcheck disable=1090
        source "$sourceFile" || {
            printf "\e[31m$?: %s\e[0m\n" \
                   "failed to source $sourceFile"
        }
    }
    popd >/dev/null || chdirExitCode=$?

    (( ${chdirExitCode:-0} > 0 )) && {
        printf "\e[31m$chdirExitCode: %s\e[0m\n" \
               "failed to change directory"
    }
    unset chdirExitCode sourceFile
}
unset sourcePath

promptExitCode() {
    # Only when non-zero and no SIGINT
    [[ $1 != 0 && $1 != 130 ]] && printf "(%s)" "$1"
}
nsl() {
    local mainArgument="$1"
    whoisS() {
        whois "$mainArgument" \
            | grep Server --color=never
    }
    [[ -z $mainArgument || "$mainArgument" =~ --help|-h ]] && {
        echo Shows the nameservers of \
             the site and the \
             registrar\'s whois server
        return 1
    }

    whoisS > /dev/null || {
        echo Couldn\'t get the nameservers
        return 1
    }
    echo Results of "$mainArgument":
    whoisS
}
checksum() {
    # No arguments
    [[ -z $* ]] && return 1

    local esc="\033["
    local Green="$esc""32m"
    local NORMAL="$esc""0m"

    local algoritmoHash="sha256sum"
    arg=$*
    [[ $1 == "--algorithm" ]] && {
        local algoritmoHash="$2"
        arg=$3
    }

    clear
    echo -e "${Green}$algoritmoHash$NORMAL is in use\n"
    $algoritmoHash "$arg" | \
        grep --color=auto -o "^.* "
    echo -e "\n${arg//\s/\n}"
}
crc32() {
    for file in "$@" ;{
        # Gets only the result
        # and highlights the crc32 in bold, underlined and yellow
        local crcText
        crcText=${ rhash --crc32 "$file" | tail -n 1; }
        local crc
        crc=${
            echo "$crcText" |
                grep --only-matching "[A-Z0-9]*$";
        }

        echo -e "\e[04;01;33m$crc\e[0m" "$file"
    }
}
eslintLess() {
    [[ -z "$*" || "$1" =~ --help|-h ]] && {
        echo "eslintLess [config_file] <files...>"
        echo
        return 1
    }
    local configPath
    [[ "$1" != *.[mc]*[jt]*s ]] && configPath="./eslint.config.ts"
    configPath="${configPath:=$1}"
    shift

    less -f <(
        'eslint' \
            --config "$configPath" \
            --color "$@"
    )
}
trash() {
    local esc="\033["
    local red="${esc}31m"
    local yellow="$esc""33m"
    local green="$esc""32m"
    local underline="$esc""4m"
    local exitUnderline="${esc}24m"
    local bold="${esc}1m"
    local exitBold="${esc}22m"
    local normal="$esc""0m"

    local files=("$@")
    [[ "${files[*]}" =~ --help|-h ]] && {
        echo "trash <files>"
        return 1
    }
    [[ -z "${files[*]}" ]] && {
        # shellcheck source=./scripts/selectFiles.bash
        . ~/scripts/selectFiles.bash || { _fs_cleanUpFuncs &>/dev/null; }
        videofile_selector \
            --incase --invert-jk \
            --sort '-size' . || local fSelectorExitCode=$?
        (( fSelectorExitCode )) && return "$fSelectorExitCode"
        files=("${REPLY[@]}")
        unset REPLY
    }
    for file in "${files[@]}" ;{
        [[ ! -e "$file" ]] && {
            echo -e "$red$bold$underline${file}$exitUnderline$exitBold doesn't exist$normal"
            return 1
        }
    }
    # shellcheck disable=2154
    [[ ! -f "$trashCleanupTimeFile" ]] && {
        local DAYS_TO_WAIT=4
        local days=$(( 60**2 * 24 * DAYS_TO_WAIT ))
        local nextDate=$(( EPOCHSECONDS + days ))

        echo "$nextDate" > "$trashCleanupTimeFile"
    }

    local trashedMsg="${green}trashed$normal $underline%s$normal\n"
    local notMmovedMsg="$yellow$underline%s$exitUnderline didn't move$normal\n"
    # subshell hides bash's text
    # when creating jobs
    (
        for file in "${files[@]}" ;{
            {
                mv "$file" "$HOME/.trash/" || exit

                # shellcheck disable=2059
                if [[ -e "$HOME/.trash/${file##*\/}" ]] ;then
                    printf "$trashedMsg" "$file"
                else
                    printf "$notMmovedMsg" "$file"
                fi
            } &
        }
        wait -f
    )
}
showTrashingDelay() {
    [[ ! -e ~/.trash_cleanup_time ]] && {
        printf '\e[31m%s\e[0m\n' \
               ".trash_cleanup_time doesn't exists," \
               "trash something to create it"
        return 1
    }
    local trash_time
    mapfile -n 1 trash_time < ~/.trash_cleanup_time
    qalc --color --terse \
        '('"${trash_time[0]}"' - timestamp(now)) seconds'
}
unameAll() {
    mapfile -t -d ' ' unameResults <<< "${ uname -a; }"

    # Remove last newline since it's unnecessary
    local lastArgument=$(( ${#unameResults[@]} - 1 ))
    unameResults[lastArgument]="${unameResults[lastArgument]//$'\n'/}"

    local dateOfBuild=()
    printWithPadding() {
        local colorTag=$'\e[32m'
        local normal=$'\e[0m'
        local paddingToUse=$((COLUMNS - 50))

        [[ $1 =~ version ]] && {
            printf "$colorTag%${paddingToUse}s$normal" "$1"
            printf "%$((COLUMNS - 30))s\n" "$2"
            return
        }
        printf "$colorTag%${paddingToUse}s$normal" "$1"
        printf "%${paddingToUse}s\n" "$2"
    }

    for (( i = 0; i < ${#unameResults[@]}; i++ )) ;{
        case $i in
            0) printWithPadding "Kernel:" "${unameResults[i]}" ;;
            1) printWithPadding "Node name:" "${unameResults[i]}" ;;
            2) printWithPadding "Kernel release:" "${unameResults[i]}" ;;
            3|4|5|6|7|8|9|10|11)
                # date of build as separate arguments
                # so add to an array for now
                dateOfBuild+=("${unameResults[i]}")
                continue
            ;;
            12) ;; # Keeps the uname order
            13)
                printWithPadding \
                    "Kernel version:"   "${dateOfBuild[*]}"
                printWithPadding \
                    "Architecture:"     "${unameResults[i-1]}"
                printWithPadding \
                    "Operating System:" "${unameResults[i]}"
            ;;
        esac
    }
}
storageUsed() {
    local dfOutput
    # Filesystem       1K-blocks   Used Available Use% Mounted on
    # /dev/block/dm-15    655792 655792         0 100% /
    # ...
    mapfile -t dfOutput < <(df -k)
    dfOutput=(
        "${dfOutput[0]}"
        "${dfOutput[@]:${#dfOutput[@]}-1}" # last line
    )
    local header storage
    mapfile -t -d '|' header  <<< "${dfOutput[0]//+( )/\|}"
    mapfile -t -d '|' storage <<< "${dfOutput[1]//+( )/\|}"
    header[1]="total"

    # Precision to .2f, but as an integer
    # so we need to build it later
    local total     totPrecStart   \
          used      usedPrecStart  \
          available availPrecStart
    total=$((     storage[1] * 10000 / 100 / 1000 ** 2 ))
    used=$((      storage[2] * 10000 / 100 / 1000 ** 2 ))
    available=$(( storage[3] * 10000 / 100 / 1000 ** 2 ))
    totPrecStart=$((   ${#total}     - 2 ))
    usedPrecStart=$((  ${#used}      - 2 ))
    availPrecStart=$(( ${#available} - 2 ))

    #   Used  Available ...
    # 100.52       8.63 ...
    printf '\e[32m%11s\e[0m' \
        "${header[@]:1:${#header[@]}-2}" "${header[*]:${#header}-2}"$'\n'
    printf '%11s' \
        "${total:0:$totPrecStart}.${total:$totPrecStart} Gb" \
        "${used:0:$usedPrecStart}.${used:$usedPrecStart} Gb" \
        "${available:0:$availPrecStart}.${available:$availPrecStart} Gb" \
        "${storage[4]}" "  ${storage[5]}"
}
d() {
    # Prettify dir stack of dirs -v output
    local line firstLine list=()
    while read -r line ;do
        mapfile -d " " -t line <<< "$line"
        firstLine="  \e[32m${line[0]}\e[0m"

        #                  ↓ empty string
        unset "line[0]" "line[1]"
        list+=( "$firstLine  ${line[@]/%$'\n'}" )
    done <<< "${ dirs -v; }"

    printf '%b\n' "${list[@]}"
}
# Use the pager when showing the list
# otherwise just as normal
history() {
    [[ -z "$*" ]] && {
        builtin history | $PAGER
        return
    }
    builtin history "$@"
}
showTSErrorFileList() {
    [[ ! -e ./tsconfig.json ]] && {
        printf '\e[31m%s\e[0m\n' \
               "Non-existent typescript project inside current directory"
        return 1
    }
    local regex='Found [0-9]+ errors in ([0-9]+ files.|the same file, )' \
          foundIt

    while read -r line ;do
        case "$foundIt" in
            "true") printf '%b\n' "$line" ;;
            *)
                [[ $line =~ $regex ]] && {
                    foundIt="true"
                    printf '\n%b\n' "$line"
                }
            ;;
        esac
    done < <(tsc --pretty)
}

