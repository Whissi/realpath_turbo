--TEST--
realpath_turbo: resolve the same path again after clearing the cache
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}"
realpath_cache_size=4096K
--FILE--
<?php
$file = __DIR__ . DIRECTORY_SEPARATOR . 'first' . DIRECTORY_SEPARATOR . 'data.txt';
for ($i = 0; $i < 2; $i++) {
    clearstatcache(true);
    var_dump(isset(realpath_cache_get()[$file]));
    var_dump(realpath($file) === $file);
    var_dump(isset(realpath_cache_get()[$file]));
}
--EXPECT--
bool(false)
bool(true)
bool(true)
bool(false)
bool(true)
bool(true)
