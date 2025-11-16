#!/bin/bash
echo "Verifying sharding status..."
echo "=== Total documents ==="
docker compose exec -T mongos mongosh --port 27020 --quiet --eval <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "=== Shard 1 verify ==="
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval <<EOF
use somedb
db.helloDoc.countDocuments();
EOF

echo "=== Shard 2 verify ==="
docker compose exec -T shard2 mongosh --port 27019 --quiet --eval <<EOF
use somedb
db.helloDoc.countDocuments();
EOF