--TEST--
realpath_turbo: add both functions to an existing list
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
open_basedir=
realpath_turbo.open_basedir="{PWD}"
realpath_turbo.disable_dangerous_functions=1
disable_functions="touch"
--FILE--
<?php
var_dump(ini_get('open_basedir') === __DIR__);
echo ini_get('disable_functions'), "\n";
foreach (array('link', 'symlink', 'touch') as $function) {
    var_dump(function_exists($function));
}
--EXPECT--
bool(true)
link,symlink,touch
bool(false)
bool(false)
bool(false)
