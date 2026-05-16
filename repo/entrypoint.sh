#!/bin/bash

# Start MySQL and configure it to listen on 12753
sed -i 's/bind-address\s*=\s*127.0.0.1/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf
echo "port = 12753" >> /etc/mysql/mysql.conf.d/mysqld.cnf

service mysql start

# Wait for MySQL to start
until mysqladmin ping >/dev/null 2>&1; do
  echo "Waiting for MySQL to start..."
  sleep 2
done

# Initialize Database
mysql -e "CREATE DATABASE IF NOT EXISTS user_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql user_management < /app/backend/src/main/resources/sql/init.sql
mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'root'; FLUSH PRIVILEGES;"

# Start Backend
cd /app/backend
java -jar target/user-manager-0.0.1-SNAPSHOT.jar \
    --server.port=22753 \
    --spring.datasource.url=jdbc:mysql://localhost:12753/user_management?useUnicode=true\&characterEncoding=utf8\&serverTimezone=Asia/Shanghai\&allowPublicKeyRetrieval=true\&useSSL=false \
    --spring.datasource.username=root \
    --spring.datasource.password=root &

# Start Nginx
nginx -g "daemon off;"
