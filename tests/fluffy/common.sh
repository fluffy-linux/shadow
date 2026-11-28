# Sourced by each of Fluffy's tests: stop at the first failure, and give
# the test a scratch root, $root, in a scratch directory, $scratch,
# removed when it ends.

set -e

# newroot ROOT: make ROOT an empty root, but for useradd's defaults:
# no mailboxes (it has no /var/mail).
newroot() {
	mkdir -p "$1/etc/default"
	echo 'CREATE_MAIL_SPOOL=no' > "$1/etc/default/useradd"
}

scratch="$(mktemp -d "${TMPDIR:-/tmp}/shadow-test.XXXXXX")"
trap 'rm -rf "$scratch"' EXIT
root="$scratch/root"
newroot "$root"

src="$top_builddir/src"

# fail MESSAGE: report and fail the test.
fail() {
	echo "FAIL: $1" >&2
	exit 1
}

# packages ROOT: give ROOT two packages' users and groups, as Fluffy's
# glibc and dbus carry them, and the caller's own user, "me", whose
# comment is long enough not to fit a first small buffer.
packages() {
	mkdir -p "$1/sw/glibc/etc" "$1/sw/dbus/etc"
	cat > "$1/sw/glibc/etc/passwd" <<-END
	root:x:0:0:root:/root:/sw/bash/bin/bash
	daemon:*:1931809929:1931809929:Daemon User:/dev/null:/sw/coreutils/bin/false
	END
	cat > "$1/sw/glibc/etc/group" <<-END
	root:x:0:
	daemon:x:1931809929:
	wheel:x:2144053128:
	users:x:1754699298:
	END
	cat > "$1/sw/dbus/etc/passwd" <<-END
	messagebus:*:1470291244:1470291244:D-Bus Message Daemon User:/run/dbus:/sw/coreutils/bin/false
	me::$(id -u):$(id -g):$(printf '%0300d' 0):/nonexistent:/sw/bash/bin/bash
	END
	cat > "$1/sw/dbus/etc/group" <<-END
	messagebus:x:1470291244:
	END
}
