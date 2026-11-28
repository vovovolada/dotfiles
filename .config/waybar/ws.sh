#!/bin/sh
niri msg --json workspaces | jq -r 'sort_by(.idx) | map(if .is_focused then "<span background=\"#5b9bd5\" foreground=\"#0e1722\"> \(.idx) </span>" else " \(.idx) " end) | join("")'
