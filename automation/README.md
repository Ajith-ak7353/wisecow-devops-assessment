# Problem 2 – DevOps Automation Scripts

## Overview

This project contains two Bash automation scripts developed as part of the AccuKnox DevOps assessment.

## 1. System Health Monitoring

The script monitors Linux system resources and generates alerts when resource utilization exceeds configured thresholds.

### Features

- CPU utilization monitoring
- Memory utilization monitoring
- Disk utilization monitoring
- Total process count
- Top five CPU-consuming processes
- Configurable resource thresholds
- Timestamp-based logging

### Default Thresholds

| Resource | Threshold |
|---|---|
| CPU | 80% |
| Memory | 80% |
| Disk | 80% |

### Execution

Run from the repository root:

```bash
./automation/scripts/system-health.sh
```

Test threshold-based alerts:

```bash
CPU_THRESHOLD=0 MEM_THRESHOLD=0 DISK_THRESHOLD=0 \
./automation/scripts/system-health.sh
```

### Log File

```text
automation/logs/system-health.log
```

## 2. Application Health Checker

The script checks application availability using HTTP requests and reports application health based on HTTP status codes and response times.

### Features

- HTTP and HTTPS health checks
- HTTP status code validation
- Application UP/DOWN detection
- Response time monitoring
- Configurable response time threshold
- Connection and request timeouts
- TLS certificate verification
- Timestamp-based logging

### Execution

```bash
./automation/scripts/application-health.sh http://localhost:4499
```

### HTTPS Health Check

Start Ingress port forwarding:

```bash
kubectl port-forward -n ingress-nginx \
svc/ingress-nginx-controller 8443:443
```

In another terminal:

```bash
CA_CERT="$HOME/wisecow-certs/tls.crt" \
APP_RESOLVE="wisecow.local:8443:127.0.0.1" \
./automation/scripts/application-health.sh \
https://wisecow.local:8443/
```

### Application Failure Test

```bash
./automation/scripts/application-health.sh \
http://127.0.0.1:19999
```

### Exit Codes

| Exit Code | Status |
|---|---|
| 0 | Application healthy |
| 1 | Application unavailable or unhealthy |
| 2 | Application responding slowly |

### Log File

```text
automation/logs/application-health.log
```

## Prerequisites

- Linux or WSL
- Bash
- curl
- Standard Linux utilities
- Kubernetes and OpenSSL for the Wisecow HTTPS test

## Testing

Both scripts were tested for normal and failure scenarios, including resource threshold alerts, application availability, slow response warnings and log generation.

Testing screenshots are available in the screenshots directory.

## Limitations

The scripts perform individual health checks on execution. Generated logs are excluded from version control.

## Implementation and Testing Evidence

### System Health Monitoring

![System Health Monitoring](screenshots/system-health.png)

### Application Health Checker

![Application Health Test 1](screenshots/application-health-1.png)

![Application Health Test 2](screenshots/application-health-2.png)

![Application Health Test 3](screenshots/application-health-3.png)
## Author

Ajith Kumar

AccuKnox DevOps Assessment
