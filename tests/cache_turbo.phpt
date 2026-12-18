--TEST--
realpath_turbo: cache the included file and enforce realpath_turbo.open_basedir
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}/first"
realpath_cache_size=4096K
--FILE--
<?php
var_dump(ini_get('open_basedir') === __DIR__ . '/first');
var_dump(ini_get('realpath_turbo.open_basedir') === __DIR__ . '/first');
require __DIR__ . '/first/cache_probe.inc';
--EXPECT--
bool(true)
bool(true)
include=loaded
cached=yes
resolved=no
outside=denied
