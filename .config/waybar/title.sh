#!/bin/sh
niri msg --json focused-window | jq -r 'if . == null then "" else ((.title // "") | .[0:24]) end'
