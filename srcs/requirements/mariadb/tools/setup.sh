#!/bin/bash
# .... : this tells linux to excute the file using bash. without it the system may not know  which interpreter to use to run the script, leading to errors or unexpected behavior.


# This tells bash : "Stop the script if any command fails"
set -e


# the directory /run/mysqld is  used by MariaDB to store the Unix socket file and other runtime files. The script creates this directory if it doesn't exist and sets the ownership to the mysql user and group, ensuring that the MariaDB server can access and write to it.
    # -p : This option tells mkdir to create the directory and any necessary parent directories if they don't already exist. If the directory already exists, it won't raise an error.
    # A Unix is a local communication endpoint that allows processes to communicate with each other on the same machine. MariaDB uses a Unix socket file (usually located in /run/mysqld/) for local connections, which is faster and more secure than using TCP/IP for local communication.
mkdir -p /run/mysqld

# the MariaDB package creates a linux user ad group named mysql. The script changes the ownership of the /run/mysqld directory to this user and group, ensuring that the MariaDB server process (which runs as the mysql user) has the necessary permissions to read from and write to this directory.
# without this, MariaDb may not be able to create the socket file or other runtime files, leading to errors when starting the server.
# /run/mysqld/mysqld.sock 
# /run/mysqld/mysqld.pid
chown mysql:mysql /run/mysqld

# The script checks if the directory /var/lib/mysql/mysql exists. This directory is created by MariaDB when it initializes its data directory. If this directory does not exist, it indicates that MariaDB has not been initialized yet, and the script proceeds to initialize it. 
# /var/lib/mysql/mysql : contains MariaDB system tables sush as user privileges, database metadata, and other essential information required for the proper functioning of the MariaDB server.
if [ ! -d "/var/lib/mysql/mysql" ]; then 
    echo "Initializing MariaDB..."

    # This creates MariaDB's initial data structures. it creates internal databases sush as: 
            # mysql : contains user privileges, database metadata, and other essential information required for the proper functioning of the MariaDB server.
            # performance_schema : provides insight into the performance of the MariaDB server, allowing you to monitor and analyze query execution, resource usage, and other performance-related metrics.
            # sys : provides a set of views and functions that simplify the process of monitoring and managing the MariaDB server. It offers a more user-friendly interface for accessing performance and system-related information.
    # --user=mysql : This makes initialization files owned by the mysql user 
    # --datadir=/var/lib/mysql : This specifies the location where MariaDB will store its data files. By default, MariaDB uses /var/lib/mysql as its data directory, but you can change this to a different location if needed.
    #                           - that path is mounted to persistent mariaDb volume.
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql

    echo "Starting temporary MariaDB server..."


    # After initializing the database, the script starts a temporary MariaDB server in the background. This is necessary to perform further configuration tasks, such as creating databases and users.
    # --skip-networking : This option tells the MariaDB server to not listen for TCP/IP connections. This is a security measure to prevent external access to the temporary server while it's running in the background. The script will only connect to the server using the Unix socket file.
    # & : This symbol tells the shell to run the command in the background, allowing the script to continue executing subsequent commands without waiting for the MariaDB server to finish starting up.
    mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking &
    

    # The script captures the process ID (PID) of the background MariaDB server using the special variable $!. This PID is used later to wait for the server to finish its tasks and shut down gracefully.
    pid="$!"

    echo "Waiting for MariaDB..."


    # The script enters a loop that repeatedly checks if the temporary MariaDB server is ready to accept connections. It uses the mariadb-admin command with the ping option to check the server's status. The --socket option specifies the Unix socket file used for local communication.
    # --silent : This option suppresses the output of the ping command, making it easier to check the server's status without cluttering the script's output. The loop continues until the server responds successfully to the ping command, indicating that it is ready to accept connections.
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent
    do
        sleep 1
    done

    echo "Creating database: $DB_NAME"
    echo "Creating database user: $DB_USER"


# % : This is a wildcard character that allows the user to connect from any host. In this case, it means that the user can connect to the MariaDB server from any IP address or hostname, not just localhost.
# GRANT ALL PRIVILEGES : This gives the application user full permissions only on the WordPress database. ALL PRIVILEGES LIKE : 
            # SELECT : allows the user to read data from tables.
            # INSERT : allows the user to add new rows to tables.
            # UPDATE : allows the user to modify existing rows in tables.
            # ...
