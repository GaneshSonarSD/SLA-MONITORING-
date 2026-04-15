#!/bin/bash

source config.env
mkdir -p logs

echo "===== SLA Check - $(date) =====" >> $LOG_FILE

SUCCESS=0

for i in $(seq 1 $TOTAL_REQUESTS)
do
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" $API_URL)

  if [ "$STATUS" -eq 200 ]; then
    SUCCESS=$((SUCCESS+1))
    echo "Request $i: SUCCESS (200)" >> $LOG_FILE
  else
    echo "Request $i: FAILED ($STATUS)" >> $LOG_FILE
  fi

  sleep $INTERVAL
done

SLA=$((SUCCESS * 100 / TOTAL_REQUESTS))

echo "SLA: $SLA%" >> $LOG_FILE
echo "$(date),$SLA" >> sla_history.csv

if [ "$SLA" -lt "$THRESHOLD" ]; then
  ALERT_MSG="ALERT: SLA dropped to $SLA% (Threshold: $THRESHOLD%)"
  echo "$ALERT_MSG" | tee -a $LOG_FILE
fi

echo "==============================" >> $LOG_FILE
