*This project has been created as part of the 42 curriculum by molamham.*

# Inception

## Description

Three Debian Bookworm images host a WordPress blog. NGINX terminates HTTPS and serves static files from a read-only mount of the website volume. PHP-FPM runs WordPress and connects to MariaDB over a private Compose network. Only NGINX publishes a port.

## Instructions

Follow the [VM setup guide](VM_SETUP.md) to install Docker and configure storage and the domain. Run `make` from the repository root and open https://molamham.42.fr. See the [user guide](USER_DOC.md) for sign-in and the [developer guide](DEV_DOC.md) for configuration.

## Project description

The Makefile calls Compose using the definitions under srcs. Each service directory contains its Dockerfile and startup script. The NGINX directory also supplies the virtual host configuration. MariaDB initializes its schema once. WP-CLI installs WordPress and creates the accounts. NGINX generates a self-signed certificate on first start.

| Choice | Reason |
| --- | --- |
| Virtual machines vs Docker | The school VM has its own kernel. Containers share that kernel and isolate each service's processes and files. |
| Secrets vs environment variables | Environment variables hold names and settings. Compose mounts password files only into services that use them. |
| Docker network vs host network | A bridge provides service-name discovery and private ports. Host networking shares the VM network namespace. |
| Docker volumes vs bind mounts | Docker manages named volumes across container replacements. A bind mount directly exposes a chosen host path. The school VM places Docker's data directory under the login's home. |

## Resources

- [Compose reference](https://docs.docker.com/reference/compose-file/)
- [Docker daemon configuration](https://docs.docker.com/engine/daemon/)
- [NGINX FastCGI](https://nginx.org/en/docs/http/ngx_http_fastcgi_module.html)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [MariaDB documentation](https://mariadb.com/docs/)

I used AI to review the subject, draft the Dockerfiles, scripts, Compose configuration, Makefile and documentation, and test the deployment.
