#!/bin/bash
# Synthesizes the Nightmix sound library (27 loops) with ffmpeg: 24 s seamless mono AAC loops.
# Each sound is rendered 27 s long, then the last 3 s are equal-power crossfaded
# over the first 3 s so the loop point is inaudible.
set -euo pipefail

FF=/opt/homebrew/bin/ffmpeg
OUT="$1"
TMP="$(mktemp -d)"
LEN=24
FADE=3
TOTAL=$((LEN + FADE))
SR=44100

render() {
  local name="$1" graph="$2"
  "$FF" -hide_banner -loglevel error -y \
    -filter_complex "${graph},loudnorm=I=-18:TP=-1.5:LRA=6,aresample=${SR},aformat=channel_layouts=mono[out]" \
    -map "[out]" -t "$TOTAL" "$TMP/$name.wav"
  "$FF" -hide_banner -loglevel error -y -i "$TMP/$name.wav" \
    -filter_complex "[0:a]asplit[a][b];\
[a]atrim=0:${LEN},asetpts=PTS-STARTPTS,afade=t=in:st=0:d=${FADE}:curve=qsin[main];\
[b]atrim=${LEN}:${TOTAL},asetpts=PTS-STARTPTS,afade=t=out:st=0:d=${FADE}:curve=qsin,apad=whole_dur=${LEN}[tail];\
[main][tail]amix=inputs=2:normalize=0:dropout_transition=0[mix]" \
    -map "[mix]" -t "$LEN" -ac 1 -ar "$SR" -c:a aac -b:a 64k -movflags +faststart "$OUT/$name.m4a"
  printf '%-12s %s bytes\n' "$name" "$(stat -f%z "$OUT/$name.m4a")"
}

mkdir -p "$OUT"

render white-noise "anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.3:s=1,lowpass=f=9000"
render pink-noise  "anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.6:s=2"
render brown-noise "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=3"
render rain "anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.5:s=4,highpass=f=500,lowpass=f=6500,tremolo=f=0.5:d=0.25[hiss];\
anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.6:s=5,lowpass=f=300,volume=0.6[rumble];\
[hiss][rumble]amix=inputs=2:normalize=0"
render ocean "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=6,lowpass=f=1200,volume='0.55+0.45*sin(2*PI*t/12)':eval=frame[swell];\
anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.25:s=7,lowpass=f=3000,highpass=f=400,volume='0.35*(0.5+0.5*sin(2*PI*t/12-0.6))':eval=frame[wash];\
[swell][wash]amix=inputs=2:normalize=0"
render wind "anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.6:s=8,highpass=f=150,lowpass=f=1500,tremolo=f=0.125:d=0.6"
render fan "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.8:s=9,lowpass=f=2500[body];\
sine=f=120:r=${SR}:d=${TOTAL},volume=0.06[hum];\
[body][hum]amix=inputs=2:normalize=0"
render low-drone "sine=f=55:r=${SR}:d=${TOTAL}[a];sine=f=110.3:r=${SR}:d=${TOTAL},volume=0.5[b];sine=f=164.6:r=${SR}:d=${TOTAL},volume=0.25[c];\
[a][b][c]amix=inputs=3:normalize=0,volume='0.85+0.15*sin(2*PI*t/12)':eval=frame,lowpass=f=400"

# Rhythmic loops use periods that divide 24 s, so the crossfaded tail lands in phase with the start.
click() { echo "aevalsrc=exprs='if(lt(random(0)\,$1)\,random(1)*2-1\,0)':s=${SR}:d=${TOTAL}"; }

