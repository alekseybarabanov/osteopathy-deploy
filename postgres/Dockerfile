# postgres: официальный образ, но gosu (Go-бинарь, его stdlib даёт CRITICAL CVE в скане
# dep-watch) заменён на su-exec из Alpine — тот же синтаксис `<user> <cmd>`, которым
# docker-entrypoint.sh / docker-ensure-initdb.sh сбрасывают привилегии.
FROM postgres:16.16-alpine3.25
RUN apk add --no-cache su-exec \
 && rm -f /usr/local/bin/gosu /usr/local/bin/su-exec \
 && sed -i 's/exec gosu postgres/exec su-exec postgres/' \
      /usr/local/bin/docker-entrypoint.sh /usr/local/bin/docker-ensure-initdb.sh \
 && ! grep -q gosu /usr/local/bin/docker-entrypoint.sh /usr/local/bin/docker-ensure-initdb.sh
