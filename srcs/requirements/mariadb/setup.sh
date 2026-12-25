#!/bin/sh
set -eu
install -d -o mysql -g mysql /run/mysqld
chown mysql:mysql /var/lib/mysql
if [ ! -d /var/lib/mysql/mysql ]; then
    mariadb-install-db --user=mysql --skip-test-db
fi
if [ ! -e /var/lib/mysql/.configured ]; then
    case "$DB_NAME$DB_USER" in *[!a-zA-Z0-9_]*) exit 1;; esac
    root=$(cat /run/secrets/db_root)
    pass=$(cat /run/secrets/db_password)
    case "$root$pass" in *[!a-f0-9]*) exit 1;; esac
    mariadbd --user=mysql --skip-networking &
    pid=$!
    for i in $(seq 1 60); do
        mariadb-admin ping --silent && break
        sleep 1
    done
    mariadb <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\`;
CREATE OR REPLACE USER '$DB_USER'@'%' IDENTIFIED BY '$pass';
GRANT ALL ON \`$DB_NAME\`.* TO '$DB_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket OR mysql_native_password USING PASSWORD('$root');
SQL
    mariadb-admin shutdown
    wait "$pid"
    touch /var/lib/mysql/.configured
fi
exec mariadbd --user=mysql --bind-address=0.0.0.0
