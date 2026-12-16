#!/usr/bin/env bash
# Downloads every episode of this repo into neat subject folders, with the
# English subtitles built into each MP4. Run it again any time: it only
# fetches episodes you don't have yet (or ones that were re-uploaded).
#
#   curl -fsSL https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.sh | bash -s -- "/path/to/folder"
#
# Optional settings (environment variables):
#   CSE_VIDEOS_DIR  where to save (same as the folder argument)
#   CSE_ONLY        only download paths containing this text, e.g. CSE_ONLY=Maths
#   GITHUB_TOKEN    a GitHub token, only needed if GitHub says "rate limit"

REPO="peterish8/cloud-bigdata-explainers"
BRANCH="main"
NAME="${REPO#*/}"

say()  { printf '%s\n' "$*"; }
warn() { printf 'Warning: %s\n' "$*" >&2; }
die()  { printf 'Error: %s\n' "$*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || die "curl is needed but wasn't found."

# Where the videos go -------------------------------------------------------
if [ -n "${1:-}" ]; then
  DEST="$1"
elif [ -n "${CSE_VIDEOS_DIR:-}" ]; then
  DEST="$CSE_VIDEOS_DIR"
elif [ "$(uname -s)" = "Darwin" ]; then
  DEST="$HOME/Movies/$NAME"
else
  DEST="$HOME/Videos/$NAME"
fi
case "$DEST" in "~"*) DEST="$HOME${DEST#\~}" ;; esac
mkdir -p "$DEST" || die "Couldn't create the folder: $DEST"
STATE="$DEST/.download-state"
touch "$STATE" 2>/dev/null || die "Can't write inside: $DEST"

# ffmpeg is what puts the subtitles inside the MP4 --------------------------
HAVE_FFMPEG=0
if command -v ffmpeg >/dev/null 2>&1; then
  HAVE_FFMPEG=1
else
  warn "ffmpeg isn't installed, so subtitles will be saved as a .srt file next to each video"
  warn "(VLC still picks them up). To have them built into the MP4, install ffmpeg and run this again:"
  if [ "$(uname -s)" = "Darwin" ]; then
    warn "  brew install ffmpeg        (Homebrew: https://brew.sh)"
  else
    warn "  sudo apt install ffmpeg    (Ubuntu/Debian)   or   sudo dnf install ffmpeg   (Fedora)"
  fi
  say ""
fi

# Folder names: sem3/Data-Science -> "Semester 3/Data Science" ----------------
pretty() {
  case "$1" in
    sem[0-9]*) printf 'Semester %s' "${1#sem}" ;;
    gsoc-*)    printf 'GSoC %s' "${1#gsoc-}" ;;
    *)         printf '%s' "$1" | tr '-' ' ' ;;
  esac
}
local_path() {  # repo path of an mp4 -> path under DEST
  repo_dir=$(dirname "$1"); file=$(basename "$1")
  out=""
  old_ifs=$IFS; IFS=/
  for part in $repo_dir; do
    [ -n "$part" ] && [ "$part" != "." ] && out="$out$(pretty "$part")/"
  done
  IFS=$old_ifs
  printf '%s%s' "$out" "$file"
}

# Ask GitHub what's in the repo right now -----------------------------------
say "Checking $REPO for episodes..."
AUTH=()
TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
[ -n "$TOKEN" ] && AUTH=(-H "Authorization: Bearer $TOKEN")
TMPD=$(mktemp -d 2>/dev/null || mktemp -d -t cse) || die "Couldn't make a temp folder."
trap 'rm -rf "$TMPD"' EXIT
code=$(curl -sS -L ${AUTH[@]+"${AUTH[@]}"} -H "Accept: application/vnd.github+json" \
  -o "$TMPD/tree.json" -w '%{http_code}' \
  "https://api.github.com/repos/$REPO/git/trees/$BRANCH?recursive=1") || die "Couldn't reach GitHub. Check your internet and try again."
if [ "$code" != "200" ]; then
  if grep -qi "rate limit" "$TMPD/tree.json" 2>/dev/null; then
    die "GitHub only allows 60 checks an hour from one internet connection, and that's used up. Wait a while and run it again."
  fi
  die "GitHub answered $code. Try again in a few minutes."
fi

# One "sha<TAB>path" line per file, without needing jq or python.
tr -d '\r\n' < "$TMPD/tree.json" | tr '{}' '\n\n' | grep '"type": *"blob"' | while IFS= read -r obj; do
  p=$(printf '%s' "$obj" | sed -n 's/.*"path": *"\([^"]*\)".*/\1/p')
  s=$(printf '%s' "$obj" | sed -n 's/.*"sha": *"\([^"]*\)".*/\1/p')
  [ -n "$p" ] && printf '%s\t%s\n' "$s" "$p"
done > "$TMPD/files.tsv"

