#!/bin/bash
# This script is triggered when the display goes to sleep

echo "[$(date)] Display sleep detected" >>/tmp/deskauto.log
$(dirname $0)/yeelight.sh 0 '"method":"set_power","params":["off"]'
