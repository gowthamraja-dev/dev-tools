✅ Run Inside Container

Use:

docker exec -it kafka1 kafka-topics \
  --bootstrap-server kafka1:9092 \
  --list

⚠ Notice:

We use kafka1:9092 (internal listener)

Not localhost

✅ Create Topic
docker exec -it kafka1 kafka-topics \
  --create \
  --topic test-topic \
  --bootstrap-server kafka1:9092 \
  --replication-factor 3 \
  --partitions 3
✅ Produce Messages
docker exec -it kafka1 kafka-console-producer \
  --topic test-topic \
  --bootstrap-server kafka1:9092

Type messages → press Enter.

✅ Consume Messages

Open another terminal:

docker exec -it kafka1 kafka-console-consumer \
  --topic test-topic \
  --bootstrap-server kafka1:9092 \
  --from-beginning

You should see messages.