--TEST--
realpath_turbo: cache an allowed file while enforcing the configured directory
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
open_basedir=
realpath_turbo.open_basedir={PWD}
realpath_cache_size=4096K
--FILE--
<?php
clearstatcache(true);
$file = __DIR__ . '/skipif.inc';
var_dump(realpath($file) === $file);
$cache = realpath_cache_get();
var_dump(isset($cache[$file]) && $cache[$file]['realpath'] === $file);
var_dump(@realpath(__DIR__ . '/../config.m4'));
--EXPECT--
bool(true)
bool(true)
bool(false)
