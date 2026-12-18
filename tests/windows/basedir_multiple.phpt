--TEST--
realpath_turbo: separate Windows roots with a semicolon
--SKIPIF--
<?php
if (PATH_SEPARATOR !== ';') die('skip Windows only');
require dirname(__DIR__) . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}/../first;{PWD}/../second"
--FILE--
<?php
echo file_get_contents(dirname(__DIR__) . '/first/data.txt');
echo file_get_contents(dirname(__DIR__) . '/second/data.txt');
var_dump(@file_get_contents(dirname(__DIR__) . '/skipif.inc'));
--EXPECT--
first
second
bool(false)
