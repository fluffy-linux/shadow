# As shadow.sh, for passwd and chage, which change another user's
# password or aging only when run by root: skipped otherwise.

. "$srcdir/common.sh"

test "$(id -u)" = 0 || exit 77

entry() {
	local got
	got="$(grep "^$2:" "$root/etc/$1" 2> /dev/null || :)"
	if test -z "$3"
	then
		test -z "$got" || fail "/etc/$1 has '$got'"
	else
		printf '%s\n' "$got" | grep -qx -- "$3" || fail "/etc/$1 has '$got', not '$3'"
	fi
}

packages "$root"
echo 'ENCRYPT_METHOD YESCRYPT' > "$root/etc/login.defs"
y='\$y\$[^:]*'

# passwd: root's password goes to a new /etc/shadow, and daemon's,
# whose "*" leaves /etc/passwd.
echo 'Secret0ne' | "$src/passwd" -P "$root" -s root
entry shadow root "root:$y:.*"
entry passwd root ''
"$src/passwd" -P "$root" -l daemon
entry passwd daemon 'daemon:x:1931809929:1931809929:Daemon User:/dev/null:/sw/coreutils/bin/false'
entry shadow daemon 'daemon:!\*:.*'

# chage: a new shadow entry, and no copy in /etc/passwd.
"$src/chage" -P "$root" -M 90 messagebus
entry shadow messagebus 'messagebus:\*:[0-9]*:[^:]*:90:.*'
entry passwd messagebus 'messagebus:x:.*'
"$src/chage" -P "$root" -M 90 me
entry shadow me 'me::[0-9]*:[^:]*:90:.*'
newroot "$scratch/two"
root="$scratch/two"
packages "$root"
"$src/chage" -P "$root" -M 90 root
entry shadow root 'root:x:[0-9]*:[^:]*:90:.*'
entry passwd root ''
