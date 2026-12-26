#!/bin/bash

# Application configuration
APP_URL="${1:-http://localhost:4499}"
RESPONSE_THRESHOLD="${RESPONSE_THRESHOLD:-2}"

# Log file configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/../logs"
LOG_FILE="$LOG_DIR/application-health.log"

mkdir -p "$LOG_DIR"

# Function to display and save logs
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Configure curl options
CURL_OPTIONS=(
    --silent
    --show-error
    --output /dev/null
    --connect-timeout 5
    --max-time 10
    --write-out "%{http_code} %{time_total}"
)

# Optional custom TLS certificate
if [ -n "${CA_CERT:-}" ]; then
    CURL_OPTIONS+=(--cacert "$CA_CERT")
fi

# Optional local hostname resolution
if [ -n "${APP_RESOLVE:-}" ]; then
    CURL_OPTIONS+=(--resolve "$APP_RESOLVE")
fi

log_message "========== APPLICATION HEALTH CHECK =========="
log_message "Application URL: $APP_URL"

# Send request to application
RESULT=$(curl "${CURL_OPTIONS[@]}" "$APP_URL" 2>> "$LOG_FILE")
CURL_EXIT=$?

# Check connection errors
if [ "$CURL_EXIT" -ne 0 ]; then
    log_message "[DOWN] Application is unreachable or request failed"
    log_message "Curl exit code: $CURL_EXIT"
    log_message "========== END OF REPORT =========="
    exit 1
fi

# Extract HTTP status code and response time
read -r HTTP_CODE RESPONSE_TIME <<< "$RESULT"

log_message "HTTP Status Code: $HTTP_CODE"
log_message "Response Time: ${RESPONSE_TIME} seconds"

# Check HTTP response status
if [[ "$HTTP_CODE" =~ ^2[0-9][0-9]$ ]]; then

    log_message "[UP] Application is running successfully"

    # Check response time threshold
    if awk -v time="$RESPONSE_TIME" \
           -v threshold="$RESPONSE_THRESHOLD" \
           'BEGIN {exit !(time > threshold)}'; then

        log_message "[WARNING] Application response is slow"
        log_message "Response threshold: ${RESPONSE_THRESHOLD} seconds"
        log_message "========== END OF REPORT =========="
        exit 2
    fi

    log_message "[OK] Response time is within threshold"
    log_message "========== END OF REPORT =========="
    exit 0

else

    log_message "[DOWN] Application returned an unhealthy HTTP status"
    log_message "========== END OF REPORT =========="
    exit 1

fi
