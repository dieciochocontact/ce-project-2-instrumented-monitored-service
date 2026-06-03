# Alerting Strategy

## SNS Topic
- Name: project2-alerts
- ARN: arn:aws:sns:us-east-1:101551113442:project2-alerts
- Subscription: dieciochocontact@gmail.com

## Alarms

### CPU-High
- Metric: CPUUtilization
- Threshold: 80%
- Period: 300s
- Evaluation Periods: 2 (10 minutes)
- Justification: Sustained high CPU for 10 minutes indicates a real problem, not a spike

### High-Error-Rate
- Metric: ErrorCount
- Threshold: 10 errors
- Period: 300s
- Evaluation Periods: 1 (5 minutes)
- Justification: 10 errors in 5 minutes indicates a systemic issue

### High-Latency
- Metric: APILatency
- Threshold: 1000ms
- Period: 300s
- Evaluation Periods: 2 (10 minutes)
- Justification: Response time above 1 second is unacceptable for users

## Auto-Remediation
Lambda function project2-auto-remediation triggers automatically when:
- CPU-High alarm fires → restarts Flask app via SSM
- High-Error-Rate alarm fires → restarts Flask app via SSM

## Response Procedures
1. Check CloudWatch dashboard
2. Identify affected metric
3. Check application logs
4. Lambda auto-remediation triggers automatically
5. If problem persists, SSH into EC2 and investigate manually