FROM debian:bookworm

RUN apt update && apt install -y nginx openssl

COPY ./conf/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 443
CMD ["nginx", "-g", "daemon off;"]
