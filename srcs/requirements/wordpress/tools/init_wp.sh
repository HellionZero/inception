#!/bin/sh

#set the script to exit immediately if any command exits with a non-zero status
set -e

# set the default values for the database and WordPress configuration
DB_NAME="${WP_DATABASE:-wordpress}"
DB_USER="${WP_USER:-user}"
DB_PASSWORD=$(cat /run/secrets/mariadb_user_password)
DB_HOST="${WP_HOST:-mariadb}"
DOMAIN_NAME="${DOMAIN_NAME:-localhost}"
WP_PATH="${DOMAIN_ROOT:-/var/www/html}"

#sensitive data
WP_ADMIN_USER=$(cat /run/secrets/wp_admin_user)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_pass)
WP_EDITOR=$(cat /run/secrets/wp_editor_user)
WP_EDITOR_PASS=$(cat /run/secrets/wp_editor_pass)

echo "Checking for the database connection at ${DB_HOST}..."

# wait for the MariaDB server to be available by attempting to connect to it using the 
# mariadb command-line client.
count=0
until mariadb --protocol=TCP -h mariadb -P 3306 -u"${DB_USER}" -p"${DB_PASSWORD}" -e "SELECT 1"; do
    count=$((count + 1))
    if [ $count -gt 30 ]; then
        echo "Database server at ${DB_HOST} failed to respond."
        exit 1
    fi
    sleep 1
done

echo "Database server at ${DB_HOST} is available."

# instalation of the core WordPress files, creation of the wp-config.php file, 
# and installation of WordPress itself.
if ! wp core is-installed --path="${WP_PATH}" --allow-root > /dev/null 2>&1; then
    echo "WordPress is not installed. Proceeding with installation..."
    
    if [ ! -f "${WP_PATH}/wp-config.php" ]; then
        echo "Downloading wp-core..."
        wp core download \
            --path="${WP_PATH}" \
            --allow-root
        echo "wp-core downloaded."
    fi

    if [ ! -f "${WP_PATH}/wp-config.php" ]; then
        echo "Generating wp-config.php..."
        wp config create \
            --path="${WP_PATH}" \
            --dbname="${DB_NAME}" \
            --dbuser="${DB_USER}" \
            --dbpass="${DB_PASSWORD}" \
            --dbhost="${DB_HOST}" \
            --dbprefix="${DB_TABLE_PREFIX:-wp_}" \
            --allow-root
        echo "wp-config.php generated."
    fi

    # creates the WordPress database tables and sets up the initial 
    # configuration, including the site title, admin user credentials, 
    # and email address.
    echo "Installing WordPress..."
    wp core install \
        --path="${WP_PATH}" \
        --url="${DOMAIN_NAME}" \
        --title="Inception" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_USER}@${DOMAIN_NAME}" \
        --skip-email \
        --allow-root

    # creates a new WordPress user with the specified username, 
    # email address, password, and role.
    echo "Creating editor user..."
    wp user create "${WP_EDITOR}" "${WP_EDITOR}@${DOMAIN_NAME}" \
        --path="${WP_PATH}" \
        --user_pass="${WP_EDITOR_PASS}" \
        --role=author \
        --allow-root

    # php-fpm runs as nobody — hand over ownership
    chown -R nobody:nobody "${WP_PATH}"

    echo "WordPress installation completed."
else
    echo "WordPress is already installed. Skipping installation."
fi

# execute the PHP FastCGI Process Manager (php-fpm) with the specified 
# configuration file and run it in the foreground.
# it uses the flag --nodaemonize to prevent php-fpm from running as a background process,
# which is necessary for running it in a containerized environment.
exec php-fpm84 --nodaemonize -c /etc/php84/php-fpm.conf

