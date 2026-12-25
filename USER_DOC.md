# Using the blog

After [VM setup](DEV_DOC.md), run `make` from the project folder. Allow time for WordPress to download on first startup. NGINX handles HTTPS, WordPress runs the blog and MariaDB stores posts and accounts.

- Visit https://molamham.42.fr/ or https://molamham.42.fr/wp-admin/ for administration. The certificate is self-signed. Verify you are connecting to your own VM before accepting it.
- On the laptop, map molamham.42.fr to 127.0.0.1 locally.
- See srcs/.env for the usernames. The administrator password is in secrets/wp_owner and the author password in secrets/wp_author. Keep secrets private and outside Git.
- Change WordPress passwords through the user's profile and update the corresponding private file. Editing a file alone does not change an existing account. Keep secrets/db_password and secrets/db_root with the database backup.
- Run `make ps` and check that all services are up and both MariaDB and WordPress are healthy. Verify that the homepage loads and you can sign in. Use `make logs` for errors.
- Run `make down` to stop the site. Start again with the original command. Posts and uploads persist.
