# Sourced by each of Fluffy's tests: stop at the first failure, and give
# the test a scratch root, $root, removed when it ends.

set -e

root="$(mktemp -d "${TMPDIR:-/tmp}/shadow-test.XXXXXX")"
trap 'rm -rf "$root"' EXIT
mkdir -p "$root/etc/default"
# No mailboxes (the root has no /var/mail).
echo 'CREATE_MAIL_SPOOL=no' > "$root/etc/default/useradd"

src="$top_builddir/src"

# fail MESSAGE: report and fail the test.
fail() {
	echo "FAIL: $1" >&2
	exit 1
}
