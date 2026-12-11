#!/usr/bin/env bash
# Smoke test: build the site and verify core routes, aliases, search index,
# reference catalogs, AI endpoints, and bare-HTML invariants.
set -euo pipefail
export LC_ALL=C LANG=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

rm -rf public
hugo --gc --minify

fail() { echo "smoke: FAIL — $1" >&2; exit 1; }

# 1. Search index contains core Frothy terms
INDEX="public/index.json"
test -f "$INDEX" || fail "missing $INDEX"
for needle in 'save' 'dangerous.wipe' 'gpio' 'adc' 'blink' 'frothy in y minutes' 'attempt' 'rescue' 'record point' 'wifi.disconnected' 'pad.emit-byte' 'trace.open' 'pulse.play' 'console.read-line' 'console.uart' 'ble.gatt.find' '$baud_1200' 'frothy_propose_candidate' 'print.value'; do
  grep -Fqi "$needle" "$INDEX" || fail "search index missing term: $needle"
done

# 2. Core routes exist
for route in \
  public/index.html \
  public/start/index.html \
  public/install/index.html \
  public/editor/index.html \
  public/flash/index.html \
  public/errors/index.html \
  public/guide/index.html \
  public/guide/editor/index.html \
  public/guide/terminal/index.html \
  public/guide/01-first-live-session/index.html \
  public/guide/02-state-and-events/index.html \
  public/guide/03-persistence-and-recovery/index.html \
  public/guide/04-bench-tools-and-files/index.html \
  public/guide/05-data-buffers-and-errors/index.html \
  public/guide/06-handles-and-ai-audition/index.html \
  public/manual/index.html \
  public/guide/concepts/index.html \
  public/guide/01-what-frothy-is/index.html \
  public/guide/02-getting-started/index.html \
  public/guide/12-ffi-and-c/index.html \
  public/tutorials/index.html \
  public/examples/index.html \
  public/tutorials/blink-an-led/index.html \
  public/tutorials/live-tuning-and-agent-audition/index.html \
  public/reference/index.html \
  public/reference/ten-minutes/index.html \
  public/reference/language/index.html \
  public/reference/words/index.html \
  public/reference/words/index.json \
  public/reference/modules/index.html \
  public/reference/modules/board/index.html \
  public/reference/modules/gpio/index.html \
  public/reference/modules/timing/index.html \
  public/reference/modules/events/index.html \
  public/reference/modules/math-and-random/index.html \
  public/reference/modules/text-bytes-pad/index.html \
  public/reference/modules/i2c/index.html \
  public/reference/modules/uart/index.html \
  public/reference/modules/pwm/index.html \
  public/reference/modules/wifi/index.html \
  public/reference/modules/power/index.html \
  public/reference/modules/signals/index.html \
  public/reference/modules/console/index.html \
  public/reference/modules/bluetooth/index.html \
  public/reference/hardware/index.html \
  public/reference/hardware/gpio/index.html \
  public/reference/device/index.html \
  public/reference/device/interactive-profile/index.html \
  public/reference/device/image-and-persistence/index.html \
  public/reference/toolchain/index.html \
  public/reference/toolchain/cli/index.html \
  public/reference/toolchain/project-and-build/index.html \
  public/reference/toolchain/editor/index.html \
  public/reference/ffi/index.html \
  public/what-makes-frothy-different/index.html \
  public/agent-guide/index.html \
  public/agents/index.html \
  public/limits/index.html \
  public/boards/index.html \
  public/contact/index.html
do
  test -f "$route" || fail "missing route: $route"
done

# 3. Stable error-code and notice anchors
ERRORS_PAGE="public/errors/index.html"
for ((code = 0; code <= 27; code++)); do
  grep -Eq "id=[\"']?code-${code}[\"'> ]" "$ERRORS_PAGE" || fail "errors page missing code-${code} anchor"
