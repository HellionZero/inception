FROM alpine:3.23

RUN apk update && apk add --no-cache nginx openssl

RUN mkdir -p /etc/nginx/ssl /run/nginx

COPY ./tools/init_nginx.sh /init_nginx.sh
RUN chmod +x /init_nginx.sh

COPY ./conf/nginx.conf /etc/nginx/http.d/default.conf

EXPOSE 443

ENTRYPOINT ["/init_nginx.sh"]