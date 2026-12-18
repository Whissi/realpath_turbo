#ifdef HAVE_CONFIG_H
# include "config.h"
#endif

#include "realpath_turbo_private.h"
#include <ext/standard/info.h>
#include <string.h>

#define RPT_LINK "link"
#define RPT_SYMLINK "symlink"
#define RPT_RISKY_FUNCTIONS RPT_LINK "," RPT_SYMLINK

ZEND_DECLARE_MODULE_GLOBALS(realpath_turbo)

static PHP_GINIT_FUNCTION(realpath_turbo)
{
	realpath_turbo_globals->disabled_functions.input = NULL;
	realpath_turbo_globals->disabled_functions.merged = NULL;
}

static PHP_GSHUTDOWN_FUNCTION(realpath_turbo)
{
	if (realpath_turbo_globals->disabled_functions.input) {
		pefree(realpath_turbo_globals->disabled_functions.input, 1);
	}
}

zend_module_entry realpath_turbo_module_entry = {
	STANDARD_MODULE_HEADER,
	REALPATH_TURBO_EXTNAME,
	NULL,
	PHP_MINIT(realpath_turbo),
	PHP_MSHUTDOWN(realpath_turbo),
	PHP_RINIT(realpath_turbo),
	NULL,
	PHP_MINFO(realpath_turbo),
	REALPATH_TURBO_VERSION,
	PHP_MODULE_GLOBALS(realpath_turbo),
	PHP_GINIT(realpath_turbo),
	PHP_GSHUTDOWN(realpath_turbo),
	NULL,
	STANDARD_MODULE_PROPERTIES_EX
};

#ifdef COMPILE_DL_REALPATH_TURBO
ZEND_GET_MODULE(realpath_turbo)
#endif

/* MINIT changes the function table before FPM applies pool settings. */
static PHP_INI_MH(rpt_update_link_policy)
{
	int startup = stage == PHP_INI_STAGE_STARTUP;
	int previous = startup ? 0 : RPT_G(disable_dangerous_functions);
#if PHP_VERSION_ID < 70000
	int result = OnUpdateBool(entry, new_value, new_value_length,
		mh_arg1, mh_arg2, mh_arg3, stage TSRMLS_CC);
#else
	int result = OnUpdateBool(entry, new_value, mh_arg1, mh_arg2, mh_arg3, stage);
#endif

	if (!startup && RPT_G(disable_dangerous_functions) != previous) {
		RPT_G(disable_dangerous_functions) = previous;
		php_error(E_WARNING, "realpath_turbo.disable_dangerous_functions can only be set "
			"at startup in php.ini. Keeping the startup value (%d).", previous);
		return FAILURE;
	}
	return result;
}

PHP_INI_BEGIN()
	STD_PHP_INI_ENTRY("realpath_turbo.open_basedir",                  NULL, PHP_INI_SYSTEM, OnUpdateString, open_basedir, zend_realpath_turbo_globals, realpath_turbo_globals)
	STD_PHP_INI_BOOLEAN("realpath_turbo.disable_dangerous_functions", "1", PHP_INI_SYSTEM, rpt_update_link_policy, disable_dangerous_functions, zend_realpath_turbo_globals, realpath_turbo_globals)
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

/* Keep one copy of each name we disable, followed by the other INI entries. */
static void rpt_merge_disabled_functions(char *out, const char *list)
{
	const char *p = list;

	memcpy(out, RPT_RISKY_FUNCTIONS, sizeof(RPT_RISKY_FUNCTIONS) - 1);
	out += sizeof(RPT_RISKY_FUNCTIONS) - 1;
	while (*p) {
		size_t len;

		p += strspn(p, " ,");
		len = strcspn(p, " ,");
		if (!len) {
			break;
		}
		if (!(len == sizeof(RPT_LINK) - 1 && !memcmp(p, RPT_LINK, len)) &&
		    !(len == sizeof(RPT_SYMLINK) - 1 && !memcmp(p, RPT_SYMLINK, len))) {
			*out++ = ',';
			memcpy(out, p, len);
			out += len;
		}
		p += len;
	}
	*out = '\0';
}

/* INI values may be request-owned. Keep one private copy per worker/thread,
 * with the merged list immediately after the input in the same allocation. */
static char *rpt_disabled_functions(const char *list, rpt_function_list *cache)
{
	if (!cache->input || strcmp(cache->input, list) != 0) {
		size_t len = strlen(list);
		char *copy = safe_pemalloc(2, len, sizeof(RPT_RISKY_FUNCTIONS) + 2, 1);

		memcpy(copy, list, len + 1);
		rpt_merge_disabled_functions(copy + len + 1, list);
		if (cache->input) {
			pefree(cache->input, 1);
		}
		cache->input = copy;
		cache->merged = copy + len + 1;
	}
	return cache->merged;
}

PHP_RINIT_FUNCTION(realpath_turbo)
{
	char *basedir = RPT_G(open_basedir);

	if (basedir && *basedir) {
		if (PG(open_basedir) && *PG(open_basedir)) {
			RPT_WARNING("Both open_basedir and realpath_turbo.open_basedir are set. "
				"Clear open_basedir to use realpath_turbo.open_basedir.");
			return FAILURE;
		}
		if (rpt_set_ini("open_basedir", basedir) == FAILURE) {
			RPT_WARNING("Failed to apply realpath_turbo.open_basedir to open_basedir.");
			return FAILURE;
		}
	}

	/* MINIT disables the functions. Reflect that in the request's INI value. */
	if (RPT_G(disable_dangerous_functions)) {
		const char *list = RPT_DISABLED_FUNCTIONS();
		int result;

		if (!list || !*list) {
			result = rpt_set_ini("disable_functions", RPT_RISKY_FUNCTIONS);
		} else if (strcmp(list, RPT_RISKY_FUNCTIONS) == 0) {
			return SUCCESS;
		} else {
			char *combined = rpt_disabled_functions(list,
				&RPT_G(disabled_functions));
			result = rpt_set_ini("disable_functions", combined);
		}
		if (result == FAILURE) {
			RPT_WARNING("Failed to update disable_functions for realpath_turbo.");
			return FAILURE;
		}
	}

	return SUCCESS;
}

PHP_MINIT_FUNCTION(realpath_turbo)
{
	REGISTER_INI_ENTRIES();

	if (RPT_G(disable_dangerous_functions)) {
#if PHP_VERSION_ID < 80000
		/* PHP 5 includes the trailing NUL in its function table lookup. */
		zend_disable_function(ZEND_STRL(RPT_LINK) TSRMLS_CC);
		zend_disable_function(ZEND_STRL(RPT_SYMLINK) TSRMLS_CC);
#else
		zend_disable_functions(RPT_RISKY_FUNCTIONS);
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
	php_info_print_table_row(2, "Creator", "Artur Graniszewski");
	php_info_print_table_end();

	DISPLAY_INI_ENTRIES();
}
