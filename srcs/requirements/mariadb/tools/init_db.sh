#!/bin/sh

#set the script to exit immediately if any command exits with a non-zero status
set -e

# prepare the script variables for the database root password, user password, 
# database name, and user name. you can alter the 
# default values of the database name and user name by setting the MARIADB_DATABASE
# and MARIADB_USER environment variables, respectively.
DB_ROOT_PASSWORD=$(cat /run/secrets/mariadb_root_password)
DB_USER_PASSWORD=$(cat /run/secrets/mariadb_user_password)
DB_NAME="${MARIADB_DATABASE:-wordpress}"
DB_USER="${MARIADB_USER:-user}"

#proceed with the initialization of the MariaDB data directory if it does not exist.
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Preparing MariaDB data directory..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null 2>&1

    echo "MariaDB data directory prepared."
    mariadbd-safe \
        --user=mysql \
        --datadir=/var/lib/mysql \
        --socket=/run/mysqld/mysqld.sock \
        --pid-file=/run/mysqld/mysqld.pid \
        --skip-networking &
    pid="$!"
    #wait for the MariaDB server to start and check if it is running by pinging it 
    #using the mariadb-admin command. 
    #If the server fails to start after 30 attempts, exit the script with an error message.
    count=0
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent> /dev/null 2>&1; do
        count=$((count + 1))
        if [ $count -gt 30 ]; then
            echo "MariaDB server failed to start."
            exit 1
        fi
        sleep 1
    done

#initiate the MariaDB server and create the root user with the specified password,
#create the database and user with the specified names and passwords,
#grant all privileges to the user on the database, and flush the privileges to
#ensure that the changes take effect. Finally, shut down the MariaDB server and wait for
#the process to complete before printing a message 
#indicating that the initialization is complete.
    mariadb --socket=/run/mysqld/mysqld.sock -uroot<<-EOF
    ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
    CREATE DATABASE IF NOT EXISTS  \`${DB_NAME}\`;
    CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_USER_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';
    FLUSH PRIVILEGES;
EOF

    mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot \
        --password="${DB_ROOT_PASSWORD}" shutdown
    wait "$pid"
    echo "MariaDB initialization completed."
else
    echo "MariaDB data directory already exists. Skipping initialization."
fi

#execute the MariaDB server with the specified user.
exec mariadbd --user=mysql