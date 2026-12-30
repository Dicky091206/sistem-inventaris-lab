@echo off
cd /d "%~dp0"
if not exist dist\LabInventory.jar (
  echo Jalankan Clean and Build di NetBeans dulu, atau ./build.sh
  pause
  exit /b 1
)
java -Dlab.data=data -jar dist\LabInventory.jar
