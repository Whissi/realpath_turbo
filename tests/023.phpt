--TEST--
realpath_turbo: allow two directory roots and deny their parent
--SKIPIF--
<?php require 'skipif.inc';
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
