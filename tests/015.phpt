--TEST--
realpath_turbo: preserve a disable_functions list containing just the two link functions
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
disable_functions=link,symlink
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
var_dump(function_exists('link'), function_exists('symlink'));
--EXPECT--
link,symlink
bool(false)
bool(false)
