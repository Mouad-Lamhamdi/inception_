FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends nginx openssl && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default
COPY site.conf /etc/nginx/conf.d/site.conf
COPY setup.sh /setup.sh
ENTRYPOINT ["sh", "/setup.sh"]
