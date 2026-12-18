<?php
$file = __DIR__ . DIRECTORY_SEPARATOR . 'value.inc';
clearstatcache(true);
echo 'include=', require_once($file), "\n";
$cache = realpath_cache_get();
echo 'cached=', isset($cache[$file]) && $cache[$file]['realpath'] === $file ? 'yes' : 'no', "\n";

$outside = dirname(__DIR__) . DIRECTORY_SEPARATOR . 'second' . DIRECTORY_SEPARATOR . 'data.txt';
echo 'resolved=', @realpath($outside) === $outside ? 'yes' : 'no', "\n";
$restricted = false;
set_error_handler(function ($severity, $message) use (&$restricted) {
    if (strpos($message, 'open_basedir restriction in effect') !== false) {
        $restricted = true;
    }
    return true;
});
$data = file_get_contents($outside);
restore_error_handler();
if ($restricted && $data === false) {
    echo "outside=denied\n";
} elseif (!$restricted && str_replace("\r\n", "\n", $data) === "second\n") {
    echo "outside=read\n";
} else {
    echo "unexpected read result\n";
}
