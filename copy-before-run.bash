#!/bin/bash                                                                                                                                                               
topdir_list="\
	`ls -1 /usr/local/sdm` \
	copy-before-run.bash \
	sdm-citadel-* \
	rk-*"

function copyif() {
    local fl=$1 od=$2
    echo "Checking $fl"
    if [ -f $fl ]
    then
        odfl="$od/$(basename $fl)"
        if [ -f $odfl ]
        then
            if [ $fl -nt $odfl ]
            then
                echo "Copy $fl to $od"
                cp -a $fl $od
            fi
        else
            echo "Copy $fl to $od for the first time"
            cp -a $fl $od
        fi
    else
        echo "$fl does not exist. Is this a problem?"
    fi
}

[ $EUID -ne 0 ] && echo "? Script must run as root" && exit

srcdir="$1"
[ "$srcdir" == "" ] && echo "? Usage: $0 /path/to/sdm/sources" && exit

mkdir -p /usr/local/sdm/{1piboot,plugins,local-plugins}
for f in $topdir_list
do
    copyif $srcdir/$f /usr/local/sdm
done

plugin_list="$(ls plugins)"
for f in $plugin_list
do
    copyif $srcdir/plugins/$f /usr/local/sdm/plugins
done

copyif $srcdir/mysdm /usr/local/bin

[ -L /usr/local/bin/sdm ] || ln -s /usr/local/sdm/sdm /usr/local/bin/sdm
chown -R root:root /usr/local/sdm/*
chmod 755 /usr/local/sdm/sdm*
chmod 755 /usr/local/sdm/plugins/*
