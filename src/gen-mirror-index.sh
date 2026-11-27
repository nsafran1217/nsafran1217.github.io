#!/bin/bash
# Generate Apache-style directory listing index.html files for every
# directory in the file mirror. R2 does not do directory browsing, and
# folder URLs are not mapped to index.html, so links point at index.html
# explicitly.
#
# Usage: gen-mirror-index.sh [mirror_dir]   (default: files.nsafran.com)

set -euo pipefail
export LC_ALL=C

ROOT="${1:-files.nsafran.com}"
ROOT="${ROOT%/}"

html_escape() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    s="${s//\"/&quot;}"
    printf '%s' "$s"
}

url_encode() {
    local s="$1" out="" c i
    for ((i = 0; i < ${#s}; i++)); do
        c="${s:i:1}"
        case "$c" in
            [a-zA-Z0-9._~-]) out+="$c" ;;
            *) out+=$(printf '%%%02X' "'$c") ;;
        esac
    done
    printf '%s' "$out"
}

human_size() {
    local b=$1
    if (( b < 1024 )); then
        printf '%s' "$b"
    else
        numfmt --to=iec --format='%.1f' "$b"
    fi
}

row() {  # href, name, date, size
    printf '<tr><td><a href="%s">%s</a></td><td align="right">%s</td><td align="right">%s</td></tr>\n' "$1" "$2" "$3" "$4"
}

gen_index() {
    local dir="$1" rel title tmp entry name
    rel="${dir#"$ROOT"}"
    title="/${rel#/}"
    [[ "$title" == "/" ]] || title="${title%/}"
    tmp=$(mktemp)

    {
        echo '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 3.2 Final//EN">'
        echo '<html>'
        echo "<head><title>Index of $(html_escape "$title")</title></head>"
        echo '<body>'
        echo "<h1>Index of $(html_escape "$title")</h1>"
        echo '<table>'
        echo '<tr><th align="left">Name</th><th align="right">Last modified</th><th align="right">Size</th></tr>'
        echo '<tr><th colspan="3"><hr></th></tr>'
        if [[ "$dir" != "$ROOT" ]]; then
            row "../index.html" "Parent Directory" "&nbsp;" "-"
        fi

        # Directories first, then files, both sorted by name. Hidden entries skipped.
        while IFS= read -r -d '' entry; do
            name="${entry##*/}"
            row "$(url_encode "$name")/index.html" "$(html_escape "$name")/" "-" "-"
        done < <(find "$dir" -mindepth 1 -maxdepth 1 -type d -not -name '.*' -print0 | sort -z)

        while IFS= read -r -d '' entry; do
            name="${entry##*/}"
            [[ "$name" == "index.html" ]] && continue
            row "$(url_encode "$name")" "$(html_escape "$name")" \
                "$(date -r "$entry" '+%Y-%m-%d %H:%M')" \
                "$(human_size "$(stat -c %s "$entry")")"
        done < <(find "$dir" -mindepth 1 -maxdepth 1 -type f -not -name '.*' -print0 | sort -z)

        echo '<tr><th colspan="3"><hr></th></tr>'
        echo '</table>'
        echo '</body></html>'
    } > "$tmp"

    # Only rewrite when the listing changed, so make/rclone see no churn.
    if ! cmp -s "$tmp" "$dir/index.html"; then
        cat "$tmp" > "$dir/index.html"
        echo "Generated $dir/index.html"
    fi
    rm -f "$tmp"
}

while IFS= read -r -d '' d; do
    gen_index "$d"
done < <(find "$ROOT" -type d -not -path '*/.*' -print0 | sort -z)
