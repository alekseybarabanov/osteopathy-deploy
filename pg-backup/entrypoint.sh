#!/bin/sh
# Запуск pg-backup: cron по CRON_SCHEDULE (TZ из окружения), бэкап от uid BACKUP_UID.
set -eu
BACKUP_UID="${BACKUP_UID:-1000}"

# окружение для заданий cron (crond его не передаёт)
env | grep -E '^(TZ|PG[A-Z]*|TABLES|ARCHIVE_FORMAT|COMPRESS_INDIVIDUAL|KEEP_CSV|RETAIN_COUNT|BACKUP_DIR)=' \
  | sed "s/'/'\\\\''/g; s/=\(.*\)/='\1'/; s/^/export /" > /etc/pg-backup.env
chmod 600 /etc/pg-backup.env; chown "$BACKUP_UID" /etc/pg-backup.env

run="su-exec $BACKUP_UID:$BACKUP_UID sh -c '. /etc/pg-backup.env && /usr/local/bin/backup.sh'"
echo "${CRON_SCHEDULE:-0 2 * * *} $run > /proc/1/fd/1 2>&1" | crontab -

if [ "${STARTUP_BACKUP:-false}" = "true" ]; then
  sh -c "$run" || echo "pg-backup: startup backup FAILED"
fi
echo "pg-backup: schedule '${CRON_SCHEDULE:-0 2 * * *}' TZ=${TZ:-UTC}"
exec crond -f -l 8
