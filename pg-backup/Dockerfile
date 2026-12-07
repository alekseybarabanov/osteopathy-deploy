# pg-backup: та же версия postgres, что и у БД (pg_dump/psql совпадают с сервером)
FROM postgres:16.1-alpine3.18
COPY backup.sh entrypoint.sh /usr/local/bin/
RUN chmod 755 /usr/local/bin/backup.sh /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
