# Dashboard Guide

## Dashboard Name
project2-observability

## Widgets

### Orders Created + API Latency (Line chart)
- Shows traffic and response time over time
- Normal: OrdersCreated > 0, APILatency < 200ms
- Alert if: APILatency > 1000ms

### Error Count (Number)
- Shows current error count
- Normal: 0-1 errors per 5 minutes
- Alert if: > 10 errors in 5 minutes

### CPU Utilization (Line chart)
- Shows EC2 CPU usage over time
- Normal: 5-20%
- Alert if: > 80% for 10 minutes

## How to Investigate an Issue
1. Check Error Count first - are there errors?
2. Check API Latency - is the app slow?
3. Check CPU - is the server overloaded?
4. Check Orders Created - is traffic normal?

## Time Ranges
- Last 1 hour: for recent incidents
- Last 3 hours: for investigating ongoing issues
- Last 24 hours: for daily review