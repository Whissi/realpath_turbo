--TEST--
realpath_turbo: module metadata and phpinfo output (#1)
--FILE--
<?php
var_dump(extension_loaded('realpath_turbo'));
var_dump((bool) phpversion('realpath_turbo'));
ob_start();
phpinfo(INFO_MODULES);
$info = ob_get_clean();
var_dump(strpos($info, 'realpath_turbo support') !== false);
--EXPECT--
bool(true)
bool(true)
bool(true)
