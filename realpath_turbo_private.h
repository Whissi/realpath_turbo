#ifndef REALPATH_TURBO_PRIVATE_H
#define REALPATH_TURBO_PRIVATE_H

#include "realpath_turbo.h"
#include <php_ini.h>

typedef struct {
	char *input;
	char *merged;
} rpt_function_list;

ZEND_BEGIN_MODULE_GLOBALS(realpath_turbo)
	rpt_function_list disabled_functions;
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

#if PHP_VERSION_ID < 70000
# define RPT_WARNING(message) php_error_docref(NULL TSRMLS_CC, E_WARNING, message)
# define RPT_DISABLED_FUNCTIONS() INI_STR("disable_functions")
#else
# define RPT_WARNING(message) php_error_docref(NULL, E_WARNING, message)
# define RPT_DISABLED_FUNCTIONS() zend_ini_string(ZEND_STRL("disable_functions"), 0)
#endif

#if PHP_VERSION_ID >= 70000
#define RPT_G(v) ZEND_MODULE_GLOBALS_ACCESSOR(realpath_turbo, v)
#elif defined(ZTS)
#define RPT_G(v) TSRMG(realpath_turbo_globals_id, zend_realpath_turbo_globals *, v)
#else
#define RPT_G(v) (realpath_turbo_globals.v)
#endif

#endif /* REALPATH_TURBO_PRIVATE_H */
