# Monitoring Strategy

## Dashboard
Name: project2-observability
Region: us-east-1

## Golden Signals

### Traffic
- Metric: OrdersCreated
- Widget: Line chart
- Purpose: Track request rate over time

### Errors
- Metric: ErrorCount
- Widget: Number
- Purpose: See current error count at a glance

### Latency
- Metric: APILatency
- Widget: Line chart
- Purpose: Track response time over time

### Saturation
- Metric: CPUUtilization
- Widget: Line chart
- Purpose: Track EC2 resource usage

## How to Use the Dashboard
1. Check Traffic first - is the app receiving requests?
2. Check Errors - are requests failing?
3. Check Latency - are requests slow?
4. Check CPU - is the server overloaded?

## Baseline Behavior
- Normal CPU: 5-20%
- Normal Latency: 50-200ms
- Normal Error Rate: 0-1 per 5 minutes
- Normal Traffic: depends on load

## CloudWatch Logs
- Log Group: project2-observability
- Log Stream: flask-app
- Format: JSON structured logs
- Agent: amazon-cloudwatch-agent