--TEST--
realpath_turbo: leave ordinary path caching intact when neither directory option is set
--SKIPIF--
<?php require 'skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir=
realpath_cache_size=4096K
--FILE--
<?php
clearstatcache(true);
$file = dirname(__DIR__) . '/config.m4';
var_dump(ini_get('open_basedir'), realpath($file) === $file);
var_dump(isset(realpath_cache_get()[$file]));
--EXPECT--
string(0) ""
bool(true)
bool(true)
