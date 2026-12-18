FROM docker.io/library/php:8.6-cli

ARG mode
ARG revision
RUN set -eu; \
    case "$mode" in \
        debug) packages=valgrind ;; \
        master) packages="bison re2c" ;; \
        sanitizers) packages="" ;; \
        *) exit 1 ;; \
    esac; \
    if [ -n "$packages" ]; then \
        apt-get update -qq; \
        DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $packages; \
    fi; \
    if [ "$mode" = master ]; then \
        mkdir -p /usr/src/php; \
        curl -fsSL --retry 3 "https://codeload.github.com/php/php-src/tar.gz/$revision" -o /tmp/php.tgz; \
        tar -xzf /tmp/php.tgz --strip-components=1 -C /usr/src/php; \
        cd /usr/src/php; \
        ./buildconf --force; \
    else \
        docker-php-source extract; \
        cd /usr/src/php; \
    fi; \
    if [ "$mode" = sanitizers ]; then \
        set -- --enable-address-sanitizer --enable-undefined-sanitizer; \
    fi; \
    CFLAGS="-O0 -g1 -fno-omit-frame-pointer" ./configure --prefix=/opt/php \
        --disable-all --enable-cli --disable-cgi --disable-phpdbg \
        --enable-debug --disable-opcache-jit --without-pcre-jit "$@"; \
    make -j3; \
    make install; \
    /opt/php/bin/php -n -v

ENV PATH="/opt/php/bin:${PATH}"
WORKDIR /work
COPY run.sh /run-tests.sh
