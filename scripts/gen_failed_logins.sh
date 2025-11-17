#!/bin/bash
# Mini-SIEM Log Generator
# Generates fake failed login logs for testing Filebeat → Logstash → Elasticsearch pipeline

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running inside Docker or on host
if [ -d "/usr/share/filebeat/logs" ]; then
  LOG_FILE="/usr/share/filebeat/logs/test_logs.log"
  DOCKER_ENV=true
else
  LOG_FILE="./filebeat/logs/test_logs.log"
  DOCKER_ENV=false
fi

# Create the logs directory if it doesn't exist
mkdir -p "$(dirname "$LOG_FILE")"

echo -e "${YELLOW}Starting log generation...${NC}"
echo -e "${YELLOW}Generating 10 failed login attempts${NC}"
echo ""

# Generate 10 failed login entries with random IPs
for i in {1..10}; do
  RANDOM_IP="192.168.1.$((RANDOM % 256))"
  LOG_LINE="$(date -u +'%Y-%m-%dT%H:%M:%SZ') Failed login from $RANDOM_IP"
  echo "$LOG_LINE" >> "$LOG_FILE"
  echo -e "${GREEN}[${i}]${NC} $LOG_LINE"
  sleep 0.5
done

echo ""
echo -e "${GREEN}✓ Log generation complete!${NC}"
echo -e "${YELLOW}Logs saved to: $LOG_FILE${NC}"
echo ""
echo -e "${YELLOW}View logs in Kibana:${NC}"
echo -e "  → Open: http://localhost:5601"
echo -e "  → Index: logs-*"
echo -e "  → Filter by log_type: system_logs"