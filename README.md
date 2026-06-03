# Project 2: Instrumented & Monitored Cloud Service

## Overview
Production-ready cloud service with full observability stack including structured logging, custom metrics, CloudWatch dashboard, tiered alerting and auto-remediation.

## Architecture
- EC2 t3.micro with Python Flask API
- CloudWatch for logs, metrics, dashboard and alarms
- SNS for email notifications
- Lambda for auto-remediation via SSM

## Endpoints
- GET /health → health check
- POST /orders → create order
- GET /orders/<id> → get order

## How to Deploy

### 1. Create infrastructure
```bash
cd terraform
terraform init
terraform apply
```

### 2. Upload app to EC2
```bash
scp -i ~/claveoreja.pem app/server.py ec2-user:<EC2-IP>:~/
```

### 3. Start app
```bash
ssh -i ~/claveoreja.pem ec2-user:<EC2-IP>
python3 server.py &
```

## Golden Signals
| Signal | Metric | Threshold |
|--------|--------|-----------|
| Traffic | OrdersCreated | - |
| Errors | ErrorCount | >10 in 5min |
| Latency | APILatency | >1000ms |
| Saturation | CPUUtilization | >80% |

## Alarms
| Alarm | Metric | Threshold |
|-------|--------|-----------|
| CPU-High | CPUUtilization | >80% for 10min |
| High-Error-Rate | ErrorCount | >10 in 5min |
| High-Latency | APILatency | >1000ms for 10min |

## Auto-Remediation
When CPU-High or High-Error-Rate alarms fire, Lambda automatically restarts the Flask app via SSM.

## Screenshots
See evidence/ folder for dashboard, alerts and incident screenshots.