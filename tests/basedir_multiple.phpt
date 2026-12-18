--TEST--
realpath_turbo: allow both configured roots and deny their parent
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}/first:{PWD}/second"
--FILE--
<?php
echo file_get_contents(__DIR__ . '/first/data.txt');
echo file_get_contents(__DIR__ . '/second/data.txt');
var_dump(@file_get_contents(__DIR__ . '/skipif.inc'));
--EXPECT--
first
second
bool(false)
