# A system's /etc/passwd, /etc/group and /etc/shadow may not exist (its
# users and groups then all the packages'): the programs that only read
# them take them as empty.  A missing file named to pwck or grpck is
# still an error.

. "$srcdir/common.sh"

packages "$root"

# chage -l reads the caller's own entry, a package's.
"$src/chage" -P "$root" -l me > "$scratch/out"
grep -q '^Maximum number of days' "$scratch/out" || fail 'chage -l me'
for f in passwd group shadow
do
	test ! -e "$root/etc/$f" || fail "/etc/$f was created"
done

# pwck and grpck, given a system's files.
"$src/pwck" -r "$root/etc/passwd" "$root/etc/shadow" || fail 'pwck -r'
"$src/grpck" -r "$root/etc/group" || fail 'grpck -r'

# Files that are no system's.
rc=0
"$src/pwck" -r "$scratch/passwd" "$scratch/shadow" 2> /dev/null || rc=$?
test "$rc" = 3 || fail "pwck -r of a missing file exited $rc, not 3"
rc=0
"$src/grpck" -r "$scratch/group" 2> /dev/null || rc=$?
test "$rc" = 3 || fail "grpck -r of a missing file exited $rc, not 3"
