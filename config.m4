PHP_ARG_ENABLE([realpath_turbo],
  [whether to enable realpath_turbo],
  [AS_HELP_STRING([--enable-realpath_turbo], [Enable realpath_turbo])])

if test "$PHP_REALPATH_TURBO" != "no"; then
  PHP_NEW_EXTENSION([realpath_turbo], [realpath_turbo.c], [$ext_shared])
fi
