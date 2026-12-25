# Developer guide

## Setup

Start with a dedicated Linux VM, Git, Make, OpenSSL, Docker Engine and Docker Compose. The [VM setup guide](VM_SETUP.md) covers installation, Docker storage and the hosts file. Check that `molamham.42.fr` resolves to the VM and port 443 is free.

From the repository root, run `make init`. The Makefile copies `srcs/.env.example` to `srcs/.env` and generates four passwords in `secrets/`. It preserves existing settings and nonempty passwords. Review the domain, database name and WordPress accounts before the first launch. Keep both the settings and passwords out of Git.

## Build and run

Run `make` to initialize, build and start all three services. Use `make build` to build images only. The Makefile uses `srcs/docker-compose.yml` with the project name `molamham`.

```sh
make ps
make logs
make restart
make down
```

To check the Compose configuration directly, run

```sh
docker compose -p molamham --env-file srcs/.env -f srcs/docker-compose.yml config -q
```

## Storage

MariaDB stores accounts and posts in `molamham_database`. WordPress stores uploads, plugins and configuration in `molamham_website`. NGINX reads the website volume. Both volumes survive `make down`.

```sh
docker volume inspect molamham_database molamham_website --format '{{.Mountpoint}}'
```

On the VM, both paths should be under `/home/molamham/data/volumes/`. Back up both volumes together with their original secrets. Generating new passwords will not update existing database accounts.
