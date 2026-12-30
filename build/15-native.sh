#!/bin/bash
# Compile what has to fit exactly the Qt and KDE of this system: the window frame and the settings, in native/ of the repository
# desktop. This runs in a copy of the system that is thrown away. Only the folder RESULT goes on into the image.
#
# usage: 15-native.sh prepare                 fetches compilers and headers, packages/devel.txt
#        15-native.sh make SOURCE RESULT      SOURCE is the repository desktop
set -euo pipefail

ctx=$(dirname "$(dirname "$(realpath "$0")")")
case ${1:-} in
prepare)
    before=$(rpm -qa | sort)
    mapfile -t names < <(grep -vE '^\s*(#|$)' "$ctx/packages/devel.txt")
    dnf5 -y --setopt=install_weak_deps=False --setopt=tsflags=nodocs install "${names[@]}"
    # Headers of a newer Qt would bring that Qt along, and what is compiled with it need not run on the one of the image.
    others=$(comm -23 <(echo "$before") <(rpm -qa | sort))
    [[ -z $others ]] || { printf 'Fedora has newer packages than this system, install its packages anew:\n%s\n' "$others" >&2; exit 1; } ;;
make)
    [[ -f $2/native/Makefile ]] || { echo "15-native.sh: $2 has no folder native" >&2; exit 1; }
    # Always at the same place, so that the same source stays the same program.
    rm -rf /tmp/native
    make -C "$2/native" install OUT=/tmp/native DESTDIR="$3" PREFIX=/usr
    rm -rf /tmp/native ;;
*) sed -n '5,6s/^# //p' "$0" >&2; exit 64 ;;
esac
