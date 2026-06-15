#!/bin/bash
set -e

echo "==> Installing MySQL..."
sudo apt-get update -q
sudo apt-get install -y -q default-mysql-server default-mysql-client
sudo service mysql start

echo "==> Setting up databases..."
sudo mysql -u root -e "
  CREATE DATABASE IF NOT EXISTS zuluru CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE DATABASE IF NOT EXISTS zuluru_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE USER IF NOT EXISTS 'zuluru'@'localhost' IDENTIFIED BY 'zuluru';
  GRANT ALL PRIVILEGES ON zuluru.* TO 'zuluru'@'localhost';
  GRANT ALL PRIVILEGES ON zuluru_test.* TO 'zuluru'@'localhost';
  FLUSH PRIVILEGES;
"

echo "==> Installing Composer dependencies..."
composer install

echo "==> Copying app config..."
if [ ! -f config/app_local.php ]; then
  cp config/app_local.default.php config/app_local.php
fi

echo "==> Running migrations..."
bin/cake migrations migrate || echo "Migrations failed — check DB config"

echo ""
echo "✅ Done! Run: bin/cake server"