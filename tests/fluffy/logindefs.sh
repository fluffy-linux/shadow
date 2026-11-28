# The settings come from every package's login.defs (<root>/sw/*/etc,
# in name order), then from the root's own /etc/login.defs: a later
# file's setting wins.  shadow's own is the one this tree installs.

. "$srcdir/common.sh"

mkdir -p "$root/sw/shadow/etc" "$root/sw/zz/etc"
cp "$top_srcdir/etc/login.defs" "$root/sw/shadow/etc/"
printf '%s\n' 'GID_MIN 3500' 'PASS_MAX_DAYS 4242' > "$root/sw/zz/etc/login.defs"
echo 'UID_MIN 3100' > "$root/etc/login.defs"

"$src/useradd" -P "$root" -M alice
grep -qx 'alice:x:3100:3500::/home/alice:[^:]*' "$root/etc/passwd" \
	|| fail "passwd: $(cat "$root/etc/passwd")"
grep -qx 'alice:!:3500:' "$root/etc/group" || fail "group: $(cat "$root/etc/group")"
grep -q '^alice:!:[0-9]*:[^:]*:4242:' "$root/etc/shadow" \
	|| fail "shadow: $(cat "$root/etc/shadow")"

# shadow's login.defs: yescrypt.
echo 'alice:Secret0ne' | "$src/chpasswd" -P "$root"
grep -q '^alice:\$y\$' "$root/etc/shadow" || fail "not yescrypt: $(cat "$root/etc/shadow")"
