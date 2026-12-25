#!/bin/sh
set -eu
umask 077
test -f srcs/.env || cp srcs/.env.example srcs/.env
mkdir -p secrets
for key in db_root db_password wp_owner wp_author; do
    if [ ! -s "secrets/$key" ]; then
        openssl rand -hex 24 > "secrets/$key"
    fi
done
