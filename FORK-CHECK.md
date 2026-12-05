# Fork check

Last check: 2026-12-05

Personal file: it lives on the branch `snake` only and never goes into a pull request.

Once a month, [ZDoom/Raze](https://github.com/ZDoom/Raze) and all its forks - forks of
forks too - are checked for work worth taking into `snake` (or into a topic branch that
might become an upstream pull request). What is watched is set in
`tools/fork-check/fork-check.conf`; `tools/fork-check/fork-check.sh` is generic and comes
from the `fork-check` skill (replace it with a newer copy from there, keep the conf). A
SessionStart hook in `.claude/settings.json` (`tools/fork-check/fork-check.sh hook`)
reminds when the date above is more than a month old, or missing.

## How to check

1. `tools/fork-check/fork-check.sh changed` lists every branch that is new or moved since
   `tools/fork-check/fork-heads.tsv` (repository, branch, old head or `new`).
2. `tools/fork-check/fork-check.sh upstream` lists upstream's pull requests and issues
   opened or updated since the last check. An open pull request that nobody touched does
   not show up there; `gh pr list -R ZDoom/Raze --state open` lists them all.
3. For each new or moved branch, read the new commits:
   `gh api repos/<owner>/<repo>/compare/<old>...<new>`, or, for a new branch,
   `gh api repos/ZDoom/Raze/compare/master...<owner>:<repo>:<branch>`. Many forks are
   based on another fork (e.g. the Duke-RT and Raze-iOS families): compare against that
   fork to see only their own commits. Most new forks have no commits of their own.
   Never build or run fork code without asking: it is untrusted.
4. Worth taking: bug fixes in the game code (Duke, Blood, Shadow Warrior, Exhumed,
   Redneck Rampage and the add-ons), fixes for macOS (build, Vulkan/MoltenVK, input,
   window handling, app bundle), input and camera fixes, game and add-on detection in
   the launcher, small quality-of-life features (savegames, menus, automap), crash fixes.
   Not: renderer rewrites and ray-tracing forks (Duke-RT and relatives), iOS/Android
   ports as a whole (single input or platform fixes from them may be worth a look),
   gameplay mods (roguelite, chaos modes), WebGPU/VR experiments, release automation and
   CI for other platforms.
5. Licence: Raze's non-Build code is under the GPL v2 (most files "or later"), the Build
   engine code under the Build licence (`build-doc/buildlic.txt`). Forks inherit both, so
   their code may be taken with the source named in the commit message (cherry-pick with
   `-x`). Code a fork marks as GPL v3 only must not go into GPL-v2-only files; then take
   the idea only and write own code.
6. Write the findings into "Open" below (naming the repository and commit or pull
   request) or into "Decided", update "State", set "Last check", then
   `tools/fork-check/fork-check.sh snapshot`, and commit these files together on `snake`.

For a full review of every branch (as at the first check),
`tools/fork-check/fork-check.sh ahead` lists all branches with commits that
`ZDoom/Raze` master lacks, newest first, without cloning.

## State

As of 2026-12-05 (first full review):

- `tools/fork-check/fork-heads.tsv` holds the heads of 1096 branches in 95 repositories
  (ZDoom/Raze and its forks, without our own).
- Reviewed: all open upstream pull requests; every fork branch that moved since 2026-06
  (72 branches in 21 forks; the Duke-RT and Raze-iOS families by commit titles, then the
  promising commits in full); the older forks only by branch names and their upstream
  pull requests. Release branch copies of upstream (`1.x`, `buildinterface`, ...) are
  not fork work and were left out.
- Upstream issues since 2026-11-01 were read for context; issues carry no code to take.

## Open

Candidates, each to be checked against current master before taking it:

- **Heroic game discovery** (ZDoom/Raze#1215, neuromancer): finds GOG games installed by
  the Heroic launcher under `~/Games/Heroic` on macOS and Linux; 18 lines. Take it into
  `snake` only if Heroic is used here, otherwise wait for upstream to merge it.
- **Stuck keys on macOS** (loui1989/Raze 3cae4e846 and the input part of 8eda15329, in
  `source/common/platform/posix/cocoa/`): releases held keys when the window loses focus
  and releases keys that macOS reports as up but whose release event never came. Port
  by hand (the branch is a ray-tracing fork). Before taking it: check that
  `CGEventSourceKeyState` asks for no permission (Input Monitoring); if it does, take
  only the focus-loss part, which needs none.
- **Duke level summary** (loui1989/Raze 8eda15329, `wadsrc/static/zscript/games/duke/ui/screens.zs`):
  a key press while Duke speaks on the level summary goes on to the next level. First
  check in the game whether current master really restarts his animation and speech.
- **Sync mode latched per input command** (postmemetic/Duke-RT ac85c54d0, `source/core/coreplayer.cpp`):
  follow-up to upstream's #1213 (the Duke-RT version of #1213 itself is 73e2c4142).
  Applies a command's yaw, pitch and roll with the input sync mode it was built with.
  Check whether it still fixes anything after #1213; drop its trace instrumentation.

## Decided

- 2026-12-05: not taken, already upstream: neuromancer/Raze's macOS, Shadow Warrior water,
  Twin Dragon and low-frame-rate input fixes (#1208, #1210-#1213); sbroccardi/Raze's
  "fall back to OpenGL, not GLES" (684bbdf9f, same change as in #1208); rheit/Raze's
  GOG paths (#934); Jan200101/Raze's desktop GPU fix.
- 2026-12-05: not taken, only for CI or other platforms: ZDoom/Raze#1214 (release
  automation), #1209 (GCC 9 in CI), Edward850/MultiDuke d8279d1a5 (CMake 4 fix for the
  Windows yasm port; CMake 4.5 builds fine here), dhwz/Raze (351ELEC/GLES),
  emileb/Raze and Alex3474247/Raze (Android ports), jpd002/Raze (PS2).
- 2026-12-05: not taken, too big or a different direction: sbroccardi/Raze's sync with
  the UZDoom backend (work in progress, does not build; ZMusic built in-tree, while our
  build gets ZMusic and OpenAL Soft its own way); the Duke-RT family (postmemetic,
  creaktive, hghpublic, pitchblackice, mark-temporary, clarkehackworth, loui1989's
  `raze-rt-mac`), NextGenSoftwareUK's RT ports, riccardogiorato/dukewebgpu,
  vcmatias/Raze `voxel-weapons` and Team-Beef-Studios (VR); rwynnr/raze-blood-mods
  (gameplay mods); missingno7/isoraze (isometric view).
- 2026-12-05: not taken for now: LAN multiplayer from the Raze-iOS fork
  (makaherpasswordlostmedia/Raze-iOS6 484007459 and 900f7a269; sithewok13-dev/Raze-iOS-
  is a copy). Not iOS-specific: switches on Raze's lockstep network for Duke, Redneck,
  Blood and Shadow Warrior and fixes desyncs (about 500 lines in core and game code).
  Worth a look only if multiplayer becomes a goal; then rather as an upstream pull
  request than as a personal patch. The rest of the iOS port (touch controls, HUD, iOS
  build) is not needed here.
- 2026-12-05: not taken, old or abandoned: Talon1024/Raze's closed pull requests
  (#363/#364 Duke save, #642, #707; fixed or superseded since 2021-2023),
  thescarydoor1/Raze `levelstart` (debug output only), gdelappa, gg-big-org,
  madame-rachelle, Cacodemon345 and the `develop`/`newrenderer`/`vpx-replacement`
  copies of 2020-2022.
