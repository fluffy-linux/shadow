# Fluffy's tests.  Each runs the programs just built on a root of its
# own (--prefix, which drops privileges), as whoever runs make check.

TEST_EXTENSIONS = .sh
SH_LOG_COMPILER = $(SHELL)
AM_TESTS_ENVIRONMENT = \
	top_builddir='$(abs_top_builddir)'; export top_builddir; \
	top_srcdir='$(abs_top_srcdir)'; export top_srcdir;

check_PROGRAMS = btrfs
btrfs_SOURCES = btrfs.c
btrfs_CPPFLAGS = -I$(top_srcdir)/lib -I$(top_srcdir)
btrfs_LDADD = $(top_builddir)/lib/libshadow.la

TESTS = \
	absent.sh \
	btrfs.sh \
	chpasswd-salt.sh \
	logindefs.sh \
	locate.sh \
	membership.sh \
	package-shadow.sh \
	packages.sh \
	shadow-root.sh \
	shadow.sh \
	unprivileged.sh \
	useradd-shell.sh

EXTRA_DIST = \
	common.sh \
	$(TESTS)
