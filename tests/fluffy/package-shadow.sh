# Passwords never come from a package: the programs read /etc/shadow,
# /etc/gshadow, /etc/subuid and /etc/subgid only, never a package's
# copy of one (<root>/sw/*/etc), though they read the packages' passwd,
# group and login.defs.

. "$srcdir/common.sh"

packages "$root"
cat > "$root/sw/glibc/etc/shadow" <<END
root:\$6\$pkg\$roothash:20000:0:99999:7:::
daemon:\$6\$pkg\$daemonhash:20000:0:99999:7:::
me:\$6\$pkg\$mehash:20000:0:90:7:::
ghost:\$6\$pkg\$ghosthash:20000:0:99999:7:::
END
cat > "$root/sw/glibc/etc/gshadow" <<END
wheel:\$6\$pkg\$wheelhash::daemon
ghost:\$6\$pkg\$ghosthash::
END
echo 'alice:100000:65536' > "$root/sw/glibc/etc/subuid"
echo 'alice:100000:65536' > "$root/sw/glibc/etc/subgid"
cp -r "$root/sw" "$scratch/sw"

# passwd -S and chage -l: "me" has no password and no aging.
"$src/passwd" -P "$root" -S me | grep -qE '^me NP( |$)' || fail 'passwd -S me'
"$src/chage" -P "$root" -l me > "$scratch/out"
grep -q '^Maximum number of days between password change.*: -1$' "$scratch/out" \
	|| fail "chage -l me: $(cat "$scratch/out")"

# usermod -L: daemon's new shadow entry is its passwd's "*", locked.
"$src/usermod" -P "$root" -L daemon
grep -qx 'daemon:!\*:.*' "$root/etc/shadow" || fail "usermod -L: $(cat "$root/etc/shadow")"

# chpasswd: only root's new entry joins /etc/shadow.
echo 'root:Secret0ne' | "$src/chpasswd" -P "$root" -c YESCRYPT
test "$(grep -c '' "$root/etc/shadow")" = 2 || fail "chpasswd: $(cat "$root/etc/shadow")"
! grep -q 'pkg' "$root/etc/shadow" || fail 'a package hash in /etc/shadow'

# pwck and grpck don't see the packages' ghost entries.
"$src/pwck" -r "$root/etc/passwd" "$root/etc/shadow" > "$scratch/out" 2>&1 || :
! grep -q ghost "$scratch/out" || fail "pwck: $(cat "$scratch/out")"
echo 'wheel:x:2144053128:' > "$root/etc/group"
: > "$root/etc/gshadow"
"$src/grpck" -r "$root/etc/group" "$root/etc/gshadow" > "$scratch/out" 2>&1 || :
! grep -q ghost "$scratch/out" || fail "grpck: $(cat "$scratch/out")"

# useradd: alice's package ranges don't count, so bob gets the first.
: > "$root/etc/subuid"
: > "$root/etc/subgid"
"$src/useradd" -P "$root" -M bob
grep -qx 'bob:100000:65536' "$root/etc/subuid" || fail "subuid: $(cat "$root/etc/subuid")"
grep -qx 'bob:100000:65536' "$root/etc/subgid" || fail "subgid: $(cat "$root/etc/subgid")"

diff -r "$scratch/sw" "$root/sw" || fail 'a package file changed'
