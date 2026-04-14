#!/bin/sh

set -e

if [ ! -d "/var/lib/mysql/mysql" ]; then
	mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null
fi

mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=127.0.0.1 --skip-networking=0 --port=3306 &
pid="$!"

for i in $(seq 1 30); do
	if mysqladmin ping --silent; then
		break
	fi
	sleep 1
done

if ! mysqladmin ping --silent; then
	kill -s TERM "$pid" 2>/dev/null || true
	exit 1
fi

if ! mysql -e "USE ${MARIADB_NAME};" 2>/dev/null; then
	mysql -e "CREATE DATABASE IF NOT EXISTS \`${MARIADB_NAME}\`;"
	mysql -e "CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';"
	mysql -e "GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE}\`.* TO '${MARIADB_USER}'@'%';"
	mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';"
	mysql -e "FLUSH PRIVILEGES;"
fi

kill -s TERM "$pid"
wait "$pid" 2>/dev/null || true

exec mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0 --port=3306 --skip-networking=0
