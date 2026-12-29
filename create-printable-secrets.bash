#!/bin/bash
#
# The SDM key drive has 3 secrets files that need to be restorable from paper.
# This script creates those files
#
# sudo apt install jq binutils
#
# To install qr-backup:
#   sudo apt update
#   sudo apt install pipx
#   python3 -m pipx ensurepath
#   source ~/.bashrc
#   git clone https://github.com/za3k/qr-backup.git
#   cd qr-backup
#   python3 -m venv env
#   . env/bin/activate
#   pip install -r requirements.txt
#   sudo make install
#

set -euo pipefail

function errexit() {
    echo -e "$1"
    exit 1
}

function usage() {
    errexit "Usage: $0 /path/to/file-to-back-up /path/to/output/dir"
}

function make_printable() {
    local infile_basename="$(basename "$infile")"
    local outfile="$outdir/$infile_basename.txt"
    local mod_date=$(stat --printf=%Y "$infile")
    local mod_date_human=$(stat --printf=%y "$infile")
    local md5sum=$(md5sum "$infile" | awk '{print $1}')

    objcopy -I binary -O ihex "$infile" /dev/stdout | jq --raw-input --arg date $mod_date --arg date_human "$mod_date_human" --arg filename "$infile_basename" --arg md5sum $md5sum '$ARGS.named + { contents: [inputs] }' > "$outfile"
}

[ "$#" -ne 2 ] && usage
infile="$1"
outdir="$2"

rm -fr "$outdir"
mkdir -p "$outdir"

make_printable 

exit 0
