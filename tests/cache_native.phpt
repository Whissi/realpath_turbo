--TEST--
realpath_turbo: native open_basedir restricts reads and turns caching off
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir="{PWD}/first"
realpath_turbo.open_basedir=
realpath_cache_size=4096K
--FILE--
<?php
var_dump(ini_get('open_basedir') === __DIR__ . '/first');
var_dump(ini_get('realpath_turbo.open_basedir') === '');
require __DIR__ . '/first/cache_probe.inc';
--EXPECT--
bool(true)
bool(true)
include=loaded
cached=no
resolved=no
outside=denied
