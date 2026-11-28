# The programs find the packages' users and groups (/sw/*/etc/passwd
# and group) that the system's own files don't have, and an update to
# one of them goes to the system's own file, where it wins over the
# package's; the package's file is never written.

. "$srcdir/common.sh"

packages "$root"
cp -r "$root/sw" "$scratch/sw"
echo 'USERGROUPS_ENAB yes' > "$root/etc/login.defs"

# usermod changes a package's user: a copy of it, in /etc/passwd.
"$src/usermod" -P "$root" -c 'Modified Daemon' daemon
grep -qx 'daemon:\*:1931809929:1931809929:Modified Daemon:/dev/null:/sw/coreutils/bin/false' \
	"$root/etc/passwd" || fail 'usermod -c daemon'

# groupmod changes a package's group: a copy of it, in /etc/group.
"$src/groupmod" -P "$root" -g 3000 wheel
grep -qx 'wheel:x:3000:' "$root/etc/group" || fail 'groupmod -g wheel'

# userdel removes the copy, and leaves the package's group of the same
# name alone (USERGROUPS_ENAB would remove the user's own group).
"$src/userdel" -P "$root" daemon
! grep -q '^daemon:' "$root/etc/passwd" || fail 'userdel daemon'

diff -r "$scratch/sw" "$root/sw" || fail 'a package file changed'

# pwck finds the user of a shadow entry among the packages' for a
# system's /etc/passwd, and only there.
echo 'messagebus:*:20000:0:99999:7:::' > "$root/etc/shadow"
"$src/pwck" -r "$root/etc/passwd" "$root/etc/shadow" > "$scratch/out" 2>&1 || :
! grep -q 'messagebus' "$scratch/out" || fail 'pwck: messagebus'
cp "$root/etc/passwd" "$root/etc/shadow" "$scratch/"
"$src/pwck" -r "$scratch/passwd" "$scratch/shadow" > "$scratch/out" 2>&1 || :
grep -q "no matching password file entry in $scratch/passwd" "$scratch/out" \
	|| fail 'pwck: messagebus in plain files'
