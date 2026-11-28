#!/usr/bin/env bash
# 마이크를 rosbag 으로 녹음한다. Ctrl+C 로 끝낸다. roscore 가 없으면 roslaunch 가 띄운다.
#   bringup/record.sh   → output/<YYYYMMDD>/mic_<YYYY-MM-DD-HH-MM-SS>.bag  (/audio/audio, /audio/audio_info)
cd "$(dirname "$0")/.." || exit 1
. bringup/common.sh

out="$PWD/output/$(date +%Y%m%d)"
mkdir -p "$out"
exec roslaunch launch/record.launch out_dir:="$out" \
    format:="$MIC_FORMAT" sample_rate:="$MIC_RATE" channels:="$MIC_CHANNELS"
