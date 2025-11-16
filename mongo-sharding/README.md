# pymongo-api

## Как запустить

Запускаем mongodb с шардированием и приложение:
```shell
docker compose up -d
```

Запускаем скрипт инициации сервера конфигураций, шардов, роутера, наполнение базы данными:
```shell
chmod +x scripts/*.sh
./scripts/mongo-sharding-init.sh
```

Запускаем скрипт для проверки распределения записей по шардам:
```shell
./scripts/mongo-sharding-verify.sh
```