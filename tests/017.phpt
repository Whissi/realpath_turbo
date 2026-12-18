--TEST--
realpath_turbo: disabled link functions cannot create files (issue #18)
--SKIPIF--
<?php require 'skipif.inc';
--INI--
disable_functions=
realpath_turbo.disable_dangerous_functions=1
--FILE--
<?php
foreach (array('link', 'symlink') as $function) {
    $target = __FILE__ . '.' . $function;
    try {
        // PHP 5 and 7 warn, PHP 8 removes the function.
        @$function(__FILE__, $target);
    } catch (Error $error) {
        if (strpos($error->getMessage(), 'undefined function ' . $function) === false) {
            throw $error;
        }
    }
    var_dump(file_exists($target));
}
--CLEAN--
<?php
@unlink(__DIR__ . '/017.php.link');
@unlink(__DIR__ . '/017.php.symlink');
--EXPECT--
bool(false)
bool(false)
