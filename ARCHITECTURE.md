# Architecture

## Overview
Simple order API deployed on EC2 with full observability stack.

## Components

### Application
- EC2 t3.micro (Amazon Linux 2)
- Python Flask API
- Port 5000

### Observability
- CloudWatch Logs: structured JSON logs
- CloudWatch Metrics: custom application metrics
- CloudWatch Dashboard: Golden Signals visualization
- CloudWatch Alarms: threshold-based alerting

### Alerting
- SNS Topic: project2-alerts
- Email subscription: dieciochocontact@gmail.com
- Lambda auto-remediation: project2-auto-remediation

### Infrastructure
- VPC: vpc-08b02d416f49ef4cf
- Subnet: subnet-06b6a14f70a169567 (public)
- Internet Gateway: for public access
- Security Group: ports 22 and 5000 open

## Data Flow

### Request Flow
User → EC2:5000 → Flask App → Response
                      ↓
                 CloudWatch Logs
                 CloudWatch Metrics

### Alert Flow
CloudWatch Alarm → SNS → Email
                      → Lambda → SSM → EC2 (restart app)

## Technology Choices
- Python Flask: simple, lightweight API framework
- boto3: AWS SDK for Python to publish metrics
- Terraform: infrastructure as code
- CloudWatch: native AWS observability, no extra cost