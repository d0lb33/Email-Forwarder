#!/usr/bin/env bash
set -euo pipefail
umask 077

directory=/mnt/cache/appdata/yahoo-proton-forwarder
owner=65532
address_pattern='^[A-Za-z0-9._+%!-]+@[A-Za-z0-9][A-Za-z0-9.-]*\.[A-Za-z][A-Za-z0-9-]*$'

if [[ $(id -u) != 0 || ! -d /mnt/cache/appdata ]]; then
    printf 'Run this as root on the Unraid server with /mnt/cache/appdata mounted.\n' >&2
    exit 1
fi

read -r -p 'Yahoo email address: ' yahoo
read -r -p 'Proton destination address: ' proton
if [[ ! $yahoo =~ $address_pattern || ! $proton =~ $address_pattern || ${yahoo,,} == "${proton,,}" ]]; then
    printf 'Enter two distinct, complete email addresses.\n' >&2
    exit 1
fi
if [[ -f $directory/account ]]; then
    mapfile -t previous < "$directory/account"
    if [[ ${previous[0],,} != "${yahoo,,}" || ${previous[1],,} != "${proton,,}" ]]; then
        printf 'The existing setup uses different addresses. Its account and state were kept.\n' >&2
        exit 1
    fi
fi
read -rs -p 'Yahoo app password (hidden): ' app_password
printf '\n'
app_password=${app_password//[[:space:]]/}
if [[ -z $app_password ]]; then
    printf 'A Yahoo app password is required.\n' >&2
    exit 1
fi

install -d -m 0700 -o root -g root "$directory"
install -d -m 0700 -o "$owner" -g "$owner" "$directory/state"
temporary=$(mktemp "$directory/.account.XXXXXXXX")
trap 'rm -f -- "$temporary"' EXIT
printf '%s\n' "$yahoo" "$proton" "$app_password" > "$temporary"
chown "$owner:$owner" "$temporary"
chmod 0600 "$temporary"
mv -f -- "$temporary" "$directory/account"
unset app_password
printf 'Account file saved. Deploy or recreate the Portainer stack to load it.\n'
