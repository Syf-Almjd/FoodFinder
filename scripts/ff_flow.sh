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
snap(){ sleep 3; adb shell input keyevent KEYCODE_WAKEUP; adb shell svc power stayon true; echo "CLOCK $(adb shell date +%T | tr -d '\r') FOCUS $(adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | tr -d '\r' | cut -c1-90)"; adb shell screencap -p /sdcard/s_$1.png; adb pull /sdcard/s_$1.png "shots/flow_$1.png" >/dev/null 2>&1; echo "MD5 $1 $(md5sum shots/flow_$1.png | cut -c1-8) WAKE $(adb shell dumpsys power | grep -m1 mWakefulness= | tr -d '\r')"; echo "STEP $1 pid=$(adb shell pidof $P | tr -d '\r')"; dump | grep -o '\(text\|content-desc\)="[^"]\+"' | tr '\n' ' ' | cut -c1-500; echo; }
adb logcat -c
adb shell am force-stop $P
adb shell input keyevent 3; sleep 5
for t in 1 2 3 4; do adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; [ -n "$(adb shell pidof $P | tr -d '\r')" ] && break; done
sleep 6; dump >/dev/null; snap 1_home_light
SZ=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1); W=${SZ%x*}; H=${SZ#*x}
swp(){ adb shell input swipe $((W/2)) $((H*3/4)) $((W/2)) $((H/5)) 150; }
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do swp; done; sleep 2; snap 1b_home_scrolled
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do adb shell input swipe $((W/2)) $((H/5)) $((W/2)) $((H*3/4)) 100; done; sleep 1
tapby "EditText"; sleep 1; adb shell input text "pan"; sleep 1; adb shell input keyevent 66; sleep 4; snap 2_search_results
tapby "EditText"; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "zzqx"; adb shell input keyevent 66; sleep 4; snap 3_search_empty
tapby "EditText"; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "chicken"; adb shell input keyevent 66; sleep 5; snap 4_long_titles
for i in 1 2 3 4 5 6; do swp; done; sleep 2; snap 4b_results_end
for i in 1 2 3 4 5 6; do adb shell input swipe $((W/2)) $((H/5)) $((W/2)) $((H*3/4)) 100; done; tapby "EditText"; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6 7 8 9 10; do adb shell input keyevent 67; done; adb shell input keyevent 66; sleep 12
tapby " · "; snap 5_details_light
swp; swp; sleep 2; snap 5b_details_scrolled_light
for i in 1 2 3 4 5 6; do adb shell input swipe $((W/2)) $((H/5)) $((W/2)) $((H*3/4)) 100; done; sleep 1
tapby "Save meal"; sleep 1; tapby "Add all to list"; sleep 1; snap 6_added_light
adb shell input keyevent 4; sleep 2
tapby "List"; snap 7_list_light
for i in 1 2 3 4; do swp; done; sleep 2; snap 7b_list_end
tapby "Home"; sleep 1
tapby "Switch to dark"; sleep 2
snap 8_home_dark
tapby " · "; snap 9_details_dark
swp; swp; sleep 2; snap 9b_details_scrolled_dark
adb shell input keyevent 4; sleep 2
tapby "Saved"; snap 10_saved_dark
tapby "List"; snap 11_list_dark
adb shell cmd connectivity airplane-mode enable; sleep 4
adb shell am force-stop $P; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 22; dump >/dev/null
adb shell input tap $((W/2)) $((H*93/100)); sleep 3; snap 12_saved_offline
adb shell input tap $((W/2)) $((H*30/100)); sleep 4; snap 12b_saved_details_offline
swp; swp; sleep 2; snap 12c_saved_recipe_offline
adb shell input keyevent 4; sleep 2
adb shell input tap $((W*17/100)) $((H*93/100)); sleep 25; snap 13_home_offline
adb shell cmd connectivity airplane-mode disable
adb logcat -d > shots/flow_logcat.txt 2>/dev/null
echo "FLOW_FATAL=$(grep -c 'FATAL EXCEPTION' shots/flow_logcat.txt)"
for f in $(ls shots/flow_[0-9]*.png | sort); do echo "B64_BEGIN $f"; base64 -w0 "$f"; echo; echo "B64_END $f"; done
