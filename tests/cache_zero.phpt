--TEST--
realpath_turbo: a zero cache size keeps restrictions active without caching
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}/first"
realpath_cache_size=0
--FILE--
<?php
var_dump(ini_get('open_basedir') === __DIR__ . '/first');
var_dump(ini_get('realpath_turbo.open_basedir') === __DIR__ . '/first');
require __DIR__ . '/first/cache_probe.inc';
var_dump(realpath_cache_size());
--EXPECT--
bool(true)
bool(true)
include=loaded
cached=no
resolved=no
outside=denied
int(0)
