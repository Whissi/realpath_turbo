<?php
if (PHP_SAPI === 'fpm-fcgi') {
    // Read the worker's settings without OPcache folding literal ini_get() calls.
    $ini = ini_get_all(null, false);
    echo json_encode(array(
        $ini['realpath_turbo.disable_dangerous_functions'],
        $ini['disable_functions'],
        function_exists('link'),
        function_exists('symlink'),
        function_exists('touch'),
        $ini['open_basedir']
    ));
    exit;
}

require '/work/fcgi.inc';
$startup = $argv[1];
$expected = json_encode(array(
    $startup, $startup ? 'link,symlink,touch' : 'touch',
    !$startup, !$startup, false, __DIR__
));

$status = 0;
foreach (array(0, 1) as $pool) {
    $socket = "unix:///work/$pool.sock";
    for ($request = 1; $request <= 2; $request++) {
        $client = class_exists('FPM\FastCGI\Client')
            ? new FPM\FastCGI\Client($socket, 0, new FPM\FastCGI\StreamTransport())
            : new Adoy\FastCGI\Client($socket, 0);
        $response = $client->request(array(
            'REQUEST_METHOD' => 'GET',
            'SCRIPT_FILENAME' => __FILE__
        ), '');
        $body = explode("\r\n\r\n", $response, 2);
        $case = "startup=$startup pool=$pool request=$request";
        if (!isset($body[1]) || $body[1] !== $expected) {
            echo "FAIL $case expected $expected, got ", isset($body[1]) ? $body[1] : $response, "\n";
            $status = 1;
        } else {
            echo "PASS $case\n";
        }
    }
}
exit($status);
