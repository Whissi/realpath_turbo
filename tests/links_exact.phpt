--TEST--
realpath_turbo: leave the exact link-only list unchanged
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
realpath_turbo.disable_dangerous_functions=1
disable_functions="link,symlink"
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
foreach (array('link', 'symlink') as $function) {
    var_dump(function_exists($function));
}
--EXPECT--
link,symlink
bool(false)
bool(false)
