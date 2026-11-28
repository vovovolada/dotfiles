#!/usr/bin/env bash
EWW=/home/wortexer/.local/bin/eww
if $EWW active-windows 2>/dev/null | grep -q clock-popup; then
  $EWW update popup_open=false
  sleep 0.4
  $EWW close clock-popup clock-closer
else
  $EWW open clock-closer
  $EWW open clock-popup
  sleep 0.05
  $EWW update popup_open=true
fi
