#!/bin/sh
set -eu
if [ ! -s /etc/nginx/site.crt ]; then
    openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
        -subj "/CN=$DOMAIN_NAME" -addext "subjectAltName=DNS:$DOMAIN_NAME" \
        -keyout /etc/nginx/site.key -out /etc/nginx/site.crt
fi
exec nginx -g 'daemon off;'
