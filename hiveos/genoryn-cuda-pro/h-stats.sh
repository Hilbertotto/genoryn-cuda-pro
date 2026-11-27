#!/usr/bin/env bash

gnr_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
. "$gnr_dir/h-manifest.conf"

gnr_log="$CUSTOM_LOG_BASENAME.log"
khs=0
stats=""
gnr_line=""

if [[ -r $gnr_log ]] && \
   (($(date +%s) - $(stat -c %Y "$gnr_log") < 60)); then
    gnr_line=$(tail -n 400 "$gnr_log" |
        grep -a '^{"' |
        grep -a '"event":"status"' |
        tail -n 1)
fi

if [[ -n $gnr_line ]] && jq -e . >/dev/null 2>&1 <<<"$gnr_line"; then

    stats=$(python3 - "$gnr_line" "$CUSTOM_VERSION" <<'PY'
import json
import subprocess
import sys

data = json.loads(sys.argv[1])
version = sys.argv[2]

raw = subprocess.check_output([
    "nvidia-smi",
    "--query-gpu=uuid,pci.bus_id,temperature.gpu,fan.speed,power.draw",
    "--format=csv,noheader,nounits"
], text=True, timeout=10)

hardware = {}

def number(value):
    try:
        return float(value)
    except ValueError:
        return None

for line in raw.splitlines():
    uuid, pci, temp, fan, power = [
        x.strip() for x in line.split(",")
    ]

    hardware[uuid.lower()] = {
        "bus": int(pci.split(":")[-2], 16),
        "temp": number(temp),
        "fan": number(fan),
        "power": number(power)
    }

hs = []
temps = []
fans = []
power = []
bus_numbers = []

for gpu in data.get("gpu_stats", []):
    uuid = (gpu.get("uuid") or "").lower()
    hw = hardware.get(uuid)

    if hw is None:
        continue

    hs.append(gpu["hashrate_hs"] / 1000)
    temps.append(hw["temp"])
    fans.append(hw["fan"])
    power.append(hw["power"])
    bus_numbers.append(hw["bus"])

result = {
    "hs": hs,
    "hs_units": "khs",
    "temp": temps,
    "fan": fans,
    "power": power,
    "bus_numbers": bus_numbers,
    "uptime": data.get("uptime_secs", 0),
    "ver": version,
    "ar": [
        data.get("accepted_shares", 0),
        data.get("rejected", 0)
    ],
    "algo": "kryptohash",
    "height": data.get("height", 0)
}

print(json.dumps(result, separators=(",", ":")))
PY
    )

    if [[ -n $stats ]]; then
        khs=$(jq -r '(.hs | add) // 0' <<<"$stats")
    fi
fi
