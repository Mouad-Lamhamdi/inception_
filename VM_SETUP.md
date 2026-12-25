# Inception on the school VM

Use this guide for a **fresh, dedicated Ubuntu Desktop 24.04 LTS VM** with the login `molamham`. You'll open [the blog](https://molamham.42.fr/) in Firefox inside the VM. Run each command block in order and stop if a command fails.

Already installed everything? Skip to [Daily commands](#daily-commands).

## 1. Create the VM in VirtualBox

Download the [Ubuntu Desktop 24.04 LTS ISO](https://releases.ubuntu.com/24.04/) on the school computer. In VirtualBox, select **New**, choose the ISO and skip unattended installation if you want to set the username yourself.

| Setting | Value |
| --- | --- |
| Name and type | Inception, Ubuntu 64-bit |
| Memory and processors | 4096 MB and 2 CPUs |
| Virtual disk | 30 GB, dynamically allocated |
| Network | NAT |
| Ubuntu username | `molamham` |
| Computer name | `inception` |

Use a school-approved storage location with enough space for the VM. Start it, install Ubuntu on the new virtual disk, then reboot into Ubuntu. Remove the ISO if prompted.

**Run everything below inside the VM.** Open Terminal with Ctrl+Alt+T.

## 2. Install prerequisites

```bash
whoami
echo "$HOME"
```

Confirm the output is `molamham` and `/home/molamham` before continuing.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git make curl openssl ca-certificates
```

## 3. Install Docker Engine and Compose

Add [Docker's official Ubuntu repository](https://docs.docker.com/engine/install/ubuntu/). Paste the whole block, including the final `EOF`.

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

Install Docker and enable it at boot. Membership in the [docker group](https://docs.docker.com/engine/install/linux-postinstall/) grants root-equivalent access inside this VM.

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
```

## 4. Set the storage location before building

Docker will store the project's two named volumes under `/home/molamham/data/volumes`. This [daemon setting](https://docs.docker.com/engine/daemon/) affects the entire VM. Changing it on a machine with existing workloads can make their containers and volumes inaccessible.

Check the VM first.

```bash
sudo docker ps -a
sudo docker volume ls
sudo test ! -e /etc/docker/daemon.json || echo "Existing Docker configuration found"
```

**Continue only if both lists are empty and there is no existing configuration.** Otherwise, use a fresh VM or review the existing setup before changing it. The next block writes a new configuration file.

```bash
sudo systemctl stop docker.service docker.socket
sudo mkdir -p /home/molamham/data /etc/docker
sudo tee /etc/docker/daemon.json > /dev/null <<'EOF'
{
    "data-root": "/home/molamham/data"
}
EOF
cat /etc/docker/daemon.json
sudo dockerd --validate --config-file=/etc/docker/daemon.json
```

Wait for `configuration OK`. Then start Docker and reboot to activate group membership.

```bash
sudo systemctl start docker && sudo reboot
```

## 5. Verify Docker after reboot

Log back in and open a new terminal.

```bash
docker --version
docker compose version
docker info --format '{{.DockerRootDir}}'
docker ps
```

The root directory must be `/home/molamham/data`. Verify that `docker ps` works without sudo. If either check fails, resolve it before building.

## 6. Configure the local domain

Check for a previous entry.

```bash
grep -wF 'molamham.42.fr' /etc/hosts || echo "No existing entry"
```

If there is no entry, add it once. If an existing entry points elsewhere, edit it with `sudoedit /etc/hosts` instead.

```bash
echo "127.0.0.1 molamham.42.fr" | sudo tee -a /etc/hosts
```

```bash
getent hosts molamham.42.fr
```

Expect `127.0.0.1 molamham.42.fr`. This mapping applies to the browser inside the VM.

## 7. Clone the repository

```bash
cd ~
git clone https://github.com/Mouad-Lamhamdi/inception_.git inception
cd ~/inception
ls -la
git log -1 --oneline
```

If GitHub requests authentication for a private repository, use your GitHub username and a personal access token at the password prompt. Keep the token out of the URL. If GitHub SSH access is already configured, the alternative clone command is `git clone git@github.com:Mouad-Lamhamdi/inception_.git inception`.

Check for `Makefile`, `srcs/`, `tools/` and the Markdown guides. The initial implementation was commit `2884f85`. This guide is in a later commit, so stay on the current `main` branch.

## 8. Generate local settings and passwords

```bash
cd ~/inception
make init
cat srcs/.env
ls -la secrets/
git check-ignore srcs/.env secrets/*
git status --short
```

Compare the settings with [the environment template](srcs/.env.example). The domain should be `molamham.42.fr`, the administrator `molamham` and the author `writer`.

Expect four files in `secrets/` named `db_password`, `db_root`, `wp_author` and `wp_owner`. Git should ignore all four and `srcs/.env`. The last command should print nothing.

Keep these files private and back them up with the volumes. A new clone generates new passwords. Regenerating files does not change passwords already stored in the database.

## 9. Build and launch

```bash
docker compose -p molamham --env-file srcs/.env -f srcs/docker-compose.yml config -q
make
```

Allow several minutes for downloads and installation. The Makefile builds all three images, starts the services and checks HTTPS. Wait for `NGINX is ready on HTTPS port 443`.

## 10. Verify the deployment

```bash
make ps
docker image ls
docker network ls
docker volume ls
```

| Check | Expected result |
| --- | --- |
| Services | MariaDB and WordPress healthy, NGINX running, only port 443 published |
| Images | `mariadb:molamham`, `wordpress:molamham`, `nginx:molamham` |
| Network | `molamham_inception` |
| Volumes | `molamham_database` and `molamham_website` |

Inspect where Docker actually stores the data.

```bash
docker volume inspect molamham_database molamham_website --format '{{.Mountpoint}}'
```

Expected paths

```text
/home/molamham/data/volumes/molamham_database/_data
/home/molamham/data/volumes/molamham_website/_data
```

Check HTTPS. The `-k` option skips certificate verification for this local self-signed site.

```bash
curl -kI https://molamham.42.fr
```

Expect HTTP 200. The next request **should fail** because the project does not publish port 80.

```bash
curl -I --max-time 5 http://molamham.42.fr
```

If startup fails, run `make ps` and `make logs`. For a port conflict, run `sudo ss -ltnp 'sport = :443'` to identify the listener.

## 11. Sign in to WordPress

Open [the homepage](https://molamham.42.fr/) and [the dashboard](https://molamham.42.fr/wp-admin/) in Firefox inside the VM. Confirm the hostname belongs to your VM before accepting the self-signed certificate warning under **Advanced**.

Run only the command for the account you need, in a private terminal.

| Role | Username | Show password |
| --- | --- | --- |
| Administrator | `molamham` | `cat secrets/wp_owner` |
| Author | `writer` | `cat secrets/wp_author` |

Sign in with each account separately. As the administrator, publish a test post containing an uploaded image.

## 12. Test persistence and automatic startup

Recreate the containers while keeping both named volumes.

```bash
cd ~/inception
make down
make
make ps
```

Refresh the post and verify the text and image are still present. Leave the services running for the reboot test.

```bash
sudo reboot
```

After logging back in, check the services **before running make again**.

```bash
cd ~/inception
make ps
curl -kI https://molamham.42.fr
```

Allow a moment for startup. Verify both services with health checks are healthy, NGINX is running, and the post and image still load. Optionally shut down the VM and create a VirtualBox snapshot named `Inception-ready`.

## Daily commands

Run these from `~/inception`.

| Command | Purpose |
| --- | --- |
| `make` | Build and start the stack |
| `make init` | Create missing local settings and secret files |
| `make build` | Build images only |
| `make ps` | Check service status |
| `make logs` | Read service logs |
| `make stop` | Stop the containers without removing them |
| `make restart` | Restart existing containers |
| `make down` | Remove containers and network while retaining named volumes |
| `docker volume ls` | List Docker volumes |
| `docker network ls` | List Docker networks |

See the [user guide](USER_DOC.md) and [developer guide](DEV_DOC.md) for account management and project maintenance.
