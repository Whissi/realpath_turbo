--TEST--
realpath_turbo: both link functions are available when the policy is off
--SKIPIF--
<?php require __DIR__ . '/skipif.inc';
--INI--
disable_functions=
realpath_turbo.disable_dangerous_functions=0
--FILE--
<?php
var_dump(ini_get('disable_functions') === '');
$target = __FILE__ . '.tmp';
var_dump(link(__FILE__, $target));
var_dump(unlink($target));
$target = __FILE__ . '.sym';
var_dump(function_exists('symlink'));
// Windows can deny symlink creation even when PHP exposes the function.
$denied = false;
set_error_handler(function ($severity, $message) use (&$denied) {
    $denied = PHP_OS === 'WINNT' && $severity === E_WARNING
        && $message === 'symlink(): Permission denied';
    return $denied;
});
$created = symlink(__FILE__, $target);
restore_error_handler();
var_dump($created ? unlink($target) : $denied);
--CLEAN--
<?php
@unlink(__DIR__ . '/links_opt_out.php.tmp');
@unlink(__DIR__ . '/links_opt_out.php.sym');
--EXPECT--
bool(true)
bool(true)
bool(true)
bool(true)
bool(true)
