#!/usr/bin/env bash

hidden=0

niri msg event-stream | while IFS= read -r event; do
    case "$event" in
        *"Overview toggled: true"*)
            if [ "$hidden" -eq 0 ]; then
                pkill -SIGUSR1 -x .waybar-wrapped
                hidden=1
            fi
            ;;
        *"Overview toggled: false"*)
            if [ "$hidden" -eq 1 ]; then
                pkill -SIGUSR1 -x .waybar-wrapped
                hidden=0
            fi
            ;;
    esac
done
