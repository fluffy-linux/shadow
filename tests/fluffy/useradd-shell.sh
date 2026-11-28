# A new user's shell, unless /etc/default/useradd or -s says otherwise,
# is bash: /sw/bash/bin/bash.

. "$srcdir/common.sh"

"$src/useradd" -P "$root" -M alice
grep -q '^alice:.*:/sw/bash/bin/bash$' "$root/etc/passwd" \
	|| fail "passwd: $(cat "$root/etc/passwd")"
