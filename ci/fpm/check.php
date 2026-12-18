<?php
if (PHP_SAPI === 'fpm-fcgi') {
    // Read the worker's settings without OPcache folding literal ini_get() calls.
    $ini = ini_get_all(null, false);
    $pool = (int) getenv('POOL');
    $file = "/work/pool$pool/data";
    $other = '/work/pool' . (1 - $pool) . '/data';
    $warm = isset(realpath_cache_get()[$file]);
    echo json_encode(array(
        'pid' => getmypid(),
        'warm' => $warm,
        'data' => file_get_contents($file),
        'cached' => isset(realpath_cache_get()[$file]),
        'other' => @file_get_contents($other),
        'opcache' => opcache_is_script_cached(__FILE__),
        'policy' => $ini['realpath_turbo.disable_dangerous_functions'],
        'disabled' => $ini['disable_functions'],
        'link' => function_exists('link'),
        'symlink' => function_exists('symlink'),
        'touch' => function_exists('touch'),
        'basedir' => $ini['open_basedir']
    ));
    exit;
}

require '/work/fcgi.inc';
function requestBody($socket, $script)
{
    $client = class_exists('FPM\FastCGI\Client')
        ? new FPM\FastCGI\Client($socket, 0, new FPM\FastCGI\StreamTransport())
        : new Adoy\FastCGI\Client($socket, 0);
    $response = $client->request(array(
        'REQUEST_METHOD' => 'GET',
        'SCRIPT_FILENAME' => $script
    ), '');
    $body = explode("\r\n\r\n", $response, 2);
    if (!isset($body[1])) {
        throw new RuntimeException("Invalid FastCGI response: " . $response);
    }
    return $body[1];
}

$startup = $argv[1];
$opcache = $argv[2];
$status = 0;
foreach (array(0, 1) as $pool) {
    $socket = "unix:///work/$pool.sock";
    $pid = null;
    for ($request = 1; $request <= 2; $request++) {
        $response = requestBody($socket, __FILE__);
        $case = "startup=$startup pool=$pool opcache=$opcache request=$request";
        $actual = json_decode($response, true);
        if ($request === 1 && isset($actual['pid'])) {
            $pid = $actual['pid'];
        }
        $expected = array(
            'pid' => $pid,
            'warm' => $request > 1,
            'data' => (string) $pool,
            'cached' => true,
            'other' => false,
            'opcache' => (bool) $opcache,
            'policy' => $startup,
            'disabled' => $startup ? 'link,symlink,touch' : 'touch',
            'link' => !$startup,
            'symlink' => !$startup,
            'touch' => false,
            'basedir' => __DIR__ . ":/work/pool$pool"
        );
        if (!$pid || $actual !== $expected) {
            echo "FAIL $case expected ", json_encode($expected), ", got $response\n";
            $status = 1;
        } else {
            echo "PASS $case\n";
        }
    }
}

$pid = null;
foreach (array(0, 1, 0) as $site) {
    $root = "/work/pool$site";
    $response = requestBody('unix:///work/paths.sock', "$root/path.php");
    $actual = json_decode($response, true);
    if ($pid === null && isset($actual[0])) {
        $pid = $actual[0];
    }
    $expected = array($pid, $root, (string) $site, false);
    if (!$pid || $actual !== $expected) {
        echo "FAIL PATH=$root expected ", json_encode($expected), ", got $response\n";
        $status = 1;
    } else {
        echo "PASS PATH=$root startup=$startup opcache=$opcache\n";
    }
}
exit($status);
