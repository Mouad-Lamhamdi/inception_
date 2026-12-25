# Developer guide

Use a fresh Linux VM with Git, Make, OpenSSL, Docker Engine and Docker Compose. The account running Make needs Docker access. Ensure TCP 443 is free.

## School VM

Before creating any containers on a **new dedicated VM**, set Docker's data root in /etc/docker/daemon.json. Merge this key with existing settings if necessary.

```json
{"data-root":"/home/molamham/data"}
```

This affects all Docker workloads. Changing the root on an existing installation can hide existing containers and volumes. Leave the laptop daemon unchanged.

```sh
sudo systemctl restart docker
docker info --format '{{.DockerRootDir}}'
```

Verify the printed path is /home/molamham/data. Map molamham.42.fr to the VM's IP in the browsing machine's /etc/hosts. For a browser inside the VM use 127.0.0.1.

```sh
git clone git@github.com:Mouad-Lamhamdi/inception_.git
cd inception_
make init
# Review srcs/.env before starting
make
make ps
docker volume inspect molamham_database molamham_website --format '{{.Mountpoint}}'
```

The volumes should live below /home/molamham/data/volumes. Both use Docker's default local volume driver. The database stores accounts and posts. The website volume stores files, uploads and wp-config.php. Keep backups of both volumes and their corresponding secrets together.

## Development

Use `make build` to build only, `make logs` for diagnostics, `make restart` to restart services and `make down` to remove containers while keeping data. Run `make` after editing sources. The equivalent Compose invocation for status is `docker compose -p molamham --env-file srcs/.env -f srcs/docker-compose.yml ps`. Use docker-compose on older installations.

For laptop-only access, add `LISTEN_IP=127.0.0.1` to srcs/.env after `make init`. Map molamham.42.fr to 127.0.0.1 in /etc/hosts and run `make`. Check HTTPS using

```sh
curl -kI https://molamham.42.fr/
```

Only use -k for the local self-signed certificate. Git transfers source files only. A new clone generates fresh passwords and a fresh site.
