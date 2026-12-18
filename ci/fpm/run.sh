#!/usr/bin/env bash
set -euo pipefail

# Give each pool a single worker so repeated requests exercise the same state.
for pool in 0 1; do
    cat <<CONF
[pool$pool]
listen = /work/$pool.sock
user = www-data
group = www-data
pm = static
pm.max_children = 1
php_admin_value[realpath_turbo.open_basedir] = /work/ci/fpm
php_admin_value[realpath_turbo.disable_dangerous_functions] = $pool
CONF
done >fpm.conf

status=0
for startup in 0 1; do
    : >php.log
    chown www-data php.log
    php-fpm -n -F -y /work/fpm.conf -d extension=/work/modules/realpath_turbo.so \
        -d display_errors=0 -d log_errors=1 -d error_log=/work/php.log \
        -d disable_functions=touch -d realpath_turbo.disable_dangerous_functions="$startup" &
    master=$!
    trap 'kill "$master" 2>/dev/null || true' EXIT
    for _ in {1..100}; do
        [[ -S 0.sock && -S 1.sock ]] && break
        kill -0 "$master"
        sleep 0.05
    done
    php -n ci/fpm/check.php "$startup" || status=1
    kill "$master"
    wait "$master"
    trap - EXIT

    # Only the pool that contradicts the startup value should trigger a warning.
    if [[ $(grep -c 'realpath_turbo.disable_dangerous_functions' php.log) != 1 ]]; then
        echo "Expected one warning for the conflicting pool (startup=$startup)"
        cat php.log
        status=1
    fi
done
exit "$status"
