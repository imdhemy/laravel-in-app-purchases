#!/bin/sh

set -eu

root="$(CDPATH= cd -P "$(dirname "$0")/.." && pwd)"
source_root="$root/ai"
manifest="$source_root/publish.yaml"

if [ ! -f "$manifest" ]; then
    printf 'Missing publisher manifest: %s\n' "$manifest" >&2
    exit 1
fi

temporary="$(mktemp -d)"
trap 'rm -rf "$temporary"' 0
records="$temporary/records"
ignores="$temporary/ignores"
mappings="$temporary/mappings"

awk '
    function error(message) {
        print "Invalid publish manifest: " message > "/dev/stderr"
        exit 1
    }
    /^[[:space:]]*($|#)/ { next }
    $0 == "ignore:" {
        section = "ignore"
        next
    }
    $0 == "mappings:" {
        section = "mappings"
        source = ""
        next
    }
    section == "ignore" && $0 ~ /^  - [^[:space:]].*$/ {
        print "I\t" substr($0, 5)
        next
    }
    section == "mappings" && $0 ~ /^  [^[:space:]][^:]*:[[:space:]]*$/ {
        source = substr($0, 3)
        sub(/:[[:space:]]*$/, "", source)
        next
    }
    section == "mappings" && source != "" && $0 ~ /^    - [^[:space:]].*$/ {
        print "M\t" source "\t" substr($0, 7)
        next
    }
    { error($0) }
' "$manifest" > "$records"

tab="$(printf '\t')"
while IFS="$tab" read -r kind first second; do
    case "$kind" in
        I) printf '%s\n' "$first" >> "$ignores" ;;
        M) printf '%s\t%s\n' "$first" "$second" >> "$mappings" ;;
        *)
            printf 'Invalid publisher manifest record\n' >&2
            exit 1
            ;;
    esac
done < "$records"

if [ ! -s "$mappings" ]; then
    printf 'Publisher manifest has no mappings\n' >&2
    exit 1
fi

is_safe_path() {
    case "$1" in
        ''|/*|..|../*|*/../*|*//*) return 1 ;;
    esac

    return 0
}

publish_directory() {
    source_path="$1"
    target_path="$2"
    staging="$temporary/staging"

    rm -rf "$staging"
    mkdir "$staging"
    COPYFILE_DISABLE=1 cp -R "$source_path/." "$staging/"

    if [ -f "$ignores" ]; then
        while IFS= read -r ignored; do
            [ -n "$ignored" ] || continue
            if ! is_safe_path "$ignored"; then
                printf 'Unsafe ignored path: %s\n' "$ignored" >&2
                exit 1
            fi
            rm -rf "$staging/${ignored%/}"
        done < "$ignores"
    fi

    rm -rf "$target_path"
    mkdir -p "$target_path"
    COPYFILE_DISABLE=1 cp -R "$staging/." "$target_path/"
}

while IFS="$tab" read -r source target; do
    if ! is_safe_path "$source" || ! is_safe_path "$target"; then
        printf 'Unsafe mapping: %s -> %s\n' "$source" "$target" >&2
        exit 1
    fi

    source_path="$source_root/${source%/}"
    target_path="$root/${target%/}"
    if [ ! -e "$source_path" ]; then
        printf 'Mapped source does not exist: %s\n' "$source" >&2
        exit 1
    fi

    if [ -d "$source_path" ]; then
        publish_directory "$source_path" "$target_path"
        continue
    fi

    mkdir -p "$(dirname "$target_path")"
    rm -rf "$target_path"
    cp "$source_path" "$target_path"
done < "$mappings"
