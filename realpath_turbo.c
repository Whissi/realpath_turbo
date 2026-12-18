#include "realpath_turbo.h"
#include "realpath_turbo_private.h"

static zend_function_entry realpath_turbo_functions[] = {
	PHP_FE_END
};

#define RPT_LINK "link"
#define RPT_SYMLINK "symlink"
static const char risky_functions[] = RPT_LINK "," RPT_SYMLINK;

zend_module_entry realpath_turbo_module_entry = {
	STANDARD_MODULE_HEADER,
	REALPATH_TURBO_EXTNAME,
	realpath_turbo_functions,
	PHP_MINIT(realpath_turbo),
	PHP_MSHUTDOWN(realpath_turbo),
	PHP_RINIT(realpath_turbo),
	NULL,
	PHP_MINFO(realpath_turbo),
	REALPATH_TURBO_VERSION,
	PHP_MODULE_GLOBALS(realpath_turbo),
	NULL,
	NULL,
	NULL,
	STANDARD_MODULE_PROPERTIES_EX
};

ZEND_DECLARE_MODULE_GLOBALS(realpath_turbo)

#ifdef COMPILE_DL_REALPATH_TURBO
ZEND_GET_MODULE(realpath_turbo)
#endif

PHP_INI_BEGIN()
	STD_PHP_INI_ENTRY("realpath_turbo.open_basedir",                  NULL, PHP_INI_SYSTEM, OnUpdateString, open_basedir, zend_realpath_turbo_globals, realpath_turbo_globals)
	STD_PHP_INI_BOOLEAN("realpath_turbo.disable_dangerous_functions", "1", PHP_INI_SYSTEM, OnUpdateBool, disable_dangerous_functions, zend_realpath_turbo_globals, realpath_turbo_globals)
PHP_INI_END()

static int rpt_set_ini(char *name, char *value)
{
#if PHP_VERSION_ID < 70000
	return zend_alter_ini_entry(name, strlen(name) + 1, value, strlen(value),
		PHP_INI_SYSTEM, PHP_INI_STAGE_ACTIVATE);
#else
	zend_string *key = zend_string_init(name, strlen(name), 0);
	int result = zend_alter_ini_entry_chars(key, value, strlen(value),
		PHP_INI_SYSTEM, PHP_INI_STAGE_ACTIVATE);
	zend_string_release(key);
	return result;
#endif
}

PHP_RINIT_FUNCTION(realpath_turbo)
{
	char *basedir = RPT_G(open_basedir);

	if (basedir && *basedir) {
		if (PG(open_basedir) && *PG(open_basedir)) {
			php_error_docref(NULL
#if PHP_VERSION_ID < 70000
				TSRMLS_CC
#endif
				, E_WARNING, "open_basedir already set! Please unset open_basedir and only use "
				"realpath_turbo.open_basedir option. realpath_turbo will not have any effect "
				"when open_basedir is already set.");
			return FAILURE;
		}
		if (rpt_set_ini("open_basedir", basedir) == FAILURE) {
			php_error(E_WARNING, "Failed to activate realpath_turbo.open_basedir");
			return FAILURE;
		}
	}

	/* MINIT disables the functions. Reflect that in the request's INI value. */
	if (RPT_G(disable_dangerous_functions)) {
#if PHP_VERSION_ID >= 70000
		const char *disabled = zend_ini_string(ZEND_STRL("disable_functions"), 0);
#else
		const char *disabled = INI_STR("disable_functions");
#endif
		char *combined;
		int result;

		spprintf(&combined, 0, "%s%s%s", risky_functions,
			disabled && *disabled ? "," : "", disabled ? disabled : "");
		result = rpt_set_ini("disable_functions", combined);
		efree(combined);
		return result;
	}

	return SUCCESS;
}

PHP_MINIT_FUNCTION(realpath_turbo)
{
	REGISTER_INI_ENTRIES();

	if (RPT_G(disable_dangerous_functions)) {
#if PHP_MAJOR_VERSION < 8
		/* PHP 5 includes the trailing NUL in its function table lookup. */
		zend_disable_function(ZEND_STRL(RPT_LINK) TSRMLS_CC);
		zend_disable_function(ZEND_STRL(RPT_SYMLINK) TSRMLS_CC);
#else
		zend_disable_functions(risky_functions);
#endif
	}
	return SUCCESS;
}

PHP_MSHUTDOWN_FUNCTION(realpath_turbo)
{
	UNREGISTER_INI_ENTRIES();
	return SUCCESS;
}

PHP_MINFO_FUNCTION(realpath_turbo)
{
	php_info_print_table_start();
	php_info_print_table_header(2, "realpath_turbo support", "enabled");
	php_info_print_table_row(2, "Version", REALPATH_TURBO_VERSION);
	php_info_print_table_row(2, "Build Date", __DATE__ " " __TIME__);
	php_info_print_table_row(2, "Creator", "Artur Graniszewski");
	php_info_print_table_end();

	DISPLAY_INI_ENTRIES();
}
