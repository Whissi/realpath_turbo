--TEST--
realpath_turbo: Option realpath_turbo.open_basedir (set; with open_basedir already set)
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
open_basedir="/tmp/previous-value"
realpath_turbo.open_basedir="/tmp/realpath_turbo-test"
--FILE--
<?php
var_dump(ini_get("realpath_turbo.open_basedir"));
var_dump(ini_get("open_basedir"));
--EXPECTF--
Warning: %s: Both open_basedir and realpath_turbo.open_basedir are set. Clear open_basedir to use realpath_turbo.open_basedir. in %s on line %d

Warning: request_startup() for realpath_turbo module failed in %s on line %d
