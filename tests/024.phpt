--TEST--
realpath_turbo: a request cannot remove or widen the directory restriction
--SKIPIF--
<?php require 'skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir={PWD}
--FILE--
<?php
var_dump(@ini_set('realpath_turbo.open_basedir', ''));
var_dump(@ini_set('open_basedir', ''));
var_dump(@ini_set('open_basedir', dirname(__DIR__)));
var_dump(ini_get('open_basedir') === __DIR__);
var_dump(@file_get_contents(__DIR__ . '/../config.m4'));
--EXPECT--
bool(false)
bool(false)
bool(false)
bool(true)
bool(false)
