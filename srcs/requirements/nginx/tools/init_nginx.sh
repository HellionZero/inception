#!/bin/sh

#set the script to exit immediately if any command exits with a non-zero status
set -e

# set the path for the SSL certificates and the domain name 
# for which the certificates will be generated. 
# The domain name can be set using the DOMAIN_NAME environment variable,
# and if it is not set, it will default to "localhost".
SSL_PATH="/etc/nginx/ssl"
DOMAIN="${DOMAIN_NAME:-localhost}"

#create the SSL directory if it does not exist
mkdir -p "$SSL_PATH"

# if the TLS certificates do not exist, generate them using OpenSSL.
if [ ! -f "$SSL_PATH/nginx.crt" ] || [ ! -f "$SSL_PATH/nginx.key" ]; then
    echo "Generating TLS certificates for $DOMAIN..."
    openssl req -x509 -nodes -days 365 \
        -newkey rsa:2048 \
        -keyout "$SSL_PATH/nginx.key" \
        -out    "$SSL_PATH/nginx.crt" \
        -subj   "/C=BR/ST=SP/O=42SP/CN=$DOMAIN"
    echo "TLS certificates generated successfully."
else
    echo "TLS certificates already exists."
fi

# execute the Nginx server with the specified configuration file and run it 
# in the foreground.
exec nginx -g "daemon off;"


