/*
 * btrfs create|remove PATH: what useradd and userdel do for a home
 * directory on a btrfs filesystem.
 */
#include "config.h"

#include <stdio.h>
#include <string.h>

#include "btrfs.h"
#include "shadowlog.h"


int main(int argc, char *argv[])
{
	if (argc != 3)
		return 2;

	log_set_progname("btrfs-test");
	log_set_logfd(stderr);

	if (strcmp(argv[1], "create") == 0)
		return btrfs_create_subvolume(argv[2]) != 0;
	return btrfs_remove_subvolume(argv[2]) != 0;
}
