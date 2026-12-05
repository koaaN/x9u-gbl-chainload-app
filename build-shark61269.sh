#!/usr/bin/env bash
set -euo pipefail

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
upstream=https://github.com/kpgc10kai/Shark-en.git
commit=da3b29111f80717c3b8b45c79a94dcabcbdf3d5a
cache_dir=${X9U_SHARK61269_CACHE:-/tmp/x9u-shark61269-upstream}
runner_sha256=f7a621fcf204e4ca0184b1b8328e4ed424016138c3fcd27d2bae9e84e9a8dc3c

if [[ ! -d "$cache_dir/.git" ]]; then
  git clone --filter=blob:none --no-checkout "$upstream" "$cache_dir"
fi
if ! git -C "$cache_dir" cat-file -e "$commit^{commit}" 2>/dev/null; then
  git -C "$cache_dir" fetch --depth=1 origin "$commit"
fi

stage_dir=$(mktemp -d /tmp/x9u-shark61269-build.XXXXXX)
cleanup() {
  rm -rf -- "$stage_dir"
}
trap cleanup EXIT

git -C "$cache_dir" archive "$commit" | tar -x -C "$stage_dir"
runner="$stage_dir/app/app/src/main/jniLibs/arm64-v8a/libk61269.so"
printf '%s  %s\n' "$runner_sha256" "$runner" | sha256sum -c -

install -d "$project_dir/android-app/app/src/main/assets"
install -m 0755 "$runner" \
  "$project_dir/android-app/app/src/main/assets/shark61269"
install -m 0644 "$stage_dir/LICENSE" \
  "$project_dir/android-app/app/src/main/assets/shark61269-GPL-3.0.txt"

sha256sum \
  "$project_dir/android-app/app/src/main/assets/shark61269" \
  "$project_dir/android-app/app/src/main/assets/shark61269-GPL-3.0.txt"
