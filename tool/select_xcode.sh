#!/usr/bin/env bash
# Select Xcode under /Applications, plus the active xcode-select install when it
# lives outside /Applications (floor: 26.5; GHA Delivery sets
# SUPER_DEMO_XCODE_MIN_VERSION=27). Self-hosted Macs may keep Xcode on an
# external volume while /Applications/Xcode.app is a dangling symlink.
# CI: newest *released* first; beta/preview only if no released install qualifies.
# CI also prefers a released Xcode (same major) whose iOS Simulator SDK is covered
# by an installed standard iOS runtime, so UI tests run on a matching runtime.
# Local: newest install (released or seed) for README toolchain parity.
#
# Escape hatches:
#   SUPER_DEMO_XCODE_MIN_VERSION=26.5  — allow older hosts / macos-26 images
#   SUPER_DEMO_XCODE_SELECTED=1 + DEVELOPER_DIR — skip re-selection
set -euo pipefail

MIN_VERSION="${SUPER_DEMO_XCODE_MIN_VERSION:-26.5}"

if [[ -n "${SUPER_DEMO_XCODE_SELECTED:-}" ]]; then
  if [[ -n "${DEVELOPER_DIR:-}" && -x "${DEVELOPER_DIR}/usr/bin/xcodebuild" ]]; then
    return 0 2>/dev/null || exit 0
  fi
  unset SUPER_DEMO_XCODE_SELECTED
fi

version_meets_min() {
  local ver="$1"
  local lowest
  lowest="$(printf '%s\n%s\n' "$MIN_VERSION" "$ver" | sort -V | head -n1)"
  [[ "$lowest" == "$MIN_VERSION" ]]
}

xcode_build_number() {
  local app="$1"
  local build
  # Live xcodebuild is authoritative (Info.plist may omit the seed letter suffix).
  build="$("$app/Contents/Developer/usr/bin/xcodebuild" -version 2>/dev/null | sed -n '2p' | awk '{print $NF}')"
  if [[ -z "$build" ]]; then
    build="$(/usr/libexec/PlistBuddy -c 'Print :DTXcodeBuild' "$app/Contents/Info.plist" 2>/dev/null || true)"
  fi
  printf '%s' "$build" | tr -d '[:space:]'
}

path_looks_beta() {
  local base
  base="$(basename "$1")"
  [[ "$base" == *[Bb]eta* || "$base" == *[Pp]review* ]]
}

# Seed/beta by ProductBuildVersion (letter suffix) or metadata — not by path alone.
# GHA may keep `_beta` in the app *name* after GM; build number is authoritative for
# released-vs-seed ranking. Path labels only affect path preference + log honesty.
is_beta_xcode() {
  local app="$1"
  local info short build
  build="$(xcode_build_number "$app")"
  if [[ -n "$build" ]]; then
    if [[ "$build" =~ [A-Za-z]$ ]]; then
      return 0
    fi
    return 1
  fi
  if path_looks_beta "$app"; then
    return 0
  fi
  info="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleGetInfoString' "$app/Contents/Info.plist" 2>/dev/null || true)"
  if [[ "$info" == *[Bb]eta* || "$info" == *[Pp]review* ]]; then
    return 0
  fi
  short="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist" 2>/dev/null || true)"
  if [[ "$short" == *[Bb]eta* || "$short" == *[Pp]review* ]]; then
    return 0
  fi
  return 1
}

xcode_short_version() {
  local app="$1"
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist" 2>/dev/null \
    | sed -E 's/[^0-9.].*$//' \
    | tr -d '[:space:]'
}

resolve_app() {
  local app="$1"
  if command -v realpath >/dev/null 2>&1; then
    realpath "$app"
  else
    (cd "$app" && pwd -P)
  fi
}

# Ranked rows:
#   channel(0=released,1=beta) \t version \t path_penalty(0=clean,1=_beta/_preview) \t path
# Keep every /Applications alias (e.g. Xcode_27.1.app → Xcode_27.1_beta.app) so CI can
# prefer the clean non-beta path label when several names share one install.
rank_file="$(mktemp)"
trap 'rm -f "$rank_file"' EXIT

shopt -s nullglob
apps=(/Applications/Xcode*.app /Applications/Xcode.app)
shopt -u nullglob

