#!/bin/bash
# Starts 1 goalie + 4 players + coach, each with its own RPC server on a random port
cd "$(dirname "$0")"
source venv/bin/activate
export APPIMAGE_EXTRACT_AND_RUN=1
trap 'kill $(jobs -p) 2>/dev/null' EXIT INT
python3 start.py --goalie --use-random-rpc-port &
sleep 2
for i in 1 2 3 4; do python3 start.py --player --use-random-rpc-port & sleep 2; done
python3 start.py --coach --use-random-rpc-port &
wait
