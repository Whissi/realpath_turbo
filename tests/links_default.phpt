--TEST--
realpath_turbo: link functions are disabled by default (#18)
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
disable_functions=
--FILE--
<?php
echo ini_get('realpath_turbo.disable_dangerous_functions'), "\n";
echo ini_get('disable_functions'), "\n";
foreach (array('link', 'symlink') as $function) {
    $target = __FILE__ . '.' . $function;
    $reason = 'unexpected result';
    set_error_handler(function ($severity, $message) use (&$reason) {
        if (strpos($message, 'has been disabled') !== false) {
            $reason = 'disabled';
            return true;
        }
        return false;
    });
    try {
        $function(__FILE__, $target);
    } catch (Error $error) {
        if (strpos($error->getMessage(), 'undefined function ' . $function) === false) {
            throw $error;
        }
        $reason = 'disabled';
    }
    restore_error_handler();
    echo $function, '=', $reason, "\n";
    var_dump(function_exists($function), file_exists($target));
}
--CLEAN--
<?php
@unlink(__DIR__ . '/links_default.php.link');
@unlink(__DIR__ . '/links_default.php.symlink');
--EXPECT--
1
link,symlink
link=disabled
bool(false)
bool(false)
symlink=disabled
bool(false)
bool(false)