# flush privileges : This command tells the MariaDB server to reload the grant tables, applying any changes made to user privileges. This is necessary for the new user and their permissions to take effect immediately.

    mariadb -uroot << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

CREATE DATABASE IF NOT EXISTS ${DB_NAME};

CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';

FLUSH PRIVILEGES;
EOF

        echo "Stopping temporary server..."

        # The script uses the mariadb-admin command to shut down the temporary MariaDB server gracefully. It connects to the server using the root user and the password specified in the DB_ROOT_PASSWORD environment variable. This ensures that the server is stopped properly, allowing it to save any changes made during the initialization process.
        mariadb-admin -uroot -p"${DB_ROOT_PASSWORD}" shutdown

        # The script waits for the temporary MariaDB server process to finish shutting down by using the wait command with the captured PID. This ensures that the script does not proceed until the server has completely stopped, preventing any potential issues with starting the main MariaDB server later.
        wait "$pid"

        echo "Initialization complete."
    else 
        echo "DATABASE ALREADY EXISTS"
fi

echo "Starting MariaDB..."

# This starts the real long-running MariaDB server process in the foreground, Unlike the temporary server this one does not use --skip-networkingL
# therefore, it listen for TCP/IP connectionson: 
    # port 3306 : the default port for MariaDB. This allows external clients to connect to the database server over the network.
    # bind-address: 0.0.0.0
#Why exec is important here? 
    #exec mariadbd --user=mysql --datadir=/var/lib/mysql
# Normally, the script itself is the initial container process.
#Before exec:
#PID 1 = setup.sh
#exec replaces the shell process with MariaDB:
#PID 1 = mariadbd
#It does not create a child process. It replaces the current process.
#This matters because Docker controls the container through PID 1.
#When you run:
#docker stop mariadb
#Docker sends a termination signal to PID 1.
#With exec:
#Docker
#  ↓ SIGTERM
#mariadbd directly
#MariaDB can shut down gracefully.
#Without exec:
#Docker
#  ↓ SIGTERM
#bash script
#  ↓ maybe not forwarded correctly
#mariadbd
#This can cause less reliable shutdown behavior.
#Also, the container remains alive as long as mariadbd is alive.
#When mariadbd exits, the container exits.
exec mariadbd --user=mysql --datadir=/var/lib/mysql

#Why the final MariaDB server is not put in the background
#Correct:
#exec mariadbd ...
#Incorrect:
#mariadbd ... &

#If you put the final process in the background, the script can reach the end and exit.
#Docker then considers the main process finished and stops the container.
#The main service must run in the foreground.
#---------------------------------------------------------------
# -> 1. Docker executes setup.sh
# -> 2. set -e enables failure stopping
# -> 3. /run/mysqld is created
# -> 4. The directory is assigned to mysql:mysql
# -> 5. /var/lib/mysql/mysql is not found
# -> 6. mariadb-install-db initializes the data directory
# -> 7. Temporary mariadbd starts with networking disabled
# -> 8. Script records its process ID
# -> 9. Script waits for the Unix socket to respond
# -> 10. Root password is configured
# -> 11. WordPress database is created
# -> 12. WordPress database user is created
# -> 13. Privileges are granted
# -> 14. Temporary server is shut down
# -> 15. Script waits until it fully exits
# -> 16. Final MariaDB server starts
# -> 17. mariadbd becomes PID 1
# -> 18. MariaDB listens on port 3306 through the Docker network




#You can explain your MariaDB container like this:
#My MariaDB image is built from Debian Bookworm. During the image build, I install mariadb-server, remove the automatically generated data directory, copy my server configuration and startup script, and set the script as the container entry point.
#When the container starts, the script checks whether /var/lib/mysql/mysql exists. If it does not, this is the first startup, so the script initializes the MariaDB system tables with mariadb-install-db. It then starts a temporary MariaDB server with networking disabled, waits for the Unix socket to become ready, creates the WordPress database and user, grants permissions, and shuts the temporary server down.
#Finally, it uses exec to start mariadbd as PID 1 in the foreground. The data directory is mounted to a persistent volume, so later container restarts skip initialization and reuse the existing database. MariaDB listens on 0.0.0.0 so the WordPress container can connect through the private Docker network using the mariadb service name.