# When /Applications has no usable Xcode (dangling symlink, external volume),
# still consider the active xcode-select DeveloperDir's .app bundle.
xcode_select_developer="$(xcode-select -p 2>/dev/null || true)"
if [[ "$xcode_select_developer" == */Contents/Developer ]]; then
  xcode_select_app="${xcode_select_developer%/Contents/Developer}"
  if [[ "$xcode_select_app" == *.app && "$xcode_select_app" != /Applications/* ]]; then
    apps+=("$xcode_select_app")
  fi
fi

seen_paths=$'\n'
seen_resolved=$'\n'
for app in "${apps[@]}"; do
  [[ -d "$app" ]] || continue
  [[ -x "$app/Contents/Developer/usr/bin/xcodebuild" ]] || continue

  # Deduplicate identical path strings and resolved installs (aliases / xcode-select).
  if [[ "$seen_paths" == *$'\n'"$app"$'\n'* ]]; then
    continue
  fi
  resolved_app="$(resolve_app "$app")"
  if [[ "$seen_resolved" == *$'\n'"$resolved_app"$'\n'* ]]; then
    continue
  fi
  seen_paths="${seen_paths}${app}"$'\n'
  seen_resolved="${seen_resolved}${resolved_app}"$'\n'

  ver="$(xcode_short_version "$app")"
  if [[ -z "$ver" ]] || ! version_meets_min "$ver"; then
    continue
  fi

  channel=0
  if is_beta_xcode "$app"; then
    channel=1
  fi
  path_penalty=0
  if path_looks_beta "$app"; then
    path_penalty=1
  fi
  printf '%s\t%s\t%s\t%s\n' "$channel" "$ver" "$path_penalty" "$app" >>"$rank_file"
done

if [[ ! -s "$rank_file" ]]; then
  echo "error: no Xcode >= ${MIN_VERSION} found under /Applications or xcode-select" >&2
  echo "Installed Xcode apps:" >&2
  find /Applications -maxdepth 1 -iname '*xcode*' -print 2>/dev/null >&2 || true
  if [[ -n "${xcode_select_developer:-}" ]]; then
    echo "xcode-select -p: ${xcode_select_developer}" >&2
  fi
  exit 1
fi

# Numeric major.minor key (27.2.1 -> 27002) for SDK/runtime comparisons.
major_minor_key() {
  awk -F. '{ printf "%d\n", ($1 * 1000) + $2 }' <<<"$1"
}

xcode_simulator_sdk() {
  DEVELOPER_DIR="$1/Contents/Developer" xcrun --show-sdk-version --sdk iphonesimulator 2>/dev/null || true
}

# Newest installed iOS runtime that hosts a standard iPhone (same order as the
# CI simulator picker). Runs in a subshell so DEVELOPER_DIR is not leaked.
newest_standard_ios_runtime() {
  local dev="$1/Contents/Developer"
  DEVELOPER_DIR="$dev" PATH="${dev}/usr/bin:${PATH}" bash -c '
    source "$1/ios_simulator_runtime.sh"
    runtimes="$(select_ios_runtime_ids_prefer_standard || true)"
    rid="$(sed -n "1p" <<<"$runtimes")"
    [[ -n "$rid" ]] || exit 0
    ios_runtime_version "$rid"
  ' _ "$2"
}

# GHA images can ship a newer Xcode before its simulator runtime (27.3 SDK with
# iOS 27.2 runtime on run 52234196825: every UI shard hit UI-query timeouts).
prefer_runtime_matched_xcode() {
  local newest="$1"
  local tool_dir sdk runtime runtime_key major channel ver app candidate_sdk
  sdk="$(xcode_simulator_sdk "$newest")"
  [[ -n "$sdk" ]] || return 0
  tool_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  runtime="$(newest_standard_ios_runtime "$newest" "$tool_dir" || true)"
  [[ -n "$runtime" ]] || return 0
  runtime_key="$(major_minor_key "$runtime")"
  (( $(major_minor_key "$sdk") > runtime_key )) || return 0

  major="${sdk%%.*}"
  while IFS=$'\t' read -r channel ver _ app; do
    [[ "$channel" == "0" && "${ver%%.*}" == "$major" ]] || continue
    candidate_sdk="$(xcode_simulator_sdk "$app")"
    [[ -n "$candidate_sdk" ]] || continue
    if (( $(major_minor_key "$candidate_sdk") <= runtime_key )); then
      echo "==> iOS Simulator SDK ${sdk} > newest installed iOS runtime ${runtime}; using matching Xcode ${ver}" >&2
      printf '%s\n' "$app"
      return 0
    fi
  done < <(sort -t $'\t' -k1,1n -k2,2Vr -k3,3n "$rank_file")
}

if [[ "${CI:-}" == "true" ]]; then
  # CI: released first, then highest version, then clean (non-_beta) path label.
  xcode_app="$(sort -t $'\t' -k1,1n -k2,2Vr -k3,3n "$rank_file" | head -n1 | cut -f4)"
  if [[ "${CI_DOWNLOAD_IOS_PLATFORM:-0}" != "1" ]]; then
    matched_xcode="$(prefer_runtime_matched_xcode "$xcode_app" || true)"
    if [[ -n "$matched_xcode" ]]; then
      xcode_app="$matched_xcode"
    fi
  fi
else
  # Local: newest version (seed OK) so README Xcode 27 hosts keep working.
  xcode_app="$(sort -t $'\t' -k2,2Vr -k3,3n "$rank_file" | head -n1 | cut -f4)"
fi

# Prefer a resolved path for DEVELOPER_DIR stability, but keep the chosen
# (often clean-alias) path for logging.
xcode_real="$(resolve_app "$xcode_app")"
developer_dir="${xcode_app}/Contents/Developer"
developer_bin="${developer_dir}/usr/bin"
export DEVELOPER_DIR="$developer_dir"
export PATH="${developer_bin}:${PATH}"
current_dir="$(xcode-select -p 2>/dev/null || true)"
if [[ "$current_dir" != "$developer_dir" && "$current_dir" != "${xcode_real}/Contents/Developer" ]]; then
  if [[ "${CI:-}" == "true" ]]; then
    sudo xcode-select -s "$developer_dir"
  elif ! xcode-select -s "$developer_dir" 2>/dev/null; then
    echo "warning: run: sudo xcode-select -s ${developer_dir}" >&2
  fi
fi

if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "DEVELOPER_DIR=${developer_dir}" >>"$GITHUB_ENV"
fi
if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "${developer_bin}" >>"$GITHUB_PATH"
fi

xcodebuild="${developer_bin}/xcodebuild"
version_line="$("$xcodebuild" -version 2>/dev/null | sed -n '1p')"
build_line="$("$xcodebuild" -version 2>/dev/null | sed -n '2p')"
build_is_beta=0
if is_beta_xcode "$xcode_app"; then
  build_is_beta=1
fi
path_is_beta=0
if path_looks_beta "$xcode_app"; then
  path_is_beta=1
fi

if [[ "$build_is_beta" -eq 1 ]]; then
  if [[ "${CI:-}" == "true" ]]; then
    channel_label="beta/preview (no released install qualifies)"
  else
    channel_label="local newest (seed/beta allowed)"
  fi
elif [[ "$path_is_beta" -eq 1 ]]; then
  # GM/release build still living under a _beta/_preview path label (no clean alias).
  channel_label="released (GM build; path still labelled beta/preview)"
else
  channel_label="released"
fi

echo "Using ${xcode_app} [${channel_label}]"
if [[ "$xcode_app" != "$xcode_real" ]]; then
  echo "realpath=${xcode_real}"
fi
echo "${version_line}"
if [[ -n "$build_line" ]]; then
  echo "${build_line}"
fi
echo "xcodebuild=$(command -v xcodebuild)"

picked_ver="$(echo "$version_line" | sed -E 's/^Xcode[[:space:]]+//' | sed -E 's/[^0-9.].*$//' | tr -d '[:space:]')"
if [[ -z "$picked_ver" ]] || ! version_meets_min "$picked_ver"; then
  echo "error: expected Xcode >= ${MIN_VERSION}, got: ${version_line}" >&2
  exit 1
fi

export SUPER_DEMO_XCODE_SELECTED=1
if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "SUPER_DEMO_XCODE_SELECTED=1" >>"$GITHUB_ENV"
fi
