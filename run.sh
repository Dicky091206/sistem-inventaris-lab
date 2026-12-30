#!/bin/sh
# Menjalankan aplikasi (build dulu dengan ./build.sh bila dist/LabInventory.jar belum ada).
# Data disimpan di folder ./data (ubah: LAB_DATA=/path ./run.sh)
cd "$(dirname "$0")"
[ -f dist/LabInventory.jar ] || ./build.sh || exit 1
exec java -Dlab.data="${LAB_DATA:-data}" -jar dist/LabInventory.jar
