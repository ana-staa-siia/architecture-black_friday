#!/bin/bash
echo "Verifying sharding replica status..."

echo "--- Shard 1 Replicas status ---"
docker compose exec -T rs1-1 mongosh --port 27018 --quiet <<EOF
rs.status().members.forEach(member => {
  print(member.name + ' : ' + member.stateStr + ' (health: ' + member.health + ')');
});
EOF

echo "--- Shard 2 Replicas Status ---"
docker compose exec -T rs2-1 mongosh --port 27019 --quiet <<EOF
rs.status().members.forEach(member => {
  print(member.name + ' : ' + member.stateStr + ' (health: ' + member.health + ')');
});
EOF

echo "=== Total documents ==="
docker compose exec -T mongos mongosh --port 27020 --quiet <<EOF
 use somedb
 db.helloDoc.countDocuments()
EOF

echo "=== Shard 1 Replicas ==="
docker compose exec -T rs1-2 mongosh --port 27018 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "=== Shard 2 Replicas ==="
docker compose exec -T rs2-2 mongosh --port 27019 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "=== Test cache ==="
echo "First request:"
curl -s -o /dev/null -w "HTTP Status: %{http_code}\nTotal Time: %{time_total}s \n" http://localhost:8080/helloDoc/users

echo ""
echo "Second request:"
curl -s -o /dev/null -w "HTTP Status: %{http_code}\nTotal Time: %{time_total}s \n" http://localhost:8080/helloDoc/users

echo ""
echo "Third request:"
curl -s -o /dev/null -w "HTTP Status: %{http_code}\nTotal Time: %{time_total}s \n" http://localhost:8080/helloDoc/users
