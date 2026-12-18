#ifndef REALPATH_TURBO_PRIVATE_H
#define REALPATH_TURBO_PRIVATE_H

#include <php.h>
#include "main/php_config.h"

#ifdef HAVE_CONFIG_H
# include "config.h"
#endif

#ifdef ZTS
#  include "TSRM.h"
#endif

#include <php_ini.h>           /* for PHP_INI_* constant */
#include <ext/standard/info.h> /* for php_info_print_table_* */

ZEND_BEGIN_MODULE_GLOBALS(realpath_turbo)
	char      *open_basedir;
#if PHP_VERSION_ID >= 80000
	bool       disable_dangerous_functions;
#else
	zend_bool  disable_dangerous_functions;
#endif
ZEND_END_MODULE_GLOBALS(realpath_turbo)

PHP_RINIT_FUNCTION(realpath_turbo);
PHP_MINIT_FUNCTION(realpath_turbo);
PHP_MINFO_FUNCTION(realpath_turbo);
PHP_MSHUTDOWN_FUNCTION(realpath_turbo);

#if PHP_VERSION_ID >= 70000
#define RPT_G(v) ZEND_MODULE_GLOBALS_ACCESSOR(realpath_turbo, v)
#elif defined(ZTS)
#define RPT_G(v) TSRMG(realpath_turbo_globals_id, zend_realpath_turbo_globals *, v)
#else
#define RPT_G(v) (realpath_turbo_globals.v)
#endif

ZEND_EXTERN_MODULE_GLOBALS(realpath_turbo)

#endif /* REALPATH_TURBO_PRIVATE_H */
