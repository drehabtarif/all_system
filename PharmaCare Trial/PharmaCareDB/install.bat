echo off
cls
 
echo Configure Database ...

copy NUL "%~dp0my.ini"
echo [client] > "%~dp0my.ini"
echo port = 3307 >> "%~dp0my.ini"
echo default-character-set=utf8 >> "%~dp0my.ini"

echo [mysql] >> "%~dp0my.ini"
echo default-character-set=utf8 >> "%~dp0my.ini"

echo [mysqld] >> "%~dp0my.ini"
echo port = 3307 >> "%~dp0my.ini"
echo basedir="%~dp0" >> "%~dp0my.ini"
echo datadir="%~dp0data\" >> "%~dp0my.ini"
echo default-storage-engine=InnoDB >> "%~dp0my.ini"
echo character-sets-dir="%~dp0share\" >> "%~dp0my.ini"

"%~dp0bin\mysqld" --install PetraPharmaCareMySQL --defaults-file="%~dp0my.ini"
net start PetraPharmaCareMySQL
"%~dp0bin\mysqladmin" -u root password dhvfds,u

echo Database Server Configured Successfully

echo Recover Database ...

"%~dp0bin\mysql" -u root -pdhvfds,u --port 3307 --default-character-set=utf8 < "%~dp0DB\PharmaCareDB.sql"

echo Database Recovered Successfully...
certutil.exe -addstore root "%~dp0ISalescer.cer"
"%~dp0bin\mysql" -u root -pdhvfds,u -P 3307 -e "GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' Identified by 'dhvfds,u' WITH GRANT OPTION;
FLUSH PRIVILEGES;"

echo on