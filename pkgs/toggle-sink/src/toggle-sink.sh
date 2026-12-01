#!/usr/bin/env bash

SINKS=()
INDEX=0
while IFS=$'\t' read -r id _ _ default; do
    [[ $default == "*" ]] && INDEX=${#SINKS[@]}
    SINKS+=("$id")
done < <(wpctl list audio sinks)

(( ${#SINKS[@]} > 0 )) || exit 0

wpctl set-default "${SINKS[$(( (INDEX + 1) % ${#SINKS[@]} ))]}"
