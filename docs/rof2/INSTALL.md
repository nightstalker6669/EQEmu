# Install the RoF2 Restoration Pack

**Rain of Fear is the default era for fresh r47 installs.** The shipped rules allow AA eligibility through Rain of Fear. Normal quest and mission prerequisites still apply.

**The r47 PEQ dump is for new, empty databases only.** Importing it over an existing database replaces tables and can destroy player data.

## Native Windows and Linux packages

Download the platform ZIP and its SHA-256 sidecar from the [EQEmu r47 server release](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r47-a1-d7ac36f9b3a6). Verify the checksum before extracting, then use the archive's platform `INSTALL.md` for its runtime dependencies and detailed steps. The ZIP already includes the matched `database/full.sql`. If you need it separately, download the [matching r47 PEQ archive](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-29-default-era).

| Host | ZIP | Launcher from `server/` |
| --- | --- | --- |
| Linux x86-64 | `EQEmu-RoF2-Linux-x86_64.zip` | `./run-server.sh` |
| Windows x64 | `EQEmu-RoF2-Windows-x64.zip` | `run-server.cmd` in an interactive console |

Use Python 3.9 or newer and a MariaDB 10.11 client. Match the Linux ABI and system libraries to the package's dependency inventory. Windows requires the VC++ 2015–2022 or newer x64 Redistributable, the matching full Strawberry Perl x64 distribution on PATH and the `py -3` launcher.

### Fresh installation

1. Create a **new, empty MariaDB 10.11 database** named `peq_full` with the `latin1_swedish_ci` collation. The bundled Housing activation is tied to that database name. Import `database/full.sql` with the MariaDB client using your private database credentials.
2. In `server/`, copy `eqemu_config.json.example` and `login.json.example` to `eqemu_config.json` and `login.json`. Set the database name, credentials, addresses and world key. Keep those files private.
3. Follow the archive's geometry import instructions using your authorized original RoF2 client resources. Supply the Housing EQGs, including `furniture06.eqg`, under `server/housing-test-assets/` and the matching neighborhood and interior collision maps under `server/maps/base/`. The archive's `INSTALL.md` identifies the Housing manifests that list the required files and digests.
4. From `server/`, run `bin/shared_memory` on Linux or `bin\shared_memory.exe` on Windows. Set `EQEMU_DATABASE_NAME=peq_full` and start the platform launcher from that directory.

