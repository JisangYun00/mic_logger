#!/usr/bin/env bash
# bag 의 /audio/audio 를 기본 출력으로 재생한다. 센서 토픽이 섞인 bag 도 된다.
#   bringup/play.sh [bag]     bag 을 안 주면 output/ 의 가장 최근 bag
bag=${1:+$(realpath "$1")}   # cd 전에, 사용자 위치 기준 절대 경로로
cd "$(dirname "$0")/.." || exit 1
. bringup/common.sh

bag=${bag:-$(ls -t "$PWD"/output/*/*.bag 2>/dev/null | head -1)}
if [ ! -f "$bag" ]; then
    echo "재생할 bag 이 없다: ${bag:-output/*/*.bag}" >&2
    exit 1
fi
echo "재생: $bag"
exec roslaunch launch/play.launch bag:="$bag" \
    format:="$MIC_FORMAT" sample_rate:="$MIC_RATE" channels:="$MIC_CHANNELS"
