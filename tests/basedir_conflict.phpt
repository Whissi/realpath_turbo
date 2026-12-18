--TEST--
realpath_turbo: reject conflicting settings before script execution (#23)
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir="{PWD}/first"
realpath_turbo.open_basedir="{PWD}/second"
--FILE--
<?php
echo "unexpected script execution";
--EXPECTF--
Warning: %s: Both open_basedir and realpath_turbo.open_basedir are set. Clear open_basedir to use realpath_turbo.open_basedir. in %s on line %d

Warning: request_startup() for realpath_turbo module failed in %s on line %d