done
grep -q 'data-reference-catalog' "$ERRORS_PAGE" || fail "errors page missing catalog shell"
grep -q 'data-diagnostic-catalog' "$ERRORS_PAGE" || fail "errors page missing diagnostic hook"
grep -Fq '13 — not saved' "$ERRORS_PAGE" || fail "errors page missing save status"
for ((notice = 100; notice <= 103; notice++)); do
  grep -Eq "id=[\"']?notice-${notice}[\"'> ]" "$ERRORS_PAGE" || fail "errors page missing notice-${notice} anchor"
done
grep -Fq '100 — saved; handle values stored as nil' "$ERRORS_PAGE" || fail "errors page loses notice semantics"

# Contact email must not appear as plain text in source.
grep -q 'nkozak@nyu.edu' public/contact/index.html && fail "contact email is plain-text in source" || true

# Removed legacy sections stay gone.
for gone in public/machine public/workshop public/oldfroth; do
  test ! -e "$gone" || fail "removed section still present: $gone"
done

# 4. Bare-HTML design invariants, mascot, search, metadata, and architectural figures
grep -q 'Frothy' public/index.html || fail "homepage missing 'Frothy'"
grep -q 'id=mascot' public/index.html || grep -q 'id="mascot"' public/index.html || fail "homepage missing mascot symbol"
grep -q 'og:title' public/index.html || fail "homepage missing Open Graph title"
grep -q 'og:image' public/index.html || fail "homepage missing Open Graph image"
grep -q 'rel=canonical' public/index.html || grep -q 'rel="canonical"' public/index.html || fail "homepage missing canonical link"
test -f public/og.png || fail "missing public/og.png"
grep -q 'data-search-open' public/index.html || fail "homepage missing search button"
grep -q 'data-search-shell' public/index.html || fail "homepage missing search dialog"
grep -q 'fig-arch-title' public/index.html || fail "homepage missing architecture diagram"
grep -q 'fig-agent-title' public/agent-guide/index.html || fail "agent guide missing agent diagram"
grep -q 'fonts.googleapis.com' public/index.html && fail "homepage loads external Google Fonts" || true
grep -q 'unpkg.com' public/index.html && fail "homepage loads external unpkg script" || true
grep -q 'docs-side' public/guide/index.html || fail "manual missing sidebar"
grep -q 'prefers-color-scheme' public/index.html && fail "homepage defaults to system dark mode" || true

# 5. Legacy URL aliases resolve
test -f public/what-makes-froth-different/index.html || fail "missing alias for old how-its-different URL"
for old in 01-what-is-froth 03-the-stack 05-perm-and-named 06-quotations-and-control 07-error-handling 08-strings-and-io 09-talking-to-hardware 10-snapshots-and-persistence; do
  test -f "public/guide/$old/index.html" || fail "missing alias for old guide URL: $old"
done
test ! -e public/js/froth-highlight.js || fail "old highlighter name is still published"
test -f public/reference/interactive-profile/index.html || fail "missing alias for old interactive-profile URL"
test -f public/reference/image-and-persistence/index.html || fail "missing alias for old image-and-persistence URL"
test -f public/reference/cli/index.html || fail "missing alias for old CLI URL"
test -f public/reference/editor/index.html || fail "missing alias for old editor URL"
test -f public/reference/errors/index.html || fail "missing alias for error-code reference URL"
test -f public/reference/hardware/bluetooth/index.html || fail "missing alias for old Bluetooth module URL"

