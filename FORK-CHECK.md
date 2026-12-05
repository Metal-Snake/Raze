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

Nothing open.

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
- 2026-12-05: not taken, not wanted here: Heroic game discovery (ZDoom/Raze#1215; Heroic
  is not used), the macOS stuck-key handling and the Duke level summary change
  (loui1989/Raze 3cae4e846, 8eda15329).
- 2026-12-05: not taken: input sync mode per command (postmemetic/Duke-RT ac85c54d0). The
  bug is real but small. The mode (`GameInput::SyncInput()`) is reset at the start of
  every tic and forced again during the tic before the yaw and pitch input are applied
  (Duke cameras and crane, deaths, Exhumed's Ramses, Shadow Warrior's vehicles). A
  command is applied with the mode of the tic that runs it, not the mode it was built
  with: on entering such a state, the input already given to the camera is applied
  again (turned twice); on leaving it, the command's turning is multiplied by zero
  (lost). Each time only the input of the tics built under the other mode, normally one
  tic (1/30 s). The fix touches the network code in five files and only covers the
  local loopback; not worth a personal patch. Found by reading the code, not tested in
  the game.
