--TEST--
realpath_turbo: ignore repeated and trailing separators in disable_functions
--SKIPIF--
<?php require 'skipif.inc';
--INI--
disable_functions=" ,touch,,  linkinfo symlink , link, ,"
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
var_dump(function_exists('touch'), function_exists('linkinfo'));
--EXPECT--
link,symlink,touch,linkinfo
bool(false)
bool(false)
