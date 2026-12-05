#!/bin/sh
# Runs, on this machine, the same steps as .github/workflows/checks.yml (minus the two downloads of
# the WoW API audit), plus the generated files that must match their source.
# Used by .githooks/pre-push: a push with a red step is refused. Run it by hand before any push:
#   sh tools/prepush.sh
cd "$(dirname "$0")/.." || exit 1
fail() { echo "PREPUSH FAILED: $1"; exit 1; }

echo "== generated files match their sources"
before=$(cat Locales/*.lua | md5sum)
python3 tools/gen/build.py >/dev/null || fail "tools/gen/build.py"
[ "$before" = "$(cat Locales/*.lua | md5sum)" ] || fail "Locales/ was not up to date with tools/gen (now regenerated: review and commit it)"
lua5.1 tools/changelog_md.lua > /tmp/prepush_changelog.md || fail "changelog_md.lua"
cmp -s /tmp/prepush_changelog.md CHANGELOG.md || fail "CHANGELOG.md is out of date (lua5.1 tools/changelog_md.lua > CHANGELOG.md)"
for l in enUS frFR; do
  lua5.1 tools/export_locales.lua . $l /tmp/prepush_$l.lua >/dev/null 2>&1
  cmp -s /tmp/prepush_$l.lua docs/localization/$l.lua || fail "docs/localization/$l.lua is out of date (tools/export_locales.lua)"
done

echo "== luacheck"
luacheck . >/tmp/prepush_lc.txt 2>&1 || { grep -B1 -A3 "warning\|error" /tmp/prepush_lc.txt | head -20; fail "luacheck"; }
echo "== locals and upvalues"
python3 tools/check_locals.py . | tail -1 | grep -q OK || fail "check_locals.py"
echo "== forever-lint"
if command -v forever-lint >/dev/null; then forever-lint --no-color --fail-on warning . >/dev/null 2>&1 || fail "forever-lint"; else echo "(forever-lint missing: pip install forever-lint==0.2.0)"; fi
echo "== translations"
for f in Locales/*.lua; do
  case "$f" in */enUS.lua|*/frFR.lua|*/Language.lua) continue ;; esac
  python3 tools/check_translation.py "$f" | grep -q " 0 error(s)" || { python3 tools/check_translation.py "$f" | grep -i "^error" | head -5; fail "translation $f"; }
done
echo "== mock run (7 modes)"
for args in "enUS" "frFR" "frFR broker" "deDE" "esES" "esMX" "ptBR"; do
  out=$(lua5.1 tools/mock_run.lua . $args 2>&1)
  if echo "$out" | grep -q "ERROR\|lua5.1:"; then echo "$out" | grep "ERROR\|lua5.1:" | head -5; fail "mock run $args"; fi
done
echo "== old saved variables"
out=$(TESSERA_SV=tools/fixtures/sv-rc9-forever.lua TESSERA_FULLNAME="Nora Quill" TESSERA_REALM="Classic PvE" lua5.1 tools/mock_run.lua . enUS 2>&1 | grep "^SV\|LOAD ERROR\|EVENT ERROR")
echo "$out" | grep -q "Classic Beta\|ERROR" && fail "old saved variables"
echo "$out" | grep -q "^SV chars: Mira Fenwick | Nora Quill | Tobin Harrow$" || fail "old saved variables (characters)"
echo "== fuzz"
lua5.1 tools/fuzz_blocks.lua . 2>&1 | grep -q "ERROR\|lua5.1:" && fail "fuzz_blocks"
echo "== documentation"
lua5.1 tools/check_docs.lua . | tail -1 | grep -q OK || { lua5.1 tools/check_docs.lua . | head -8; fail "check_docs"; }
echo "PREPUSH OK"
