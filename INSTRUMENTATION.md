# Instrumentation Strategy

## Structured Logging
All logs are written in JSON format with the following fields:
- timestamp: ISO 8601 format
- level: INFO, WARN, ERROR
- message: human readable description
- correlation_id: unique ID to track requests end-to-end

### Example Log Entry
```json
{
  "timestamp": "2026-06-01T00:00:00.000000",
  "level": "INFO",
  "message": "Order created",
  "correlation_id": "abc-123",
  "order_id": "xyz-456"
}
```

## Custom Metrics
All metrics published to namespace: ProjectObservability

| Metric | Unit | Description |
|--------|------|-------------|
| OrdersCreated | Count | Number of orders created |
| OrdersRetrieved | Count | Number of orders retrieved |
| APILatency | Milliseconds | Response time per request |
| ErrorCount | Count | Number of errors |
| HealthCheckCount | Count | Number of health checks |

## Correlation IDs
Every request gets a unique UUID correlation_id.
This allows tracking a request across all log entries.

## Log Levels
- INFO: normal operations (order created, health check)
- WARN: recoverable issues (order not found)
- ERROR: unexpected failures (CloudWatch publish failed)