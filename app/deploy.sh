#!/bin/bash

EC2_IP="44.223.105.205"
KEY="~/claveoreja.pem"
USER="ec2-user"

echo "Uploading app to EC2..."
scp -i $KEY app/server.py $USER@$EC2_IP:~/

echo "Installing dependencies..."
ssh -i $KEY $USER@$EC2_IP "pip3 install flask boto3 requests && pip3 install urllib3==1.26.18"

echo "Restarting app..."
ssh -i $KEY $USER@$EC2_IP "pkill -f server.py; python3 server.py &"

echo "Done! App running at http://$EC2_IP:5000"