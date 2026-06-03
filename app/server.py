from flask import Flask, jsonify, request
import boto3
import json
import logging
import time
import uuid
from datetime import datetime

# Configure logging to file AND terminal
logging.basicConfig(
    format='%(message)s',
    level=logging.INFO
)
logger = logging.getLogger(__name__)

# File handler for CloudWatch Agent
file_handler = logging.FileHandler('/home/ec2-user/app.log')
file_handler.setLevel(logging.INFO)
logger.addHandler(file_handler)

app = Flask(__name__)
cloudwatch = boto3.client('cloudwatch', region_name='us-east-1')

# In-memory orders storage
orders = {}

def log(level, message, **kwargs):
    entry = {
        "timestamp": datetime.utcnow().isoformat(),
        "level": level,
        "message": message,
        "correlation_id": kwargs.get("correlation_id", str(uuid.uuid4())),
        **kwargs
    }
    log_line = json.dumps(entry)
    print(log_line)
    logger.info(log_line)

def publish_metric(name, value, unit="Count"):
    try:
        cloudwatch.put_metric_data(
            Namespace='ProjectObservability',
            MetricData=[{
                'MetricName': name,
                'Value': value,
                'Unit': unit
            }]
        )
    except Exception as e:
        log("ERROR", f"Failed to publish metric: {e}")

@app.route('/health')
def health():
    log("INFO", "Health check called")
    publish_metric('HealthCheckCount', 1)
    return jsonify({"status": "ok", "timestamp": datetime.utcnow().isoformat()})

@app.route('/orders', methods=['POST'])
def create_order():
    correlation_id = str(uuid.uuid4())
    start_time = time.time()
    
    try:
        data = request.get_json()
        order_id = str(uuid.uuid4())
        order = {
            "id": order_id,
            "item": data.get("item"),
            "amount": data.get("amount"),
            "status": "created",
            "created_at": datetime.utcnow().isoformat()
        }
        orders[order_id] = order
        
        latency = (time.time() - start_time) * 1000
        log("INFO", "Order created", correlation_id=correlation_id, order_id=order_id)
        publish_metric('OrdersCreated', 1)
        publish_metric('APILatency', latency, 'Milliseconds')
        
        return jsonify(order), 201
    
    except Exception as e:
        log("ERROR", f"Error creating order: {e}", correlation_id=correlation_id)
        publish_metric('ErrorCount', 1)
        return jsonify({"error": str(e)}), 500

@app.route('/orders/<order_id>', methods=['GET'])
def get_order(order_id):
    correlation_id = str(uuid.uuid4())
    
    if order_id not in orders:
        log("WARN", "Order not found", correlation_id=correlation_id, order_id=order_id)
        publish_metric('ErrorCount', 1)
        return jsonify({"error": "Order not found"}), 404
    
    log("INFO", "Order retrieved", correlation_id=correlation_id, order_id=order_id)
    publish_metric('OrdersRetrieved', 1)
    return jsonify(orders[order_id])

if __name__ == '__main__':
    log("INFO", "Starting server")
    app.run(host='0.0.0.0', port=5000)