# 6. Word catalog and JSON integrity
grep -q 'data-word-catalog' public/reference/words/index.html || fail "word catalog missing catalog hook"
grep -q 'data-catalog-list' public/reference/words/index.html || fail "word catalog missing page sidebar"
grep -q 'data-catalog-filter' public/reference/words/index.html || fail "word catalog missing search"
grep -Eq 'id="?console-read-line"?' public/reference/words/index.html || fail "word catalog missing console.read-line"
node --check static/js/reference-layout.js >/dev/null || fail "word catalog script does not parse"
node --check static/js/frothy-highlight.js >/dev/null || fail "highlighter script does not parse"
node --check static/js/search.js >/dev/null || fail "search script does not parse"
CATALOG_ANCHORS="$(grep -o '<a id=' public/reference/words/index.html | wc -l | tr -d ' ')"
CATALOG_ENTRIES="$(grep -o '<strong><code>' public/reference/words/index.html | wc -l | tr -d ' ')"
test "$CATALOG_ANCHORS" -eq "$CATALOG_ENTRIES" || fail "word catalog anchors and entries differ"
test "$CATALOG_ENTRIES" -ge 200 || fail "word catalog is unexpectedly incomplete"
node -e '
  const fs = require("node:fs");
  const catalog = JSON.parse(fs.readFileSync("public/reference/words/index.json", "utf8"));
  if (!Array.isArray(catalog.entries) || catalog.entries.length !== Number(process.argv[1])) {
    process.exit(1);
  }
  for (const expected of [
    ["is", "language"],
    ["save", "persistence"],
    ["wipe-user", "installation command"],
    ["gpio.write", "gpio"],
  ]) {
    if (!catalog.entries.some(({name, kind}) => name === expected[0] && kind === expected[1])) {
      process.exit(1);
    }
  }
' "$CATALOG_ENTRIES" || fail "word catalog JSON does not match the reference page"

# 7. Editor and flasher belong only to app.frothy.dev
grep -Fq 'https://app.frothy.dev/editor' public/editor/index.html || fail "editor route does not hand off to app"
grep -Fq 'https://app.frothy.dev/flash' public/flash/index.html || fail "flasher route does not hand off to app"
grep -Fq 'https://app.frothy.dev/editor' public/index.html || fail "site nav does not link to app editor"
grep -Fq 'https://app.frothy.dev/flash' public/index.html || fail "site nav does not link to app flasher"
test ! -e static/test/editor || fail "legacy site editor implementation returned"
test ! -e static/test/flash || fail "legacy site flasher implementation returned"
test -z "$(find public/test -type f -print -quit 2>/dev/null)" || fail "legacy tool assets are still published"

# 8. Consolidated Manual & Modules checks
grep -Fq 'persist-the-recipe-not-the-handle' public/reference/device/image-and-persistence/index.html || fail "persistence page missing handle recipe anchor"
grep -Fq 'console.read-line' public/reference/modules/console/index.html || fail "console module missing data input"
grep -Fq 'one event body per definition' public/reference/modules/events/index.html || fail "events guide omits definition limit"
for module in board gpio timing events math-and-random text-bytes-pad i2c uart pwm wifi power signals console bluetooth; do
  grep -Fq "reference/modules/${module}/" public/reference/modules/index.html || fail "modules index missing ${module}"
done

# 9. Files for AI models
for f in public/llms.txt public/llms-full.txt public/robots.txt public/agent-guide/index.html; do
  test -f "$f" || fail "missing $f"
done
grep -Fq 'Frothy is not Forth' public/llms.txt || fail "llms.txt missing its first rule"
grep -Fq 'Source: https://frothy.dev/agent-guide/' public/llms-full.txt || fail "llms-full.txt missing the agent guide"
grep -q '<a id=' public/llms-full.txt && fail "llms-full.txt keeps HTML anchors" || true
RELEASE="$(sed -n 's/^ *frothyRelease = "\(.*\)"/\1/p' hugo.toml)"
test -n "$RELEASE" || fail "hugo.toml has no frothyRelease"
grep -Fq "This guide matches Frothy $RELEASE." content/reference/agent-guide.md || fail "agent guide release differs from frothyRelease $RELEASE"
for url in $(grep -o 'https://frothy.dev/[^)]*' public/llms.txt); do
  path="public/${url#https://frothy.dev/}"
  test -f "$path" || test -f "${path%/}/index.html" || fail "llms.txt link has no page: $url"
done

echo "smoke: OK"
