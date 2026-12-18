--TEST--
realpath_turbo: with both paths unset, ordinary reads and caching work
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir=
realpath_cache_size=4096K
--FILE--
<?php
var_dump(ini_get('open_basedir') === '');
var_dump(ini_get('realpath_turbo.open_basedir') === '');
require __DIR__ . '/first/cache_probe.inc';
--EXPECT--
bool(true)
bool(true)
include=loaded
cached=yes
resolved=yes
outside=read
