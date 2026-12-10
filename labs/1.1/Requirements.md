## Task 1.1.1
- Design event-driven architectures that use appropriate messaging patterns uch as idempotency, ordering, and delivery guarantees (for example, by using Amazon EventBridge, Amazon SQS FIFO queues and standard queues, Amazon SNS, amazon Kinesis with partition keys).

## Scenario
- Build three lanes for an order system in one account and in one region. Any lambda runtime is acceptable and handlers can be minimal.

### Requirements.

#### Lane A: Strict ordering and deduplication (SNS FIFO to SQS FIFO)
1 - Create an SNS FIFO topic with content-based deduplication disabled, so the published must supply a deduplication ID.
2 - Subscribe two SQS FIFO queues, `fulfillment` and `billing`, wih raw message delivery enabled.
3 - Give `billing` a filter policy so it receives only `eventType = OrderPlaced`.
4 - Give each queue a FIFO dead-letter queue with `maxReceiveCount = 3`
5 - Scope each queue policy to `sns.amazonaws.com` with an `aws:SourceArn` condition on the topic.

#### Lane B: at-least-once delivery with an idempotent consumer (EventBridge to SQS standard to Lambda)
1 - Create a custom event bus with one rule matching source = lab.orders and detail-type = OrderPlaced.
2 - Target a standard queue from the rule, with an explicit retry policy and a target dead-letter queue.
3 - Give the standard queue its own dead-letter queue, and set its visibility timeout to at least six times the Lambda timeout.
4 - Enable ReportBatchItemFailures on the event source mapping.
5 - Have the Lambda do a DynamoDB conditional write (attribute_not_exists) keyed on orderId#eventType, with TTL enabled on the table. Do not key on the EventBridge event id.

#### Lane C: ordered stream (EventBridge to Kinesis to Lambda)
1 - Create a provisioned Kinesis stream with 2 shards.
2 - Add it as a second target on the same rule, with partition_key_path = "$.detail.orderId" and a dedicated IAM role.
3 - On the Lambda event source mapping, set TRIM_HORIZON, bisect_batch_on_function_error = true, finite maximum_retry_attempts, and an on-failure SQS destination.
4 - Have the handler log the partition key, shard ID, and sequence number.

#### Across all lanes
- No wildcard actions in any IAM or Resource policy.
- Everything is created by `terraform apply`, with no console changes.