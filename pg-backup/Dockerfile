# pg-backup: та же версия postgres, что и у БД (pg_dump/psql совпадают с сервером)
FROM postgres:16.16-alpine3.25
COPY backup.sh entrypoint.sh /usr/local/bin/
# В новых образах postgres su-exec — симлинк на gosu (Go-бинарь, его stdlib даёт
# CRITICAL CVE в скане dep-watch). Ставим настоящий su-exec из Alpine, gosu удаляем.
RUN apk add --no-cache su-exec \
 && rm -f /usr/local/bin/gosu /usr/local/bin/su-exec \
 && chmod 755 /usr/local/bin/backup.sh /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
