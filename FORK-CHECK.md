# Fork check

Last check: none yet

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

As of 2026-12-05 (setup, nothing reviewed yet):

- `tools/fork-check/fork-heads.tsv` holds the heads of 1096 branches in 95 repositories
  (ZDoom/Raze and its forks, without our own).
- `ahead` lists 915 fork branches in about 80 forks with commits upstream lacks; 72 of
  them in 21 forks moved since 2026-06. Big families based on one fork each: Duke-RT
  (about 2400 commits ahead, ray tracing), Raze-iOS (two copies of the same iOS port,
  up to 144 commits). Smaller ones worth a first look: neuromancer/Raze (8 branches, the
  author of the recent upstream fixes), sbroccardi/Raze, emileb/Raze, vcmatias/Raze
  (`voxel-weapons`), dhwz/Raze, loui1989/Raze, Edward850/MultiDuke.
- `upstream` since 2026-11-01 (the base of `snake`): 4 pull requests (2 open: #1215
  Heroic game detection, #1214 release automation) and 46 issues; 3 pull requests are
  open in total.

## Open

Nothing yet.

## Decided

Nothing yet.
