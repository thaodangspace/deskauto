#!/bin/bash
# This script is triggered when the Mac becomes active (screen unlocked + first mouse event)

echo "[$(date)] Mac became active" >>/tmp/deskauto.log
$(dirname $0)/yeelight.sh 0 '"method":"set_power","params":["on"]'
