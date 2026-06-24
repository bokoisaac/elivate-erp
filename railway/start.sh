#!/usr/bin/env sh
set -eu

mkdir -p \
  storage/app/public \
  storage/framework/cache/data \
  storage/framework/sessions \
  storage/framework/testing \
  storage/framework/views \
  storage/logs \
  bootstrap/cache

php artisan storage:link >/dev/null 2>&1 || true

if [ ! -f storage/installed ]; then
  if php artisan tinker --execute="exit(\\Webkul\\Security\\Models\\User::query()->exists() ? 0 : 1);" >/dev/null 2>&1; then
    printf "AureusERP is successfully installed.\nInstalled marker restored at: %s\n" "$(date -u +"%Y-%m-%d %H:%M:%S UTC")" > storage/installed
  else
    : "${ERP_ADMIN_NAME:?ERP_ADMIN_NAME is required}"
    : "${ERP_ADMIN_EMAIL:?ERP_ADMIN_EMAIL is required}"
    : "${ERP_ADMIN_PASSWORD:?ERP_ADMIN_PASSWORD is required}"

    php artisan erp:install \
      --admin-name="$ERP_ADMIN_NAME" \
      --admin-email="$ERP_ADMIN_EMAIL" \
      --admin-password="$ERP_ADMIN_PASSWORD" \
      --no-interaction
  fi
fi

if [ ! -f storage/plugins-installed ]; then
  for plugin in \
    products \
    accounts \
    accounting \
    contacts \
    employees \
    inventories \
    invoices \
    manufacturing \
    payments \
    projects \
    purchases \
    recruitments \
    sales \
    time-off \
    timesheets \
    website \
    blogs
  do
    php artisan "$plugin:install" --no-interaction
  done

  printf "AureusERP plugins installed at: %s\n" "$(date -u +"%Y-%m-%d %H:%M:%S UTC")" > storage/plugins-installed
fi

php artisan optimize:clear >/dev/null 2>&1 || true

exec php artisan serve --host=0.0.0.0 --port="${PORT:-8080}"
