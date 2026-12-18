--TEST--
realpath_turbo: clear and repopulate the realpath cache
--SKIPIF--
<?php require 'skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir={PWD}
realpath_cache_size=4096K
--FILE--
<?php
$file = __DIR__ . '/skipif.inc';
for ($i = 0; $i < 2; $i++) {
    clearstatcache(true);
    var_dump(isset(realpath_cache_get()[$file]));
    realpath($file);
    var_dump(isset(realpath_cache_get()[$file]));
}
--EXPECT--
bool(false)
bool(true)
bool(false)
bool(true)
