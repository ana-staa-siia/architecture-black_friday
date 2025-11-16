# pymongo-api

## Как запустить

Запускаем все сервисы:
```shell
docker compose up -d
```

Инициализируем БД и шардирование:
```shell
chmod +x scripts/*.sh
./scripts/sharding-repl-cache-init.sh
```

Запускаем скрипт для тестирования кэша:
```shell
./scripts/test-cache.sh
```
[Скриншот кэширования](img.png)