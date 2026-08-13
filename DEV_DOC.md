_This project has been created as part
of the 42 curriculum by **lsarraci.**_

# INCEPTION - DEVELOPER GUIDE

## This document is intended to provide a guide for developers who want to use the Inception project. It includes instructions for setting up the environment, using the application, and troubleshooting common issues.

### table of contents:

- [Preparing the virtual machine](#preparing-the-virtual-machine)
- [Installing Docker and Docker Compose](#installing-docker-and-docker-compose)
- [Organizing the project files](#organizing-the-project-files)
- [Setting up the database](#setting-up-the-database)
- [Setting up the WordPress CMS](#setting-up-the-wordpress-cms)
- [Setting up the NGINX web server](#setting-up-the-nginx-web-server)

### Preparing the virtual machine

To prepare the virtual machine, you will need to follow these steps:
- Download and install a virtualization software such as VirtualBox or VMware on your computer.
- For this project, we will using VirtualBox. You can download it from the official website: https://www.virtualbox.org/wiki/Downloads
- The next step is to download the virtual machine image. This project use the last stable release of Debian 13(trixie). You can download it from the official website: https://www.debian.org/distrib/netinst
- Create a new virtual machine in VirtualBox and configure it with the following settings:
  - Name: Inception
  - Type: Linux
  - Version: Debian (64-bit)
  - Memory size: 2048 MB
  - Hard disk: Create a virtual hard disk now (VDI, dynamically allocated, 20 GB)
- Once the virtual machine is created, start it and follow the installation process for Debian 13. you can use the default settings for most of the installation steps, but make sure to set a strong password for the root user and create a new user account for yourself.
- You can utilize GNOME or XFCE as a desktop environment, but for this project, we will be using GNOME. You can select it during the installation process or install it later using the command line.
- with the operating system up and running, the next step is to install the sudo package. This package allows you to run commands with administrative privileges, which is necessary for installing and configuring software on the system. To install sudo, open a terminal and run the following command:

```
	apt-get update && apt-get install sudo
```

and you need to log in as the root user to add the user to the sudo group by running the following commands:
```
	su -
	usermod -aG sudo your_username
```
- optionally, you can also install the `vim` text editor, which is a powerful and widely used text editor in the Linux environment. To install `vim`, run the following command:
```
	apt-get install vim
```
- the next step is to install the `curl` command-line tool, which is used to transfer data from or to a server. To install `curl`, run the following command:

```
	apt-get install curl
```
this command will install the `curl` package and its dependencies on the system. Once the installation is complete, you can verify that `curl` is installed by running the following command:
```
	curl --version
```
once you have verified that `curl` is installed, you can use it to download files from the internet or test API endpoints. For example, you can use the following command to download a file from a URL. This will be useful to download the Docker installation script in the next step.

you also need to download Make, to use the Make tools. it will help to run the makefile commands.

``` shell
	sudo apt install make
``` 

## Installing Docker and Docker Compose

To install Docker and Docker Compose, you will need to follow these steps:
- First, you need to update the package index and install the required packages for Docker. You can do this by running the following command:
```
	apt-get update && apt-get install apt-transport-https ca-certificates curl gnupg2 software-properties-common
```
- Next, you need to add the Docker GPG key and repository. You can do this by running the following commands:
```
	# Add Docker's official GPG key:

	sudo apt update
	sudo apt install ca-certificates curl
	sudo install -m 0755 -d /etc/apt/keyrings
	sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
	sudo chmod a+r /etc/apt/keyrings/docker.asc

	# Add the repository to Apt sources:

	sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
	Types: deb
	URIs: https://download.docker.com/linux/debian
	Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
	Components: stable
	Architectures: $(dpkg --print-architecture)
	Signed-By: /etc/apt/keyrings/docker.asc
	EOF

	sudo apt update
```
this will allow the debian package manager to download and install Docker from the official Docker repository.
- After adding the Docker repository, you need to update the package index again and install Docker. You can do this by running the following command:
```
	sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```
- Once Docker is installed, you can verify that it is working by running the following command:
```
	docker --version
```
- Once Docker Compose is installed, you can verify that it is working by running the following command:
```
	docker compose version
```
if everything is working correctly, you should see the version numbers for both Docker and Docker Compose displayed in the terminal. now, for the final step, you need to add your user to the Docker group. This will allow you to run Docker commands without using `sudo`. You can do this by running the following command:
```
	usermod -aG docker your_username
```
with all of this, the next step is to use a simple script to check if Docker and Docker Compose are installed correctly. You can create a new file called `docker_test.sh` and add the following code to it:
```
	#!/bin/bash
	docker run hello-world
	docker compose version
```
then, make the script executable by running the following command:

```bash
	chmod +x docker_test.sh
```
finally, run the script by executing the following command:

```bash
	./docker_test.sh
```
if everything is working correctly, you should see a message from Docker indicating that the installation was successful. This means that Docker and Docker Compose are installed and working correctly on your system, and you are ready to start using them for your Inception project.

## Organizing the project files

This is the trickiest part, as it requires you to create a specific directory structure for the project files. You will need to create a new directory called `inception` in your home directory, and then create the following subdirectories inside it:

```
	inception/
	├── secrets/
	├── srcs/
	|	  ├──── requirements
	|	  |			├──	nginx/
	|	  |			├──	wordpress/
	|	  |			├──	mariadb/
	|	  |			└──	other_services/
	|	  ├── docker-compose.yml
	|	  └──.env
	└──	Makefile
```

## setting up the database

As the backbone of the project, MariaDB must be installed first. It is a popular open-source relational database management system that is used to store and manage data for web applications. In this project, MariaDB will be used to store the data for the WordPress CMS and other services that may be added in the future. By installing MariaDB first, you can ensure that the database is set up and ready to use before installing the other services that depend on it.

to properly set up the environment, we need to add a `.env` file in the `srcs/` directory, which will contain the necessary environment variables for the project. The `.env` file will be used to define the non-sensitive data that is required for the project to run, such as the domain name, database name, and other configuration settings. The `.env` file will be used by the Docker Compose file to configure the services.

```env
	# .env file for Inception project

	DOMAIN_NAME=lsarraci.42.fr
	DOMAIN_PORT=5050
	DOMAIN_ROOT=/var/www/html
	DATA_PATH=/home/$USER/data 
	#you can also set /home/$USER/<project_folder>/data, where <project_folder> is the name of the folder where you cloned the project. This will allow you to easily change the path if necessary, without having to modify the docker-compose.yml file.

	#make sure to fill the blanks in the variables below with the appropriate values for your project. These variables will be used to configure the MariaDB database and the WordPress CMS. this is an alternate way to manage sensitive data, but it is not recommended to store sensitive information in the `.env` file, as it can be easily accessed by other users or services. Instead, we will use the `secrets/` directory to store the sensitive information, and mount it into the containers as read-only files.
	
	MARIADB_DATABASE=
	MARIADB_USER=

	WP_DATABASE=
	WP_USER=
	WP_HOST=
	WP_TABLE_PREFIX=
	WP_DEBUG=false
```

In this project, we will set up MariaDB using Docker Compose and custom configuration files. The configuration files will be stored in the `srcs/requirements/mariadb/` directory, and will include a `Dockerfile`, a `mariadb.cnf` file for custom configuration, and an `init_db.sh_` file for initializing the database with the necessary tables and data, utilizing the secrets stored in the `secrets/` directory. The `docker-compose.yml` file will define the MariaDB service and its dependencies, and will be used to start and stop the service as needed.

we need to set up the dockerfile first, as we cannot rely on the official MariaDB image to have the necessary configuration for our project. The Dockerfile will be used to build a custom image for the MariaDB service, which will include the necessary configuration files and scripts for initializing the database.

The Dockerfile will be stored in the `srcs/requirements/mariadb/` directory, and will be based on the alpine Linux image, which is a lightweight and secure Linux distribution that is ideal for running Docker containers. The Dockerfile will include the necessary commands to copy the configuration files and scripts into the container, set the appropriate permissions, and start the MariaDB service.

```Dockerfile
	#current stable version of alpine
	FROM alpine:3.23

	# install mariadb and mariadb-client, with the option --no-cache to avoid caching the package index and reduce the size of the image.
	RUN apk update && apk add --no-cache mariadb mariadb-client

	#create the directories for the MariaDB data and runtime files, and set the appropriate ownership and permissions for the mysql user and group.
	RUN mkdir -p /run/mysqld /var/log/mysql 
	RUN chown -R mysql:mysql /run/mysqld /var/log/mysql

	#copy the custom configuration file for MariaDB into the container.
	COPY conf/mariadb.cnf /etc/my.cnf.d/mariadb-server.cnf
	
	#copy the script for initializing the database into the container, and set the appropriate ownership and permissions for the mysql user and group.
	COPY tools/init_db.sh /init_db.sh
	RUN chmod +x /init_db.sh

	#expose the default port for MariaDB, which is 3306, to allow incoming connections from other services and applications.
	EXPOSE 3306

	#set the entrypoint for the container to the init_db.sh script to initialize the database when the container is started.
	ENTRYPOINT ["/init_db.sh"]
```

the `mariadb.cnf` file will be used to configure the MariaDB service, and will include settings for the database server, such as the port number, data directory, and other options. The mariadb.cnf file will be stored in the `srcs/requirements/mariadb/conf/` directory, and will be copied into the container during the build process.

the `init_db.sh` file will be used to initialize the database with the necessary tables and data, utilizing the secrets stored in the `secrets/` directory. This script will be executed on the start of the container and will create the necessary data to run the service accordingly. The init_db.sh file will be stored in the `srcs/requirements/mariadb/tools/` directory, and will be copied into the container during the build process. The `init_db.sh` is documented and commented to explain the purpose of each command and how it works. This will help other developers understand the script and make modifications if necessary.

With the Dockerfile, mariadb.cnf, and init_db.sh files in place, we can now define the MariaDB service in the `docker-compose.yml` file. The docker-compose.yml file will be stored in the `srcs/` directory, and will include the necessary configuration for the MariaDB service, such as the image name, container name, environment variables, ports, volumes, and health check.

```yaml
	#we need to define the network to be used by the services, in this case we will use a bridge network called "inception". This will allow the containers to communicate with each other and with the host system.
	networks:
	inception:
		driver: bridge

	#we also need to define the volumes to be used by the services, in this case we will use two named volumes called "mariadb_data" and "wp_data". This will allow the containers to persist data even if they are stopped or removed. both volumes will be binded to the host machine, using the `device` option to specify the path to the data directory on the host machine. This will allow us to access the data from the host machine and make backups if necessary. the variable `${DATA_PATH}` will be defined in the `.env` file, which will be used to specify the path to the data directory on the host machine. This will allow us to easily change the path if necessary, without having to modify the docker-compose.yml file, and for the record, is stored in /home/username/inception/data or home/user/data, where username is the name of the user that is running the virtual machine.
	volumes:
		wordpress_data:
			driver: local
			driver_opts:
			type: none
			o: bind
			device: ${DATA_PATH}/wordpress

		mariadb_data:
			driver: local
			driver_opts:
			type: none
			o: bind
			device: ${DATA_PATH}/mariadb


	#secrets are important resources to store sensitive information as passwords and API keys. The secrets are stored in the `secrets/` directory, and will be mounted into the containers as read-only files. This will allow the containers to access the secrets without exposing them to other services or users.
	secrets:
		mariadb_root_password:
        file: ../secrets/mariadb_root_password.txt
		mariadb_user_password:
			file: ../secrets/mariadb_user_password.txt
		wp_admin_user:
			file: ../secrets/wp_admin_user.txt
		wp_admin_pass:
			file: ../secrets/wp_admin_pass.txt
		wp_editor_user:
			file: ../secrets/wp_editor_user.txt
		wp_editor_pass:
			file: ../secrets/wp_editor_pass.txt

	services:
		mariadb:
        build: 
          context: ./requirements/mariadb
          dockerfile: Dockerfile
        container_name: mariadb
        restart: unless-stopped
        volumes:
            - mariadb_data:/var/lib/mysql
        networks:
            - inception
        env_file:
            - ./.env
        secrets:
            - mariadb_root_password
            - mariadb_user_password
		#we need to set a healthcheck for the MariaDB service to ensure that it will run accordingly. The healthcheck will use the `mariadb-admin` command to ping the database server and check if it is responding. The healthcheck will be configured to run every 10 seconds, with a timeout of 5 seconds, and will retry up to 3 times before marking the service as unhealthy. The start_period option will be set to 15 seconds, which will allow the service to start up before the healthcheck is performed.
        healthcheck:
            test: ["CMD-SHELL", "mariadb-admin ping -h localhost -u root -p$$(cat /run/secrets/mariadb_root_password)"]
            interval: 10s
            timeout: 5s
            retries: 3
            start_period: 15s

```

with all those steps, the MariaDB service should be set up and ready to use. You can start the service by running the following command in the `srcs/` directory:

```bash
	docker compose up -d mariadb
```

It can take a few seconds for the service to start up and become healthy. You can check the status of the service by running the following command:

```bash
	docker compose ps
```
or 
```bash
	make status
```

## setting up the WordPress CMS

Once the database is up and running, we can proceed to set up the WordPress CMS. As the same as the MariaDB service, we will set up WordPress using Docker Compose and custom configuration files. Inside the `srcs/requirements/wordpress/` directory, we will create a `Dockerfile` with the following instructions:

```Dockerfile
	FROM alpine:3.23

	#we need to install all the necessary packages for running WordPress, including PHP and its extensions, the MariaDB client, and wget for downloading files. We will use the `apk` package manager to install these packages, with the option `--no-cache` to avoid caching the package index and reduce the size of the image.
	RUN apk add --no-cache \
		php84 \
		php84-fpm \
		php84-mysqli \
		php84-pdo \
		php84-pdo_mysql \
		php84-gd \
		php84-curl \
		php84-mbstring \
		php84-xml \
		php84-zip \
		php84-opcache \
		php84-session \
		php84-intl \
		php84-fileinfo \
		php84-phar \
		wget \
		mariadb-client

	#here we use the ADD feature of the Dockerfile to download the latest version of the WP-CLI tool from the official website and add it to the `/usr/local/bin/` directory in the container. The WP-CLI tool is a command-line interface for managing WordPress installations, and will be used to install and configure WordPress in the container.
	ADD https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar /usr/local/bin/wp
	RUN chmod +x /usr/local/bin/wp

	#we need to set the memory limit for PHP to 256M, which will allow WordPress to run smoothly and handle larger requests. We will create a new configuration file called `memory.ini` in the `/etc/php84/conf.d/` directory, and add the `memory_limit` directive to it. This will override the default memory limit for PHP and set it to 256M.
	RUN echo "memory_limit = 256M" > /etc/php84/conf.d/memory.ini

	#we need to create the directory for the WordPress files.
	RUN mkdir -p /var/www/html

	#we need to copy the custom configuration file for PHP-FPM into the container, which will be used to configure the PHP-FPM service for WordPress. The `www.conf` file will be stored in the `srcs/requirements/wordpress/conf/` directory, and will be copied into the container during the build process.
	COPY conf/www.conf /etc/php84/php-fpm.d/www.conf
	COPY tools/init_wp.sh /init_wp.sh
	RUN chmod +x /init_wp.sh

	#we need to expose the port 9000, which is the default port for PHP-FPM. This will allow incoming requests from the NGINX web server to be forwarded to the PHP-FPM service for processing.
	EXPOSE 9000

	#to finish the setup, we need to set up the entrypoint for the container to the `init_wp.sh` script, which will be used to initialize the WordPress installation and configure it with the necessary settings. The `init_wp.sh` script will be stored in the `srcs/requirements/wordpress/tools/` directory, and will be copied into the container during the build process.
	ENTRYPOINT ["/init_wp.sh"]
```

The `www.conf` file will be used to configure the PHP-FPM service for WordPress, and will include settings for the user and group, the listen address and port, and other options. The `www.conf` file will be stored in the `srcs/requirements/wordpress/conf/` directory, and will be copied into the container during the build process.

```conf
	[www]
	user = nobody
	group = nobody

	listen = 0.0.0.0:9000
	pm = dynamic
	pm.max_children = 5
	pm.start_servers = 2
	pm.min_spare_servers = 1
	pm.max_spare_servers = 3

	clear_env = no
```

To run the WordPress service, we will create a new script called `init_wp.sh` in the `srcs/requirements/wordpress/tools/` directory. This script will be used to initialize the WordPress installation and configure it with the necessary settings, utilizing the secrets stored in the `secrets/` directory. The `init_wp.sh` script is documented and commented to explain the purpose of each command and how it works. This will help other developers understand the script and make modifications if necessary.

And finally we need to set up the service in the `docker-compose.yml` file, which will define the WordPress service and its dependencies, such as the MariaDB service and the NGINX web server. The WordPress service will be configured to use the custom image built from the Dockerfile, and will be connected to the `inception` network and the `wp_data` volume for persisting data.

```yaml

	wordpress:
        build: 
          context: ./requirements/wordpress
          dockerfile: Dockerfile
        container_name: wordpress
        restart: unless-stopped
        volumes:
            - wordpress_data:/var/www/html
        networks:
            - inception
        env_file:
            - ./.env
        secrets:
            - mariadb_root_password
            - mariadb_user_password
            - wp_admin_user
            - wp_admin_pass
            - wp_editor_user
            - wp_editor_pass
        depends_on:
            mariadb:
                condition: service_healthy
        healthcheck:
            test: ["CMD-SHELL",
                   "php-fpm84 -t >/dev/null 2>&1 || exit 1"]
            interval: 10s
            timeout: 5s
            retries: 3
            start_period: 15s

```
once the WordPress service is set up, we can start it by running the following command in the `srcs/` directory:

```bash
	docker compose up -d wordpress
```

## setting up the NGINX web server

this is the most critical part of the project, as we need to make sure the NGINX web server is the only way to access the entire project, with all the security configurations to access the services with the correct credentials. The NGINX web server will be set up using Docker Compose and custom configuration files, similar to the MariaDB and WordPress services. The configuration files will be stored in the `srcs/requirements/nginx/` directory, and will include a `Dockerfile`, a `nginx.conf` file for custom configuration.

```Dockerfile
	FROM alpine:3.23

	#download nginx and openssl packages
	RUN apk update && apk add --no-cache nginx openssl

	#make two directories, one for the SSL certificates and another for the NGINX runtime files. The `/etc/nginx/ssl` directory will be used to store the SSL certificates for the domain name, which will be generated using OpenSSL. The `/run/nginx` directory will be used to store the NGINX runtime files, such as the PID file and the lock file.
	RUN mkdir -p /etc/nginx/ssl /run/nginx

	#copy the script for the initialization for the SSL autentication and the NGINX configuration into the container, and set the appropriate ownership and permissions for the script.
	COPY ./tools/init_nginx.sh /init_nginx.sh
	RUN chmod +x /init_nginx.sh

	#copy the custom configuration file for NGINX into the container inside the path `/etc/nginx/http.d/default.conf`, which will be used to configure the NGINX web server for the project, which is the pathway where NGINX looks inside the alpine image for the configuration files.
	COPY ./conf/nginx.conf /etc/nginx/http.d/default.conf

	#expose the default ports for https (443). This will allow incoming requests from the internet to be forwarded to the NGINX web server for processing.
	EXPOSE 443

	#set up the script for initialization of the certificates and the NGINX configuration as the entrypoint for the container. This will ensure that the script is executed when the container is started, and will generate the SSL certificates and configure NGINX accordingly.
	ENTRYPOINT ["/init_nginx.sh"]
```

The next part is set up the script to initialize the SSL certificates and configure NGINX accordingly. The `init_nginx.sh` script will be stored in the `srcs/requirements/nginx/tools/` directory, and will be copied into the container during the build process. The `init_nginx.sh` script is commented to explain the purpose of each command and how it works. This will help other developers understand the script and make modifications if necessary.

And finally, the custom `nginx.conf`, which will be used to configure the NGINX web server for the project. The `nginx.conf` file will be stored in the `srcs/requirements/nginx/conf/` directory, and will be copied into the container during the build process. The `nginx.conf` is also documented to help other developers understand the configuration and make modifications. The configuration will include settings for the server name, SSL certificates, and proxying requests to the WordPress service.

Once the NGINX files are set up, we can define the NGINX service in the `docker-compose.yml` file. The NGINX service will be configured to use the custom image built from the Dockerfile, and will be connected to the `inception` network and the `wordpress_data` volume for persisting data.

```yaml
	 nginx:
        build:
            context: ./requirements/nginx
            dockerfile: Dockerfile
        container_name: nginx
        restart: unless-stopped
        ports:
            - 443:443
        env_file:
            - ./.env
        volumes:
            - wordpress_data:/var/www/html
        networks:
            - inception
        depends_on:
            wordpress:
                condition: service_healthy
```

If everything is set up correctly, we can start the NGINX service by running the following command in the `srcs/` directory:

```bash
	docker compose up -d nginx
```

to run the entire project, you can run the following command in the `srcs/` directory:

```bash
	docker compose up -d
```
or 
```bash
	make up
```

and to view all the services running at once, you can run the following command:

```bash
	docker compose ps
```
or
```bash
	make status
```

If you find on the localhost the error "Warning: Potential Security Risk Ahead", it is because the SSL certificate is self-signed, and the browser does not trust it. You can ignore this warning and proceed to the website by clicking on "Advanced" and then "Proceed to lsarraci.42.fr (unsafe)". This will allow you to access the website and test the functionality of the project.



