# useradd, usermod and userdel change a user's memberships in the
# packages' groups too: each package group that changes is copied into
# /etc/group, changed, and the package's file is left as it is.

. "$srcdir/common.sh"

packages "$root"
cat >> "$root/sw/dbus/etc/group" <<END
staff:x:1100000001:alice,bob
audio:x:1100000002:alicenew,bob
video:x:1100000003:bob
games:x:1100000004:alicenew
floppy:x:1100000005:bob
cdrom:x:1100000006:carol
END
cp -r "$root/sw" "$scratch/sw"
echo 'USERGROUPS_ENAB yes' > "$root/etc/login.defs"

# group NAME ENTRY: /etc/group's NAME is ENTRY ("" for none).
group() {
	local got
	got="$(grep "^$1:" "$root/etc/group" || :)"
	test "$got" = "$2" || fail "/etc/group has '$got', not '$2'"
}

# useradd -G, by name and by ID.
"$src/useradd" -P "$root" -M -G wheel alice
"$src/useradd" -P "$root" -M -G 1470291244 carol
"$src/useradd" -P "$root" -M bob
group wheel 'wheel:x:2144053128:alice'
group messagebus 'messagebus:x:1470291244:carol'

# usermod -l renames the user in all of its groups, the packages' too.
"$src/usermod" -P "$root" -l alicenew alice
group wheel 'wheel:x:2144053128:alicenew'
group staff 'staff:x:1100000001:bob,alicenew'
group audio ''

# usermod -G leaves every group it doesn't name.
"$src/usermod" -P "$root" -G '' alicenew
group wheel 'wheel:x:2144053128:'
group staff 'staff:x:1100000001:bob'
group audio 'audio:x:1100000002:bob'
group games 'games:x:1100000004:'
group video ''

# usermod -aG joins, and -rG leaves, a package's group or a copy.
"$src/usermod" -P "$root" -aG video alicenew
group video 'video:x:1100000003:bob,alicenew'
"$src/usermod" -P "$root" -rG video alicenew
group video 'video:x:1100000003:bob'
"$src/usermod" -P "$root" -rG cdrom carol
group cdrom 'cdrom:x:1100000006:'

# userdel takes the user out of all of its groups, the packages' too.
"$src/userdel" -P "$root" bob
group staff 'staff:x:1100000001:'
group audio 'audio:x:1100000002:'
group video 'video:x:1100000003:'
group floppy 'floppy:x:1100000005:'

diff -r "$scratch/sw" "$root/sw" || fail 'a package file changed'
