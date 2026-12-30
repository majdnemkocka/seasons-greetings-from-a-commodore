#!/bin/sh
# hang.sh program.prg|lemez.d64 ki.wav masodperc : valos ideju hangfelvetel
timeout $(($3 + 25)) xvfb-run -a x64sc -default -pal -sounddev wav -soundarg "$2" -soundrate 48000 -limitcycles $(($3 * 985248)) -autostartprgmode 1 -autostart "$1" >/dev/null 2>&1; ls -l "$2"
