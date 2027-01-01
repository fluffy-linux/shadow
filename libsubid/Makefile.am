lib_LTLIBRARIES = libsubid.la
libsubid_la_SOURCES = api.c
# Of libshadow, a static library here, only what api.c calls: as the
# convenience library that it is, all of it would be in libsubid, with the
# libraries that the rest links (libcrypt, libacl).  -z defs: one that turns out
# to be missing below is an error.
libsubid_la_LDFLAGS = -version-info @LIBSUBID_ABI_MAJOR@ -export-symbols-regex '^subid_' -Wl,-z,defs

pkginclude_HEADERS = subid.h

MISCLIBS = \
	$(LIBAUDIT) \
	$(LIBSELINUX) \
	$(LIBSEMANAGE) \
	$(LIBSKEY) \
	$(LIBMD) \
	$(LIBECONF) \
	$(LIBTCB) \
	$(LIBPAM)

libsubid_la_LIBADD = \
	$(top_builddir)/lib/.libs/libshadow.a \
	$(MISCLIBS) -ldl

AM_CPPFLAGS = \
	-I${top_srcdir}/lib \
	-DLOCALEDIR=\"$(datadir)/locale\"
