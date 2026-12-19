# *realpath_turbo* – Use realpath cache despite *open_basedir* restriction

[![PHP tests](https://github.com/Whissi/realpath_turbo/actions/workflows/tests.yml/badge.svg)](https://github.com/Whissi/realpath_turbo/actions/workflows/tests.yml)

When you set PHP's open_basedir restriction, PHP will deactivate the
realpath cache.

This will decrease the performance of any PHP application which uses
multiple files (`include_once`, `require_once`) like WordPress,
Drupal and Magento -- just to mention a few.

The decision to deactivate the realpath cache when using open_basedir
(and the previous safe_mode) restriction was made when the PHP team fixed
CVE-2006-5178. Please see [PHP's bug report 52312](https://bugs.php.net/bug.php?id=52312)
for further information.

The *realpath_turbo* PHP extension, created by Artur Graniszewski, is a
workaround:


## How *realpath_turbo* works

1. Instead of setting `open_basedir` you will set
   `realpath_turbo.open_basedir`.

   Because now `open_basedir` isn't set, PHP will **not** deactivate the
   realpath cache.

2. When the *realpath_turbo* extension will be loaded, it will set the
   `open_basedir` restriction, which won't deactivate the realpath cache
   which will happen if you set the `open_basedir` restriction in your
   `php.ini`.


## How to install *realpath_turbo*

### Installing with PIE

Use [PIE](https://github.com/php/pie) to install
[whissi/realpath_turbo](https://packagist.org/packages/whissi/realpath_turbo)
from Packagist on Unix or Windows. Verify the installation with PHP.

```sh
pie install whissi/realpath_turbo
php --ri realpath_turbo
```

On Unix, PIE builds the extension from source. On Windows, PIE downloads
the matching prebuilt DLL from
[GitHub Releases](https://github.com/Whissi/realpath_turbo/releases).
See [Experimental Windows builds](#experimental-windows-builds) for supported
PHP versions.

If PIE has already enabled the extension, omit the `extension=` line in
the examples below. Review the [warning](#warning) before configuring it.

To build a local checkout or extracted source archive on Unix, run
`pie install` in the source directory instead.


### Building from source on Unix

1. Download the *realpath_turbo* source code.

2. Extract and compile the extension

   ```sh
   $ tar -xaf realpath_turbo*
   $ cd realpath_turbo*
   $ phpize
   $ ./configure
   $ make
   $ make test NO_INTERACTION=1
   # make install
   ```

3. Adjust your `php.ini` to load and configure *realpath_turbo* extension.


### Experimental Windows builds

We provide x64 DLLs for PHP 7.4 and 8.0–8.6, both thread-safe (TS)
and non-thread-safe (NTS). Match the DLL to the PHP version, architecture
and thread safety shown by `php -i`.

Use a semicolon between Windows directories in `php.ini` and quote the
entire list. For example, with PHP's own `open_basedir` left empty:

```ini
extension=php_realpath_turbo.dll
realpath_turbo.open_basedir="C:\app;C:\shared"
```

See the [warning](#warning) before enabling the extension.


## Configuration

```ini
; you have to load the extension first
extension=realpath_turbo.so

; Disable dangerous functions (see the warning in the README file for
; details).
; Possible values:
;   0 - Ignore potential security issues
;   1 - Disable dangerous PHP functions (link,symlink)
realpath_turbo.disable_dangerous_functions = 1

; Set realpath_turbo.open_basedir to whatever you want to set open_basedir to
realpath_turbo.open_basedir = "/var/www/html/drupal:/usr/share/php"

; Disable PHP's open_basedir directive so that the realpath cache won't be
; disabled.
; Remember, realpath_turbo will set this option later to the
; realpath_turbo.open_basedir value.
open_basedir = ""
```


### PHP-FPM pools

Set `realpath_turbo.disable_dangerous_functions` in the startup `php.ini`.
The extension disables `link()` and `symlink()` at module startup, before
PHP-FPM applies pool settings. A conflicting pool setting triggers a
warning and the startup value stays in effect. If the startup value is
`0`, setting it to `1` in a pool cannot disable these functions.

You can still configure `realpath_turbo.open_basedir` separately for each
pool using `php_admin_value[realpath_turbo.open_basedir]`.

For example, add this line to the relevant FPM pool configuration.

```ini
php_admin_value[realpath_turbo.open_basedir] = /srv/site-a:/usr/share/php
```

If one pool serves several applications, you can instead put a section
for each script directory at the end of the administrator-managed
`php.ini`. Leave the global directory settings empty.

```ini
[PATH=/srv/site-a]
realpath_turbo.open_basedir = "/srv/site-a:/usr/share/php"

[PATH=/srv/site-b]
realpath_turbo.open_basedir = "/srv/site-b:/usr/share/php"
```

The extension's settings cannot be changed through `.user.ini`. The
[shared hosting warning](#warning) applies to both configurations.


## Warning

It is very important to deactivate **any** PHP function which can be used
to create/manipulate symlinks. If you don't do that, any attacker could
create or manipulate a symlink to bypass the `open_basedir` restriction.

But even if you have disabled those functions in PHP you still maybe at
risk: If you allow your users to create symlinks because they have shell
access, they could do the same.

So it is more than just PHP you have to take care of when you rely on
`open_basedir` restriction and want to use *realpath_turbo*.

Therefore *realpath_turbo* is **not recommended** for any shared hosting
environment. Instead of relying on `open_basedir`, you should create VMs or
use containers (LXC) to safely separate your users without any performance
degradation.

See http://www.php.net/security-note.php for more information.


## Testing with containers

The Linux CLI test matrix covers PHP 5.6, 7.0–7.4 and 8.0–8.6.
From a Git checkout, use Bash and Podman to test a single PHP version
or the full matrix.

```sh
ci/test.sh 8.6

for version in 5.6 7.{0..4} 8.{0..6}; do
    ci/test.sh "$version" || break
done
```

Run `ci/test-fpm.sh 8.6` to test PHP-FPM pools, per-site configuration
and cache reuse across requests, with OPcache enabled and disabled.

### Debug, memory and compatibility checks

The following commands build PHP from source in containers. GitHub
Actions runs them weekly and on demand. Set `CONTAINER_ENGINE=docker`
to use Docker instead of Podman for any of the test scripts.

```sh
ci/test-debug.sh debug       # Debug build and Valgrind
ci/test-debug.sh sanitizers  # AddressSanitizer and UndefinedBehaviorSanitizer
ci/test-debug.sh master      # Current php-src master, for early compatibility checks
```

The first two modes also send 1,000 requests to a single PHP worker.
Test `basedir_conflict.phpt` deliberately aborts request startup. PHP exits before
module shutdown, so only this test runs with leak detection disabled
under AddressSanitizer. Valgrind runs the full suite.

The same workflow builds the extension and runs the PHPT suite against
Windows x64 snapshots of PHP master in both TS and NTS mode.


## Further information

 - http://php.webtutor.pl/en/2011/06/02/running-php-on-nfs-huge-performance-problems-and-one-simple-solution/
   ([archived copy](https://web.archive.org/web/20180315195127/http://php.webtutor.pl/en/2011/06/02/running-php-on-nfs-huge-performance-problems-and-one-simple-solution/))

 - http://php.webtutor.pl/en/2011/07/01/running-php-on-nfs-new-version-of-turbo_realpath-extension/
   ([archived copy](https://web.archive.org/web/20180308143016/http://php.webtutor.pl/en/2011/07/01/running-php-on-nfs-new-version-of-turbo_realpath-extension/))

 - http://php.webtutor.pl/en/2011/07/12/running-php-on-nfs-version-1-2-of-turbo_realpath-extension/
   ([archived copy](https://web.archive.org/web/20180303015926/http://php.webtutor.pl/en/2011/07/12/running-php-on-nfs-version-1-2-of-turbo_realpath-extension/))

 - http://php.webtutor.pl/en/2013/05/13/running-php-on-nfs-version-1-3-of-turbo_realpath-extension/
   ([archived copy](https://web.archive.org/web/20180308144815/http://php.webtutor.pl/en/2013/05/13/running-php-on-nfs-version-1-3-of-turbo_realpath-extension/))
