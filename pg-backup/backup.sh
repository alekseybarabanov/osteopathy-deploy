#!/bin/sh
# Бэкап БД: CSV по таблицам (+ полный pg_dump -Fc для восстановления) -> архив в /backup.
# Параметры — переменные окружения (см. compose.yaml, сервис pg-backup).
set -eu

: "${PGDATABASE:?}" "${PGUSER:?}" "${PGHOST:?}"
PGSCHEMA="${PGSCHEMA:-public}"
TABLES="${TABLES:-}"
ARCHIVE_FORMAT="${ARCHIVE_FORMAT:-tar.gz}"
COMPRESS_INDIVIDUAL="${COMPRESS_INDIVIDUAL:-false}"
KEEP_CSV="${KEEP_CSV:-false}"
RETAIN_COUNT="${RETAIN_COUNT:-10}"
BACKUP_DIR="${BACKUP_DIR:-/backup}"
PREFIX="pg_csv_backup_${PGDATABASE}"

log() { echo "$(date '+%F %T %Z') pg-backup: $*"; }

if [ -z "$TABLES" ]; then
  TABLES=$(psql -Atc "select tablename from pg_tables where schemaname = '$PGSCHEMA' order by 1")
fi

name="${PREFIX}_$(date +%Y%m%d-%H%M%S)"
work="$BACKUP_DIR/.tmp-$name"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/$name"

for t in $TABLES; do
  out="$work/$name/$t.csv"
  psql -v ON_ERROR_STOP=1 -c "\\copy \"$PGSCHEMA\".\"$t\" to '$out' with (format csv, header)"
  if [ "$COMPRESS_INDIVIDUAL" = "true" ]; then
    if [ "$KEEP_CSV" = "true" ]; then gzip -k "$out"; else gzip "$out"; fi
  fi
done

pg_dump -Fc -f "$work/$name/$PGDATABASE.dump"

case "$ARCHIVE_FORMAT" in
  tar.gz) archive="$name.tar.gz"; tar -C "$work" -czf "$work/$archive" "$name" ;;
  zip)    archive="$name.zip"; (cd "$work" && zip -qr "$archive" "$name") ;;
  *) log "unknown ARCHIVE_FORMAT=$ARCHIVE_FORMAT"; exit 1 ;;
esac
chmod 600 "$work/$archive"
mv "$work/$archive" "$BACKUP_DIR/$archive"
log "created $BACKUP_DIR/$archive ($(du -h "$BACKUP_DIR/$archive" | cut -f1)), tables: $(echo $TABLES)"

# ротация: оставить RETAIN_COUNT последних архивов
ls -1 "$BACKUP_DIR" | grep -E "^${PREFIX}_[0-9]{8}-[0-9]{6}\.(tar\.gz|zip)$" | sort -r \
  | tail -n +"$((RETAIN_COUNT + 1))" | while read -r old; do
    rm -f "$BACKUP_DIR/$old"; log "removed old $old"
  done
