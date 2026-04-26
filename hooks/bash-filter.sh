#!/usr/bin/env bash
# PostToolUse hook: ANSI strip + dedupe + 500 soros csonkítás
# npm install, pip install, terraform plan zajos outputját szűri
# Hatás: 40-60% token megtakarítás noisy bash outputokon

cat \
  | sed 's/\x1b\[[0-9;]*m//g' \
  | awk '!seen[$0]++' \
  | head -500
