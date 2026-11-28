# Passwords are always shadowed: a system starts without /etc/shadow,
# which the first password set creates, and a password never goes to
# /etc/passwd.  A user that gets a shadow entry and had its password in
# /etc/passwd (a package's locked "*", say) keeps "x" there, and one
# that already had "x" isn't copied from its package into /etc/passwd.

. "$srcdir/common.sh"

# entry FILE NAME PATTERN: /etc/FILE's NAME matches PATTERN (grep -x;
# "" for no entry).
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
echo 'old:$6$salt$oldhash:1234:1234::/home/old:/sw/bash/bin/bash' > "$root/etc/passwd"
y='\$y\$[^:]*'

# chpasswd: root's password goes to a new /etc/shadow; root stays the
# package's.
echo 'root:Secret0ne' | "$src/chpasswd" -P "$root" -c YESCRYPT
entry shadow root "root:$y:[0-9]*:.*"
entry passwd root ''

# chpasswd: daemon's "*" leaves /etc/passwd, and so does old's hash.
printf '%s\n' 'daemon:Secret7wo' 'old:Secret7hree' | "$src/chpasswd" -P "$root" -c YESCRYPT
entry passwd daemon 'daemon:x:1931809929:1931809929:Daemon User:/dev/null:/sw/coreutils/bin/false'
entry shadow daemon "daemon:$y:.*"
entry passwd old 'old:x:1234:1234::/home/old:/sw/bash/bin/bash'
entry shadow old "old:$y:.*"

# usermod -L and -p: messagebus's "*" goes to a new shadow entry.
"$src/usermod" -P "$root" -L messagebus
entry passwd messagebus 'messagebus:x:1470291244:1470291244:D-Bus Message Daemon User:/run/dbus:/sw/coreutils/bin/false'
entry shadow messagebus 'messagebus:!\*:.*'
"$src/usermod" -P "$root" -p '$6$new$hash' messagebus
entry shadow messagebus 'messagebus:\$6\$new\$hash:.*'

# usermod -L and -e on a package's user with "x" and no shadow entry:
# a new one, and no copy in /etc/passwd.
newroot "$scratch/two"
root="$scratch/two"
packages "$root"
"$src/usermod" -P "$root" -L root
entry shadow root 'root:!x:.*'
"$src/usermod" -P "$root" -e 2030-01-01 root
entry shadow root 'root:!x:[0-9]*:[^:]*:[^:]*:[^:]*:[^:]*:21915:'
"$src/usermod" -P "$root" -L me
entry shadow me 'me:!:.*'
entry passwd root ''
entry passwd me "me:x:$(id -u):.*"
