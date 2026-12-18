#!/usr/bin/env bash
set -euo pipefail

mode=$1
tar -xf -
php -n -v
php -n -r 'exit(PHP_DEBUG ? 0 : 1);'
phpize
./configure --with-php-config=/opt/php/bin/php-config
if [[ $mode == sanitizers ]]; then
    flags="-fsanitize=address,undefined -fno-sanitize-recover=all"
    make -j2 CFLAGS="-O0 -g -fno-omit-frame-pointer $flags" LDFLAGS="$flags"
    export USE_ZEND_ALLOC=0 ASAN_OPTIONS=detect_leaks=1:halt_on_error=1
    export UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1
else
    make -j2
fi
php -n -d extension="$PWD/modules/realpath_turbo.so" --ri realpath_turbo

export NO_INTERACTION=1 REPORT_EXIT_STATUS=1 TEST_PHP_ARGS="-n --show-diff"
run_tests() {
    make test TESTS="$*" >results.log 2>&1 || { cat results.log; exit 1; }
    cat results.log
    grep -Eq "^Tests passed *: +$# " results.log
}

case $mode in
    debug)
        run_tests tests/*.phpt
        export USE_ZEND_ALLOC=0 TEST_PHP_ARGS="-n -m --show-diff --show-mem"
        run_tests tests/*.phpt
        grep -Eq '^Tests leaked *: +0 ' results.log
        ;;
    sanitizers)
        # PHP exits directly on failed request startup, without module
        # shutdown. Only skip leak detection for that deliberate abort.
        tests=()
        for test in tests/*.phpt; do
            if [[ $test != tests/basedir_conflict.phpt ]]; then tests+=("$test"); fi
        done
        run_tests "${tests[@]}"
        ASAN_OPTIONS=detect_leaks=0:halt_on_error=1 run_tests tests/basedir_conflict.phpt
        ;;
    master)
        run_tests tests/*.phpt
        ;;
esac

# PHPT starts a fresh PHP process per test. Exercise persistent allocations
# across requests as well, including cleanup during normal server shutdown.
if [[ $mode == master ]]; then exit 0; fi
runner=()
if [[ $mode == debug ]]; then
    runner=(valgrind --error-exitcode=91 --leak-check=full
        '--errors-for-leak-kinds=definite,indirect,possible' --log-file=memcheck.log)
fi
cat >probe.php <<'PHP'
<?php
echo getmypid(), ' ', ini_get('disable_functions'), ' ', ini_get('open_basedir');
PHP
"${runner[@]}" php -n -d extension="$PWD/modules/realpath_turbo.so" \
    -d disable_functions=touch -d realpath_turbo.open_basedir="$PWD" \
    -S 127.0.0.1:9037 >server.log 2>&1 &
pid=$!
trap 'kill -INT "$pid" 2>/dev/null || true; tail -60 server.log' EXIT
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 --max-time 10 \
    'http://127.0.0.1:9037/probe.php?n=[1-1000]' -w '\n' >responses 2>curl.log || {
    cat curl.log
    exit 1
}
kill -INT "$pid"
result=0
wait "$pid" || result=$?
if [[ -f memcheck.log ]]; then cat memcheck.log; fi
[[ $result == 0 ]]
[[ $(grep -Fxc "$pid link,symlink,touch $PWD" responses) == 1000 ]]
trap - EXIT
echo 'Passed 1000 requests in one worker'
