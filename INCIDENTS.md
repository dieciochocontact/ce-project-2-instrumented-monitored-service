# Incident Reports

## Incident 1: High CPU Utilization

**Date:** 2026-05-31  
**Duration:** ~10 minutes  
**Severity:** High  

### What happened
CPU utilization exceeded 80% for 10 minutes on instance i-00db46d7d453e8348.

### How it was detected
CloudWatch alarm CPU-High triggered and sent notification via SNS to dieciochocontact@gmail.com.

### Investigation (USE Method)
- **Utilization:** CPU at 100% (stress test)
- **Saturation:** System overloaded with 4 CPU processes
- **Errors:** No application errors during incident

### Root Cause
Stress test tool generating artificial CPU load simulating a runaway process.

### Remediation
Lambda function auto_remediation automatically restarted the Flask application via SSM.

### Fixes Applied
- Lambda auto-remediation triggered automatically
- App restarted successfully
- CPU returned to normal levels

---

## Incident 2: High Error Rate

**Date:** 2026-06-01  
**Duration:** ~5 minutes  
**Severity:** Medium  

### What happened
Error rate exceeded 10 errors in 5 minutes on the orders API.

### How it was detected
CloudWatch alarm High-Error-Rate triggered and sent notification via SNS.

### Investigation (RED Method)
- **Rate:** 15 requests to /orders/fake-id
- **Errors:** 15 x 404 Order not found
- **Duration:** ~200ms per request

### Root Cause
Requests made with invalid order IDs that don't exist in the system.

### Fixes Applied
- Add input validation for order IDs
- Add rate limiting to prevent abuse

### Lessons Learned
- Correlation IDs helped track each request individually
- JSON logs made it easy to filter errors in CloudWatch
- Auto-remediation sa