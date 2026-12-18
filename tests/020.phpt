--TEST--
realpath_turbo: Option realpath_turbo.open_basedir (set; without open_basedir set)
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
open_basedir=
realpath_turbo.open_basedir="/tmp/realpath_turbo-test"
--FILE--
<?php
var_dump(ini_get("realpath_turbo.open_basedir"));
var_dump(ini_get("open_basedir"));
$restricted = false;
set_error_handler(function ($severity, $message) use (&$restricted) {
    if (strpos($message, 'open_basedir restriction in effect') !== false) {
        $restricted = true;
    }
    return true;
});
var_dump(file_get_contents(__DIR__ . '/skipif.inc'));
restore_error_handler();
var_dump($restricted);
--EXPECT--
string(24) "/tmp/realpath_turbo-test"
string(24) "/tmp/realpath_turbo-test"
bool(false)
bool(true)