render heavy-rain "anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.7:s=10,highpass=f=300,lowpass=f=9000[hiss];\
anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=11,lowpass=f=400[rumble];\
[hiss][rumble]amix=inputs=2:normalize=0"
render rain-roof "anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.25:s=12,highpass=f=400,lowpass=f=5000[hiss];\
$(click 0.004),bandpass=f=2600:w=1800,volume=2.2[patter];\
[hiss][patter]amix=inputs=2:normalize=0"
render thunder "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=13,lowpass=f=180,volume='0.25+0.75*pow(max(0\,sin(2*PI*t/8))\,5)':eval=frame[roll];\
anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.3:s=14,highpass=f=600,lowpass=f=6000[rain];\
[roll][rain]amix=inputs=2:normalize=0"
render stream "anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.6:s=15,highpass=f=700,lowpass=f=4200,tremolo=f=6:d=0.35,tremolo=f=2.5:d=0.3"
render waterfall "anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.4:s=16,lowpass=f=5000,highpass=f=80[a];\
anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.8:s=17,lowpass=f=600[b];\
[a][b]amix=inputs=2:normalize=0"
render campfire "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.7:s=18,lowpass=f=450[roar];\
$(click 0.0012),highpass=f=1200,volume=2.5[crackle];\
[roar][crackle]amix=inputs=2:normalize=0"
render crickets "aevalsrc=exprs='0.22*sin(2*PI*4400*t)*gt(sin(2*PI*28*t)\,0)*lt(mod(t\,0.8)\,0.35)+0.15*sin(2*PI*4750*t)*gt(sin(2*PI*32*t)\,0)*lt(mod(t+0.3\,1.2)\,0.4)':s=${SR}:d=${TOTAL}[bugs];\
anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.4:s=19,lowpass=f=500[air];\
[bugs][air]amix=inputs=2:normalize=0"
render heartbeat "aevalsrc=exprs='sin(2*PI*52*t)*(exp(-22*mod(t\,0.96))+0.7*exp(-22*mod(t+0.68\,0.96)))':s=${SR}:d=${TOTAL},lowpass=f=180"
render clock "aevalsrc=exprs='(random(0)*2-1)*(exp(-350*mod(t\,2))+0.6*exp(-350*mod(t+1\,2)))':s=${SR}:d=${TOTAL},highpass=f=1400,lowpass=f=6000"
render train "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.8:s=20,lowpass=f=350[rumble];\
aevalsrc=exprs='(random(0)*2-1)*(exp(-60*mod(t\,1.2))+exp(-60*mod(t+1.0\,1.2)))':s=${SR}:d=${TOTAL},bandpass=f=900:w=700,volume=0.8[clack];\
[rumble][clack]amix=inputs=2:normalize=0"
render airplane "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=21,lowpass=f=700[body];\
anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.2:s=22,lowpass=f=1800[air];\
sine=f=180:r=${SR}:d=${TOTAL},volume=0.03[hum];\
[body][air][hum]amix=inputs=3:normalize=0"
render purr "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=23,lowpass=f=320,tremolo=f=24:d=0.85,volume='0.6+0.4*sin(2*PI*t/4)':eval=frame"
render singing-bowl "aevalsrc=exprs='(0.5*sin(2*PI*220*t)+0.3*sin(2*PI*528.7*t)+0.15*sin(2*PI*951*t))*exp(-0.45*mod(t\,8))':s=${SR}:d=${TOTAL}"
render chimes "aevalsrc=exprs='0.35*sin(2*PI*1046.5*t)*exp(-1.6*mod(t\,4))+0.3*sin(2*PI*1174.7*t)*exp(-1.6*mod(t+1.5\,6))+0.3*sin(2*PI*1568*t)*exp(-1.8*mod(t+0.7\,3))+0.25*sin(2*PI*1318.5*t)*exp(-1.6*mod(t+2.2\,8))':s=${SR}:d=${TOTAL}[bells];\
anoisesrc=d=${TOTAL}:c=pink:r=${SR}:a=0.25:s=24,highpass=f=150,lowpass=f=1200,tremolo=f=0.125:d=0.5[air];\
[bells][air]amix=inputs=2:normalize=0"
render delta-pulse "aevalsrc=exprs='0.5*sin(2*PI*180*t)*(0.5+0.5*sin(2*PI*2*t))+0.2*sin(2*PI*90*t)':s=${SR}:d=${TOTAL}"
render tone-528 "aevalsrc=exprs='(0.45*sin(2*PI*528*t)+0.25*sin(2*PI*264*t))*(0.75+0.25*sin(2*PI*t/8))':s=${SR}:d=${TOTAL}"
render deep-space "aevalsrc=exprs='(0.5*sin(2*PI*41*t)+0.35*sin(2*PI*61.7*t)+0.15*sin(2*PI*123*t))*(0.8+0.2*sin(2*PI*t/12))':s=${SR}:d=${TOTAL}[drone];\
anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.4:s=25,lowpass=f=250[dust];\
[drone][dust]amix=inputs=2:normalize=0"
render underwater "anoisesrc=d=${TOTAL}:c=brown:r=${SR}:a=0.9:s=26,lowpass=f=260,volume='0.7+0.3*sin(2*PI*t/6)':eval=frame[deep];\
$(click 0.0004),lowpass=f=900,volume=1.5[bubbles];\
[deep][bubbles]amix=inputs=2:normalize=0"
render hair-dryer "anoisesrc=d=${TOTAL}:c=white:r=${SR}:a=0.45:s=27,bandpass=f=1600:w=2400[air];\
sine=f=210:r=${SR}:d=${TOTAL},volume=0.05[motor];\
[air][motor]amix=inputs=2:normalize=0"

rm -rf "$TMP"
