# chpasswd hashes the passwords as the login.defs of the root it works
# on says (with --prefix), not the running system's.

. "$srcdir/common.sh"

echo 'ENCRYPT_METHOD SHA256' > "$root/etc/login.defs"
echo 'me:x:1000:1000::/home/me:/sw/bash/bin/bash' > "$root/etc/passwd"
echo 'me:Secret0ne' | "$src/chpasswd" -P "$root"
grep -q '^me:\$5\$' "$root/etc/shadow" || fail "not SHA256: $(cat "$root/etc/shadow")"
