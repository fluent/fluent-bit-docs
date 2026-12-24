#!/usr/bin/env bash
set -euo pipefail

# This script checks that the command line reference page lists the same flags as a Fluent Bit release.
# It compares the page with the output of `fluent-bit --help` from the release container image.
# Descriptions are written by hand, so update the page when this script reports a difference.
#
# Usage:
#   ./scripts/check-cli-reference.sh [version]
#
# Parameters:
#   version (optional): The release to check, for example 5.2.2.
#                       Defaults to the latest stable version named in installation/downloads/windows.md,
#                       which the release process updates.
#
# Output:
#   Returns 0 if the page is up to date, or 1 with the list of differences on stderr.

REPO_DIR=$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." >/dev/null 2>&1 && pwd )
PAGE="$REPO_DIR/administration/configuring-fluent-bit/command-line.md"
VERSION=${1:-$(sed -n 's/^The latest stable version is \([0-9.]*[0-9]\)\.*$/\1/p' "$REPO_DIR/installation/downloads/windows.md")}
IMAGE=${FLUENT_BIT_IMAGE:-docker.io/fluent/fluent-bit:${VERSION:?"No version given or found in windows.md"}}

# Flags on the page that can't be checked with the Linux image.
WINDOWS_FLAGS=" --windows_maxstdio "

CONTAINER_RUNTIME=${CONTAINER_RUNTIME:-$(command -v docker || command -v podman || true)}
if [ -z "$CONTAINER_RUNTIME" ]; then
    echo "ERROR: Docker or Podman is required" >&2
    exit 1
fi

failures=0
fail() {
    echo "ERROR: $1" >&2
    failures=$((failures + 1))
}

# One line for each option in the help text, for example "-c --config".
help_text=$("$CONTAINER_RUNTIME" run --rm "$IMAGE" --help)
help_flags=$(echo "$help_text" | sed $'s/\x1b\\[[0-9;]*m//g' \
    | sed -n '/^Available Options/,/^Inputs/p' \
    | sed -nE 's/^ +(-[A-Za-z])?,? *(--[A-Za-z_-]+).*/\1 \2/p')

# One line for each table row on the page, for example "-P --port=PORT --http_port=PORT".
# shellcheck disable=SC2016
page_flags=$(sed -nE 's/^\| (`-[^|]*`) \|.*/\1/p' "$PAGE" | sed 's/[`,]//g')

if [ -z "$help_flags" ] || [ -z "$page_flags" ]; then
    echo "ERROR: Found no flags in the help text of $IMAGE or in $PAGE" >&2
    exit 1
fi

# Every flag in the help text must be on the page. The help text can run a long flag into its
# description without a space, so for a matching short flag the name only has to start the same.
while read -r short long; do
    if [ -z "$long" ]; then
        long=$short
        short=""
    fi
    found=0
    while read -r row; do
        row_short=""
        for flag in $row; do
            name=${flag%%=*}
            case "$name" in
                --*)
                    if [ "$name" = "$long" ] && [ "$row_short" = "$short" ]; then
                        found=1
                    elif [ -n "$short" ] && [ "$row_short" = "$short" ] && [[ "$long" == "$name"* ]]; then
                        found=1
                    fi
                    ;;
                -?) row_short=$name ;;
            esac
        done
    done <<< "$page_flags"
    if [ "$found" -eq 0 ]; then
        fail "'$short $long' is in the help text of $IMAGE, but not on the page"
    fi
done <<< "$help_flags"

# Every flag on the page must be accepted by the release. This also covers flags that the help text omits.
while read -r row; do
    for flag in $row; do
        name=${flag%%=*}
        if [[ "$name" != --* ]] || [[ "$WINDOWS_FLAGS" == *" $name "* ]]; then
            continue
        fi
        if [[ "$flag" == *=* ]]; then
            name="$name=x"
        fi
        # An unknown flag is reported before Fluent Bit acts on any other flag.
        # Some flags fail because of the placeholder value, which is expected.
        status=0
        output=$("$CONTAINER_RUNTIME" run --rm "$IMAGE" "$name" --version 2>&1) || status=$?
        # The container runtime uses these codes when it can't run the container or the command.
        if [ "$status" -ge 125 ] && [ "$status" -le 127 ]; then
            echo "ERROR: Could not run $IMAGE to check '$name': $output" >&2
            exit 1
        fi
        if grep -qE "unrecognized option|doesn't allow an argument|requires an argument" <<< "$output"; then
            fail "'$name' is on the page, but $IMAGE doesn't accept it"
        fi
    done
done <<< "$page_flags"

if [ "$failures" -gt 0 ]; then
    echo "Update $PAGE to match $IMAGE" >&2
    exit 1
fi
echo "INFO: The command line reference matches $IMAGE"
