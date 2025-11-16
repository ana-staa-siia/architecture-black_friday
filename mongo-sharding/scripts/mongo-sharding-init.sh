#!/bin/bash
echo "Initializing Config Server..."
docker compose exec -T configSrv mongosh --port 27017 --quiet --eval <<EOF
rs.initiate({
  _id: "config_server",
  configsvr: true,
  members: [
    { _id: 0, host: "configSrv:27017" }
  ]
})
EOF
echo "Config Server initialized"

echo "Initializing Shard 1..."
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval <<EOF
rs.initiate({
  _id: "shard1",
  members: [
    { _id: 0, host: "shard1:27018" }
  ]
})
EOF
echo "Shard 1 initialized"

echo "Initializing Shard 2..."
docker compose exec -T shard2 mongosh --port 27019 --quiet --eval <<EOF
rs.initiate({
  _id: "shard2",
  members: [
    { _id: 0, host: "shard2:27019" }
  ]
})
EOF
echo "Shard 2 initialized"
sleep 15
echo "Adding shards to mongos..."
docker compose exec -T mongos mongosh --port 27020 --quiet --eval <<EOF

sh.addShard("shard1/shard1:27018")
sh.addShard("shard2/shard2:27019")

sh.enableSharding("somedb");

use somedb

try {
  db.helloDoc.drop()
} catch (e) {}

db.createCollection("helloDoc")

sh.enableSharding("somedb")
sh.shardCollection("somedb.helloDoc", { "_id": "hashed" })

for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})

db.helloDoc.countDocuments()
EOF
echo "=== Sharding enabled for somedb.helloDoc ==="
