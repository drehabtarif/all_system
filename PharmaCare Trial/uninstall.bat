echo off
net stop PetraPharmaCareMySQL
SC delete "PetraPharmaCareMySQL"

move "%~dp0PharmaCareDB/data" "%~dp0/data"
rename "%~dp0data" "data_%time:~0,2%%time:~3,2%-%DATE:/=%"
RD /S /Q "%~dp0PharmaCareDB"
RD /S /Q "%~dp0PharmaCare"

echo on