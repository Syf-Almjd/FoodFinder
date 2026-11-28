#!/bin/bash
# FoodFinder UI flow on the emulator. Finds controls by their text through uiautomator, so a layout change does not break it.
# Search, open a dish, add it to the list, open the list, switch to dark (with the reveal), open Saved. No ad taps.
P=com.mjd.foodfinder; mkdir -p shots
dump(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml; }
# tapby <substring> : taps the first node whose text or content-desc contains the substring
tapby(){ dump | python3 -c "
import re,sys
x=sys.stdin.read(); k=sys.argv[1]
for n in re.findall(r'<node [^>]*>',x):
    t=re.search(r'text=\"([^\"]*)\"',n); d=re.search(r'content-desc=\"([^\"]*)\"',n); b=re.search(r'bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"',n)
    c=re.search(r'class=\"([^\"]*)\"',n); s=(t.group(1) if t else '')+'|'+(d.group(1) if d else '')+'|'+(c.group(1) if c else '')
    if k in s and b:
        a=[int(v) for v in b.groups()]; print((a[0]+a[2])//2,(a[1]+a[3])//2); break
" "$1" | { read X Y; if [ -n "$X" ]; then adb shell input tap $X $Y; echo "TAP '$1' at $X,$Y"; else echo "NOT FOUND '$1'"; fi; }; }
snap(){ sleep 3; echo "CLOCK $(adb shell date +%T | tr -d '\r') FOCUS $(adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | tr -d '\r' | cut -c1-90)"; adb exec-out screencap -p > "shots/flow_$1.png"; echo "STEP $1 pid=$(adb shell pidof $P | tr -d '\r')"; dump | grep -o '\(text\|content-desc\)="[^"]\+"' | tr '\n' ' ' | cut -c1-500; echo; }
adb logcat -c
adb shell am force-stop $P
adb shell input keyevent 3; sleep 5
for t in 1 2 3 4; do adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; [ -n "$(adb shell pidof $P | tr -d '\r')" ] && break; done
sleep 6; dump >/dev/null; snap 1_home_light
tapby "EditText"; sleep 1; adb shell input text "pan"; sleep 1; adb shell input keyevent 66; sleep 4; snap 2_search_results
for i in 1 2 3; do adb shell input keyevent 67; done; adb shell input text "zzqx"; adb shell input keyevent 66; snap 3_search_empty
for i in 1 2 3 4; do adb shell input keyevent 67; done; adb shell input text "carbonara"; adb shell input keyevent 66; sleep 5; snap 4_long_titles
for i in 1 2 3 4 5 6 7 8 9; do adb shell input keyevent 67; done; adb shell input keyevent 66; sleep 12
tapby " · "; snap 5_details_light
tapby "Save meal"; sleep 1; tapby "Add all to list"; sleep 1; snap 6_added_light
adb shell input keyevent 4; sleep 2
tapby "List"; snap 7_list_light
tapby "Home"; sleep 1
command -v ffmpeg >/dev/null || sudo apt-get install -y -qq ffmpeg >/dev/null 2>&1
adb shell "screenrecord --time-limit 6 /sdcard/r.mp4" & RP=$!
sleep 1; tapby "Switch to dark"; wait $RP
adb pull /sdcard/r.mp4 shots/r.mp4 >/dev/null 2>&1
mkdir -p shots/rv; ffmpeg -loglevel error -y -i shots/r.mp4 -vf "fps=8,scale=216:-1" shots/rv/rv_%02d.png; echo "REVEAL_FRAMES=$(ls shots/rv | wc -l)"
snap 8_home_dark
tapby " · "; snap 9_details_dark
adb shell input keyevent 4; sleep 2
tapby "Saved"; snap 10_saved_dark
tapby "List"; snap 11_list_dark
adb shell cmd connectivity airplane-mode enable; sleep 4
adb shell am force-stop $P; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; dump >/dev/null
tapby "Saved"; snap 12_saved_offline
tapby "Home"; sleep 25; snap 13_home_offline
adb shell cmd connectivity airplane-mode disable
adb logcat -d > shots/flow_logcat.txt 2>/dev/null
echo "FLOW_FATAL=$(grep -c 'FATAL EXCEPTION' shots/flow_logcat.txt)"
for f in $(ls shots/flow_*.png | sort); do ffmpeg -loglevel error -y -i "$f" -vf scale=720:-1 "${f%.png}_s.png"; echo "B64_BEGIN ${f%.png}_s.png"; base64 -w0 "${f%.png}_s.png"; echo; echo "B64_END $f"; done
for f in $(ls shots/rv/*.png | sort); do echo "B64_BEGIN $f"; base64 -w0 "$f"; echo; echo "B64_END $f"; done
