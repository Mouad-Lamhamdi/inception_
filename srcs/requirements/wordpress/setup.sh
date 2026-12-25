#!/bin/sh
set -eu
chown www-data:www-data /var/www/html

wp_cli() {
    runuser -u www-data -- env HOME=/tmp wp "$@"
}

# WP-CLI echoes prompted arguments, including passwords, in its output.
wp_secret() {
    secret=$1
    shift
    if ! wp_cli "$@" < "/run/secrets/$secret" >/dev/null 2>&1; then
        echo "WP-CLI failed during $1 $2. Check the configuration and database." >&2
        exit 1
    fi
}

if [ ! -f wp-includes/version.php ]; then
    wp_cli core download --force
fi
if [ ! -f wp-config.php ]; then
    wp_secret db_password config create --dbname="$DB_NAME" --dbuser="$DB_USER" \
        --dbhost=mariadb --prompt=dbpass
    chmod 600 wp-config.php
fi
if ! wp_cli core is-installed; then
    wp_secret wp_owner core install --url="https://$DOMAIN_NAME" --title="$WP_TITLE" \
        --admin_user="$WP_OWNER" --admin_email="$WP_OWNER_EMAIL" \
        --skip-email --prompt=admin_password
fi
if ! wp_cli user get "$WP_AUTHOR" >/dev/null 2>&1; then
    wp_secret wp_author user create "$WP_AUTHOR" "$WP_AUTHOR_EMAIL" \
        --role=author --prompt=user_pass
fi
exec php-fpm8.2 -F
