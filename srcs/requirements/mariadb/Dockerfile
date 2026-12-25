FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends mariadb-server mariadb-client && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*
COPY setup.sh /setup.sh
ENTRYPOINT ["sh", "/setup.sh"]
