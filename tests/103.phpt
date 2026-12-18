--TEST--
realpath_turbo: respect a zero realpath_cache_size
--SKIPIF--
<?php require 'skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir={PWD}
realpath_cache_size=0
--FILE--
<?php
$file = __DIR__ . '/skipif.inc';
var_dump(realpath($file) === $file);
var_dump(realpath_cache_size());
var_dump(@realpath(__DIR__ . '/../config.m4'));
--EXPECT--
bool(true)
int(0)
bool(false)
