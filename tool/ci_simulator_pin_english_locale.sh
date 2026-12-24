#!/usr/bin/env bash
# Pin an iOS Simulator's language/region to English for deterministic UI tests.
set -euo pipefail

ci_simulator_pin_english_locale() {
  local udid="${1:-}"
  if [[ ! "$udid" =~ ^[0-9A-F-]{36}$ ]]; then
    echo "warning: ci_simulator_pin_english_locale: invalid UDID '${udid:-}'" >&2
    return 0
  fi

  echo "==> Pin simulator ${udid} locale to en / en_US (UI test determinism)"
  xcrun simctl spawn "$udid" defaults write "Apple Global Domain" AppleLanguages -array en
  xcrun simctl spawn "$udid" defaults write "Apple Global Domain" AppleLocale -string en_US
  xcrun simctl spawn "$udid" defaults write .GlobalPreferences AppleLanguages -array en 2>/dev/null || true
  xcrun simctl spawn "$udid" defaults write .GlobalPreferences AppleLocale -string en_US 2>/dev/null || true
}

if [[ "${BASH_SOURCE[0]:-}" == "${0}" ]]; then
  ci_simulator_pin_english_locale "${1:-}"
fi
