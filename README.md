# 무선 마이크 rosbag 녹음·재생 가이드

데이터 로깅 때 음성(주행 중 상황 메모·코멘트)도 rosbag 에 함께 남기는 방법이다.
기준 환경은 랩오닉 Main PC(ROS 1 Noetic 네이티브 설치, Ubuntu 데스크톱 PulseAudio)와 DJI MIC MINI 다.

## 구성

```
mic_logger/
├── bringup/record.sh, play.sh   # 진입점 (common.sh: 설정 읽기·PulseAudio 접속)
├── launch/record.launch         # audio_capture + rosbag record
├── launch/play.launch           # audio_play + rosbag play
├── config/mic.env               # 마이크 입력 이름, 샘플레이트·채널·포맷
└── output/<YYYYMMDD>/mic_*.bag
```

## 1. 설치 (1회)

```bash
sudo apt install ros-noetic-audio-capture ros-noetic-audio-play \
    gstreamer1.0-plugins-ugly gstreamer1.0-pulseaudio libasound2-plugins
```

bag 을 열어보기만 하는 PC 에도 `ros-noetic-audio-common-msgs` 가 있어야 메시지를 읽는다.

## 2. 마이크 확인

우분투 **설정 → 소리 → 입력 장치**에서 녹음할 마이크를 고른다. 녹음은 시스템 기본 입력으로 한다.
특정 마이크로 고정하려면 `pactl list sources short` 의 이름을 `config/mic.env` 의 `MIC_SOURCE` 에 넣는다.

## 3. 녹음·재생

```bash
bringup/record.sh        # 말하고 Ctrl+C → output/<YYYYMMDD>/mic_<시각>.bag
bringup/play.sh          # 가장 최근 bag 재생 (bringup/play.sh <bag> 으로 다른 bag)
```

기존 로깅에 음성을 섞을 때는 녹음 노드만 띄우고, `rosbag record` 에 토픽 두 개를 더한다.

```bash
roslaunch audio_capture capture.launch device:=pulse sample_rate:=48000 channels:=2
rosbag record <기존 토픽들> /audio/audio /audio/audio_info
```

| 토픽 | 타입 | 내용 |
|---|---|---|
| `/audio/audio` | `audio_common_msgs/AudioData` | mp3 조각, 약 42 Hz, 약 58 MB/h |
| `/audio/audio_info` | `audio_common_msgs/AudioInfo` | 샘플레이트·채널·코덱. latched |

`AudioData` 에는 header 가 없어 bag 수신 시각만 남는다. 무선·USB·인코딩 지연은 재지 않았다. 상황 메모용으로는 충분하지만, 센서와 ms 단위로 맞추는 용도에는 쓰지 않는다.

## 4. 주의

- **`device:=pulse` 로 연다.** PulseAudio 가 USB 마이크를 점유해서 `hw:N,0` 으로 직접 열면 `Device is being used by another application` 이 난다.
- **재생이 안 들리면 기본 출력부터 본다.** 출력이 HDMI·광출력으로 잡혀 있을 수 있다. 소리 설정이나 `pactl set-default-sink <이름>` 으로 바꾼다.
- **`gstreamer: Could not get/set settings from/on resource`** 가 나면 마이크가 없는 것이다. 수신기 USB 연결과 전원을 확인한다. `pactl list sources short` 에 DJI 가 보여야 한다.
- 재생 끝의 `REQUIRED process [mic_play-3] has died!` 는 bag 이 끝나 launch 를 닫는 것이라 정상이다.
- bag 은 절대 경로로 넘긴다. 노드 cwd 가 `~/.ros` 라 상대 경로는 못 연다. `play.sh` 는 알아서 바꿔 넘긴다.

## 5. AutoHYU 에 넣을 때 (아직 반영 안 함)

- **브랜치**: `main` 에서 `feat/audio-logging` → PR `[MERGE] main <- feat/audio-logging` (CONTRIBUTING 1장)
- **고칠 곳** (코드 수정 없음. `autohyu_data_logger` 는 ShapeShifter 로 구독해서 어떤 타입이든 기록한다):
  - `config/tools/common/lab_ioniq5.env`: `MIC_SOURCE` 추가
  - `config/tools/bsw_launch_manager/lab_ioniq5.yaml`: 위 `capture.launch` 명령으로 노드 카드 추가 → `check_nodes.py` 점검
  - `config/tools/autohyu_data_logger/data_trigger.ini`: `logged_topics` 에 `/audio/audio, /audio/audio_info`
- **정할 것**: `data_trigger.ini` 는 차량 공용이라 tcar 로거 화면에도 0 Hz 로 보인다.

## 부록: docker 개발 PC 에서 시험할 때

컨테이너에는 PulseAudio 소켓이 없다. 그래서 호스트 PulseAudio 를 TCP 로 연다. 재부팅하면 다시 열어야 한다.
`bringup/common.sh` 는 컨테이너 안이면 `tcp:127.0.0.1:4713` 을 쓴다(`network_mode: host` 필요).

```bash
# 호스트에서
pactl load-module module-native-protocol-tcp auth-ip-acl=127.0.0.1
# 컨테이너는 위 1장 apt 목록을 설치 (sudo 없이)
```
