#!/bin/bash
echo "=== MongoDB Sharding with Replication Setup ==="

echo "1. Initializing Config Server..."
docker compose exec -T configSrv mongosh --port 27017 --quiet <<EOF
rs.initiate({
  _id: 'config_server',
  configsvr: true,
  members: [
    { _id: 0, host: 'configSrv:27017' }
  ]
})
EOF
echo "Config Server initialized"

echo "2. Initializing Shard 1..."
docker compose exec -T rs1-1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: 'shard1',
  members: [
    {_id: 0, host: 'rs1-1:27018'},
    {_id: 1, host: 'rs1-2:27018'},
    {_id: 2, host: 'rs1-3:27018'}
  ]
})
EOF
echo "Shard 1 - 3 replicas initialized"

echo "3. Initializing Shard 2..."
docker compose exec -T rs2-1 mongosh --port 27019 --quiet <<EOF
rs.initiate({
  _id: 'shard2',
  members: [
    {_id: 0, host: 'rs2-1:27019'},
    {_id: 1, host: 'rs2-2:27019'},
    {_id: 2, host: 'rs2-3:27019'}
  ]
})
EOF
echo "Shard 2 - 3 replicas initialized"

sleep 20
echo "4. Adding shards to mongos..."
# Добавляем каждый шард отдельной командой с проверкой
docker compose exec -T mongos mongosh --port 27020 --quiet --eval "sh.addShard('shard1/rs1-1:27018')" && echo "✓ Shard 1 added"
docker compose exec -T mongos mongosh --port 27020 --quiet --eval "sh.addShard('shard2/rs2-1:27019')" && echo "✓ Shard 2 added"
echo "Added shards to mongos"

echo "5. Setting up database..."
docker compose exec -T mongos mongosh --port 27020 --quiet <<EOF
use somedb

try {
  db.helloDoc.drop()
  print("Old collection dropped")
} catch (e) {
  print("No old collection to drop: " + e.message)
}

db.createCollection("helloDoc")
print("Collection created")

sh.enableSharding("somedb")
print("Sharding enabled for database")

sh.shardCollection("somedb.helloDoc", { "_id": "hashed" })
print("Collection sharded")

print("Starting data insertion...")
for(var i = 0; i < 1000; i++) {
  db.helloDoc.insertOne({age: i, name: "user" + i})
}

print("Documents count: " + db.helloDoc.countDocuments())
EOF

echo "6. Testing Redis connection..."
docker compose exec -T redis-service redis-cli ping

echo "=== Setup completed! ==="