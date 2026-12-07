#!/usr/bin/env bash
set -euo pipefail
shopt -s nocasematch
umask 077

directory=/mnt/cache/appdata/yahoo-proton-forwarder
owner=65532
address_pattern='^[A-Za-z0-9._+-]+@(gmail|googlemail)\.com$'

if [[ $(id -u) != 0 || ! -f $directory/account || ! -d $directory/state ]]; then
    printf 'Run this as root on Unraid after the Yahoo account has been set up.\n' >&2
    exit 1
fi

read -r -p 'Gmail sign-in address: ' gmail
if [[ ! $gmail =~ $address_pattern ]]; then
    printf 'Enter the full personal Gmail address you sign in with.\n' >&2
    exit 1
fi
read -rs -p 'Gmail app password (hidden): ' app_password
printf '\n'
app_password=${app_password//[[:space:]]/}
if [[ ! $app_password =~ ^[A-Za-z0-9]{16}$ ]]; then
    printf 'Enter the 16-character app password from your Google Account.\n' >&2
    exit 1
fi

read -r -p 'Yahoo Inbox UID to retry through Gmail (Return to skip): ' replay_uid
if [[ -n $replay_uid && ( ! $replay_uid =~ ^[1-9][0-9]{0,9}$ || ! -f $directory/state/cursor.json ) ]]; then
    printf 'A previous Yahoo inbox position and a positive numeric UID are required for a replay.\n' >&2
    exit 1
fi
if [[ -n $replay_uid ]] && (( replay_uid > 4294967295 )); then
    printf 'Enter a valid Yahoo Inbox UID.\n' >&2
    exit 1
fi

temporary=$(mktemp "$directory/state/.gmail-account.XXXXXXXX")
trap 'rm -f -- "$temporary"' EXIT
printf '%s\n' "$gmail" "$app_password" "$replay_uid" > "$temporary"
chown "$owner:$owner" "$temporary"
chmod 0600 "$temporary"
mv -f -- "$temporary" "$directory/state/gmail-account"
unset app_password
printf 'Gmail settings saved. Pull and redeploy the Portainer stack to load them.\n'
