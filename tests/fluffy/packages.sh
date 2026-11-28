# Under --prefix, the programs read the root's packages' users and
# groups (<root>/sw/*/etc/passwd and group) after the root's own
# /etc/passwd and /etc/group, as Fluffy's C library reads them.

. "$srcdir/common.sh"

# status EXPECTED COMMAND...: COMMAND exits with EXPECTED.
status() {
	local want="$1" rc=0
	shift
	"$@" 2> /dev/null || rc=$?
	test "$rc" = "$want" || fail "$* exited $rc, not $want"
}

check() {
	local root="$1"

	newroot "$root"
	packages "$root"

	# Names and IDs the packages hold are taken; no /etc/passwd or
	# /etc/group exists yet.
	status 9 "$src/useradd" -P "$root" -M daemon
	status 9 "$src/useradd" -P "$root" -M messagebus
	status 4 "$src/useradd" -P "$root" -M -u 1470291244 bus
	status 9 "$src/groupadd" -P "$root" wheel
	status 4 "$src/groupadd" -P "$root" -g 1470291244 bus

	# A package's group, by name or by ID.
	"$src/useradd" -P "$root" -M -g wheel alice
	"$src/useradd" -P "$root" -M -g 1470291244 bob
	grep -q '^alice:[^:]*:[0-9]*:2144053128:' "$root/etc/passwd" || fail 'alice not in wheel'
	grep -q '^bob:[^:]*:[0-9]*:1470291244:' "$root/etc/passwd" || fail 'bob not in messagebus'

	# The root's own groups and the packages' users: a group that is a
	# package user's primary group can't be removed.
	echo 'staff:x:1754699298:' >> "$root/etc/group"
	echo 'staff2:x:1931809929:' >> "$root/etc/group"
	status 8 "$src/groupdel" -P "$root" staff2
	"$src/groupdel" -P "$root" staff

	# A package's user is found by name (the long one, too).
	"$src/passwd" -P "$root" -S me | grep -q '^me ' || fail 'passwd -S me'
}

check "$root"
# Pattern characters in the root's name are just characters.
check "$scratch/a[b]*?"
