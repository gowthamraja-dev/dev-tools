echo "Starting Kafka..."
echo "Removing existing Kafka containers..."
docker compose down
echo "Removing existing Kafka data..."
docker volume rm kafka_kafka-data
echo "Starting Kafka containers..."
docker compose up -d
echo "Kafka started"
echo "Creating topics..."
docker exec -it kafka1 kafka-topics --create --topic test-topic --bootstrap-server localhost:29092 --replication-factor 3 --partitions 3
echo "Topics created"
echo "Kafka started"