#!/bin/bash
set -e

REPO_URL="$1"
TARGET_DIR="$2"
EXT_ARG="${3:-sol}"   # default: sol

if [ -z "$REPO_URL" ] || [ -z "$TARGET_DIR" ]; then
  echo "Usage: ./col0niz3r.sh <git_repo_url> <target_folder> [ext1,ext2,...]"
  echo "  e.g: ./col0niz3r.sh https://github.com/... ./out sol"
  echo "       ./col0niz3r.sh https://github.com/... ./out rs"
  echo "       ./col0niz3r.sh https://github.com/... ./out sol,rs,go"
  exit 1
fi

REPO_NAME="$(basename -s .git "$REPO_URL")"
CLONE_DIR="$TARGET_DIR/$REPO_NAME"

# Derive output filename from first extension
FIRST_EXT="${EXT_ARG%%,*}"
OUTFILE="collection_contract.${FIRST_EXT}"

mkdir -p "$TARGET_DIR"
rm -rf "$CLONE_DIR"
git clone --depth 1 "$REPO_URL" "$CLONE_DIR" >/dev/null 2>&1

# Build find args: -name "*.sol" -o -name "*.rs" ...
FIND_ARGS=()
IFS=',' read -ra EXTS <<< "$EXT_ARG"
for i in "${!EXTS[@]}"; do
  ext="${EXTS[$i]}"
  [ $i -gt 0 ] && FIND_ARGS+=("-o")
  FIND_ARGS+=(-name "*.${ext}")
done

find "$CLONE_DIR" -type f \( "${FIND_ARGS[@]}" \) | sort | while read -r file; do
  printf "\n\n// ===== FILE: %s =====\n\n" "${file#$CLONE_DIR/}"
  cat "$file"
done > "$TARGET_DIR/$OUTFILE"

pbcopy < "$TARGET_DIR/$OUTFILE"
echo "Extensions : ${EXT_ARG}"
echo "Saved to   : $TARGET_DIR/$OUTFILE"
echo "Copied to clipboard."
