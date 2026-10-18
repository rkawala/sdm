#!/bin/bash
#
# The SDM key drive has 3 secrets files that need to be restorable from paper.
# This script creates those files
#
# sudo apt install jq binutils

set -euo pipefail

function errexit() {
    echo -e "$1"
    exit 1
}

function usage() {
    errexit "Usage: $0 /path/to/key/file/drive /path/to/output/dir"
}

function newline() {
    echo >> "$1"
}

function write_intel_hex() {
    local infile="$1"
    local outfile="$2"
    local tempfile=`mktemp /tmp/cpsXXXXXX`

    objcopy -I binary -O ihex "$infile" $tempfile
    tr -d '' < $tempfile | sponge $tempfile
    sed --in-place 's/^://' $tempfile
    sed --in-place 's/\(..\)/\1 /g' $tempfile
    cat $tempfile >> "$outfile"
    rm $tempfile
}

function make_printable() {
    local infile="$keydrive/$1"
    local outfile="$outdir/$1.txt"
    local kvpairsfile=`mktemp /tmp/kvXXXXXX`

    jq -c --null-input --arg date $(date +%Y-%m-%d) --arg filename "$1" --arg md5sum $(md5sum $infile | awk '{print $1}') '$ARGS.named' > $kvpairsfile
    write_intel_hex $kvpairsfile "$outfile"
    newline "$outfile"
    newline "$outfile"
    newline "$outfile"
    newline "$outfile"
    write_intel_hex "$infile" "$outfile"
    rm $kvpairsfile
}

[ "$#" -ne 2 ] && usage
keydrive="$1"
outdir="$2"

if [ `ls -al "$keydrive"/*.lek | wc -l` != 1 ]; then
    errexit "There should be exactly one LEK file on the keydrive"
fi

rm -fr "$outdir"
mkdir -p "$outdir"

make_printable restic-env.sh
make_printable citadel-s3-user_accessKeys.csv
make_printable `basename "$keydrive"/*.lek`

exit 0
