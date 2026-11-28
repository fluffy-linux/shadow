# The database files a program creates under --prefix, which drops
# privileges, are the caller's own, so that the next program can update
# them.  Run by root, they are root's, and /etc/shadow is read-only, as
# without --prefix.

. "$srcdir/common.sh"

# Shadowed passwords and groups from the start, so /etc/shadow and
# /etc/gshadow are created too, and a group for each user.
printf '%s\n' 'FORCE_SHADOW yes' 'USERGROUPS_ENAB yes' > "$root/etc/login.defs"

"$src/useradd" -P "$root" -M alice
"$src/useradd" -P "$root" -M bob

for f in passwd group shadow gshadow
do
	grep -q '^alice:' "$root/etc/$f" || fail "alice is not in $f"
	grep -q '^bob:' "$root/etc/$f" || fail "bob is not in $f"
	test "$(stat -c %u:%g "$root/etc/$f")" = "$(id -u):$(id -g)" \
		|| fail "$f is not ours"
done
test "$(stat -c %a "$root/etc/passwd")" = 644 || fail 'passwd is not 644'
test "$(stat -c %a "$root/etc/group")" = 644 || fail 'group is not 644'
if test "$(id -u)" = 0
then
	mode=400
else
	mode=600
fi
for f in shadow gshadow
do
	test "$(stat -c %a "$root/etc/$f")" = $mode || fail "$f is not $mode"
done
