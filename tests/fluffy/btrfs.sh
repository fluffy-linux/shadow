# A home directory on a btrfs filesystem is made and removed by btrfs,
# which is found through PATH, by itself (no env runs it); and if it
# fails, or there is none, that is an error.

. "$srcdir/common.sh"

mkdir "$scratch/bin" "$scratch/empty"
cat > "$scratch/bin/btrfs" <<-END
	#!$BASH
	printf '<%s>' "\$@" >> "$scratch/said"
	test "\$3" != /full
END
chmod +x "$scratch/bin/btrfs"

PATH="$scratch/bin" ./btrfs create "/home/a b" || fail "create"
PATH="$scratch/bin" ./btrfs remove "/home/a b" || fail "remove"
test "$(cat "$scratch/said")" = "<subvolume><create></home/a b><subvolume><delete><-C></home/a b>" \
	|| fail "btrfs was told: $(cat "$scratch/said")"
if PATH="$scratch/bin" ./btrfs create /full
then
	fail "btrfs failed, and nobody said so"
fi
if PATH="$scratch/empty" ./btrfs remove /home/a
then
	fail "no btrfs, and nobody said so"
fi
