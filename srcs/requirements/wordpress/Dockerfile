FROM debian:bookworm

RUN apt update && apt install -y php8.2 php8.2-fpm php8.2-mysql curl unzip netcat-openbsd

COPY tools/wp-setup.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/wp-setup.sh
RUN sed -i 's|listen = /run/php/php8.2-fpm.sock|listen = 0.0.0.0:9000|' /etc/php/8.2/fpm/pool.d/www.conf

EXPOSE 9000
CMD ["bash", "/usr/local/bin/wp-setup.sh"]
