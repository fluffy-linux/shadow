# Fluffy's tests.  Each runs the programs just built on a root of its
# own (--prefix, which drops privileges), as whoever runs make check.

TEST_EXTENSIONS = .sh
SH_LOG_COMPILER = $(SHELL)
AM_TESTS_ENVIRONMENT = \
	top_builddir='$(abs_top_builddir)'; export top_builddir;

TESTS = \
	absent.sh \
	chpasswd-salt.sh \
	locate.sh \
	membership.sh \
	packages.sh \
	shadow-root.sh \
	shadow.sh \
	unprivileged.sh

EXTRA_DIST = \
	common.sh \
	$(TESTS)
