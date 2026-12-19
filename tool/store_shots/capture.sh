#!/bin/zsh
# Raw simulator captures for the App Store set, one debug build for all.
# Usage: capture.sh OUT [locale ...] [-- shot ...]
# Needs a debug simulator build installed (flutter build ios --simulator --debug).
# Each launch writes StoreShot settings to the app's tmp/store_shot.env;
# only TZ goes through SIMCTL_CHILD_* (native code reads it).
set -u
OUT=$1; shift
S=${SIM:-2A97B0FC-6CA5-4DCC-B9BB-A77DB02AC885}
APP=com.osmyildiz.digitalminaret
locs=(); shots=()
while (( $# )); do [[ $1 == -- ]] && { shift; shots=("$@"); break; }; locs+=$1; shift; done
(( ${#locs} )) || locs=(en tr ar fr id ur fa ja)
(( ${#shots} )) || shots=(ring_walk ring_dhikr ring_sink imsakiye kadir home_night home_day home_ramadan qibla adhan calculation language)

typeset -A CITY TZS
CITY=(en "40.7128,-74.0060,New York,US"   tr "41.0082,28.9784,İstanbul,TR"
      ar "21.4225,39.8262,مكة المكرمة,SA" fr "48.8566,2.3522,Paris,FR"
      id "-6.2088,106.8456,Jakarta,ID"     ur "31.5204,74.3587,لاہور,PK"
      fa "35.6892,51.3890,تهران,IR"        ja "35.6762,139.6503,東京,JP")
TZS=(en America/New_York tr Europe/Istanbul ar Asia/Riyadh fr Europe/Paris
     id Asia/Jakarta ur Asia/Karachi fa Asia/Tehran ja Asia/Tokyo)

DATA=$(xcrun simctl get_app_container $S $APP data)
mkdir -p "$DATA/tmp"

shot() { # loc name now screen holy wait
  local loc=$1 name=$2 now=$3 scr=$4 holy=$5 wait=$6
  local hm=${now#*T}
  if [[ $loc == en ]]; then
    local h=${hm%%:*} m=${hm#*:}; h=$((10#$h % 12)); (( h == 0 )) && h=12; hm="$h:$m"
  fi
  xcrun simctl terminate $S $APP 2>/dev/null
  xcrun simctl status_bar $S override --time "$hm" --batteryState charged \
    --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4 >/dev/null
  # Dart on iOS does not see SIMCTL_CHILD_* variables: StoreShot reads this file.
  printf 'SHOT_LOCALE=%s\nSHOT_CITY=%s\nSHOT_NOW=%s\nSHOT_SCREEN=%s\nSHOT_HOLY=%s\n' \
    $loc "${CITY[$loc]}" $now $scr "$holy" > "$DATA/tmp/store_shot.env"
  SIMCTL_CHILD_TZ=${TZS[$loc]} xcrun simctl launch $S $APP >/dev/null
  sleep $wait
  mkdir -p $OUT/$loc
  xcrun simctl io $S screenshot $OUT/$loc/$name.png >/dev/null 2>&1 && echo "$loc/$name"
}

for loc in $locs; do
  for s in $shots; do
    case $s in
      ring_walk)    shot $loc $s 2027-01-21T05:52 ring:sabah:walk "" 11 ;;
      ring_dhikr)   shot $loc $s 2027-01-21T04:40 ring:tahajjud:dhikr "" 9 ;;
      ring_sink)    shot $loc $s 2027-01-21T05:52 ring:sabah:sink "" 9 ;;
      imsakiye)     shot $loc $s 2027-02-17T16:20 imsakiye "" 9 ;;
      kadir)        shot $loc $s 2027-03-05T21:10 home 2027-03-05 15 ;;
      home_night)   shot $loc $s 2027-01-20T20:30 home "" 14 ;;
      home_day)     shot $loc $s 2027-01-20T13:10 home "" 9 ;;
      home_ramadan) shot $loc $s 2027-03-02T20:30 home "" 9 ;;
      qibla)        shot $loc $s 2027-01-20T20:30 qibla "" 9 ;;
      adhan)        shot $loc $s 2027-01-20T20:30 adhan "" 9 ;;
      calculation)  shot $loc $s 2027-01-20T20:30 calculation "" 9 ;;
      language)     shot $loc $s 2027-01-20T20:30 language "" 9 ;;
      alarm)        shot $loc $s 2027-01-20T21:30 alarm "" 9 ;;
    esac
  done
done
rm -f "$DATA/tmp/store_shot.env"
xcrun simctl status_bar $S clear
