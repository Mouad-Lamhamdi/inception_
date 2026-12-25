PROJECT ?= molamham
COMPOSE = $(shell docker compose version >/dev/null 2>&1 && echo docker compose || echo docker-compose) -p $(PROJECT) --env-file srcs/.env -f srcs/docker-compose.yml
.PHONY: all init build up down logs ps stop restart
all: up
init:
	sh tools/init.sh
build: init
	$(COMPOSE) build
up: init
	$(COMPOSE) up -d --build
	@for attempt in 1 2 3 4 5 6 7 8 9 10; do \
		if $(COMPOSE) exec -T nginx openssl s_client -connect 127.0.0.1:443 -brief </dev/null >/dev/null 2>&1; then \
			echo "NGINX is ready on HTTPS port 443"; exit 0; \
		fi; \
		sleep 1; \
	done; echo "HTTPS startup failed. Check make logs." >&2; exit 1
down logs ps stop restart:
	$(COMPOSE) $@
