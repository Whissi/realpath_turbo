--TEST--
realpath_turbo: Option realpath_turbo.disable_dangerous_functions (disabled; with disable_functions set)
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
disable_functions=date
realpath_turbo.disable_dangerous_functions=0
--FILE--
<?php
var_dump(ini_get("realpath_turbo.disable_dangerous_functions"));
var_dump(ini_get("disable_functions"));

var_dump(function_exists("date"));
$target = __FILE__ . ".link";
var_dump(link(__FILE__, $target));
var_dump(unlink($target));
var_dump(symlink(__FILE__, $target));
var_dump(unlink($target));
--CLEAN--
<?php
@unlink(__DIR__ . '/010.php.link');
--EXPECT--
string(1) "0"
string(4) "date"
bool(false)
bool(true)
bool(true)
bool(true)
bool(true)
