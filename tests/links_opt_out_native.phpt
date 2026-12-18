--TEST--
realpath_turbo: preserve PHP link restrictions when the policy is off
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
disable_functions=link,touch
realpath_turbo.disable_dangerous_functions=0
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
var_dump(function_exists('link'), function_exists('symlink'), function_exists('touch'));
--EXPECT--
link,touch
bool(false)
bool(true)
bool(false)
