# pymongo-api

## Как запустить

Запускаем mongodb с шардированием и репликациями:
```shell
docker compose up -d
```

Запускаем скрипт инициации сервера конфигураций, реплик, роутера, наполнение базы данными:
```shell
chmod +x scripts/*.sh
./scripts/mongo-sharding-repl-init.sh
```

Запускаем скрипт для проверки распределения записей по шардам (с учетом реплик):
```shell
./scripts/mongo-sharding-repl-verify.sh
```