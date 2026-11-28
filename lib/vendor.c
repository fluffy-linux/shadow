/*
 * SPDX-FileCopyrightText: 2026, Toushun
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "config.h"

#include <glob.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "alloc/malloc.h"
#include "string/strcmp/streq.h"
#include "vendor.h"


bool is_system_db (const char *file, const char *etc)
{
	size_t  flen = strlen (file);
	size_t  elen = strlen (etc);

	return flen >= elen && streq (file + flen - elen, etc);
}


/*
 * vendor_pattern - the pattern of FILE's packages' copies, or NULL
 *
 * <root>/sw/ * <etc> for FILE <root><etc> (any slashes the root ends
 * with dropped), with each pattern character of the root quoted, as
 * [*], [?] and [[].  The caller frees it.
 */
static /*@null@*/char *vendor_pattern (const char *file, const char *etc)
{
	size_t  elen = strlen (etc);
	size_t  rlen;
	char    *pat, *p;

	if (!is_system_db (file, etc)) {
		return NULL;
	}
	rlen = strlen (file) - elen;
	while (rlen > 0 && file[rlen - 1] == '/') {
		rlen--;
	}

	pat = xmalloc_T (3 * rlen + strlen ("/sw/*") + elen + 1, char);
	p = pat;
	for (size_t i = 0; i < rlen; i++) {
		if (strchr ("*?[", file[i]) != NULL) {
			*p++ = '[';
			*p++ = file[i];
			*p++ = ']';
		} else {
			*p++ = file[i];
		}
	}
	p = stpcpy (p, "/sw/*");
	strcpy (p, etc);
	return pat;
}


void dbfiles_open (struct dbfiles *df, const char *file, const char *etc,
                   bool own)
{
	char  *pat;

	df->own = own ? file : NULL;
	df->globbed = false;
	df->next = 0;
	df->fp = NULL;
	df->name = NULL;

	pat = vendor_pattern (file, etc);
	if (NULL == pat) {
		return;
	}
	/* No match (or an error) leaves gl_pathc 0 or what was found. */
	(void) glob (pat, GLOB_NOESCAPE, NULL, &df->gl);
	df->globbed = true;
	free (pat);
}


/*@null@*/FILE *dbfiles_next (struct dbfiles *df)
{
	if (NULL != df->fp) {
		(void) fclose (df->fp);
		df->fp = NULL;
	}
	if (NULL != df->own) {
		df->name = df->own;
		df->fp = fopen (df->own, "r");
		df->own = NULL;
	}
	while (NULL == df->fp && df->globbed && df->next < df->gl.gl_pathc) {
		df->name = df->gl.gl_pathv[df->next++];
		df->fp = fopen (df->name, "r");
	}
	return df->fp;
}


/*@null@*/const char *dbfiles_name (const struct dbfiles *df)
{
	return df->name;
}


void dbfiles_close (struct dbfiles *df)
{
	if (NULL != df->fp) {
		(void) fclose (df->fp);
		df->fp = NULL;
	}
	if (df->globbed) {
		globfree (&df->gl);
		df->globbed = false;
	}
	df->own = NULL;
}
