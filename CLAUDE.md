# Working on Tessera (notes for Claude)

Tessera is written by Claude from the ideas and decisions of Braincell1980, who does not code.
Answer him in French; code, comments and commit messages in English.

Quick start for a new session: `docs/REPRISE-CLAUDE.md`. Game texts are written in `tools/gen/*.py`
(`python3 tools/gen/build.py`, see that file).

## Every change, in the same commit
The documentation is as important as the code. With any new feature, block, option, command
or visible fix, update:
- the in-game help (Help tab, English and French) and the tooltip of every new option;
- `Extras/Changelog.lua`, then `lua5.1 tools/changelog_md.lua > CHANGELOG.md`. Reread the whole entry of the
  version: it must not contradict itself (a later change in the same version rewrites the earlier
  line instead of adding a "fix" for something players never had). Sort the changes by kind
  (`sections`: intro, new, improved, fixed). Each version also gets `highlights`: one short line per new
  thing for the What's new topic and the update popup, with a `show` target when a setting fits. The changelog stays in `Extras/Changelog.lua` (English and
  French only);
- `README.md` (highlights, block list, commands, file table, developer notes);
- `docs/pages/description.md`, the CurseForge and Wago page (English and French parts);
- `docs/pages/summary.md` if the core of the addon changes, `docs/A-REPRENDRE.md` (status),
  `docs/IDEES-FUTUR.md` (ideas done or new);
- `docs/localization/` (`lua5.1 tools/export_locales.lua . enUS docs/localization/enUS.lua`, same for frFR), the English reference for translators.

Then run, and fix everything they report:
```sh
luacheck .
python3 tools/check_locals.py .   # Lua's limit of 200 locals per file (we keep 160); needs luac5.1
lua5.1 tools/mock_run.lua . enUS      # also: frFR, "frFR broker" (includes a dungeon + combat scenario)
lua5.1 tools/fuzz_blocks.lua .        # WoW Forever's blocks survive a changing game
lua5.1 tools/check_docs.lua .         # add "release" before publishing
python3 tools/api_audit.py <lua-language-server> <vscode-wow-api folder>   # reviewers' audit
python3 tools/forever_api_check.py <BlizzardInterfaceResources, branch forever>   # real Forever API
forever-lint --fail-on warning .   # Forever's rules (pip install forever-lint)
```
Before every push run `sh tools/prepush.sh` (about 10 s: luacheck, locals, forever-lint, translations, generated files in sync); `sh tools/prepush.sh full` adds the slow runs (7 mock modes, fuzz, docs: about 6 min), run it before a release or a big change, not before every test zip. `git config core.hooksPath .githooks` makes git run it on each push and refuse a red one; set it in every fresh clone.
The WoW API audit (Ketho's annotations) runs on every push. No deprecated function, no unknown
global: WoW Forever-only functions and other addons' globals are read through `_G["Name"]`.
`tools/check_docs.lua` also runs on every push (`.github/workflows/checks.yml`) and stops a
release (`.github/workflows/release.yml`) when the documentation is behind. The release guide
is `docs/RELEASE.md`.

## Files stay small enough to load
Lua refuses a file (or a function) with more than 200 local variables alive at once, and a function
with more than 60 upvalues: the addon would not load at all. `tools/check_locals.py` fails above 160
locals or 50 upvalues. When a file gets near that, split it before adding anything: shared tools in
one file (exported through a table on `ns`), then one file per topic, in the same commit and with no
change a player can see (see the `tessera-refactor` skill). Never add a local to a file that is over
the limit (`KNOWN_DEBT` in the tool lists a file waiting for its split; it is empty since 13/11).
The Lua files live in folders (`Core/`, `Blocks/`, `Lists/`, `Options/`, `Extras/`; `Locales/` and `Media/` unchanged): a new file goes in the folder of its topic and in `Tessera.toc` with its folder (`Blocks\\Foo.lua`), and the tools read the file list from the .toc.
`Options/Options.lua` is split in `Options*.lua` (shared tools through `ns.OptionsTools`, shared state in its table `S`).
Data blocks go in the `Modules*.lua` file of their category; the order of the older blocks is
`ns.MODULE_ORDER` in `Blocks/Modules.lua`.

## Texts that are easy to translate
Changing a text makes translators redo all of it. Keep every text short: one key
per line or paragraph (the help: `HELP_<TOPIC>_<n>` keys ordered by `ns.HELP_LAYOUT` at the end
of `Locales/enUS.lua`). Add a line = a NEW key; change a line = keep its key; never renumber,
rename or reuse a key. `tools/check_docs.lua` refuses texts over 600 characters.

## Rules set by Braincell1980
- Every player-facing English text (help, tooltips, changelog, descriptions, README, posts) goes through the `stop-slop` skill before it is written; French texts follow the same principles (active voice, no filler).
- Texts inside the addon (help, tooltips, changelog) name FlareUI only to describe the built-in styles.
- Never tag, release or publish without his explicit go ("on publie"); hold pushes when he asks to.
- Debug builds are never pushed to git.
- Players' layouts, styles and profiles must keep working after every update; if a big change
  ever has to break them, show a message and convert them.
- A rework never takes anything away: every option a 1.0.0 player has stays, so nobody thinks
  "this is not the addon I downloaded".
- Every language lives in the repository (`Locales/`). Since 1.1.0 translations come as GitHub
  pull requests or "Translation" issues (`docs/TRANSLATING.md`), never from CurseForge's
  localization tool. Before publishing, Claude translates the new or changed texts into German,
  Spanish (Spain and Mexico) and Brazilian Portuguese directly in those files, checked with
  `tools/check_translation.py`.
- Released versions have no command a player does not need. Test and development commands
  (`/tessera test`, debug report, probes) live only in `TesseraDev.lua`, in the private
  repository `Brainc3ll/Tessera-dev` (never in this one), added to the test zips given to Braincell1980 (never pushed, never released).
- Every probe or debug command in `TesseraDev.lua` shows its result in a window to copy (`ns:ShowTextWindow`, Ctrl+C), not only in the chat (rule of 20/11). When asking Braincell1980 to run a command, give each command in its own code block, ready to copy.
- No trademarked operating system names in layouts.
- From 1.3 on, every new feature prepares accessibility (bigger text, high contrast, fewer animations,
  shapes as well as colors) and gamepad navigation (focus order, visible selection, confirm / back),
  so they never have to be redone: check each design with a text twice as big, without a mouse,
  and in high contrast (see `docs/A-REPRENDRE.md`, roadmap).
- Never recode what the game already offers (Blizzard's accessibility settings, for one): Tessera
  follows those settings and points to them; it only adds what the game lacks for its own blocks.
- Inclusive texts: address the player directly and prefer gender-neutral French wording
  ("Bienvenue", not "Bienvenu(e)"); no "(e)" or middle dot, screen readers read them badly.
  A block that shows a class or race name uses the gendered name the game gives for that character.
- Commit messages end with the model actually used (rule of 11/11), for example `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`, plus a line `Model: Sonnet 5.5`. No `Claude-Session` line.
