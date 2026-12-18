#!/usr/bin/env bash
set -euo pipefail

# Give each pool a single worker so repeated requests exercise the same state.
for pool in 0 1; do
    mkdir "/work/pool$pool"
    printf '%s' "$pool" >"/work/pool$pool/data"
    cp ci/fpm/path.php "/work/pool$pool/path.php"
    cat >>php.ini <<INI
[PATH=/work/pool$pool]
realpath_turbo.open_basedir = /work/pool$pool
INI
    cat <<CONF
[pool$pool]
listen = /work/$pool.sock
user = www-data
group = www-data
pm = static
pm.max_children = 1
env[POOL] = $pool
php_admin_value[realpath_turbo.open_basedir] = /work/ci/fpm:/work/pool$pool
php_admin_value[realpath_turbo.disable_dangerous_functions] = $pool
CONF
done >fpm.conf

# One more worker serves both sites using only administrator-owned PATH sections.
cat >>fpm.conf <<'CONF'
[paths]
listen = /work/paths.sock
user = www-data
group = www-data
pm = static
pm.max_children = 1
CONF

# Recent PHP versions bundle OPcache, older images ship it separately.
opcache_args=()
if [[ -f $(php-config --extension-dir)/opcache.so ]]; then
    opcache_args=(-d zend_extension=opcache.so)
fi

status=0
for opcache in 0 1; do
    for startup in 0 1; do
        : >php.log
        chown www-data php.log
        PHP_INI_SCAN_DIR='' php-fpm -c /work/php.ini "${opcache_args[@]}" -d opcache.enable="$opcache" \
            -d opcache.file_update_protection=0 -F -y /work/fpm.conf \
            -d extension=/work/modules/realpath_turbo.so \
            -d display_errors=0 -d log_errors=1 -d error_log=/work/php.log \
            -d disable_functions=touch -d realpath_turbo.disable_dangerous_functions="$startup" &
        master=$!
        trap 'kill "$master" 2>/dev/null || true' EXIT
        for _ in {1..100}; do
            [[ -S 0.sock && -S 1.sock && -S paths.sock ]] && break
            kill -0 "$master"
            sleep 0.05
        done
        php -n ci/fpm/check.php "$startup" "$opcache" || status=1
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
done
exit "$status"
