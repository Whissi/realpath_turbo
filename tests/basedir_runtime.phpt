--TEST--
realpath_turbo: reject runtime removal or widening of the restriction
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}/first"
--FILE--
<?php
var_dump(@ini_set('realpath_turbo.open_basedir', ''));
var_dump(@ini_set('open_basedir', ''));
var_dump(@ini_set('open_basedir', __DIR__));
var_dump(ini_get('open_basedir') === __DIR__ . '/first');
var_dump(@file_get_contents(__DIR__ . '/second/data.txt'));
--EXPECT--
bool(false)
bool(false)
bool(false)
bool(true)
bool(false)
