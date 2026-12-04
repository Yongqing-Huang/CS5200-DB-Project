#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

while IFS='=' read -r key value || [[ -n "$key" ]]; do
    case "$key" in
        DB_HOST|DB_PORT|DB_USER|DB_PASSWORD) export "$key=$value" ;;
    esac
done < ../.env
export MYSQL_PWD="$DB_PASSWORD"
mysql_cmd=(mysql --protocol=TCP -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER")

for file in create_database.sql insert_data.sql create_view.sql \
            create_cursor.sql create_trigger.sql stored_procedure.sql; do
    echo "Running $file"
    if [[ "$file" == create_cursor.sql ]]; then
        # Adapt the cursor procedure to the MySQL command-line delimiter.
        sed -e 's/^CREATE OR REPLACE PROCEDURE/DELIMITER $$\
CREATE PROCEDURE/' -e 's/^END;$/END$$\
DELIMITER ;/' "$file" | "${mysql_cmd[@]}"
    else
        "${mysql_cmd[@]}" < "$file"
    fi
done