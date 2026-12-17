# ЛР5. PostgreSQL, шаблоны и журнал HTTP

[Репозиторий](https://github.com/vakulenk0/TAP_kubsu) · [Приложение ЛР2](../LAB2/app/) · [Dockerfile ЛР4](../LAB4/Dockerfile) · [Тег lab5](https://hub.docker.com/r/vakulenk0/tap-board/tags?name=lab5)

Для варианта №3 веб-сервис подключён к сети `Vakulenko` с подсетью `10.20.3.0/24` и ко внутренней сети `database`. PostgreSQL принимает соединения только через внутреннюю сеть. Его данные хранятся в томе `pgdata`.

## Запуск на Debian

Понадобятся Docker Engine с плагином Compose, bash, curl, openssl и доступ к Docker. Порт 8001 должен быть свободен. Выполняйте команды из корня репозитория в отдельной сессии. Ключ Django и пароль PostgreSQL создаются только при первом запуске.

```bash
cd LAB5
if [ ! -e .env ]; then
  (umask 077; printf 'DJANGO_SECRET_KEY=%s\nPOSTGRES_DB=tap\nPOSTGRES_USER=tap\nPOSTGRES_PASSWORD=%s\nWEB_PORT=8001\nLAB_VARIANT=3\n' \
    "$(openssl rand -hex 32)" "$(openssl rand -hex 24)" > .env)
fi
export LAB_VARIANT=3
export TAP_IMAGE=tap-board:lab5
LAB_TEMPLATE_DIR="$(bash prepare-templates.sh)" && export LAB_TEMPLATE_DIR
sudo install -d -o 10001 -g 10001 -m 0750 "$PWD/logs/runtime"
docker compose config --quiet
docker compose up -d --build --wait
bash verify.sh
```

Скрипт подготовки берёт `index.html` из ЛР2 и добавляет [примечание](templates/hosting_note.html). Для доступа пользователя контейнера к HTML у каталога шаблонов права 755, у файлов 644. Том `template_files` подключает подготовленную папку только для чтения.

## Проверка

1. Откройте [доску](http://127.0.0.1:8001/). Внизу должна появиться отметка, что шаблон ЛР5 подключён с хоста. Создайте задачу и переведите её в работу.
2. Скрипт `verify.sh` проверяет подсеть, доступность веб-сервиса и базы, отметку в HTML и последнюю запись журнала. Django пишет UTC и IP в `/app/runtime-logs/http.jsonl`. Это [папка хоста](logs/README.md), смонтированная через bind. Для отчёта используйте обезличенный пример.
3. Проверьте сохранение данных при замене контейнера базы:

```bash
docker compose ps -q db
docker compose up -d --no-deps --force-recreate --no-build --wait db
docker compose ps -q db
bash verify.sh
```

Идентификаторы должны различаться, а задача остаться на доске. Для остановки используйте `docker compose down` без `-v`, чтобы сохранить том.

## Образ из Docker Hub

Для проверки уже опубликованного тега на Linux ARM64 подготовьте `.env`, шаблоны и каталог журнала, как описано выше. В том же терминале из `LAB5` выполните:

```bash
export TAP_IMAGE=docker.io/vakulenk0/tap-board:lab5
docker compose pull web
docker compose up -d --no-build --wait
bash verify.sh
```

Если нужна публикация своего образа, замените `YOUR_LOGIN` на имя в Docker Hub и выберите свободный тег:

```bash
docker login
export TAP_IMAGE=docker.io/YOUR_LOGIN/tap-board:lab5-repeat
docker compose build web
docker push "$TAP_IMAGE"
```

В Git не попадают `.env`, подготовленные шаблоны `.runtime/` и реальные запросы из `logs/runtime/`.