The [clean-install verification](https://github.com/nightstalker6669/EQEmu-Database/blob/3043f613b8a6b0a00bd0233564a39881cdd9712e/releases/peq-rof2-2026-11-29-default-era/FRESH-INSTALL-VERIFICATION.json) covers the empty-database import, Linux server startup, and AA eligibility checks against the catalog and server rules. In-client AA grants remain untested.

### Existing installations

Keep your player database and private configuration with your matched release. Use a separately reviewed additive migration plan for any upgrade. Both r47 copies of the full dump are fresh-install inputs.

## Historical Rathe r2 upgrade

The following instructions apply to the [Rathe r2 server release](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r28-a1-c0e1f6ea2276) and its [matched PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-17-rathe-r2). See the [Rathe scope](RATHE.md) and [historical EverForge setup](EVERFORGE.md).

Back up the player database, server files, quest overrides and private configuration. Stop every writer. Follow the [Rathe upgrade contract](https://github.com/nightstalker6669/EQEmu-Database/blob/507facf847cb110528126a932e013035ca584bf7/migrations/rathe/UPGRADE-CONTRACT.json) for the exact migration and your supported preimage. The normal path from the published Field of Scale database uses the guarded `APPLY.sql`. A prior Rathe step-0 database has its own correction, and managed EverForge installations have a separate guarded marker transition. Use the contract for their prerequisites and order.

After the verified upgrade, deploy the matched binaries and quest content together, preserving private configuration and deliberate custom quest changes. On EverForge, Spire's release action preserves the quest tree. Add the eight matched Rathe quest files separately and keep the 52 existing managed quest files, as described in the [EverForge guide](EVERFORGE.md#rathe-r2-server-and-database). Regenerate the target shared data before starting the new cohort. Retain the matched rollback backup.

## Verification for Rathe r2

Windows x64 and Linux x86-64 built, passed CI tests and published from [run 44185577984](https://github.com/nightstalker6669/EQEmu/actions/runs/44185577984). Build verified live fresh installation and the managed Field of Scale r26 upgrade on EverForge 0.3.0 with Linux amd64 Docker Compose. See the [EverForge verification scope](EVERFORGE.md#validation-and-scope).

## Historical source installation

The following instructions document the earlier `rof2-integration` source workflow. See the [2026-11-06 combined release guide](RELEASE-2026-11-06.md) for its source provenance. For the Rathe packages, use the historical Rathe r2 section above.

### Install `rof2-integration`

This checkout already contains the native source integration. **Do not run `apply_overlay.py` or `git apply` again.** Keep backups of the database, quests, binaries and active opcode configuration together before installing. No running server was modified by publishing this branch.

```sh
git -c core.autocrlf=false clone --branch rof2-integration --single-branch https://github.com/nightstalker6669/EQEmu.git
cd EQEmu
git submodule update --init --recursive
```

### Current upstream foundation

All feature branches now start directly from upstream `develop` commit **`c9c8747ac949deddb140d196d241fa4e777500c7`**, with no master merge in their new history. `master` remains the separate stable upstream branch. See [the branch map](BRANCHES.md), [clean comparisons and clone updates](COMPARE.md), and [exact provenance](integration.json).

Before applying feature migrations to an older database, build the matching current `world` binary through the normal upstream/vcpkg workflow and run its database updater from the configured server directory (`world database:updates`, or `world.exe database:updates` on Windows). Back up first and keep game services stopped. Review and complete the updater before the feature installation below. The housing migration ledger is not a replacement for upstream schema upgrades.

Current upstream uses vcpkg, CMake 3.20+, and a C++20 compiler. Initialize submodules before configuring. For native Windows, use the current upstream Visual Studio/vcpkg toolchain; for Akk-stack, use a build container with those dependencies and the correct mounts. System libraries alone are not a substitute for the current dependency manifest. The integrated installer keeps upstream precompiled headers enabled, matching the supported source build.

### Shared core is already included

This branch inherits [rof2-shared-core](https://github.com/nightstalker6669/EQEmu/tree/rof2-shared-core). Its canonical implementations are in `common/shared_core`; legacy housing headers are forwarding adapters. No second core overlay is needed. The housing installer applies the same existing session DDL through its original migration identity, preserving durable table names/history. Do not create a second renamed lease store or replay schema by numerical sorting.

### 1. Install housing infrastructure and content

Housing is a required implementation dependency for this branch's inventory/session guards. A PEQ fork is unnecessary: use an existing supported PEQ/MariaDB database plus the included migrations. Read the [complete housing prerequisites](../../extensions/rof2/housing/docs/INSTALL.md), including same-database requirements, matching original RoF2 resources and stopped writers.

From this repository root, first plan without `--apply`:

```sh
python3 -B extensions/rof2/housing/tools/install_housing.py \
  --integrated-source --source "$PWD" --server /srv/eqemu/server \
  --client /srv/clients/RoF2 --build /srv/eqemu-build \
  --backup /srv/backups/rof2-install-01
```

Replace the paths. On native Windows use `py -3 -B`, explicit Windows paths and the generator/toolchain options in the [Windows guide](../../extensions/rof2/housing/docs/UPGRADE-WINDOWS.md); add `--integrated-source` there too. For [Akk-stack](../../extensions/rof2/housing/docs/UPGRADE-AKK-STACK.md), run inside a one-off build container with the branch, server and private client resource mounts while normal game processes are stopped.

Repeat with `--apply` and a fresh backup directory after stopping world and every zone. **Always include `--integrated-source`.** It requires a clean committed checkout, clones that exact commit, builds all of its integrated features and deploys its full RoF2 mapping. It does not fall back to a housing-only source build. Do not pass a start command yet: companion schemas/quests below must be installed before any game process starts.

The housing driver uses the explicit [`installer-migrations.json`](../../extensions/rof2/housing/installer-migrations.json) order, not filename sorting. It installs the complete housing production schema, priced neighborhood, geometry, item/capacity profiles, NPC services, quests and reviewed trophy content. Public images remain linked to the pinned original release.

### 2. Install companion schemas and quests

Run the following groups **in this order**. Use your normal protected MariaDB credentials and stop on the first SQL error. Back up and review existing custom schema/content before applying.

- **Fellowship:** `utils/sql/fellowship/001_fellowships.sql`, `002_vitality.sql`, `003_xp_commits.sql`, `004_campsite_catalogue.sql`. Install the bundled `extensions/rof2/fellowship/quests/poknowledge/` quest override after reviewing conflicts. Follow [Database and content requirements](../../extensions/rof2/fellowship/docs/INSTALL.md#database), including matching camp spell/item templates.
- **Mercenaries:** provision the normal mercenary catalogue first; do not replay the destructive upstream bootstrap over owned contracts. Apply `utils/sql/mercenary/001_owned_roster.sql`, `003_passive_upkeep.sql`, `004_zone_permissions.sql`, `005_complete_journeyman_ranks.sql`, `006_level86_100_content.sql`, then review/apply `002_enable_rof2.sql` for the actual ruleset and database layout. Read [level-100 content qualification and release/cache requirements](../../common/mercenary/LEVEL100.md) before upgrading the high-level catalogue. The [content and activation guide](../../extensions/rof2/mercenaries/docs/INSTALL.md#content-schema-and-activation) explains catalogue prerequisites and price rules.
- **Spirit Shrouds:** apply exactly `001_storage.sql`, `003_parity_storage.sql`, `004_live_imp_wizard.sql`, `005_experience_settlement.sql`, `006_starter_inventory.sql`, `007_rof2_enumerable_aa.sql`, `008_starter_identity.sql`, `009_live_captured_catalog.sql`, `011_live_lower_level_forms.sql`, `012_live_paid_monster_rank_chains.sql`, `013_remaining_monster_aa.sql`, `014_death_resurrection_accounting.sql`, `015_system_interactions.sql` from `utils/sql/shroud/`. Omitted numbers are intentionally not migration inputs. Follow [activation and recovery requirements](../../extensions/rof2/spirit-shrouds/docs/INSTALL.md#offline-migration-and-deployment); keep native transitions at their default false for first acceptance. Preserve escrow/snapshots and drain existing sessions normally.

### Install achievements and all reviewed quest content

The nine published achievement engine patches are already integrated. **Do not run their source patch commands.** The current updater registers `utils/sql/git/2026_07_28_achievement_content.sql` and `2026_07_28_achievement_state.sql`; inspect updater history rather than blindly replaying them. Apply the required follow-up `utils/sql/git/2026_10_27_achievement_reward_classes.sql` before starting the new binaries.

Then install every reviewed content package from the [achievement release installation guide](../../extensions/rof2/achievements/README.md#install), using its guarded preflights, complete required SQL sets and quest installers. The dependency order is Crescent Reach; the Blightfire Moors foundation and all five Blightfire quest-family packages; Stone Hive; the required Blightfire parent-reward upgrade; Mesa after its Crescent/Bixie/Stone Hive prerequisites; the complete Mesa armor, gifts and encounters extension; then Blackfeather Roost with its complete six-file SQL set, quest modules, preserving global hooks and combined nest engine support. Shard’s Landing is also included and uses the same engine/schema foundation. The individual guides specify exact file order and conflict handling. Preserve existing custom quest scripts for a deliberate merge. The later public achievement milestones are Mesa `a21ffd63` and Roost `2b7d6944`; these supplement the original input table below. Follow each package guide rather than replaying historical engine patches. Roost Ascending wrist and Raider glove/bundle rewards remain unconfigured.

The released content does not claim every achievement through Rain of Fear is playable. Its disabled/unverified definitions stay disabled; this upstream update does not invent missing objectives or rewards. All five feature packages and their known limits are included in the combined branch.

### 3. Start the matched installation

Only after all required schema/content/quest groups succeed, start the server through its normal service manager. All world and zone processes must use the newly built cohort, cache and mapping. Check startup and perform representative native acceptance for each enabled feature. Preserve the installation receipt and matched rollback backup; publication itself does not deploy a server. A separate controlled 2026-10-30 migration passed a full Linux combined build/link, matched deployment, data-preservation checks and representative RoF2 gameplay. This does not establish full cross-feature or native Windows acceptance; see the scoped migration entry in the integration manifest. Original source-rebase validation remains separately recorded.

The guarded personal housing marker orientation correction is available at `utils/sql/housing/2026_10_22_housing_brimming_personal_marker_orientation.sql`. Inspect its preconditions and back up affected rows before deliberate application; it is not a new mandatory migration for already corrected databases.

### References

| Feature | Published input | Detailed prerequisites / policy |
| --- | --- | --- |
| housing | [`710ecb7`](https://github.com/nightstalker6669/eqemu-rof2-housing/tree/710ecb7530ff0a5ade837e887ad7bc2f84622d07) | [Guide](../../extensions/rof2/housing/docs/INSTALL.md) |
| fellowship | [`9382453`](https://github.com/nightstalker6669/eqemu-rof2-fellowship/tree/9382453264f4f84ac7e83a9ee5c9c9a1391c6017) | [Guide](../../extensions/rof2/fellowship/docs/INSTALL.md) |
| mercenaries | [`00b07c3`](https://github.com/nightstalker6669/eqemu-rof2-mercenaries/tree/00b07c381a738a21aff08867bf186e6c2bfaffb0) | [Guide](../../extensions/rof2/mercenaries/docs/INSTALL.md) |
| achievements | [`334a0e2`](https://github.com/nightstalker6669/eqemu-rof2-achievements/tree/334a0e2c28079af07c9a4d07a0654f74ba9e4991) | [Guide](../../extensions/rof2/achievements/README.md#install) |
| spirit-shrouds | [`e32ca15`](https://github.com/nightstalker6669/eqemu-rof2-spirit-shrouds/tree/e32ca155a67b6f4d12eef36de131c5810998517a) | [Guide](../../extensions/rof2/spirit-shrouds/docs/INSTALL.md) |

[Opcodes and structures](PROTOCOL.md) · [Integration manifest](integration.json) · [Original upstream README](UPSTREAM-README.md)


### Verification

See [integration.json](integration.json) for original rebase validation and the separate completed runtime migration. The latter preserved all 437 tables and checked original values in affected tables; it is not a blanket native acceptance claim. No live server or database change is performed by source publication.

Steppes adds two required schema migrations and a complete guarded content installer. Follow the [Steppes engine section](../../extensions/rof2/achievements/ENGINE.md#steppes-shared-task-and-scene-integration) and [content guide](../../extensions/rof2/achievements/content/steppes/README.md). Back up and stop writers; deploy the matching rebuilt engine before players reconnect.

### Short Sharp Sting content upgrade

After the existing Stone Hive foundation, install the complete [Short Sharp Sting package](../../extensions/rof2/achievements/content/short-sharp-sting/README.md). Use its guarded installer for all five SQL phases and all quest callbacks together. Rebuild and deploy this branch’s matching engine first; the journal requires the recovered RoF2 container decoder. The package includes Linux, native Windows and Akk-stack directions and targeted backups. Windows execution remains unverified.

### Vergalid Mines content upgrade

Install the complete [Vergalid package](../../extensions/rof2/achievements/content/vergalid/README.md), including all four SQL phases, actor/acquisition dependencies and preserving quest callbacks. Its one installer supports Linux, native Windows and Akk-stack workflows with private database command configuration and full backups. Native Windows execution remains unverified. Use this branch's matching engine, including the restricted original shard item-cast event support; no additional wire opcode is introduced. All 17 routes and four parent reward paths passed native checks and fresh-login persistence on the matching combined runtime. Consult the package coverage report for reconstruction and multiplayer limits.


### Carried collection and progression-dependent task rewards

The shared core supplies native carried-inventory Collect objectives and per-occurrence task reward choices gated by distinct quest completions. Use its matching core or feature binary and updater migrations **9333 (state)**, **9334 (content)** and **9335 (average-level content policy)**. These task capabilities do not require the achievement engine. Keep state/content database routing intact. Existing static rewards retain their existing policy. See [the progression guide](../../extensions/rof2/achievements/protocol/task-reward-progression.md) for definitions, delivery safeguards and validation scope. The extension reuses the documented RoF2 reward opcodes and structures; it adds no mapping or wire layout. This engine release does not activate the staged Buried Sea quest package.

### Shared reward dependency

This source inherits generic task rewards and occurrence ownership from `rof2-shared-core` commit `17d63f7d512711e911787e630f4533ee14a1e785`. Follow [shared reward schema compatibility](SHARED-REWARDS.md). Published migration9331-9334 identities and supplemental SQL names remain unchanged. Achievement progress/providers/content remain feature-owned.

Shared schema 9335 retains `2026_11_01_shared_task_average_levels.sql` exactly and supplies an empty optional average-level policy table. Generic [transport and owned shared-task instance APIs](transport-passenger-state.md) come from the shared core; no Buried Sea content is activated by this dependency update.
