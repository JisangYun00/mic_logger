# bringup/*.sh 가 source 한다. 레포 루트에서 config/mic.env 를 읽고 PulseAudio 접속을 정한다.
set -a; . config/mic.env; set +a
. /opt/ros/noetic/setup.bash

# docker 컨테이너에는 PulseAudio 소켓이 없다 → 호스트 PulseAudio TCP (README 부록)
if [ -z "$PULSE_SERVER" ] && [ -f /.dockerenv ]; then
    PULSE_SERVER='tcp:127.0.0.1:4713'
fi
if [ -n "$PULSE_SERVER" ]; then
    hp=${PULSE_SERVER#tcp:}
    if ! (exec 3<>"/dev/tcp/${hp%:*}/${hp#*:}") 2>/dev/null; then
        echo "PulseAudio($PULSE_SERVER) 에 닿지 않는다. 호스트에서 TCP 모듈을 연다 (README 부록)." >&2
        exit 1
    fi
else
    unset PULSE_SERVER   # 빈 값이 export 되면 PulseAudio 가 기본 소켓을 안 찾는다
fi
if [ -n "$MIC_SOURCE" ]; then export PULSE_SOURCE="$MIC_SOURCE"; fi
