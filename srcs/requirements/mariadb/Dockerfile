# This tells Docker:
# Start this image from the Debian Bookworm base image.
# The base image contains a minimal Debian filesystem, including directories such as: /etc /usr /var /bin
FROM debian:bookworm


# When debian installs packages, somae packages may ask interactive questions. like "Do you want to continue? [Y/n]". This environment variable tells debian to assume the answer is "yes" and not ask any questions.
# A Docker build cannot conveniently answer interactive prompts.
# This environment variable tells Debian package tools:
# Do not ask interactive questions. Use default choices
#  !!! : Without it, a Docker build could freeze while waiting for user input.
ENV DEBIAN_FRONTEND=noninteractive



#  apt-get update: Update the list of available packages and their versions, but it does not install or upgrade any packages.
#  apt-get : it updates APT's knowledge of available packages and their versions, but it does not install or upgrade any packages.
#  apt-get install -y mariadb-server: Install the MariaDB server package and its dependencies: 
    # This installs:
        # the MariaDB server
        # the MariaDB client
        # supporting libraries
        # default configuration files
        # MariaDB system utilities
        # Important programs installed include:
            # mariadbd
            # mariadb
            # mariadb-admin
            # mariadb-install-db

        # mariadbd : The MariaDB server daemon. It is the main program that runs the MariaDB database server. It listens for incoming connections, processes SQL queries, manages data storage, and handles various database operations.
        # mariadb : The MariaDB command-line client. It allows users to connect to
        # mariadb-admin : A command-line utility for performing administrative tasks on a MariaDB server, such as managing users, checking server status, and performing backups.
        # mariadb-install-db : A script that initializes the MariaDB data directory and creates the necessary system tables. It is typically run during the initial setup of a MariaDB server to prepare

    # apt-get clean : this removes downloaded package files from APT's cache, freeing up disk space. It is often used after installing packages to reduce the size of the Docker image.
            #  one Mariadb is installed, those package archives are no longer needed, removing them reduces image size. : /var/cache/apt/archives
    # rm -rf /var/lib/apt/lists/* : This command removes the package list files that were downloaded during the apt-get update command. These files are no longer needed after the installation of packages, and removing them helps reduce the size of the Docker image.
RUN  apt-get update && apt-get install -y mariadb-server && \
    rm -rf /var/lib/mysql/* && \
    apt-get clean && rm -rf /var/lib/apt/lists/*


# This copies the custom MariaDB server configuration file (50-server.cnf) from the local conf directory to the appropriate location in the container's filesystem (/etc/mysql/mariadb.conf.d/). This allows you to customize the MariaDB server settings according to your requirements.
            #  src on the host : conf/50-server.cnf 
            #  dest in the container : /etc/mysql/mariadb.conf.d/50-server.cnf
            #  ! MariaDB automatically reads configuration files from the /etc/mysql/mariadb.conf.d/ directory, so placing the custom configuration file there ensures that it will be applied when the MariaDB server starts.
COPY conf/conf.cnf  /etc/mysql/mariadb.conf.d/50-server.cnf


#  This copies the setup.sh script from the local tools directory to the /usr/local/bin/ directory in the container. The setup.sh script is likely a custom script that performs additional setup or configuration tasks for the MariaDB server.
            #  /usr/local/bin/ is a common location for user-installed executables in Unix-like systems. By placing the setup.sh script in this directory, it can be easily executed from anywhere in the container's filesystem.
COPY tools/setup.sh /usr/local/bin/setup.sh

RUN chmod +x /usr/local/bin/setup.sh


#  The ENTRYPOINT instruction specifies the command that will be executed when a container is started from this image. In this case, it sets the entry point to the setup.sh script located at /usr/local/bin/setup.sh. This means that when a container is launched from this image, the setup.sh script will be executed automatically.
#  the flow become : 
#    docker starts container
#               ↓
#    /usr/local/bin/setup.sh executes
#               ↓
#    script initializes MariaDB if necessary
#              ↓
#    script starts mariadbd
ENTRYPOINT ["/usr/local/bin/setup.sh"]