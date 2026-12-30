#!/bin/sh
# Build tanpa NetBeans (butuh JDK 17+). Hasil sama dengan Clean and Build di NetBeans:
# build/classes dan dist/LabInventory.jar. Driver JDBC TIDAK dibundel: letakkan jar-nya di folder lib/.
cd "$(dirname "$0")"
rm -rf build dist && mkdir -p build/classes dist
javac --release 17 -encoding UTF-8 -d build/classes $(find src -name "*.java") || exit 1
printf 'Manifest-Version: 1.0\nMain-Class: lab.Main\n' > build/MANIFEST.MF
jar cfm dist/LabInventory.jar build/MANIFEST.MF -C build/classes lab
echo "OK: dist/LabInventory.jar"
