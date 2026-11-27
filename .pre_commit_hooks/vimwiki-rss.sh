#!/usr/bin/env bash
# pre-commit hook to generate the diary RSS feed with :VimwikiRss.
# vimwiki-cli has no rss command, so drive Vim the same way it does.
# Assumes:
#   `git config vimwiki.options` may contain --count=N (wiki number, default 2).
#   `git config ghppages.pathhtml <absolute path>/docs`. Defaults to "docs".
#   Editor is $VIMWIKI_EDITOR, then $EDITOR, then vim.
# The feed takes the first rss_max_items diary entries in diary_sort order, so
# force "desc" for this run to publish the newest entries.

if git config --get-colorbool color.interactive
then
  # See https://github.com/vimwiki/vimwiki/blob/master/doc/logo.svg
  say_prefix='\e[90mvim\e[92m|\e[37mrss\e[0m'
else
  say_prefix='vimwiki-rss'
fi

say () {
  printf '%b: %s' "$say_prefix" "$*"
}

say_done () {
  printf 'done.\n'
}

count=$(git config vimwiki.options | sed -n 's/.*--count[= ]\([0-9]\+\).*/\1/p')
count=${count:-2}
editor=${VIMWIKI_EDITOR:-${EDITOR:-vim}}
pathhtml=$(git config ghppages.pathhtml || echo docs)
rss="$pathhtml/rss.xml"

say 'Generating diary RSS feed...'
rm -f "$rss"
"$editor" -c "VimwikiIndex $count" \
  -c 'call vimwiki#vars#set_wikilocal("diary_sort", "desc")' \
  -c 'VimwikiRss' \
  -c 'qa!' </dev/null >/dev/null 2>&1

if ! test -s "$rss"
then
  printf 'failed: %s not generated.\n' "$rss" >&2
  exit 1
fi
say_done