awk -F'\t' '$2 ~ /\.mp4$/' "$TMPD/files.tsv" > "$TMPD/videos.tsv"
if [ -n "${CSE_ONLY:-}" ]; then
  grep -F -- "$CSE_ONLY" "$TMPD/videos.tsv" > "$TMPD/v2.tsv"; mv "$TMPD/v2.tsv" "$TMPD/videos.tsv"
fi
total=$(grep -c . "$TMPD/videos.tsv" || true)
[ "$total" -gt 0 ] || die "No videos found in $REPO${CSE_ONLY:+ matching \"$CSE_ONLY\"}."
[ "$total" = 1 ] && word=video || word=videos
say "Found $total $word. Saving to: $DEST"
say ""

raw() { printf 'https://raw.githubusercontent.com/%s/%s/%s' "$REPO" "$BRANCH" "$1" | sed 's/ /%20/g'; }
state_sha() { awk -F'\t' -v p="$1" '$2 == p { s = $1 } END { print s }' "$STATE"; }
set_state() {
  awk -F'\t' -v p="$2" '$2 != p' "$STATE" > "$STATE.tmp" && printf '%s\t%s\n' "$1" "$2" >> "$STATE.tmp" && mv "$STATE.tmp" "$STATE"
}
fetch() {  # url file
  curl -fL --retry 3 --retry-delay 2 --progress-bar -o "$2" "$1" </dev/null
}
has_subs() {  # does the mp4 already carry a subtitle track?
  command -v ffprobe >/dev/null 2>&1 || return 1
  [ -n "$(ffprobe -v error -select_streams s -show_entries stream=index -of csv=p=0 "$1" </dev/null 2>/dev/null)" ]
}
embed() {  # video srt out
  ffmpeg -nostdin -loglevel error -y -i "$1" -i "$2" -map 0 -map 1 -c copy -c:s mov_text \
    -metadata:s:s:0 language=eng -metadata:s:s:0 title=English -metadata:s:s:0 handler_name=English -movflags +faststart "$3"
}

new=0; updated=0; skipped=0; failed=0; i=0
exec 3< "$TMPD/videos.tsv"
while IFS=$'\t' read -r sha path <&3; do
  i=$((i + 1))
  rel=$(local_path "$path")
  out="$DEST/$rel"
  dir=$(dirname "$out"); base=$(basename "$path" .mp4)
  srt_repo="$(dirname "$path")/subtitles/$base.srt"
  srt_sha=$(awk -F'\t' -v p="$srt_repo" '$2 == p { print $1 }' "$TMPD/files.tsv")
  side="${out%.mp4}.srt"
  known=$(state_sha "$path")

  if [ -f "$out" ] && { [ -z "$known" ] || [ "$known" = "$sha" ]; }; then
    # Already here. If ffmpeg was installed since, move the sidecar .srt inside.
    if [ "$HAVE_FFMPEG" = 1 ] && [ -f "$side" ] && ! has_subs "$out"; then
      say "[$i/$total] Adding subtitles inside: $rel"
      if embed "$out" "$side" "$out.tmp.mp4"; then mv -f "$out.tmp.mp4" "$out" && rm -f "$side"; else rm -f "$out.tmp.mp4"; fi
    fi
    [ -z "$known" ] && set_state "$sha" "$path"
    skipped=$((skipped + 1)); continue
  fi

  [ -f "$out" ] && action="Updating" || action="Downloading"
  say "[$i/$total] $action: $rel"
  mkdir -p "$dir" || { failed=$((failed + 1)); continue; }
  part="$out.part"; rm -f "$part" "$out.srt.part" "$out.tmp.mp4"
  if ! fetch "$(raw "$path")" "$part"; then
    warn "couldn't download $path, it will be tried again next time."
    rm -f "$part"; failed=$((failed + 1)); continue
  fi
  got_srt=0
  if [ -n "$srt_sha" ] && fetch "$(raw "$srt_repo")" "$out.srt.part" 2>/dev/null; then got_srt=1; fi
  if [ "$got_srt" = 1 ] && [ "$HAVE_FFMPEG" = 1 ]; then
    if embed "$part" "$out.srt.part" "$out.tmp.mp4"; then
      mv -f "$out.tmp.mp4" "$out"; rm -f "$part" "$out.srt.part" "$side"
    else
      warn "couldn't put the subtitles inside $rel, keeping them as a .srt next to it."
      rm -f "$out.tmp.mp4"; mv -f "$part" "$out"; mv -f "$out.srt.part" "$side"
    fi
  else
    mv -f "$part" "$out"
    [ "$got_srt" = 1 ] && mv -f "$out.srt.part" "$side"
  fi
  set_state "$sha" "$path"
  if [ "$action" = "Updating" ]; then updated=$((updated + 1)); else new=$((new + 1)); fi
done
exec 3<&-

[ $((new + updated + failed)) -gt 0 ] && say ""
msg="Done. $new new, $updated updated, $skipped already here"
[ "$failed" -gt 0 ] && msg="$msg, $failed failed"
say "$msg."
[ "$failed" -gt 0 ] && say "Run the same command again to retry the ones that failed."
say "Your videos are in: $DEST"
exit 0
