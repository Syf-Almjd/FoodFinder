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
snap(){ sleep 3; adb exec-out screencap -p > "shots/flow_$1.png"; echo "STEP $1 pid=$(adb shell pidof $P | tr -d '\r')"; dump | grep -o '\(text\|content-desc\)="[^"]\+"' | tr '\n' ' ' | cut -c1-500; echo; }
adb logcat -c
adb shell am force-stop $P
adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 14; dump >/dev/null; snap 1_home_light
tapby "EditText"; sleep 1; adb shell input text "pan"; sleep 1; adb shell input keyevent 66; snap 2_search_light
tapby " · "; snap 3_details_light
tapby "Add all to list"; sleep 1; tapby "Save meal"; snap 4_added_light
adb shell input keyevent 4; sleep 2
tapby "List"; snap 5_list_light
tapby "Home"; sleep 1
tapby "Switch to dark"; adb exec-out screencap -p > shots/flow_6_reveal_midway.png; adb exec-out screencap -p > shots/flow_6_reveal_b.png; snap 6_home_dark
tapby " · "; snap 7_details_dark
adb shell input keyevent 4; sleep 2
tapby "List"; snap 8_list_dark
tapby "Saved"; snap 9_saved_dark
adb logcat -d > shots/flow_logcat.txt 2>/dev/null
echo "FLOW_FATAL=$(grep -c 'FATAL EXCEPTION' shots/flow_logcat.txt)"
for f in $(ls shots/flow_*.png | sort); do echo "B64_BEGIN $f"; base64 -w0 "$f"; echo; echo "B64_END $f"; done
