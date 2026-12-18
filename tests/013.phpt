--TEST--
realpath_turbo: Option realpath_turbo.disable_dangerous_functions (enabled; without disable_functions set)
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
disable_functions=
realpath_turbo.disable_dangerous_functions=1
--FILE--
<?php
var_dump(ini_get("realpath_turbo.disable_dangerous_functions"));
var_dump(ini_get("disable_functions"));
var_dump(function_exists("link"), function_exists("symlink"));
--EXPECT--
string(1) "1"
string(12) "link,symlink"
bool(false)
bool(false)
