import boto3
import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ec2 = boto3.client('ec2', region_name='us-east-1')
ssm = boto3.client('ssm', region_name='us-east-1')

INSTANCE_ID = 'i-00db46d7d453e8348'

def lambda_handler(event, context):
    logger.info(f"Received event: {json.dumps(event)}")
    
    # Parse SNS message
    message = json.loads(event['Records'][0]['Sns']['Message'])
    alarm_name = message['AlarmName']
    state = message['NewStateValue']
    
    logger.info(f"Alarm: {alarm_name}, State: {state}")
    
    if state == 'ALARM':
        if alarm_name == 'CPU-High':
            restart_app()
        elif alarm_name == 'High-Error-Rate':
            restart_app()
    
    return {'statusCode': 200, 'body': 'Remediation complete'}

def restart_app():
    logger.info(f"Restarting app on {INSTANCE_ID}")
    
    response = ssm.send_command(
        InstanceIds=[INSTANCE_ID],
        DocumentName='AWS-RunShellScript',
        Parameters={
            'commands': [
                'pkill -f server.py',
                'cd /home/ec2-user && python3 server.py &'
            ]
        }
    )
    
    logger.info(f"SSM command sent: {response['Command']['CommandId']}")