# ЛР4. Доска задач в Docker

[Репозиторий](https://github.com/vakulenk0/TAP_kubsu) · [Приложение ЛР2](../LAB2/app/) · [Тег lab4](https://hub.docker.com/r/vakulenk0/tap-board/tags?name=lab4)

В Dockerfile используется Python 3.12. Исходники и зависимости берутся из `LAB2/app`. При запуске приложение применяет миграции и запускает Gunicorn от UID/GID 10001. Данные SQLite лежат в именованном томе `app_data`.

## Как повторить запуск

Понадобятся Docker Engine с плагином Compose, curl и openssl. Команды ниже рассчитаны на терминал с доступом к Docker. Начните из корня репозитория в отдельной сессии, чтобы переменные другой работы не повлияли на запуск.

```bash
cd LAB4
if [ ! -e .env ]; then
  (umask 077; printf 'DJANGO_SECRET_KEY=%s\nWEB_PORT=8000\n' "$(openssl rand -hex 32)" > .env)
fi
export TAP_IMAGE=tap-board:lab4
docker compose config --quiet
docker compose up -d --build --wait
docker compose ps
curl -fsS "http://$(docker compose port web 8000)/healthz/"
docker compose exec -T web id
```

Сервис должен перейти в состояние `healthy`, а запрос к `/healthz/` — вернуть `{"status":"ok"}`. В [интерфейсе](http://127.0.0.1:8000/) добавьте задачу и нажмите «Взять в работу», затем «Завершить». Кнопка у готовой задачи исчезнет.

## Как запустить опубликованный образ без пересборки

Тег из отчёта рассчитан на Linux ARM64. На этой платформе после подготовки `.env` в каталоге `LAB4` выполните:

```bash
export TAP_IMAGE=docker.io/vakulenk0/tap-board:lab4
docker compose pull web
docker compose up -d --no-build --wait
docker compose ps
docker image inspect "$TAP_IMAGE" --format '{{.Id}} {{.RepoDigests}}'
docker inspect "$(docker compose ps -q web)" --format '{{.Image}}'
curl -fsS "http://$(docker compose port web 8000)/healthz/"
```

Сравните идентификатор образа из `docker image inspect` с `.Image` контейнера. Для остановки выполните `docker compose down`. Данные в томе сохранятся.

## Публикация в своём Docker Hub

Если нужна отдельная публикация, в `LAB4` замените `YOUR_LOGIN` на своё имя. Выберите свободный тег, чтобы не перезаписывать результат из отчёта.

```bash
docker login
export TAP_IMAGE=docker.io/YOUR_LOGIN/tap-board:lab4-repeat
docker compose build web
docker push "$TAP_IMAGE"
```

В Git хранятся настройка Compose и образец `.env.example` без ключа. Файл `.env` и локальная база в репозиторий не входят.
