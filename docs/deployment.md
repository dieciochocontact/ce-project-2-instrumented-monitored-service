# Deployment Guide

## Prerequisites
- AWS CLI configured with us-east-1
- Terraform installed
- SSH key: ~/claveoreja.pem

## Infrastructure
```bash
cd terraform
terraform init
terraform apply
```

## Deploy App
```bash
# Upload app to EC2
scp -i ~/claveoreja.pem app/server.py ec2-user@<EC2-IP>:~/

# Install dependencies
ssh -i ~/claveoreja.pem ec2-user@<EC2-IP>
pip3 install flask boto3 requests
pip3 install urllib3==1.26.18

# Start app
python3 server.py &
```

## Verify Deployment
```bash
# Health check
curl http://<EC2-IP>:5000/health

# Create test order
curl -X POST http://<EC2-IP>:5000/orders \
  -H "Content-Type: application/json" \
  -d '{"item": "test", "amount": 10}'
```

## Destroy Infrastructure
```bash
cd terraform
terraform destroy
```