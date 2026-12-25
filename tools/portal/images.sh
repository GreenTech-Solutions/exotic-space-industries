#!/usr/bin/env bash
# Sets the gallery of the mod portal page from tools/portal/images.txt: takes each image from images/ or downloads it,
# uploads it and puts the uploaded images on the page in the listed order. An image id is the SHA1 of the file; an image
# the portal already has is not uploaded again, its SHA1 goes in the list, so the script can be rerun.
# Needs an API key with "ModPortal: Edit Mods" in FACTORIO_TOKEN. https://wiki.factorio.com/Mod_images_API
#   gh workflow run gallery.yml              run with the repository secret (.github/workflows/gallery.yml)
#   FACTORIO_TOKEN=... tools/portal/images.sh
#   tools/portal/images.sh --dry-run         download the images and print their ids without sending them
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
mod=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["name"])' "$repo/info.json")
dry=false
[ "${1:-}" = "--dry-run" ] && dry=true
if ! $dry && [ -z "${FACTORIO_TOKEN:-}" ]; then
  echo "error: FACTORIO_TOKEN is not set" >&2
  exit 1
fi

json() {
  python3 - "$1" "$2" <<'PY'
import json, sys
r = json.loads(sys.argv[1])
v = r.get(sys.argv[2])
if v is None:
    sys.exit("error: %s: %s" % (r.get("error"), r.get("message")))
print(v)
PY
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ids=()
n=0
while read -r url; do
  case "$url" in ''|'#'*) continue ;; esac
  n=$((n + 1))
  case "$url" in
    http*) file="$tmp/$n.png"; curl -fsSL "$url" -o "$file" ;;
    *) file="$here/images/$url" ;;
  esac
  sha=$(python3 -c 'import hashlib, sys; print(hashlib.sha1(open(sys.argv[1], "rb").read()).hexdigest())' "$file")
  if $dry; then
    ids+=("$sha")
    continue
  fi
  upload=$(json "$(curl -sS -X POST https://mods.factorio.com/api/v2/mods/images/add \
    -H "Authorization: Bearer $FACTORIO_TOKEN" --form-string "mod=$mod")" upload_url)
  answer=$(curl -sS -X POST "$upload" -F "image=@$file")
  case "$answer" in
    # an earlier run uploaded it: the portal refuses a second copy, and the id is the SHA1 of the file
    *'"Image already exists"'*) ids+=("$sha") ;;
    *) ids+=("$(json "$answer" id)") ;;
  esac
done < "$here/images.txt"

list=$(IFS=,; echo "${ids[*]}")
if $dry; then
  echo "$mod: $list"
  exit 0
fi
json "$(curl -sS -X POST https://mods.factorio.com/api/v2/mods/images/edit \
  -H "Authorization: Bearer $FACTORIO_TOKEN" --form-string "mod=$mod" --form-string "images=$list")" success > /dev/null
echo "updated the gallery of https://mods.factorio.com/mod/$mod: ${#ids[@]} images"
