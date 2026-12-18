--TEST--
realpath_turbo: merge configured link functions without duplicating exact names
--SKIPIF--
<?php
require_once('skipif.inc');
--INI--
disable_functions="symlink, touch link,linkinfo,link,symlink"
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
foreach (array('link', 'symlink', 'touch', 'linkinfo') as $name) {
    var_dump(function_exists($name));
}
--EXPECT--
link,symlink,touch,linkinfo
bool(false)
bool(false)
bool(false)
bool(false)
