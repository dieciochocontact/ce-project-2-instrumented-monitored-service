# Runbook

## High CPU Alert

### Symptoms
- CPU-High alarm firing
- Email notification received

### Steps
1. Check CloudWatch dashboard for CPU spike
2. Lambda auto-remediation should trigger automatically
3. If not resolved, SSH into EC2:
```bash
ssh -i ~/claveoreja.pem ec2-user@44.223.105.205
top  # check which process is using CPU
kill <PID>  # kill the offending process
python3 server.py &  # restart app
```

## High Error Rate Alert

### Symptoms
- High-Error-Rate alarm firing
- Multiple 404 errors in logs

### Steps
1. Check CloudWatch logs for error details
2. Look for correlation_id patterns
3. Identify which endpoint is failing
4. Check if orders exist in the system

## High Latency Alert

### Symptoms
- High-Latency alarm firing
- APILatency above 1000ms

### Steps
1. Check CPU and memory on EC2
2. Check if there are too many concurrent requests
3. Restart app if needed:
```bash
pkill -f server.py
python3 server.py &
```

## App Not Responding

### Symptoms
- curl to /health fails
- Connection timeout

### Steps
1. Check EC2 is running:
```bash
aws ec2 describe-instances --instance-ids i-00db46d7d453e8348
```
2. SSH and restart app:
```bash
ssh -i ~/claveoreja.pem ec2-user@44.223.105.205
python3 server.py &
```