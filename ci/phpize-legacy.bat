@echo off
rem PHP 7.4 and 8.0 leave the root module name undefined. Initialize it
rem as in PHP 8.1 so newer JScript engines include the root config.w32.
sed -i "s/var c, i, ok, n;/var c, i, ok, n = String();/" php-dev/script/phpize.js || exit /b 1
call php-dev\phpize.bat %*
exit /b %errorlevel%
