/*
 * SPDX-FileCopyrightText: 2026, Toushun
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#ifndef _VENDOR_H_
#define _VENDOR_H_

#include "config.h"

#include <glob.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>

/*
 * Fluffy's packages carry their own entries of a system's databases:
 * every /sw/<pkg>/etc/passwd and /sw/<pkg>/etc/group, read-only, are
 * read with the system's /etc/passwd and /etc/group, as Fluffy's C
 * library reads them (the system's own file first: an entry there wins
 * over a package's of the same name).  And their settings: every
 * /sw/<pkg>/etc/login.defs is read before the system's /etc/login.defs,
 * which has the final say.
 */

/*
 * The files of one database, opened one at a time: the system's own
 * file FILE (if OWN), then the packages' copies, in glob(3)'s order.
 * FILE is a database file under some root, such as /etc/passwd or
 * <root>//etc/passwd (as --prefix names it), and ETC its path in the
 * root (PASSWD_FILE); its packages' copies are <root>/sw/ * /etc/passwd.
 * A FILE that is not ETC under a root has no packages' copies.  Files
 * that can't be opened are skipped.
 */
struct dbfiles {
	/*@null@*/const char  *own;	/* still to be opened */
	glob_t      gl;
	bool        globbed;
	size_t      next;		/* the next of gl's files to open */
	/*@null@*/FILE        *fp;
	/*@null@*/const char  *name;	/* fp's */
};

/*
 * Whether FILE is a system's database file ETC (such as /etc/passwd,
 * or <root>//etc/passwd): one that may not exist, its users or groups
 * then all the packages'.
 */
extern bool is_system_db (const char *file, const char *etc);

extern void dbfiles_open (struct dbfiles *df, const char *file,
                          const char *etc, bool own);
/* The next file, after closing the previous one; NULL after the last. */
extern /*@null@*/FILE *dbfiles_next (struct dbfiles *df);
/* The name of the file dbfiles_next opened last. */
extern /*@null@*/const char *dbfiles_name (const struct dbfiles *df);
/* Close the files: also fine on a closed or zeroed struct dbfiles. */
extern void dbfiles_close (struct dbfiles *df);

#endif
