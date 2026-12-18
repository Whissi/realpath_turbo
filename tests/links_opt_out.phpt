--TEST--
realpath_turbo: both link operations work when the policy is off
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
disable_functions=
realpath_turbo.disable_dangerous_functions=0
--FILE--
<?php
var_dump(ini_get('disable_functions') === '');
$target = __FILE__ . '.tmp';
var_dump(link(__FILE__, $target));
var_dump(unlink($target));
$target = __FILE__ . '.sym';
var_dump(symlink(__FILE__, $target));
var_dump(unlink($target));
--CLEAN--
<?php
@unlink(__DIR__ . '/links_opt_out.php.tmp');
@unlink(__DIR__ . '/links_opt_out.php.sym');
--EXPECT--
bool(true)
bool(true)
bool(true)
bool(true)
bool(true)
