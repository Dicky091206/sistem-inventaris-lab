#!/bin/sh
# Uji otomatis (di luar proyek NetBeans). Argumen "gui" menambah uji layar (butuh display/xvfb-run).
cd "$(dirname "$0")"
./build.sh || exit 1
rm -rf build/uji && mkdir -p build/uji build/shots
javac --release 17 -encoding UTF-8 -cp build/classes -d build/uji uji/lab/*.java || exit 1
if [ "$1" = "gui" ]; then
  exec xvfb-run -a java -Dfoto.dir=build/shots -cp build/classes:build/uji lab.SelfTest gui
else
  exec java -Djava.awt.headless=true -Dfoto.dir=build/shots -cp build/classes:build/uji lab.SelfTest
fi
