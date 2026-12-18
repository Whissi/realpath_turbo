--TEST--
realpath_turbo: handle duplicates, separators and similar names
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
realpath_turbo.disable_dangerous_functions=1
disable_functions=" ,symlink, touch,,link  linkinfo,link,symlink, ,"
--FILE--
<?php
echo ini_get('disable_functions'), "\n";
foreach (array('link', 'symlink', 'touch', 'linkinfo') as $function) {
    var_dump(function_exists($function));
}
--EXPECT--
link,symlink,touch,linkinfo
bool(false)
bool(false)
bool(false)
bool(false)
