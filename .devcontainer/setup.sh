#!/bin/bash
set -e

echo "==> Installing Composer dependencies..."
composer install

echo "==> Setting up MySQL database..."
mysql -u root -e "
  CREATE DATABASE IF NOT EXISTS zuluru CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE DATABASE IF NOT EXISTS zuluru_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE USER IF NOT EXISTS 'zuluru'@'localhost' IDENTIFIED BY 'zuluru';
  GRANT ALL PRIVILEGES ON zuluru.* TO 'zuluru'@'localhost';
  GRANT ALL PRIVILEGES ON zuluru_test.* TO 'zuluru'@'localhost';
  FLUSH PRIVILEGES;
"

echo "==> Copying app_local config if not present..."
if [ ! -f config/app_local.php ]; then
  cp config/app_local.example.php config/app_local.php
fi

echo "==> Running migrations..."
bin/cake migrations migrate || echo "Migrations failed — check config/app_local.php database settings"

echo ""
echo "✅ Done! Start the dev server with: bin/cake server"