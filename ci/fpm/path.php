<?php
$other = __DIR__ === '/work/pool0' ? '/work/pool1' : '/work/pool0';
echo json_encode(array(
    getmypid(),
    ini_get_all(null, false)['open_basedir'],
    file_get_contents(__DIR__ . '/data'),
    @file_get_contents($other . '/data')
));
