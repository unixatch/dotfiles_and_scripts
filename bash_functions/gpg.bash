printPublicGPGKey() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "printPublicGPGKey <key_id>"
        echo
        return 1
    }
    gpg --list-keys 2>/dev/null
    gpg --armour --export "$1" 2>/dev/null
}
printSecretGPGKey() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "printSecretGPGKey <key_id>"
        echo
        return 1
    }
    gpg \
        --list-secret-keys \
        --keyid-format=long "$1" 2>/dev/null
}
createGPGKey() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "createGPGKey <key_id>"
        echo "if there's an already existing key,"
        echo "it'll just update it and quit."
        echo
        return 1
    }
    local secretKeys
    secretKeys="${
        printSecretGPGKey "$1" \
        | pcre2grep \
            --multiline \
            --only-matching=1 'sec.*\[.*\]\n\s*([A-Z0-9]+)'
    }"
    subKeys="${
        gpg \
            --list-keys \
            --list-options show-unusable-subkeys \
            "$1" \
        | pcre2grep \
            --multiline \
            --only-matching=1 'sub.*\[.*\]\n\s*([A-Z0-9]+)'
    }"
    # Does it exist at least one key?
    [[ ! -z "$secretKeys" ]] && {
        # Main key (without \*)
        local args=(
            --quick-set-expire
            "$secretKeys"        # existing key
            1m                   # for 1 month
        )
        gpg "${args[@]}"

        # Subkeys
        args+=("$subKeys")
        gpg "${args[@]}"

        echo Updated key:
        echo "    sec"
        echo "      $secretKeys"
        echo "    sub"
        echo "      $subKeys"
        echo for 1 month
        return
    }
    pass init "$1"
    gpg --full-generate-key
    git config \
        set --global \
        user.signingkey \
        "${
            printSecretGPGKey "$1" \
            | pcre2grep \
                --only-matching=1 'sec.*/([A-Z0-9]+) 2'
        }"
}
updateGPGKeys() {
    [[ -z "$1" || "$1" =~ --help|-h ]] && {
        echo "updateGPGKey <key_id>"
        echo
        return 1
    }
    local secretKeys
    secretKeys="${
        printSecretGPGKey "$1" \
        | pcre2grep \
            --multiline \
            --only-matching=1 'sec.*\[.*\]\n\s*([A-Z0-9]+)'
    }"
    subKeys="${
        gpg \
            --list-keys \
            --list-options show-unusable-subkeys \
            "$1" \
        | pcre2grep \
            --multiline \
            --only-matching=1 'sub.*\[.*\]\n\s*([A-Z0-9]+)'
    }"
    # Does it exist at least one key?
    [[ -z "$secretKeys" ]] && return 1

    # Main key (without \*)
    local args=(
        --quick-set-expire
        "$secretKeys"       # existing key
        1m                  # for 1 month
    )
    gpg "${args[@]}"

    args+=("$subKeys")
    gpg "${args[@]}"

    echo Updated key:
    echo "    sec"
    echo "      $secretKeys"
    echo "    sub"
    echo "      $subKeys"
    echo for 1 month
    return
}

