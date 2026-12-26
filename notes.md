# Chisel (Chisel Reborn) — port notes

Ported from **Chisel Reborn 2.0.1+mc1.21.1** for Minecraft Java 26.3 on Horizon
**`1d63e0a5a37a7a708eb0b32b49bf0dfeb28ed8a9`** / horizon-mixins
**`5a64af938ec86b00d53d16a408aabc0038fb3e57`**, and **migrated 2026-11-18 to the SDK
package format** (`api = "0.2"`, version **0.2.0**) on SDK nightly
**`0b14f8acfd97fa2c750e42795249dcc981178ca4`** / horizon-mixins
**`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`** — see *Migration to the SDK format*.
**0.2.3 is republished on the campaign pin `0a875da91dbb0fdcb7ba8c42c11341aa229af51a`**
(mixins unchanged) — see *Slice 3*; the 0.2.0/0.2.2 numbers below stay as the historical record of
the `0b14f8a` runs.
The jar is
`ports/_shared/licence-cache/chisel-neoforge-2.0.1+mc1.21.1.jar`; the behaviour was read
from the upstream repository at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) and from the jar's own data.

- **Class:** `content` — **tier:** `machines` in the pack's row, **ported here as a `data`
  carry** with one `logic` behaviour (the chisel tool). The tier's machines half (the chisel
  GUI: a menu, a screen and the bundle inventory) is *not* in slice 1 and is listed as a
  gap; the blocks themselves are exactly the data tier's shape.
- **Licence:** **GPL-2.0-only** (the jar's `neoforge.mods.toml` says `GPLv2`; the upstream
  tree at the ported tag carries no `LICENSE` file and the jar carries no licence text, so
  the port ships the canonical GPL-2.0 text, SHA-256 `edaef632…33f6`). **Rank 1** in the
  campaign's ordering: publishable under the same licence with the complete corresponding
  source. `LICENSE` and `LICENSE-NOTICE.md` travel inside the package (0.1.0 carried them
  at `mixins/chisel/`; 0.2.0 at the package root).

## The slice, and why this one

Chisel Reborn registers **1,409 blocks** whose registry names are
`chisel:<style>/<material>` (`GeneratedRegister.Register` + `EzReg.Reg`), i.e. 100 material
*families* × their styles. 19,369 jar entries is not one slice.

Slice 1 carries **one family, `andesite`, with all 32 of its variants**, plus the chisel
itself: the smallest family that still exercises the whole content path (30 plain full
cubes, the two `axis` variants `pillar`/`twist`, three weighted-model variants —
`chaotic_bricks` 9 models, `cut` 16, `french` 2 — item definitions, loot, lang, a recipe,
tags and a creative tab). Every variant of the family is shipped: nothing is left out of
the family.

Inventory and provenance: [`FINDINGS.md`](FINDINGS.md). Content generator:
[`tools/gen_content.py`](tools/gen_content.py) (fails loudly if the jar lacks an input).

## Behaviour, from upstream

- **The conversion** is `ChiselItem.canMine` (`common/src/main/java/com/periut/chisel/item/
  ChiselItem.java:126-171`): with a chisel in hand a **mining attempt** looks up the block's
  chisel *group*, writes a group member's `getDefaultState()` over the block, plays
  `chisel:chisel_sound` and returns `false` — the block is never mined. An empty group does
  nothing and still returns `false`, so a chisel never mines anything.
- **The group** for `andesite` is 34 members: `VanillaChisel.Register` puts
  `minecraft:andesite`, `minecraft:polished_andesite` first, then
  `GeneratedRegister.Register` adds the 32 `chisel:<style>/andesite` in file order
  (duplicates dropped keeping the first). The port's `runtime.rs` holds that table.
- **The block class** is `EzReg.Reg`'s choice: `PillarBlock` (an `axis` property, default
  `y`) when the style name holds `pillar` or `twist`, otherwise a plain `Block`, both with
  `AbstractBlock.Settings.copy(Blocks.ANDESITE)` — which is exactly the content
  declaration `{"template": "minecraft:andesite"}` plus, for those two, a declared `axis`.
- **The item** is `maxCount(1)`, a `BundleItem` with no bar, `getMiningSpeed` 500 for every
  block, and one shaped recipe (iron ingot + stick).

## The port

**This table is the retired 0.1.0 `.hnmod` layout.** The delivered 0.2.0 package is one flat
SDK `.hmod`; its file map and helper→hook table are in *Migration to the SDK format* below.
The behaviour description here is unchanged — `src/runtime.rs` is byte-identical.

| half | file | what |
|---|---|---|
| plan | `mixins/chisel/horizon-mixin.toml` | 2 modules + 2 injections (content root, `left_click_block`) |
| runtime | `mixins/chisel/runtime.rs` | the 34-member family and `next_variant`, pure, 7 tests |
| glue | `mixins/chisel/support.rs` | the held chisel, the block's name, the state write |
| helper | `mixins/chisel/click.rs` | one private fn at `native_left_click_block` (API 30) |
| content | `mixins/chisel/embedded_content.rs` | writes `data/chisel-content.hmod` to `.horizon-cache` and appends it to the dev list (AE2 pattern) |
| content | `content/` → `content/chisel.hmod` | 288 files, embedded at `mixins/chisel/data/chisel-content.hmod` |

**Hook choice.** Upstream converts where a dig starts (`canMine`). The pin hears that as
`native_left_click_block` (API 30, "where `ServerPlayerGameMode.handleBlockBreakAction`
takes a dig's start"), which may cancel the click so the block "isn't attacked, dug or
broken on the server". The helper cancels and writes the next member through
`native_set_block` (API 24) — one conversion per dig, and the block keeps its drops because
it is never removed. `destroy_block` (API 14) was measured first and rejected: it fires
after a break *completes*, and with a fast tool the client restarts a dig on every block
change, so a single press converted 3–4 members (`ports/_shared/evidence/chisel/` has the
final logs; the measurement is recorded below).

**Default state, not the old state.** Upstream writes `getDefaultState()`, so a conversion
*into* `pillar`/`twist` always lands on `axis=y`. The e2e asserts that
(`chisel:panel/andesite` → `chisel:pillar/andesite[axis=y]`).

## Verification

### 0.1.0, the retired `.hnmod` (historical — the sources `src/runtime.rs` came from)

Ladder (all through `ports/tools/build-slot.sh`, `CARGO_INCREMENTAL=0`, no `--target-dir`):

| step | command | result |
|---|---|---|
| runtime tests | `cargo test --locked --offline` | **7 passed, 0 failed** |
| fmt | `cargo fmt --check` | clean |
| clippy | `cargo clippy --all-targets --locked --offline -- -D warnings` | **0 warnings** |
| stage | `python3 tools/horizon.py stage` | `stage_changed: true`, pin `1d63e0a` |
| check | `python3 tools/horizon.py check` | `cargo_exit 0` |
| embedded tests | `python3 tools/horizon.py test` | `game::chisel::tests` **7 passed, 0 failed**, 0 warnings |
| build | `python3 tools/horizon.py build` | `cargo_exit 0`, `ctl_exit 0` |
| content package | `cargo horizon-mod build` in `content/` | 288 files, `no code: content only` |
| native package | `cargo horizon-mod check chisel.hnmod --kind native-mod` | ok, format `native-1/1d63e0a/5a64af9` |

Deliverables of 0.1.0 (now in `ports/_shared/evidence/chisel/retired-hnmod-0.1.0/`):

- `chisel.hnmod` — **50,712 B**, SHA-256
  `4a872f764fbb7b001512af560606a4be3445d6af942a89459ac0a047b44a6eeb`, 9 entries
  (`horizon-native.json`, `mixins/chisel/{LICENSE,NOTICE.md,horizon-mixin.toml,*.rs}`,
  `mixins/chisel/data/chisel-content.hmod`).
- `content/chisel.hmod` — **92,069 B**, SHA-256
  `1b0b4436506066b35c074633d6258c11fd1e2c35308578620bc3d91e27fb5c65`, 288 files
  (287 carried files + its own `horizon-mod.toml`).

In-game e2e of 0.1.0 (`tools/e2e.sh`, three legs driven by `tools/e2e-all.sh`; logs in
`ports/_shared/evidence/chisel/`): see [`VALIDATION.md`](VALIDATION.md) §4. The three legs
are `PASS` + `EXIT:0` (chisel, counterfactual), `FAIL` + `EXIT:1` (selftest), and
`check-e2e-logs.py chisel --strict` is green (3/3). **Those logs are historical**: they ran
the retired bundle with the retired embedded-content legs, and the 0.2.0 package has not been
run in game (no launcher here — see *Gaps after the migration*).

One packaging note: the e2e ran before the last `cargo fmt` (which re-wrapped three lines of
`runtime.rs` — whitespace only, no token change), so `chisel.hnmod` was rebuilt afterwards
and the staged `check` + `test` were re-run on the delivered bytes (green, 7/7).

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Gaps (slice boundary)

1. **1,377 of the mod's 1,409 blocks** — the other 99 material families — are not carried.
   Only the `andesite` family is.
2. **The chisel GUI** (`ChiselScreenHandler`, a bundle-backed inventory screen, and
   `ChiselItem.createMenu`) and the chisel's **bundle contents** (put a block in the chisel
   to choose the exact variant, `ChiselItem.canMine`'s second branch) are machines-tier
   work: a menu + screen + a component-carrying inventory. Slice 1 has neither; the item is
   declared `max_stack_size` 1 with no bundle component.
3. **The chisel's sound** (`chisel:chisel_sound`, `assets/chisel/sounds.json` +
   `chisel_sound.ogg`) is a **mod** sound event, and `native_play_sound` (API 25) plays
   registered **vanilla** sound events only, so a conversion is silent. The content does not
   ship the sound file either (nothing could play it).
4. **CTM.** 4,796 `assets/chisel/optifine/` files and 4,795 `textures/block/ctm/` sprites
   are the Athena/OptiFine connected-texture data; the pin has no CTM loader. The port
   strips the `athena:loader`/`ctm_textures`/`height`/`width` keys from the 32 blockstates
   and the blocks draw their plain sprite. The 27 CTM sprites the three weighted-model
   variants name *are* carried, because those models reference them directly.
5. **`getMiningSpeed` 500** is declared as the item's `minecraft:tool` component
   (`default_mining_speed` 500, one rule over `#minecraft:mineable/pickaxe`), which is what
   the pin reads for mining speed (`horizon-items/src/items.rs:1135`). It is upstream's
   value, but it is inert in this port: the dig is cancelled before any break, so a player
   never sees the fast mining. Per-stack tool stats remain impossible at the pin
   (`ARCHITECTURE.md` §3), and nothing here needs them.
6. **Translations**: only `en_us` is carried (upstream also ships `ru_ru`, `zh_cn`).
7. **Tags**: only `minecraft:mineable/pickaxe` (upstream also adds `mineable/axe`,
   `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool` and `c:glass_blocks`; none of
   those families are in slice 1). No advancements (upstream has none for these blocks).
8. **The creative tab** carries the chisel and the 32 variants only, not the other 1,377
   blocks upstream puts in it.

## Deviations (deliberate, not defects)

1. **Next member, not a random one.** Upstream picks `items.get(world.random.nextInt(
   items.size()))` — a random group member, which one time in 34 is the block itself (a
   no-op that still plays the sound). Slice 1 walks the group in order (`runtime.rs`), as
   the slice's acceptance requires ("the next variant in its family") and so the conversion
   is predictable and testable. A player notices that repeated digs cycle the family in a
   fixed order instead of jumping.
2. **The dig is refused, the conversion is not a break.** Upstream returns `false` from
   `canMine` for every block, so the chisel never mines anything; the port cancels at
   `left_click_block`, which is the pin's equivalent (the block "isn't attacked, dug or
   broken on the server"). A cancelled click leaves the client's predicted crack for the
   clicking player, which upstream's client-side `canMine` also does.
3. **The recipe's ingredient form** is 26.3's plain id string (`"I": "minecraft:iron_ingot"`)
   rather than 1.21.1's `{"item": …}` object; the pattern, category and result are
   upstream's.

## Upstream defects fixed

**D1 — every block and item name could never resolve.** The jar's lang spells names with
**dots** where the id has a **slash**:

```
assets/chisel/lang/en_us.json:   "block.chisel.array.andesite": "Array Andesite"
GeneratedRegister.java:24:       Reg("andesite", "array/andesite")  →  chisel:array/andesite
```

A block's name key comes from its id — `block.<namespace>.<path>` (at this pin
`format!("block.{}", name.replace(':', "."))`, `game/commands.rs:1360`) — so the game asks
for `block.chisel.array/andesite`, which the jar never declares, and every Chisel block and
item shows its raw key. **The port ships both spellings**: upstream's dotted keys unchanged
(for anything that already reads them) *and* the slash keys the game derives. What a user
notices: the items are called "Array Andesite", "Twisted Andesite" and so on instead of
`block.chisel.array/andesite`. Proved in game — the e2e's `/loot spawn` reply reads
`Dropped 1 [Array Andesite]` and the inventory shows the carried item by name.

Worth an upstream report: yes (a one-line lang generator fix), not filed — the campaign
files reports only when the orchestrator asks.

**Not a defect, recorded as a pin limitation:** the game's own `/setblock` cannot set a
block whose id holds a `/` (measured: `ctl command "setblock … chisel:array/andesite"`
answers "Could not set the block" while the control client's `setblock` and `/loot spawn
chisel:blocks/array/andesite` both work, and the block places, reads back, converts and
drops normally). This is the pin's command parser, not the mod's data; the port keeps the
upstream ids rather than flattening them.

## Files

0.2.0 (the delivered layout):

- `horizon-mod.toml`, `Cargo.toml` — the manifest and the crate.
- `src/lib.rs` — the one `impl mod_api::Hooks` and the pure `dig` decision.
- `src/runtime.rs` — the family table and `next_variant`, **byte-identical** to 0.1.0.
- `assets/`, `data/` — the carried content (287 files, byte-identical to the retired package).
- `chisel.hmod` — the one deliverable.
- `LICENSE`, `LICENSE-NOTICE.md` — the licence and the derivative notice.
- `FINDINGS.md`, `VALIDATION.md`, `README.md` — the inventory, the ladder, the player-facing text.
- `tools/gen_content.py`, `tools/e2e.sh`, `tools/e2e-all.sh`.
- `ports/_shared/evidence/chisel/retired-hnmod-0.1.0/` — the retired tree (`mixins/`, the
  `.hnmod`, the built content package and its manifest, `compatibility.json`,
  `rust-toolchain.toml`, `tools/horizon.py`, `tools/package.py`).

## Migration to the SDK format (0.2.0, 2026-11-18)

Horizon's mod-API merge (#16941, launcher ≥ 0.2.70, PR #17992) retired `.hnmod`. The registry
closed this port's former submission, **PR #897** (`chisel` 0.1.0), with the format purge, so
**0.2.0** is the same behaviour republished as one flat SDK `.hmod`. Pins: SDK nightly
**`0b14f8acfd97fa2c750e42795249dcc981178ca4`** (2026-11-18, `package_format` 6, `content_api`
"0.2"), horizon-mixins **`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`**, mod API `0.2`. The SDK
is cached in-tree at `ports/_shared/sdk/0b14f8a/` and fetched into `.horizon/sdk/` (gitignored,
21 MB) by the build; it is never packed.

**Done in this order.** The retired tree was moved to
`ports/_shared/evidence/chisel/retired-hnmod-0.1.0/` **before** the first
`cargo horizon-mod build` (the tool refuses a project root holding retired package paths); then
`src/runtime.rs` was copied with `cp` and proved with `cmp` + `sha256sum`; `cargo test` ran on
the new crate **before any glue existed** (7/7); the glue tests were written against a
`todo!()` and watched fail (5 red); only then was the hook implemented (12/12 green).

### Where the retired tree is, and the file map

| 0.1.0 path | 0.2.0 | Evidence |
|---|---|---|
| `mixins/chisel/runtime.rs` | `src/runtime.rs`, **copied**, `cmp` + sha256 identical (`ea0835fe…a20e`), and identical inside the package | `retired-hnmod-0.1.0/mixins/chisel/runtime.rs` |
| `mixins/chisel/support.rs` (the conversion glue) | `src/lib.rs`: `Hooks::left_click_block` + the pure `dig()` decision (5 tests) | `retired-hnmod-0.1.0/mixins/chisel/` |
| `mixins/chisel/click.rs` (one helper, `native_left_click_block`) | the same `Hooks::left_click_block` body — no per-hook file | `retired-hnmod-0.1.0/mixins/chisel/click.rs` |
| `mixins/chisel/horizon-mixin.toml` (2 `[[module]]`, 2 `[[injection]]`) | no plan: one typed `Hooks` method | `retired-hnmod-0.1.0/mixins/chisel/horizon-mixin.toml` |
| `mixins/chisel/embedded_content.rs` + `data/chisel-content.hmod` (AE2 pattern) | **gone**: the flat package carries `assets/` and `data/` itself | `retired-hnmod-0.1.0/mixins/chisel/` |
| `content/assets/`, `content/data/` (287 files) | `assets/chisel/`, `data/chisel/`, `data/minecraft/` — **every file byte-identical** (size + sha256 diff of the unpacked 0.1.0 package against the new root: 0 differences; `tools/gen_content.py`, updated to write the root, reproduces the same 287 files) | `retired-hnmod-0.1.0/content-package-0.1.0/` |
| `content/horizon-mod.toml` | merged into the root `horizon-mod.toml` (`id`/`name`/`api`/`side`/`capabilities`, `version` 0.1.0 → 0.2.0) | `retired-hnmod-0.1.0/content/horizon-mod.toml` |
| `content/chisel.hmod` (92,069 B content-only package) | not needed: content is inside the one package | `retired-hnmod-0.1.0/content/chisel-content-0.1.0.hmod` |
| `chisel.hnmod` (50,712 B, embedded content) | `chisel.hmod` (109,579 B, native + content) | `retired-hnmod-0.1.0/chisel.hnmod` |
| `compatibility.json`, `rust-toolchain.toml` | `[native]` in `horizon-mod.toml`; the pinned commit decides the toolchain | `retired-hnmod-0.1.0/` |
| `tools/horizon.py`, `tools/package.py` | deleted: staging and `.hnmod` packaging belong to the retired format | `retired-hnmod-0.1.0/` |
| `Cargo.lock` | not kept: not needed without registry deps and it changes the artifact (trap 5) | not kept |

**Kept and updated:** `tools/e2e.sh` (now requires a launcher-built game, with an optional
`CONTROL_GAME` differential; the embedded-content legs are gone), `tools/e2e-all.sh`,
`tools/gen_content.py`, `notes.md`, `FINDINGS.md`, `VALIDATION.md`, `README.md` (rewritten: it is
packed inside the `.hmod`), `LICENSE`, `LICENSE-NOTICE.md`.

### Helper → hook table (every `[[injection]]` and `[[module]]` mapped)

| 0.1.0 | 0.2.0 | Mapping notes |
|---|---|---|
| `[[module]] runtime` (`crate::game::chisel`) | `src/runtime.rs` as an ordinary module (`pub mod runtime;`) | `ANDESITE_FAMILY`, `next_variant` and the 7 tests unchanged |
| `[[module]] state` (`chisel_state`, `support.rs`) | the `dig()` decision in `src/lib.rs` + 5 glue tests | `Dig::{Allow, Convert, Refuse}`; the host I/O stays in the hook body |
| `[[injection]] embedded-content` (`content_root` HEAD, cancellable) | **none** — the SDK `.hmod` loads its own `assets/`+`data/` | the one gap this removes is the cache write and its `log::warn!` |
| `[[injection]] left-click` (`left_click_block` v1, HEAD, `click.rs`) | `Hooks::left_click_block` returning `Flow::Continue`/`Flow::Cancel` | the SDK method is the same stamped hook, typed |
| `game.held()` | `host.players().acting_player()` → `host.living(player.entity())` → `living.hand_item(&*host, Hand::Main)` | the three handle hops are the SDK's acting-player shape (`transfer_labels` uses it too) |
| `game.pack.assets.registry.state(state).name` | `event.state.block().id(&*host)` | one read instead of a registry walk |
| `game.pack.assets.registry.default_state(next)` | `host.block_key(next)` → `host.block_state_default(key)` | the same default state, so `pillar`/`twist` still land on `axis=y` |
| `game.native_set_block(dim, pos, state, UPDATE_ALL)` | `level.set_block(&mut *host, pos, state, BlockUpdateFlags::NEIGHBORS \| CLIENTS)` with `level = player.level(&*host)` | `UPDATE_ALL` is exactly those two bits (`buildinggadgets2` uses the same) |
| `log::warn!("… has no block state")` | dropped | the SDK exports no logger and a native mod may not add a crate (gap 10) |

### Behaviour changes caused by the mapping

1. **None in the rule.** The group, the order, the wrap and the default-state write are the
   same code (`runtime.rs` is byte-identical) and the same write.
2. **A missing content half is silent.** 0.1.0 logged "Chisel has no block state for {id}"; the
   SDK has no logger, so the port refuses the dig and changes nothing, silently (gap 10).
3. **The dig is heard from the same moment as before** (`left_click_block`, the pin's
   `ServerPlayerGameMode.handleBlockBreakAction`), not from `destroy_block`; that choice was
   measured in 0.1.0 and is unchanged.

### The ladder (measured 2026-11-18)

Every compile ran in a `ports/tools/build-slot.sh` lease with `BUILD_LOCAL=1` (see trap 5),
`CARGO_INCREMENTAL=0`, no `--target-dir`, and the `cd` inside the wrapped command.

| Step | Command | Result | Evidence |
|---|---|---|---|
| runtime only, no glue | `cargo test --offline` | **7 passed**, 0 failed | `sdk-test-runtime-only.log` |
| glue red (trap 21) | `cargo test --offline` with `dig` = `todo!()` | 7 passed, **5 failed** (`not yet implemented: the conversion decision`) | `sdk-test-glue-red.log` |
| tests | `cargo test --offline` | **12 passed**, 0 failed (7 `runtime::`, 5 `tests::`) | `sdk-test.log` |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, 0 warnings | `sdk-clippy.log` |
| format | `cargo fmt --check` (**not** `--all`) | exit 0, empty diff | `sdk-fmt.log` |
| package | `rm -f Cargo.lock && cargo horizon-mod build` | `SDK 0b14f8a … in ./.horizon/sdk` / `Built ./target/horizon-mod/chisel.hmod` | `sdk-build.log` |
| registry check | `cargo horizon-mod check chisel.hmod` | see the verbatim output below, **EXIT 0** | `sdk-check.log` |
| fits | `cargo horizon-mod fits chisel.hmod --build nightly` | `Chisel Reborn:` / `0b14f8a  made for`, **EXIT 0** | `sdk-check.log` |
| second build | `rm -f Cargo.lock && cargo horizon-mod build` | identical bytes (`cmp`), same sha256 | `sdk-build-second.log`, `sdk-sha256.log` |
| runtime untouched | `unzip -p chisel.hmod src/runtime.rs \| sha256sum` | `ea0835fe…a20e` = the retired file | `sdk-sha256.log` |

```
$ cargo horizon-mod check chisel.hmod
chisel 0.2.0 (native-mod, format native-1/0b14f8acfd97fa2c750e42795249dcc981178ca4/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)
  109579 bytes, SHA-256 36a2b520881ff80f1fd067da22e44a875b45e3cee2b0a8c63c096426f0157d42, unsigned
  native source: unsandboxed; not executed by the registry check. Compile and test against the exact pinned Horizon and Mixins revisions before review.

$ cargo horizon-mod fits chisel.hmod --build nightly
Chisel Reborn:
0b14f8a  made for
```

### Package

`chisel.hmod` — **109,579 B**, SHA-256
`36a2b520881ff80f1fd067da22e44a875b45e3cee2b0a8c63c096426f0157d42`, **295 entries**:
`horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`, `src/lib.rs`,
`src/runtime.rs`, `uses.json`, 219 `assets/` files and 68 `data/` files. Built **twice with
identical bytes** (reproducible). No `Cargo.lock`. The licence files travel **inside** the
package (the GPL's condition); `LICENSE` and `LICENSE-NOTICE.md` are at the root, where both
`cargo horizon-mod build` and a reader find them.

`uses.json` is 67 entries; the subscriptions this mod really makes are
`hook:left_click_block` (+ `.pos`, `.state`), `method:Hooks::left_click_block` and
`capability:registries`. The rest is the tool's over-approximation from names in the source
(`handle:LevelRef::block`, `handle:ItemStack::new`, `handle:EntityRef::push` and the like are
named by the API but not called here); `check` passes with them, so they are not a claim.

### Traps **new** to this port (the reference recipes' traps were already known)

1. **A key's `id(host)` is an owned `String`, not a `&str`.** `BlockKey::id` / `ItemKey::id`
   answer `String`, so a helper taking `&str` needs `&current` / `.as_deref()`; comparing with
   `== CHISEL` inside the hook would have hidden it.
2. **`host.player_level(..)` is declared but not reachable as a host method here.** The level is
   on the handle: `player.level(&*host)` (the compiler suggested `player`). Same shape as the
   `PlayerRef` inventory/level reads in the other migrations.
3. **The "unchanged content" diff needs the retired *package*, not the retired directory.**
   The strong evidence is `unzip` the 0.1.0 `content/chisel.hmod` into evidence and diff
   `find … -printf '%s %p'` + `sha256sum` against the new root: 287 files, 0 differences.
   Comparing against the old `content/` directory alone would have missed a stale zip.
4. **`check --json` reports `capabilities: []` and `side: null` for a native package** (the
   same fields `enderstorage` got). The packed `horizon-mod.toml` does carry
   `capabilities = ["registries"]` and `side = "both"` — do not "fix" the manifest to chase
   that report.
5. **Every step ran with `BUILD_LOCAL=1`.** The SDK is a 21 MB tree inside the port
   (`.horizon/sdk/`), and the slot runner's automatic forward to the far box would sync the
   port; the local lease is the supported path for an SDK package.
6. **`cargo test` needs `.horizon/sdk/` before the first `cargo horizon-mod` command.** It was
   copied from `ports/framedblocks/.horizon/sdk` (same pin, gitignored), so the whole ladder
   stayed offline.
7. **The 0.1.0 e2e's `EMBEDDED`/`CONTROL` legs died with the format.** They proved the bundle
   wrote its own content out; a flat package has no such step. The replacement differential is
   `CONTROL_GAME`: a game built **without** the package cannot `give` `chisel:array/andesite`,
   so the ids demonstrably come from the package. The selftest leg is unchanged.

### Gaps after the migration

Everything in *Gaps (slice boundary)* above still stands (1,377 blocks, the GUI, the sound, CTM,
mining speed, translations, tags, the creative tab). Added by this format:

9. **No in-game run of the 0.2.0 package.** The e2e needs a game the launcher built with this
   package (`horizon-launcher native-build … --trust-native-code`), and `horizon-launcher` is not
   installed in this environment — there is no game build at `0b14f8a` and no shared
   `horizon-ctl` for that pin (`ports/_shared/bin/` has `1d63e0a5` and `41f822b6` only). The
   compile-and-test gate (`cargo test` 12/12, clippy, `check`, `fits`, a reproducible package)
   is green; the *behaviour* evidence is the 0.1.0 run, whose rule is the same bytes and whose
   calls moved to their documented SDK routes. `tools/e2e.sh` is updated for the launcher-built
   game and refuses to run without one.
10. **No diagnostics.** The SDK exports no logger and a native mod may not add a crate, so the
   0.1.0 `log::warn!` on a missing block state is gone: a dug block whose next family member is
   not in the content is refused silently (it still never mines). A readout command would be
   new surface the mod does not have, so it was not added.
11. **`minecraft:andesite` and `minecraft:polished_andesite` are group members**, as upstream —
    so the chisel converts vanilla andesite too. That is not a gap, but it is why the family
    table has 34 entries for 32 carried blocks; a reader checking the count should know.

### Orchestrator actions (outside this job's write ownership)

- `ports/ledger.csv` row `chisel`: the jar's `modLicense = "GPLv2"` is read by
  `precheck-mod.py` as **`GPL`** (rank 1) and the tool asks the ledger to say that rather than
  `GPL-2.0-only`. The port keeps `GPL-2.0-only` in `Cargo.toml` (the canonical GPL-2.0 text it
  ships) and is **local-only** until the maintainer approves publishing (ARCHITECTURE.md §8).
- The ledger's `hooks` column says `left_click_block(30)`; that is the 0.1.0 API level and the
  hook is unchanged in 0.2.0, so no edit is strictly needed.

### Changelog (0.2.0)

> **0.2.0 — republished as an SDK `.hmod`.** Horizon's mod-API merge (launcher ≥ 0.2.70) retired
> `.hnmod` and closed **#897** (`chisel` 0.1.0); this version supersedes it. One flat
> `chisel.hmod` now carries the code *and* the content (the andesite family's 32 variants and
> the chisel): `src/lib.rs` is the one `impl mod_api::Hooks`, `src/runtime.rs` is byte-identical
> to 0.1.0, and `assets/`+`data/` are the 287 carried files unchanged. Built against SDK
> `0b14f8a` / mixins `e59da90` for 26.3. The `.hnmod`, the mixin plan, the two per-hook helpers
> and the embedded-content injection are gone; the conversion is
> `Hooks::left_click_block` written through `LevelRef::set_block` with the same default state.
> Same feature set and the same gaps (1,377 blocks, the bundle GUI, the sound, CTM).

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Review fixes (2026-11-18, PR #1212)

The reviewer found the server replaced blocks from `left_click_block` without checking Adventure
restrictions: the pinned host fires that hook before its `block_action_restricted` check, so a
restricted player could convert andesite-family blocks without the `can_break` permission.

- **Fix.** `dig` takes `may_build`; the hook reads `Player.may_build` (false for adventure and
  spectator, and for a stale handle) and answers `Dig::Refuse` for a family member, so no state is
  written. The click is still cancelled, as a held chisel never mines (upstream's `canMine`).
- **Test.** `a_restricted_player_converts_nothing` (a restricted player turns neither
  `minecraft:andesite` nor `chisel:array/andesite`).
- **In-game.** A new phase sets the player to adventure, clicks a family block and reads it back
  unchanged with no drop; the run then returns to creative and the conversions still happen.
  Evidence: `../_shared/evidence/chisel-e2e/e2e-launcher.log` (`PASS` + `EXIT:0`) and
  `e2e-launcher-control.log` (`EXIT:1`); checker green.
- **Package.** `chisel.hmod`, **0.2.1**, 110,005 B, sha256
  `bc38ee783e5d5e17183bf6843f16f1f005a940b7fe61af49545657fd04f08ac5`; two builds byte-identical,
  `check` and `fits --build 0b14f8a` exit 0.

Skills: superpowers/using-superpowers, brainstorming, writing-plans, test-driven-development, systematic-debugging, verification-before-completion; BeautifulRust/rust-best-practices, rust-port, rust-review

## Slice 2 — the blackstone family (0.2.2, 2026-11-20)

### The slice the notes named

The scope authority is this file's **Gaps (slice boundary)**, gap 1, verbatim:

> **1,377 of the mod's 1,409 blocks** — the other 99 material families — are not carried.
> Only the `andesite` family is.

Gap 2 (the bundle GUI and the chisel's bundle contents) is the other candidate, and it is
`machines`-tier work (a menu + a screen + a component-carrying inventory); it stays out of
this slice.

**Chosen: the `blackstone` family, all of its variants (one: `chisel:pillar/blackstone`).**
It is the **smallest complete family in the jar** (`FINDINGS.md` §2 counts 65 materials;
`blackstone` has one blockstate, the wool families two, `nether_brick` three), and it is not
a smaller copy of slice 1: `VanillaChisel.Register` gives it a **five-member vanilla group**
(`blackstone`, `polished_blackstone`, `chiseled_polished_blackstone`,
`polished_blackstone_bricks`, `cracked_polished_blackstone_bricks`), the largest vanilla group
in the mod that slice 1 does not carry, and the block is a `PillarBlock` on a **different
base template** (`minecraft:blackstone`, not `minecraft:andesite`). So the slice proves the
family table is per-material (a conversion must never leave its own family) and that a group
that is mostly *vanilla* blocks walks correctly, including the wrap into and out of the one
chisel style.

Left for a later slice: the other 98 material families (1,376 blocks), the bundle GUI and
contents, the sound, CTM, the extra translations/tags (`FINDINGS.md` §8, this file's gaps).

### Plan (written before any code)

1. **`src/runtime.rs` (TDD, tests first).** Add `BLACKSTONE_FAMILY` (6 members, the
   `VanillaChisel` order then the one generated style) and make `next_variant` search every
   family. New tests, written first and watched fail: the blackstone order, the wrap
   `cracked_polished_blackstone_bricks → chisel:pillar/blackstone → blackstone`, a
   cross-family refusal (an andesite id never yields a blackstone member and the reverse),
   and "no id is in two families". The seven slice-1 tests stay unchanged.
2. **`src/lib.rs`.** `dig()` already asks `next_variant`; one glue test is added (a blackstone
   member converts, a vanilla blackstone member converts) so the route is covered too.
3. **Content.** `tools/gen_content.py` becomes family-driven (`andesite` + `blackstone`),
   carrying the same nine things per style (blockstate without CTM keys, block declaration on
   the family's template, loot in 26.3's typed-condition shape, item definition, item model,
   block texture, `_top` texture for an axis style, lang in both spellings, pickaxe tag) plus
   the creative tab. `--check` proves every input exists in the jar. **The andesite files must
   stay byte-identical**: the 287 pre-slice hashes are compared before/after.
4. **e2e (`tools/e2e.sh`, `tools/e2e-all.sh`).** The new behaviour needs an assertion the
   0.2.1 package fails (its `chisel:pillar/blackstone` does not exist):
   - phase 0b: the blackstone variant places and reads back, `axis=x`/`axis=z` bind, and the
     default is `axis=y`;
   - phase 5: `minecraft:blackstone` → `minecraft:polished_blackstone`,
     `minecraft:cracked_polished_blackstone_bricks` → `chisel:pillar/blackstone` (the group's
     vanilla edge into the chisel style), `chisel:pillar/blackstone` → `minecraft:blackstone`
     (the wrap), and an andesite block still converting inside *its* family (no cross-family
     leak);
   - phase 6 (parity rule, recipes): the chisel's own shaped recipe is **crafted** — iron
     ingot in grid slot 101, stick in 102, result `chisel:chisel` ×1, ingredients consumed;
   - phase 7: an id the jar does **not** register (`chisel:zag/blackstone`, which upstream's
     lang names but never registers) is refused by `give` and by `setblock`;
   - the counterfactual leg mines `chisel:pillar/blackstone` with a stone pickaxe and asserts
     its own drop (the loot table);
   - a fourth leg, `SELFTEST=blackstone`, flips only the phase-5 expectation so the run fails
     exactly at the new assertion (the andesite phases stay green), keeping `EXIT:1`.
5. **Ladder + package.** `rm -f Cargo.lock`; `cargo test --offline`; clippy `-D warnings`;
   `cargo fmt --check`; two `cargo horizon-mod build` runs `cmp`-identical; `check`; `fits
   --build 0b14f8a`; `verify-sdk-package.py chisel` 1/1.
6. **In game.** `ports/tools/launcher-game.sh run chisel` (the launcher-built game at
   `0b14f8a`), the control leg against the same Nightly without the package, and the four legs
   of `e2e-all.sh`; `check-e2e-logs.py chisel-e2e --strict` green.
7. **Version** 0.2.1 → **0.2.2** (one patch above the merged entry); the registry entry is not
   touched, and its `[[versions]]` list keeps 0.2.0/0.2.1 when the orchestrator publishes.

### What changed in the code

- `src/runtime.rs`: `BLACKSTONE_FAMILY` (6 members) and `FAMILIES`, and `next_variant` now
  looks the block up **in each family** (`next_in`) instead of walking one table. The
  andesite table and its seven tests are untouched; six tests are new (the blackstone order,
  its vanilla walk, its wrap, "a conversion never leaves its own family", "no block is in two
  families", and the lang-only `chisel:zag/blackstone` in the refusal list).
- `src/lib.rs`: one glue test (`the_chisel_converts_a_blackstone_member_inside_its_own_family`)
  covers the route; `dig()` itself needed no change because it already asks `next_variant`.
- `tools/gen_content.py`: family-driven (`Family(material, template, styles)`), carrying both
  families' blockstates, declarations, loot, item definitions/models, textures, lang, tag and
  tab. `--check` still proves every input exists in the jar. **The 32 andesite variants are
  byte-identical**: the 287 pre-slice hashes were compared after regeneration — the only
  changed files are the three that must change (lang, creative tab, pickaxe tag) plus the
  nine new blackstone files.
- `tools/e2e.sh`, `tools/e2e-all.sh`: phases 0b, 5, 6, 7 and the blackstone loot in the
  counterfactual leg; a fourth leg (`SELFTEST=blackstone`).

### The ladder (measured 2026-11-20)

Every compile ran in a `ports/tools/build-slot.sh` lease with `BUILD_LOCAL=1` (the port
carries the 21 MB SDK tree), `CARGO_INCREMENTAL=0`, no `--target-dir`, `rm -f Cargo.lock`
before each build.

| Step | Command | Result | Evidence |
|---|---|---|---|
| runtime tests, red first | `cargo test --offline` (pre-slice `next_variant`, new tests) | **exit 101**, `E0425: cannot find value BLACKSTONE_FAMILY/FAMILIES` | `slice2-test-red.log` |
| tests | `cargo test --offline` | **19 passed**, 0 failed (12 runtime, 7 glue) | `sdk-test.log` |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, **0 warnings** | `sdk-clippy.log` |
| format | `cargo fmt --check` | exit 0 | run in the lints lease |
| package | `rm -f Cargo.lock && cargo horizon-mod build` | `Built ./target/horizon-mod/chisel.hmod` | `slice2-build-1.log` |
| second build | the same again | **byte-identical** (`cmp`) | `slice2-build-2.log` |
| registry check | `cargo horizon-mod check chisel.hmod` | `chisel 0.2.2 (native-mod, format native-1/0b14f8a…/e59da90…)`, **EXIT 0** | `slice2-check.log` |
| fits | `cargo horizon-mod fits chisel.hmod --build 0b14f8a` | `Chisel Reborn:` / `0b14f8a  made for`, **EXIT 0** | `slice2-fits.log` |
| package gate | `python3 ports/tools/verify-sdk-package.py chisel` | **1/1**, every check ok | printed |

**Package:** `chisel.hmod` — **115,092 B**, SHA-256
`57f859dabdcf79db3808c3c411c8c78fca41454c62204bd5f561a522d9f06206`, **304 entries**
(`horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`, `src/lib.rs`,
`src/runtime.rs`, `uses.json`, 226 `assets/` files, 70 `data/` files). No `Cargo.lock`.

### In game (2026-11-20)

The game is the launcher's build at the SDK pin carrying this package:
`ports/tools/launcher-game.sh build chisel` → `native-0b14f8a-9fcbfca9e877`, whose
`horizon-native-mods/chisel/horizon-mod.toml` reads `version = "0.2.2"`. The export is
`~/.cache/horizon-e2e/0b14f8a/chisel`, the control the same Nightly unmodified
(`~/.cache/horizon-e2e/0b14f8a/control`).

| leg | log | result |
|---|---|---|
| the chisel (default) | `../_shared/evidence/chisel-e2e/e2e-launcher.log` | `PASS:` + `EXIT:0` |
| counterfactual (stone pickaxe) | `e2e-launcher-counterfactual.log` | `PASS:` + `EXIT:0` |
| selftest (andesite assertion flipped) | `e2e-launcher-selftest.log` | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |
| selftest, blackstone only | `e2e-launcher-selftest-blackstone.log` | `FAIL: vanilla blackstone became minecraft:polished_blackstone, expected minecraft:blackstone` + `EXIT:1` |
| control (same Nightly, no package) | `e2e-launcher-control.log` | `without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`; `FAIL: setblock chisel:array/andesite … {"error":"unknown block name"}` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py chisel-e2e --strict` → `logs=5 ok=5 missing-exit=0
bad-exit=0` (exit 0).

The new behaviour's `ctl` lines, verbatim from `e2e-launcher.log`:

```
== phase 0b: the blackstone family's variant places and reads back ==
  chisel:pillar/blackstone[axis=x] -> chisel:pillar/blackstone[axis=x]
  chisel:pillar/blackstone[axis=z] -> chisel:pillar/blackstone[axis=z]
  chisel:pillar/blackstone (no properties) -> chisel:pillar/blackstone[axis=y]
== phase 5: the blackstone group (mostly vanilla) and family isolation ==
  minecraft:blackstone -> minecraft:polished_blackstone (chisel block items 0 -> 0)
  minecraft:cracked_polished_blackstone_bricks -> chisel:pillar/blackstone
  chisel:pillar/blackstone -> minecraft:blackstone
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
== phase 6: the chisel's own recipe is crafted (iron ingot + stick) ==
  inventory: {"minecraft:iron_ingot":1,"minecraft:stick":1}
  grid: [{"id":"slot-100","item":null},{"id":"slot-101","item":"minecraft:iron_ingot"},
         {"id":"slot-102","item":"minecraft:stick"},{"id":"slot-103","item":null}]
  craft result: chisel:chisel x1
  inventory after crafting: {"chisel:chisel":1}
== phase 7: an id the jar never registers is refused ==
  give chisel:zag/blackstone -> {"error":"unknown item chisel:zag/blackstone"} (in the inventory: 0)
  setblock chisel:zag/blackstone -> minecraft:air
```

and from `e2e-launcher-counterfactual.log` (the loot table):

```
== counterfactual: the blackstone pillar's loot table drops itself ==
  chisel:pillar/blackstone with the pickaxe: minecraft:air (dropped 1)
```

**The 0.2.1 package fails the new assertion.** It carries no `chisel:pillar/blackstone`, so
phase 0b's first `setblock` is refused — the control leg prints exactly the message such a
run gets (`{"error":"unknown block name"}`) — and phase 5's conversions cannot happen. The
`SELFTEST=blackstone` leg proves the phase-5 assertion itself is alive (it fails while every
other phase stays green).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` family, 32 variants: blockstates, models, item definitions, loot, textures, lang, tag, tab | **tested** — phase 0 (place + read back + axis), phase 1/1b/2/3/4 (conversion, restriction, wrap, refusal, default state), counterfactual (loot), phase 6 (the recipe) |
| `blackstone` family, 1 variant (`pillar`) | **tested** — phase 0b (place + read back + axis), phase 5 (vanilla walk, into the style, the wrap, family isolation), counterfactual (its loot table), phase 7 (the unregistered id) |
| the chisel item (`chisel:chisel`) and its shaped recipe | **tested** — phase 6 crafts it from an iron ingot + a stick, asserts `chisel:chisel` ×1 and that both ingredients are consumed; the item's held use is phases 1–5 |
| the other **98 material families** (1,376 blocks: planks 14 styles each, concretes/quartz/purpur/prismarine/ice/glowstone/end_stone/granite/diorite 32, stone/sandstone/red_sandstone/deepslate 35, …) | **not ported** — the slice boundary; `FINDINGS.md` §2 has the counts |
| the chisel GUI (`ChiselScreenHandler`, `ChiselItem.createMenu`) and the bundle contents (`canMine`'s second branch) | **not ported** — machines tier: a menu + a screen + a component-carrying inventory |
| the mod sound `chisel:chisel_sound` | **blocked(`native_play_sound` plays registered vanilla events only)** — the conversion is silent, and the content does not ship the `.ogg` |
| CTM (4,796 `optifine/` files, 4,795 `ctm/` sprites) | **not ported** — the pin has no CTM loader; the blockstates' CTM keys are stripped and the plain sprite is drawn |
| `ru_ru` / `zh_cn` translations | **not ported** — only `en_us` is carried |
| tags: `minecraft:mineable/axe`, `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks` | **not ported** — none of the blocks they list is carried (the jar's `needs_*` tags list iron/lapis blocks; `glass_blocks` needs the glass family). `mineable/pickaxe` **is** carried (both families' 33 ids) and is proven behaviourally by the counterfactual (a pickaxe mines and drops the block) |
| the creative tab (`chisel:chisel` + 33 variants) | **not asserted in game** — the launcher-built native package writes no `creative-inventory.json`, so the game does not expose the list to a file here; the tab data is in the package and every item in it is given/placed by the phases above |
| advancements | none upstream, none carried |

### Harness facts this slice measured

1. **`ctl click-slot` needs a renderer.** Under `--headless` it answers `{"error":"no renderer
   yet"}`; the launch is `--offscreen` now (every other phase is unaffected).
2. **The creative inventory screen has no 2x2 crafting grid.** Phase 6 switches the player to
   survival first and back to creative afterwards; the grid is slots 100–103 (100 top-left,
   101 top-right, 102 bottom-left, 103 bottom-right), the result 200.
3. **A click needs a tick before the next one.** Four back-to-back `click-slot`s produced an
   empty result; `ctl wait 1` between them made the craft deterministic (the cursor state is
   applied on the next tick).
4. **`reply=$(ctl …)` under `set -e` hides the error.** The assignment takes the command's
   status, so the control leg died silently at the first refused `setblock`; `setblock()` now
   captures with `|| fail`, which is why the control log names `unknown block name`.

### Not a defect (recorded, not fixed)

The jar's `en_us.json` names `item.chisel.zag.blackstone` / `block.chisel.zag.blackstone`
("Blackstone Zag"), but `GeneratedRegister` registers no `zag/blackstone` block — the jar has
one blackstone blockstate (`pillar`). The port does not invent the block; phase 7 uses the id
as its **unknown-id** case (`give` answers `unknown item`, `setblock` leaves air), so the lang
entry can never make a phantom block appear. Worth an upstream report: no (a stale lang line).

### Changelog (0.2.2)

> **0.2.2 — the `blackstone` family, and the chisel's recipe proven in game.** Slice 2 adds the
> mod's smallest complete material family — its one variant `chisel:pillar/blackstone` — and
> the five-member vanilla group it belongs to (`blackstone`, `polished_blackstone`,
> `chiseled_polished_blackstone`, `polished_blackstone_bricks`,
> `cracked_polished_blackstone_bricks`), so the chisel now walks a group that is mostly vanilla
> blocks and never steps from one material into another. `src/runtime.rs` holds both families
> and looks a block up per family; the andesite table and its tests are unchanged. Content:
> 296 files (+9: blockstate, declaration, loot, item definition, item model, two block models,
> two textures), lang/tag/tab extended, the andesite files byte-identical. The e2e gains the
> blackstone placements and conversions, the **crafted** chisel recipe (iron ingot + stick,
> ingredients consumed), the unregistered-id refusal and a blackstone-only selftest leg. Same
> gaps: 98 material families, the bundle GUI, the sound, CTM.

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Slice 3 — the chisel's bundle contents (0.2.3, 2026-11-21)

### The slice the notes named

The scope authority is this file's **Gaps (slice boundary)**, gap 2, verbatim:

> **The chisel GUI** (`ChiselScreenHandler`, a bundle-backed inventory screen, and
> `ChiselItem.createMenu`) and the chisel's **bundle contents** (put a block in the chisel
> to choose the exact variant, `ChiselItem.canMine`'s second branch) are machines-tier
> work: a menu + screen + a component-carrying inventory. Slice 1 has neither; the item is
> declared `max_stack_size` 1 with no bundle component.

**Chosen: the chisel's bundle contents — `ChiselItem.canMine`'s second branch — with the
component-carrying inventory that makes it reachable.** This is the machines half of the
tier (`horizon/docs/modpacks.md`: a `machines` port owns "menus/screens, item/fluid/energy
tanks"; an item-carried container is the item half of that), and it is the last mechanic the
mod has that the port still lacks: the port could only ever walk a family in order, never
write the variant the player chose.

Why not the custom screen half of gap 2: upstream's screen exists because a 1.21.1 bundle
had no inventory UI. At this pin a bundle's contents are edited by the game's own inventory
(a stack clicked onto a bundle goes in — `crates/horizon-client/src/lan/menu.rs`,
`bundle_click`, and the mod API exposes the same component as `minecraft:bundle_contents`,
`item_bundle_*`). A mod screen would be *new* surface the mod does not have, and the pin has
no item-opened container menu (`host.open_menu` is a chest menu of ordinary items). The
port therefore ships the mechanic on the component the game already edits — the faithful
shape at this pin — and records the mapping in *Behaviour changes caused by the mapping*.

Left for a later slice: the other 98 material families (1,376 blocks), the sound, CTM, the
extra translations/tags.

### Plan (written before any code)

1. **`src/runtime.rs` (TDD, tests first).** Add the pure rule of upstream's second branch:
   `lock_matches(target, chosen)` — the last path segment of the two ids must contain one
   another (either direction), and a target whose segment holds `stairs` never matches
   (`ChiselItem.java:158-167`). New tests, written first and watched fail: the material
   match, the containment match, another material never matching, an empty id never
   matching, and the stairs refusal. The 12 existing tests stay unchanged.
2. **`src/lib.rs`.** `dig()` takes the block the bundle holds (`Option<&str>`); when it is
   present the rule is *the lock*, never the group walk, and a lock of another material
   writes nothing (upstream returns `false` with no write). The hook reads the chisel's
   effective `minecraft:bundle_contents` (`ItemResource::value`) and decodes the front item.
   Glue tests written first against a `todo!()`: the lock wins over the walk, another
   material refuses, a restricted player still converts nothing, and the component decodes
   front first.
3. **Content.** `data/chisel/horizon/item/chisel.json` gains
   `"minecraft:bundle_contents": []` — the component that makes the chisel a bundle at this
   pin (`horizon-items/src/items.rs:809`: `bundle: c.get(...).is_some()`), so the game's
   inventory inserts a clicked block into it.
4. **e2e (`tools/e2e.sh`, `tools/e2e-all.sh`).** Phase 8 inserts a block in the chisel
   through the game's own inventory (open, pick up, click onto the chisel, close), asserts
   the inventory no longer holds a free stack of it, then digs: `minecraft:andesite` becomes
   `chisel:panel/andesite` (not the walk's `minecraft:polished_andesite`), a blackstone block
   is left alone (the lock never leaves its material, where the walk would have converted
   it), and a second andesite dig writes the same block again (upstream never consumes it).
   A fifth leg, `SELFTEST=bundle`, flips only phase 8a so the run fails exactly at the new
   assertion.
5. **Ladder + package.** `rm -f Cargo.lock`; `cargo test --offline`; clippy `-D warnings`;
   `cargo fmt --check`; two `cargo horizon-mod build` runs `cmp`-identical; `check`; `fits`
   at the pin **and at another build**; `verify-sdk-package.py chisel` 1/1.
6. **In game.** `ports/tools/launcher-game.sh build chisel` (the launcher-built game at the
   pin) with `HORIZON_E2E_INSTANCE=chisel-e2e`, the control leg against the same Nightly without
   the package, and the five legs of `e2e-all.sh`; `check-e2e-logs.py chisel-e2e --strict` green.
7. **Version** 0.2.2 → **0.2.3**; the registry entry is not touched.

### What changed in the code

- `src/runtime.rs`: `lock_matches(target, chosen)` — the pure rule of upstream's second branch.
  The last `/`-segment of the two ids is compared, either containing the other (`contains`, not
  equality), a target whose segment names a stair never matches, and an empty id never does. The
  two family tables, `next_variant` and their 12 tests are untouched; four tests are new.
- `src/lib.rs`: `dig()` takes `chosen` (the front block of the chisel's bundle). A chisel carrying
  a block **never walks**: it writes that block when `lock_matches` says yes and writes nothing
  when it says no — upstream's `if (!bcc.isEmpty()) { … return false; }` (the bundle branch ends
  the method, so there is no fallback to the group). `bundle_front()` reads the effective
  `minecraft:bundle_contents` (`ItemResource::value`, so the item's declared default counts) and
  `bundle_ids()` decodes the list front first; five glue tests are new (the lock wins over the
  walk, another material refuses, a restricted player still converts nothing, and the decode's
  bare-id/compound and empty/odd cases as two tests).
- `data/chisel/horizon/item/chisel.json` (and `tools/gen_content.py`): the chisel declares
  `"minecraft:bundle_contents": []`, which is what makes it a bundle at this pin
  (`horizon-items/src/items.rs:809`). **The other 295 carried files are byte-identical**: the
  generator rewrote all 296 and a `sha256sum` diff before/after shows only the item file changed.

### The red proof (before the fix)

`cargo test --offline`, with `lock_matches`, `dig`'s lock branch, `bundle_front` and `bundle_ids`
as `todo!()` stubs (`../_shared/evidence/chisel/slice3-test-red.log`, exit **101**, 8 failed):

```
thread 'runtime::tests::a_held_block_locks_the_conversion_to_its_material' (222123) panicked at src/runtime.rs:88:5:
not yet implemented: the lock rule
thread 'runtime::tests::a_lock_matches_by_containment_either_way' (222124) panicked at src/runtime.rs:88:5:
not yet implemented: the lock rule
thread 'runtime::tests::a_lock_of_another_material_matches_nothing' (222125) panicked at src/runtime.rs:88:5:
not yet implemented: the lock rule
thread 'runtime::tests::a_stair_is_never_locked' (222126) panicked at src/runtime.rs:88:5:
not yet implemented: the lock rule
thread 'tests::a_chisel_carrying_a_block_writes_that_block' (222137) panicked at src/lib.rs:63:9:
not yet implemented: the lock of a chisel carrying a block
thread 'tests::bundle_contents_decode_to_the_ids_inside' (222142) panicked at src/lib.rs:85:5:
not yet implemented: decoding minecraft:bundle_contents
```

(Two more tests failed in the same run — `a_lock_of_another_material_writes_nothing` and
`bundle_contents_that_hold_nothing_decode_to_nothing` — and one fixture of mine was wrong on the
first green attempt: `chisel:pillar/blackstone` *does* take a blackstone lock, which the test had
listed as a non-match. Fixed in the fixture, not in the rule.)

### The ladder (measured 2026-11-21)

The campaign pin moved to Horizon **`0a875da91dbb0fdcb7ba8c42c11341aa229af51a`** (mixins unchanged,
`e59da90…`) while this slice was in flight, so the package was republished on it: `[native] horizon`
= `0a875da`, and every number below is from that pin. `cargo horizon-mod build` re-fetched the SDK
into `.horizon/sdk/` (`"commit": "0a875da…"`); no source change was needed (the delta's three
breaking hooks — `attack_entity`, `entity_interact`, `hanging_break` — are not used here).

Every compile ran in a `ports/tools/build-slot.sh` lease with `BUILD_LOCAL=1`, `CARGO_INCREMENTAL=0`,
no `--target-dir`, `rm -f Cargo.lock` before each build.

| Step | Command | Result | Evidence |
|---|---|---|---|
| red first | `cargo test --offline` (stubs + new tests) | **exit 101**, 8 failed, `not yet implemented: the lock rule` | `slice3-test-red.log` |
| tests | `cargo test --offline` | **28 passed**, 0 failed (16 `runtime::`, 12 `tests::`) | `sdk-test.log` |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, **0 warnings** | `sdk-clippy.log` |
| format | `cargo fmt --check` | exit 0 (`FMT-OK`) | in the lints lease |
| package | `rm -f Cargo.lock && cargo horizon-mod build` | `SDK 0a875da … in ./.horizon/sdk` / `Built ./target/horizon-mod/chisel.hmod` | `slice3-build-1.log` |
| second build | the same again | **byte-identical** (`cmp`) | `slice3-build-2.log` |
| registry check | `cargo horizon-mod check chisel.hmod` | `chisel 0.2.3 (native-mod, format native-1/0a875da…/e59da90…, for 26.3)`, **EXIT 0** | `sdk-check.log` |
| fits, own pin | `cargo horizon-mod fits chisel.hmod --build 0a875da` | `0a875da  made for`, exit 0 | `sdk-fits.log` |
| fits, **different build** | `cargo horizon-mod fits chisel.hmod --build 0b14f8a` | `0b14f8a  fits`, exit 0 | `sdk-fits.log` |
| fits, nightly | `cargo horizon-mod fits chisel.hmod --build nightly` | `0a875da  made for`, exit 0 | `sdk-fits.log` |
| package gate | `python3 ports/tools/verify-sdk-package.py chisel` | **1/1**, every check ok, 28 tests | printed |

```
$ cargo horizon-mod check chisel.hmod
chisel 0.2.3 (native-mod, format native-1/0a875da91dbb0fdcb7ba8c42c11341aa229af51a/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)
  118046 bytes, SHA-256 a4169ab73a4e04b427d2fc0f0eb834c72fd70182891f88d5a7bca1bed6c44dd5, unsigned
  native source: unsandboxed; not executed by the registry check. Compile and test against the exact pinned Horizon and Mixins revisions before review.

$ cargo horizon-mod fits chisel.hmod --build 0a875da
Chisel Reborn:
0a875da  made for

$ cargo horizon-mod fits chisel.hmod --build 0b14f8a
Chisel Reborn:
0b14f8a  fits
```

### Package (0.2.3)

`chisel.hmod` — **118,046 B**, SHA-256
`a4169ab73a4e04b427d2fc0f0eb834c72fd70182891f88d5a7bca1bed6c44dd5`, **304 entries**
(`horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`, `src/lib.rs`,
`src/runtime.rs`, `uses.json`, 226 `assets/` files, 70 `data/` files). Built twice with identical
bytes. No `Cargo.lock`. `uses.json`: 83 entries, `made_for = 0a875da…`.

### In game (2026-11-21, pin `0a875da`)

The game is the launcher's build at the SDK pin carrying this package:
`HORIZON_E2E_INSTANCE=chisel-e2e ports/tools/launcher-game.sh build chisel` →
`native-0a875da-7ed44a5b954e`, exported to `~/.cache/horizon-e2e/0a875da/chisel`; the control is
the same Nightly unmodified (`~/.cache/horizon-e2e/0a875da/control`). The five legs of
`tools/e2e-all.sh` plus the standalone control run:

| leg | log | result |
|---|---|---|
| the chisel (default) | `../_shared/evidence/chisel-e2e/e2e-launcher.log` | `PASS:` + `EXIT:0` |
| counterfactual (stone pickaxe) | `e2e-launcher-counterfactual.log` | `PASS:` + `EXIT:0` |
| selftest (andesite) | `e2e-launcher-selftest.log` | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |
| selftest (blackstone) | `e2e-launcher-selftest-blackstone.log` | `FAIL: vanilla blackstone became minecraft:polished_blackstone, expected minecraft:blackstone` + `EXIT:1` |
| **selftest (bundle, this slice)** | `e2e-launcher-selftest-bundle.log` | `FAIL: the locked chisel wrote chisel:panel/andesite, expected minecraft:polished_andesite` + `EXIT:1` |
| control (same Nightly, no package) | `e2e-launcher-control.log` | `FAIL: setblock chisel:array/andesite … {"error":"unknown block name"}` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py chisel-e2e --strict` → `logs=6 ok=6 missing-exit=0
bad-exit=0` (exit 0).

The new behaviour's `ctl` lines, verbatim from `e2e-launcher.log`:

```
== phase 8: a block put in the chisel locks the conversion to that block ==
  inventory slots: chisel=0 panel=1
  inventory after locking: {"chisel:chisel":1}
  a locked chisel on minecraft:andesite -> chisel:panel/andesite (chisel block items 0 -> 0)
== phase 8b: the lock never leaves its material ==
  the same chisel on minecraft:blackstone -> minecraft:blackstone
== phase 8c: the carried block is not consumed ==
  the same chisel on chisel:array/andesite -> chisel:panel/andesite
== phase 8d: putting another block in front changes the lock ==
  inventory after the second lock: {"chisel:chisel":1}
  a chisel carrying panel then array on minecraft:andesite -> chisel:array/andesite
```

and the selftest leg, which is the proof phase 8a can fail:

```
(selftest: asserting the locked chisel walks to minecraft:polished_andesite)
FAIL: the locked chisel wrote chisel:panel/andesite, expected minecraft:polished_andesite
EXIT:1
```

**The 0.2.2 package would fail every phase-8 assertion, by construction** (not re-run against
it): its chisel has no `minecraft:bundle_contents`, so the block clicked onto it stays a free
stack (phase 8's `inventory after locking` would still list `chisel:panel/andesite`) and the dig
walks to `minecraft:polished_andesite` / `chisel:braid/andesite` instead of writing the carried
block; the blackstone dig would convert instead of leaving the block alone. The `SELFTEST=bundle`
leg is the proof the assertion is alive on the new package (it fails there while every other
phase stays green).

### Behaviour changes caused by the mapping (slice 3)

1. **The custom screen is the game's own bundle UI.** Upstream's `ChiselScreenHandler` exists
   because a 1.21.1 bundle had no inventory UI: you put the block into the chisel through the
   mod's screen. At this pin a bundle's contents are edited by the game's inventory (a stack
   clicked onto a bundle goes in, `lan/menu.rs`'s `bundle_click`; the tooltip lists the contents),
   so the port ships the component and no screen. A player notices: no chisel window; the block
   goes in by picking it up and clicking it onto the chisel in the inventory.
2. **The carried block is never consumed.** Upstream reads `bcc.get(0)` and writes it without
   removing it, so the lock is permanent until the player changes the bundle. Kept as it is
   (phase 8c proves the repeat write).
3. **The front item is the lock.** A bundle's insert puts the new stack at the front and the
   conversion reads the front, so putting a second block in changes the lock (phase 8d).
4. **A carried item that is not a block writes nothing.** Upstream resolves the item id through
   `Registries.BLOCK`, which answers air for a non-block item whose path segment happens to
   match the target's (`foo:andesite`); the port refuses the write instead of erasing the block.
   Not reachable with the mod's own data, recorded as a guard rather than a fixed defect.

### Harness facts this slice measured

1. **A block goes into a bundle by a left click on the bundle slot with the block on the cursor**
   (`bundle_click`'s `(Some(carried), false)` branch): phase 8 picks the block up first.
2. **A right click does *not* take the block back out for the host's own click.** It picks the
   bundle itself up (half a stack) — measured on a **vanilla `minecraft:bundle`** with three stone
   inside, which behaves identically (`/tmp/opencode/vanilla-bundle-probe.sh` run, 2026-11-21). So
   the take-out direction is the pin's menu, not this mod's, and phase 8d proves the lock's
   replacement instead.
3. **The creative inventory screen is the item list**, so phase 8 runs in survival (as phase 6
   does) and returns to creative for the digs.
4. **The chisel's slot and the block's slot are found from `ctl ui`** by item id, not assumed:
   `give` decided slots 0 and 1 here, but a scan is what the assertion uses.
5. **The launcher instance must be at the package's base build.** `native-build --instance e2e`
   refused the new package because that instance was still on `native-0b14f8a-…` ("works on
   another version only"); a fresh instance for the pin (`HORIZON_E2E_INSTANCE=chisel-e2e`) built
   it first try.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` family, 32 variants | **tested** — phases 0, 1/1b/2/3/4, counterfactual, 6 (unchanged from 0.2.2) |
| `blackstone` family, 1 variant | **tested** — phases 0b, 5, counterfactual, 7 (unchanged) |
| the chisel item (`chisel:chisel`) and its shaped recipe | **tested** — phase 6 crafts it and asserts both ingredients are consumed |
| **the chisel's bundle contents (`canMine`'s second branch): a carried block decides the variant** | **tested** — phase 8 inserts a block through the game's inventory and asserts `minecraft:andesite` → `chisel:panel/andesite`; 8b asserts a blackstone block is left alone; 8c asserts the lock persists; 8d asserts the newest block wins; `SELFTEST=bundle` flips 8a |
| **the chisel's custom GUI (`ChiselScreenHandler`, `createMenu`)** | **not ported — mapped to the game's bundle UI** (see *Behaviour changes caused by the mapping*): the capability exists, the 1.21.1 window does not |
| the other **98 material families** (1,376 blocks) | **not ported** — the slice boundary (`FINDINGS.md` §2) |
| the mod sound `chisel:chisel_sound` | **blocked(`native_play_sound` plays registered vanilla events only)** |
| CTM (4,796 `optifine/` files, 4,795 `ctm/` sprites) | **not ported** — the pin has no CTM loader |
| `ru_ru` / `zh_cn` translations | **not ported** — only `en_us` is carried |
| tags `mineable/axe`, `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks` | **not ported** — none of the blocks they list is carried |
| the creative tab | **not asserted in game** — the launcher-built native package writes no `creative-inventory.json` (recorded by the leg) |
| advancements | none upstream, none carried |

### Changelog (0.2.3)

> **0.2.3 — the chisel's bundle contents, and the pin moved to `0a875da`.** Slice 3 adds
> `ChiselItem.canMine`'s second branch: the chisel is now a real bundle
> (`minecraft:bundle_contents` on the item), so a block put into it in the game's own inventory
> makes every block of that material become the carried block — a chisel carrying
> `chisel:panel/andesite` turns andesite into the panel, leaves blackstone alone, keeps the block
> after the write, and takes a newly inserted block as the new lock. The rule is pure
> (`runtime::lock_matches`; segment containment either way, stairs refused, no cross-material
> write) and 4 runtime + 5 glue tests were written before it. Content: 296 files, only the chisel
> item changed. Rebuilt on Horizon `0a875da` / mixins `e59da90`; `fits` prints `made for` at the
> pin and `fits` at `0b14f8a`. In game the fifth leg and three selftests are green
> (`check-e2e-logs.py --strict` 6/6). Same gaps: 98 material families, the 1.21.1 custom screen
> (mapped to the bundle UI), the sound, CTM.

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Slice 4 — the nether_brick family, re-cut at 7ec3f5b (0.2.4)

### Gate (this slice)

- No `## Next slice` section existed in this file (grep at gate: none), so the scoped
  goal is the Gaps/coverage row quoted verbatim: "the other **98 material families**
  (1,376 blocks)" (`not ported` — the slice boundary). Chosen from that row: the
  `nether_brick` family.
- Licence: GPL-2.0-only, rank 1 — `licence-gate.py` exit 0 ("dispatchable");
  `dispatch-gate.py` exit 0: "OURS on main … publish an Update, never an Add"
  (route: Update). `precheck-mod.py` exit 3 is the expected "already ported,
  continue it" verdict for a continuation slice.
- Manifest at gate: version 0.2.3 on retired pin `0a875da…`, delivered
  `chisel.hmod` 118,046 B sha256 `a4169ab7…c44dd5` (matches the main 0.2.3 record) —
  recut verdict: re-cut needed. `repin-port.sh chisel --bump patch --apply` flipped
  the pin to `7ec3f5b46c…` and version to 0.2.4 (verified unused: main's chisel.toml
  lists 0.2.1/0.2.2/0.2.3), and staged the 7ec3f5b SDK.
- Merge state: author repo `AdLf0208/chisel_reborn` exists (registry `source`);
  no open PRs on it; main entry head is 0.2.3.
- Baseline from slice 3: 28 tests (16 runtime + 12 glue). Resume-check: no prior
  in-flight hosted runs or gh-probes for chisel; evidence stops at the 0.2.3 slice.

### The family (upstream cites)

`VanillaChisel.java` registers the vanilla group `nether_bricks`,
`chiseled_nether_bricks`, `cracked_nether_bricks`; `GeneratedRegister.java` adds
`mosaic/nether_brick`, `pillar/nether_brick`, `slant/nether_brick`. `EzReg.java`
special-cases the material name: the base block is `Blocks.NETHER_BRICKS` (plural)
while the styles keep the singular, and generated styles join the plural
`nether_bricks` group. So `NETHER_BRICK_FAMILY` is those six in registration order,
and the content template is `minecraft:nether_bricks`.

### What changed

- `src/runtime.rs`: `NETHER_BRICK_FAMILY` (6) + `FAMILIES` now 3; 4 new runtime
  tests (order, vanilla walk, wrap, singular/plural lock containment). The andesite
  and blackstone tables and tests are untouched apart from the family-count assert.
- `src/lib.rs`: 1 glue test (a nether-brick member converts inside its own family;
  the last style wraps).
- `tools/gen_content.py`: the `nether_brick` family on template
  `minecraft:nether_bricks`. Regeneration: 319 files (+23 new: 3 blockstates,
  3 declarations, 3 loot tables, 3 item definitions, 3 item models, 4 block models,
  4 textures); only lang, creative tab and the pickaxe tag changed among the
  pre-slice files (sha256 diff evidence `slice4` hashes in
  `ports/_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0c (the three variants place/read back, pillar axis
  bindings + default), phase 9 (nether_bricks -> chiseled -> cracked ->
  mosaic -> pillar -> slant -> nether_bricks wrap, family isolation),
  `SELFTEST=netherbrick`, the mosaic loot in the counterfactual leg, and the
  control leg also refuses `chisel:mosaic/nether_brick`. `tools/e2e-all.sh` gains
  the sixth leg.
- `horizon-mod.toml` / `Cargo.toml`: pin `7ec3f5b46c…`, version 0.2.4, descriptions
  now name the third family.

### Ladder (local, this slice)

| step | result |
|---|---|
| red first | `cargo test --offline` exit **101**, `E0425: cannot find value NETHER_BRICK_FAMILY` (`slice4-test-red.log`) |
| tests | **33 passed**, 0 failed (28 baseline + 5 new) (`slice4-test.log`, copied to `sdk-test.log`) |
| clippy | exit 0, 0 warnings (`slice4-clippy.log`) |
| package ×2 | byte-identical (`cmp`), `check` EXIT 0, `fits --build 7ec3f5b…` "made for" EXIT 0 |
| package gate | `verify-sdk-package.py chisel` **1/1** |

Package: `chisel.hmod` — **125,884 B**, SHA-256
`fa74e46bab572c2f324a51fceb368debfc63c63c6efbe86117a9bc679e3d7717`, 327 entries.

### Hosted proof

Hosted via `gh-slice.sh` (ROUTE_DECISION backend=github kind=full — GH core 86%,
Circle remaining 29631/30000) on `test/github-actions-chisel`
@ `73591808c73622d0e1b9d92b51450cc99220adac`, run **49667290070**, conclusion
**success** (ladder + e2e jobs both success; logs mirrored to
`ports/_shared/evidence/github-actions-probes/chisel/run-49667290070/`).
First attempt (run 49664925927, `c8fa0a5`) failed the default leg at phase 9 —
`minecraft:nether_bricks` stayed put because phase 8d's chisel still carried the
andesite lock; fixed with a fresh chisel at phase 9's start and re-prepared.
Exact lines from the green run's default leg:

```
  minecraft:nether_bricks -> minecraft:chiseled_nether_bricks (chisel block items 0 -> 0)
  minecraft:cracked_nether_bricks -> chisel:mosaic/nether_brick
  chisel:pillar/nether_brick -> chisel:slant/nether_brick chisel:slant/nether_brick
  chisel:slant/nether_brick -> minecraft:nether_bricks
PASS: 32 andesite variants, the blackstone pillar and the three nether-brick variants
placed and read back; ... and walked the nether_brick group
(nether_bricks->chiseled_nether_bricks->...->mosaic->pillar->slant->nether_bricks)
without leaving its family; nothing was mined or dropped
EXIT:0
```

Inverted leg (same run): `(selftest: asserting the chisel leaves
chisel:array/andesite in place)` / `FAIL: the chisel left chisel:braid/andesite,
expected chisel:array/andesite` / `EXIT:1`. Ladder: fmt/clippy/unit EXIT:0,
33 passed. Screenshots: none — `tools/e2e.sh` takes no screenshots and the run
exported text-log artifacts only (`ladder-logs-…`, `e2e-logs-…`; no
`e2e-shots` artifact), so no visual claim is made; the assertions above are the
parsed `ctl` evidence. `SELFTEST=netherbrick` is wired in `tools/e2e.sh` /
`e2e-all.sh` for the local all-legs harness; the hosted template's inverted leg
is `SELFTEST=1`.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` family, 32 variants | **tested** — unchanged phases 0, 1/1b/2/3/4, counterfactual, 6, 8 |
| `blackstone` family, 1 variant | **tested** — unchanged phases 0b, 5, counterfactual, 7, 8b |
| **`nether_brick` family, 3 variants** | **tested** — phase 0c (place/read back/axis), phase 9 (vanilla walk, into mosaic, pillar->slant, wrap, isolation), counterfactual (mosaic loot), control refusal; `SELFTEST=netherbrick` flips phase 9 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **97 material families** (1,373 blocks) | **not ported** — the slice boundary |
| sound / CTM / translations / remaining tags / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound…)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.4)

> **0.2.4 — the nether_brick family, re-cut at 7ec3f5b.** Slice 4 adds the mod's
> third material family — `mosaic`, `pillar` and `slant` on the plural
> `minecraft:nether_bricks` template (`EzReg`'s special case) — with its
> three-member vanilla group, so the chisel walks
> nether_bricks -> chiseled -> cracked -> mosaic -> pillar -> slant -> nether_bricks
> and never leaves the family. Content: 319 files (+23). Re-cut from the retired
> pin `0a875da` to Horizon `7ec3f5b` / mixins `e59da909`; version 0.2.4 (0.2.3 was
> the last main record). Same gaps: 97 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Slice 5 — the white_wool family (0.2.5)

### Gate (this slice)

- Scoped goal quoted verbatim from this file's tail `## Next slice`: "the smallest
  remaining by jar count is a wool family (2 styles: `legacy`, `llama`) or
  `lapis_block` (9 styles, no vanilla group)". Chosen: the `white_wool` family (the
  wool material whose name is the vanilla base itself). Jar count verified: 16 wool
  materials × 2 styles; `white_wool` carries `legacy` + `llama`.
- Licence: GPL-2.0-only, rank 1 — `licence-gate.py` exit 0 ("dispatchable");
  `dispatch-gate.py` exit 0: "OURS on main … publish an Update, never an Add".
  `precheck-mod.py` exit 3 is the expected "already ported, continue it" verdict.
  Evidence: `slice5-gate.log` (in `ports/_shared/evidence/chisel/`).
- Manifest at gate: version 0.2.4 **at the current pin** `7ec3f5b46c…` /
  `e59da909…`, delivered `chisel.hmod` 125,884 B sha256 `fa74e46b…7717` — matching
  main's 0.2.4 record. Recut verdict: **none needed** (already at pin; no bump for a
  recut). Merge state: author repo `AdLf0208/chisel_reborn` exists, no open PRs on
  it, main entry head is 0.2.4 (versions 0.2.1/0.2.2/0.2.3/0.2.4), so the product
  bump to **0.2.5** is verified unused. Resume-check: slice 4's hosted run
  49667290070 is the standing green run on the previous bytes; no in-flight work.
- Baseline from slice 4: 33 tests (20 runtime + 13 glue).

### The family (upstream cites)

`EzReg.Reg` (`EzReg.java:63-66`): the base block is
`Registries.BLOCK.get("minecraft:" + <material>)` — `minecraft:white_wool` itself —
copied by `AbstractBlock.Settings.copy(...)`, and the vanilla block joins the
`white_wool` group before the styles. `GeneratedRegister.java:1267-1268` registers
`legacy/white_wool` then `llama/white_wool`. So `WHITE_WOOL_FAMILY` is
`minecraft:white_wool`, `chisel:legacy/white_wool`, `chisel:llama/white_wool`, and
the content template is `minecraft:white_wool`. Neither style name holds `pillar` or
`twist`, so both are plain blocks (no `axis`). The jar's tag files list **no** wool
style in any mineable tag (checked all six tag files: 0 wool values), so this family
is deliberately **not** added to `mineable/pickaxe`.

### What changed

- `src/runtime.rs`: `WHITE_WOOL_FAMILY` (3) + `FAMILIES` now 4; 2 new runtime tests
  (registration order; the vanilla→legacy→llama walk, the wrap, and a coloured wool
  refused). The other three tables are untouched apart from the family-count assert.
- `src/lib.rs`: 1 glue test (a white-wool member converts inside its own family).
  `dig()` needed no change.
- `tools/gen_content.py`: the `white_wool` family on template
  `minecraft:white_wool`, with a per-family `pickaxe` flag (wool excluded, per the
  jar's tags). Regeneration: 333 files (+14 new: 2 blockstates, 2 declarations,
  2 loot tables, 2 item definitions, 2 item models, 2 block models, 2 textures);
  only lang and the creative tab changed among the pre-slice files, and the pickaxe
  tag is byte-identical (sha256 diff evidence `slice5-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0d (the two variants place/read back), phase 10
  (white_wool -> legacy -> llama -> white_wool wrap, black_wool isolation),
  `SELFTEST=whitewool`, the legacy loot in the counterfactual leg, and the control
  leg also refuses `chisel:legacy/white_wool`. `tools/e2e-all.sh` gains the seventh
  leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.5, descriptions name the fourth family.

### Ladder (local, this slice)

| step | result |
|---|---|
| red first | `cargo test --offline` exit **101**, `E0425: cannot find value WHITE_WOOL_FAMILY` (`slice5-test-red.log`) |
| tests | **36 passed**, 0 failed (33 baseline + 3 new) (`slice5-test.log`) |
| clippy | exit 0, 0 warnings (`slice5-clippy.log`); `cargo fmt --check` exit 0 |
| package ×2 | byte-identical (`cmp`), `check` EXIT 0, `fits --build 7ec3f5b…` "made for" EXIT 0 |
| package gate | `verify-sdk-package.py chisel` **1/1** (from campaign root) |

Package: `chisel.hmod` — **130,396 B**, SHA-256
`db0b20db7aeb5587624cb5e96049f1a51d76f1397b96009e9f3eb14f3d335544`, 341 entries,
version-inside 0.2.5 at pin `7ec3f5b…`.

### Hosted proof

Hosted via `gh-slice.sh` (ROUTE_DECISION backend=github kind=full — Circle token
invalid/suspended, GH core 87%, ledger remaining 28315/30000) on
`test/github-actions-chisel` @ `d267dbc2088db1e02a971c6458d9e49bf092217c`, run
**49702262575**, conclusion **success** (push-triggered by the prepare push;
dispatch resolution was delayed by a GitHub API secondary rate limit — 403s at
02:31–02:38 UTC — and the run was resolved sparsely once the API recovered;
logs mirrored to `ports/_shared/evidence/github-actions-probes/chisel/run-49702262575/`
and copied to `ports/_shared/evidence/chisel/e2e-hosted-49702262575.log` /
`e2e-hosted-selftest-49702262575.log`). Ladder: fmt/clippy/unit/package-build/
native-build all `EXIT:0`, 36 passed. Exact lines from the green run's default leg:

```
  minecraft:white_wool -> chisel:legacy/white_wool (chisel block items 0 -> 0)
  chisel:legacy/white_wool -> chisel:llama/white_wool
  chisel:llama/white_wool -> minecraft:white_wool
  minecraft:black_wool -> minecraft:black_wool (another wool colour, another family)
PASS: 32 andesite variants, the blackstone pillar, the three nether-brick variants and the two white-wool variants placed and read back; ... and walked the white_wool group (white_wool->legacy->llama->white_wool) leaving black_wool alone; nothing was mined or dropped
EXIT:0
```

Inverted leg (same run): `(selftest: asserting the chisel leaves
chisel:array/andesite in place)` / `FAIL: the chisel left chisel:braid/andesite,
expected chisel:array/andesite` / `EXIT:1`. Screenshots: none — `tools/e2e.sh`
takes no screenshots and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made. `SELFTEST=whitewool` is wired
in `tools/e2e.sh` / `e2e-all.sh` for the local all-legs harness; the hosted
template's inverted leg is `SELFTEST=1`. `check-e2e-logs.py chisel-e2e --strict`
→ `logs=10 ok=10` (exit 0) on the final bytes.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` family, 32 variants | **tested** — unchanged phases 0, 1/1b/2/3/4, counterfactual, 6, 8 |
| `blackstone` family, 1 variant | **tested** — unchanged phases 0b, 5, counterfactual, 7, 8b |
| `nether_brick` family, 3 variants | **tested** — unchanged phases 0c, 9, counterfactual |
| **`white_wool` family, 2 variants** | **tested** — phase 0d (place/read back), phase 10 (vanilla walk, legacy->llama, wrap, black_wool isolation), counterfactual (legacy loot), control refusal; `SELFTEST=whitewool` flips phase 10 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **96 material families** (1,371 blocks, incl. the 15 coloured wools) | **not ported** — the slice boundary |
| `mineable/pickaxe` for wool | **not ported (upstream has none)** — the jar lists no wool style in any mineable tag; the family joins no tag |
| sound / CTM / translations / remaining tags / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound…)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.5)

> **0.2.5 — the white_wool family.** Slice 5 adds the mod's smallest remaining
> complete material family — `legacy` and `llama` on the `minecraft:white_wool`
> template, with the vanilla `white_wool` in its group — so the chisel walks
> white_wool -> legacy -> llama -> white_wool and never crosses into a coloured
> wool. Content: 333 files (+14); the wool styles join no mineable tag (the jar
> lists none). Version 0.2.5 (0.2.4 was the last main record); pin unchanged at
> `7ec3f5b`. Same gaps: 96 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 6 — the black_wool family (0.2.6)

### Gate (this slice)

- Scoped goal quoted from slice 5's tail `## Next slice` (verbatim): "The next
  smallest is another wool colour (2 styles: `legacy`, `llama`, e.g. `black_wool`,
  whose isolation phase 10 already asserts as a non-member) or `lapis_block`
  (9 styles, no vanilla group)." Jar census re-derived at gate from the jar's
  blockstate files (1,293 files, 65 material segments): smallest remaining count
  is 2, shared by the 15 coloured wools; alphabetical first is `black_wool`, the
  family the notes row names. Next after it is `lapis_block` at 9. No guessing.
- Licence: GPL-2.0-only, rank 1 — `licence-gate.py` exit 0; `dispatch-gate.py`
  exit 0 ("OURS on main … publish an Update, never an Add").
- Manifest at gate: 0.2.5 at pin `7ec3f5b46c…`, delivered `chisel.hmod`
  130,396 B sha256 `db0b20db…335544` (slice 5's bytes). Merge state:
  registry PR 2470 "Update chisel 0.2.5" is **OPEN** (not merged); main entry
  head is 0.2.4, so the bump to **0.2.6** is verified unused. No recut (already
  at pin). Baseline: 36 tests (22 runtime + 14 glue). Evidence:
  `slice6-gate` cites in this section; hashes `slice6-pre/post-hashes.txt`.

### The family (upstream cites)

`EzReg.java:55-57`: base block `Registries.BLOCK.get("minecraft:black_wool")`,
vanilla block joins the `black_wool` group first. `GeneratedRegister.java:102-103`:
`legacy/black_wool` then `llama/black_wool`. Template `minecraft:black_wool`;
neither style is a pillar, so both are plain blocks. The jar lists no black-wool
style in any of its six block tag files (checked: 0 hits), so the family joins no
mineable tag, exactly as white_wool.

### What changed

- `src/runtime.rs`: `BLACK_WOOL_FAMILY` (3) + `FAMILIES` now 5; 2 new tests
  (order; walk/wrap/cross-colour refusal). Slice 5's white-wool test now uses
  `blue_wool` for its other-colour refusal (black wool is carried now).
- `src/lib.rs`: 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: `black_wool` family, `pickaxe=False`. Content
  333→347 files (+14); only lang + creative tab changed among pre-slice files.
- `tools/e2e.sh`: phase 0e, phase 11 (black_wool -> legacy -> llama -> black_wool,
  white_wool still converting), `SELFTEST=blackwool`, black legacy loot in the
  counterfactual, control refuses `chisel:legacy/black_wool`; phase 10's isolation
  colour changed black_wool → blue_wool (black is carried now).
  `tools/e2e-all.sh` gains the eighth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.6, five families named.

### Ladder (local, this slice)

| step | result |
|---|---|
| red first | `cargo test --offline` exit **101**, `E0425: cannot find value BLACK_WOOL_FAMILY` (`slice6-test-red.log`) |
| tests | **39 passed**, 0 failed (36 baseline + 3 new) |
| clippy / fmt | exit 0 / exit 0, 0 warnings |
| package ×2 | byte-identical (`cmp`), `check` EXIT 0, `fits` "made for" EXIT 0 |
| package gate | `verify-sdk-package.py chisel` **1/1** |

Package: `chisel.hmod` — **134,554 B**, SHA-256
`823958997011b30c67e2712cd5e6fd3b155f582aaaa069de83e238bd25cc166b`, version-inside
0.2.6 at pin `7ec3f5b…`, deployed at the port root.

### Hosted proof

Hosted via `gh-slice.sh` (ROUTE_DECISION backend=github kind=full — Circle token
invalid/suspended, GH core 96%) on `test/github-actions-chisel` @
`0aa4e71a5a0f82d0deeb8703bbaf5980e6ad169c`, run **49706313117**, conclusion
**success** (blocked in-turn via watch-bg/await to the last EXIT; logs mirrored
to `ports/_shared/evidence/github-actions-probes/chisel/run-49706313117/` and
copied to `e2e-hosted-49706313117.log` (+selftest) in `chisel-e2e/`). Ladder
fmt/clippy/unit/package-build/native-build all `EXIT:0`, 39 passed. Exact lines:

```
  minecraft:black_wool -> chisel:legacy/black_wool (chisel block items 0 -> 0)
  chisel:legacy/black_wool -> chisel:llama/black_wool
  chisel:llama/black_wool -> minecraft:black_wool
PASS: ... walked the black_wool group (black_wool->legacy->llama->black_wool) with white_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg: `FAIL: the chisel left chisel:braid/andesite, expected
chisel:array/andesite` / `EXIT:1`. No screenshots (harness takes none; text-log
artifacts only, no `e2e-shots` artifact — no visual claim). `SELFTEST=blackwool`
is wired for the local all-legs harness; the hosted inverted leg is `SELFTEST=1`.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2) | **tested** — unchanged phases (phase 10 isolation colour now blue_wool) |
| **`black_wool` family, 2 variants** | **tested** — phase 0e (place/read back), phase 11 (walk, wrap, white_wool cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=blackwool` flips phase 11 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **95 material families** (1,369 blocks in this file's accounting; the 14 remaining coloured wools are the smallest at 2 styles each) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — checked again for black_wool: 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.6)

> **0.2.6 — the black_wool family.** Slice 6 adds the next smallest family by jar
> census — `legacy` and `llama` on the `minecraft:black_wool` template — so the
> chisel walks black_wool -> legacy -> llama -> black_wool without crossing into
> white wool, and blue wool (still uncarried) is left alone. Content: 347 files
> (+14); no mineable tag (the jar lists none). Version 0.2.6 (main head 0.2.4,
> registry PR for 0.2.5 still open); pin unchanged at `7ec3f5b`. Same gaps: 95
> material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 7 — the blue_wool family (0.2.7)

### Gate (this slice)

- Scoped goal quoted from slice 6's tail `## Next slice` (verbatim): "Family: the next smallest
  remaining by the same census — `blue_wool` (2 styles: `legacy`, `llama`; alphabetical next
  among the 14 remaining coloured wools). Tier fit: `data` carry + the existing logic walk,
  exactly this slice's shape." Jar census re-derived at gate: the 14 remaining coloured wools
  share the smallest count (2 styles each); alphabetical first among them is `blue_wool`
  (`brown_wool` next).
- Licence: GPL-2.0-only, rank 1 — `licence-gate.py` exit 0 ("dispatchable");
  `dispatch-gate.py` exit 0 ("OURS on main … publish an Update, never an Add").
  `precheck-mod.py` exit 3 is the expected "already ported, continue it" verdict.
  Evidence: `../_shared/evidence/chisel/slice7-gate.log`.
- Manifest at gate: version 0.2.6 **at the current pin** `7ec3f5b46c…` / `e59da909…`,
  delivered `chisel.hmod` 134,554 B sha256 `82395899…cc166b` — matching main's 0.2.6
  record. Recut verdict: **none needed** (already at pin; a recut bump is not made).
  Merge state: author repo `AdLf0208/chisel_reborn` exists (registry `source`), no open
  PRs, main entry head is 0.2.6 (versions 0.2.6/0.2.5/0.2.1/0.2.2/0.2.4/0.2.3; PR 2470
  merged), so the product bump to **0.2.7** is verified unused.
- Resume-check: slice 6's hosted run 49706313117 is the standing green run on the previous
  bytes; no in-flight work on this port. Baseline: 39 tests (24 runtime + 15 glue).

### The family (upstream cites)

`EzReg.java`: the base block is `Registries.BLOCK.get("minecraft:blue_wool")` and the
vanilla block joins the `blue_wool` group before the styles. `GeneratedRegister.java:137-138`
registers `legacy/blue_wool` then `llama/blue_wool`. Template `minecraft:blue_wool`;
neither style is a pillar, so both are plain blocks. The jar's six block tag files list no
wool style (checked: 0 hits), so the family joins no mineable tag.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag
`1.21.1-2.0.1`, commit `b399d0f218acae743321d64604fb378c6c7b791c`; files read
`GeneratedRegister.java` (the blue_wool registration) and `EzReg.java` (base-block choice
and group membership). The clone was deleted after the findings were recorded.

### What changed

- `src/runtime.rs`: `BLUE_WOOL_FAMILY` (3) + `FAMILIES` now 6; 2 new tests (order;
  walk/wrap/cross-colour). The white-wool test's other-colour case moved from `blue_wool`
  to `red_wool` (blue is carried now) and the family-count assert says 6.
- `src/lib.rs`: 1 glue test; the header names the sixth family. `dig()` unchanged.
- `tools/gen_content.py`: the `blue_wool` family on template `minecraft:blue_wool`,
  `pickaxe=False`. Content 347→361 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures); among the
  pre-slice files only lang and the creative tab changed — the pickaxe tag is
  byte-identical (diff against the 0.2.6 package's assets/data).
- `tools/e2e.sh`: phase 0f (both variants place/read back), phase 12 (blue_wool ->
  legacy -> llama -> blue_wool wrap, black_wool still converting), `SELFTEST=bluewool`,
  phase 10's isolation colour blue→red (blue is carried now), the control leg refuses
  `chisel:legacy/blue_wool`, the blue legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the ninth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.7, six families in the descriptions.
- `README.md`: six families, the current pin, 361 content files.

### Red first (hosted)

`cargo test` on the branch with only the new tests: hosted run **49806279170**
(ROUTE_DECISION backend=github kind=full — the Circle probe `/me` failed that minute)
concluded **failure**; `unit.log`:

```
error[E0425]: cannot find value `BLUE_WOOL_FAMILY` in this scope
EXIT:101
```

The untouched e2e leg of the same run stayed green (`EXIT:0`, inverted `EXIT:1`), so the
red is the new tests and nothing else.

### The ladder (hosted, this slice)

The green run first routed to Circle (spend-Circle-first: `ROUTE_DECISION backend=circle
kind=full`, ledger 27728/30000). Circle accepted the dispatch (pipeline
`71efd509-3f94-44ac-a450-8b4ac2847dbe` number 7, run `640e4bf9-…`) but **both jobs failed
in 2 s at checkout** (`Warning: checkout key has zero length` → the clone's key load
failed) — a Circle project-configuration failure, not a port failure. Recorded, then the
same prepared branch was re-dispatched on GitHub: `ROUTE_DECISION backend=github kind=full
override=--backend (route said circle)`.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.7` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 42 passed; 0 failed` / `EXIT:0` |
| package build | `Built ./target/horizon-mod/chisel.hmod` / `EXIT:0` |
| native build | `native-7ec3f5b-94ccb40e2e77 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (control inside the same leg) |
| e2e inverted SELFTEST | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |

### Hosted proof

`test/github-actions-chisel` @ `e95b78c26d8d31733839cd72f40d0178e131ccbf`, run
**49810828254**, conclusion **success** (blocked in-turn via watch-bg/await to the last
EXIT; logs mirrored to
`../_shared/evidence/github-actions-probes/chisel/run-49810828254/` and copied to
`chisel-e2e/e2e-hosted-49810828254.log` (+`-selftest`)). Exact lines from the default leg:

```
== phase 0f: the blue_wool family's variants place and read back ==
== phase 12: the blue_wool group and family isolation ==
  minecraft:blue_wool -> chisel:legacy/blue_wool (chisel block items 0 -> 0)
  chisel:legacy/blue_wool -> chisel:llama/blue_wool
  chisel:llama/blue_wool -> minecraft:blue_wool
  minecraft:black_wool -> chisel:legacy/black_wool (the other wool family still converts)
PASS: ... the two blue-wool variants placed and read back; ... walked the blue_wool group (blue_wool->legacy->llama->blue_wool) with black_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg: `FAIL: the chisel left chisel:braid/andesite, expected
chisel:array/andesite` / `EXIT:1`. No screenshots: `tools/e2e.sh` takes none and the run
exported text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`SELFTEST=bluewool` is wired for the all-legs harness; the hosted inverted leg is
`SELFTEST=1`. `check-e2e-logs.py chisel-e2e --strict` → `logs=14 ok=14` (exit 0).

### Package (0.2.7)

`chisel.hmod` — **138,981 B**, SHA-256
`429f464010f9efdaf567ac7ba2dabc7c0c45ac3f8c1475baec92b869c74ee7d5`, **369 entries**,
version-inside 0.2.7 at pin `7ec3f5b…`, deployed at the port root. Built twice
byte-identical (`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints
`made for`, `verify-sdk-package.py chisel` 1/1.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2) | **tested** — unchanged phases (phase 10's isolation colour now red_wool) |
| **`blue_wool` family, 2 variants** | **tested** — phase 0f (place/read back), phase 12 (walk, wrap, black_wool cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=bluewool` flips phase 12 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **93 material families** (13 coloured wools at 2 styles each are the smallest left) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.7)

> **0.2.7 — the blue_wool family.** Slice 7 adds the next smallest family by jar census
> — `legacy` and `llama` on the `minecraft:blue_wool` template — so the chisel walks
> blue_wool -> legacy -> llama -> blue_wool without crossing into another colour (black
> wool still converts in its own family, red wool is left alone). Content: 361 files
> (+14); no mineable tag (the jar lists none). Version 0.2.7 (main head 0.2.6); pin
> unchanged at `7ec3f5b`. Same gaps: 93 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 8 — the brown_wool family (0.2.8)

### Gate (this slice)

- Scoped goal: slice 7's `## Next slice`, quoted verbatim at the top of
  `ports/_shared/evidence/chisel/slice8-gate.log` (`brown_wool`, 2 styles).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.7 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 138,981 B sha
  `429f4640…ee7d5` = main's 0.2.7 record -> **no recut** (already at pin).
- Merge state: main head 0.2.7 (PR #2579 merged 2026-12-16T13:58:50Z); no open PRs; author repo
  `AdLf0208/chisel_reborn` PUBLIC -> bump **0.2.8 verified unused**.
- Resume-check: standing green run 49810828254 on the 0.2.7 bytes; no in-flight work. Baseline
  42 tests.
- Log: `ports/_shared/evidence/chisel/slice8-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:203-204`: `Reg("brown_wool", "legacy/brown_wool")` then
`Reg("brown_wool", "llama/brown_wool")`. `EzReg.java:54-56` adds `minecraft:brown_wool`
(`Registries.BLOCK.get`) to the group before the style and `:79` adds the style, so the group is
`[minecraft:brown_wool, chisel:legacy/brown_wool, chisel:llama/brown_wool]` — the same shape as
every other wool. No other `brown_wool` cite in the Java tree. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`); the clone was deleted after recording. The jar
carries every input (blockstates, item definitions, item/block models, loot tables, textures,
lang) with no OptiFine CTM dependency for the base files.

### What changed

- `src/runtime.rs`: `BROWN_WOOL_FAMILY` (3) + `FAMILIES` now 7; 2 new tests (registration
  order; walk/wrap/cross-colour).
- `src/lib.rs`: 1 glue test; the header names the seventh family. `dig()` unchanged.
- `tools/gen_content.py`: the `brown_wool` family on template `minecraft:brown_wool`,
  `pickaxe=False`. Content 361→375 files (+14); among the pre-slice files only lang and the
  creative tab changed (`d198ca1b…` pickaxe tag byte-identical).
- `tools/e2e.sh`: phase 0g (both variants place/read back), phase 13 (brown_wool -> legacy ->
  llama -> brown_wool wrap, blue_wool still converting), `SELFTEST=brownwool`, the control leg
  refuses `chisel:legacy/brown_wool`, the brown legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the tenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.8, seven families in the descriptions.
- `README.md`: seven families, 375 content files.

### Red first (hosted)

`cargo test` on the branch with only the new tests: Circle hosted run
**ad2463d5-0f6c-4e21-b3cb-092116126e8b** (pipeline #9; `ROUTE_DECISION backend=circle kind=full`,
spend-Circle-first remaining 25614/30000) concluded **failed**; the ladder job's `cargo test`
exited 101 and `unit.log` reads:

```
error[E0425]: cannot find value `BROWN_WOOL_FAMILY` in this scope
EXIT:101
```

The untouched e2e job of the same run stayed green (`EXIT:0`, inverted `EXIT:1`), so the red is
the new tests and nothing else. Logs mirrored under
`ports/_shared/evidence/github-actions-probes/chisel/run-ad2463d5-…/`.

### The ladder (hosted, this slice)

Green run **cf60cb5f-f886-4067-89be-567d8204323a** (Circle pipeline #10;
`ROUTE_DECISION backend=circle kind=full`, spend-Circle-first remaining 23890 > 25% of 30000,
GH core 92%), conclusion **success**; ladder job 9 success in 124 s, e2e job 8 success in 605 s.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.8` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 45 passed; 0 failed` / `EXIT:0` (baseline 42 + 2 runtime + 1 glue) |
| package build | `no root chisel.hmod; building it in-workflow (harness precondition)` / `EXIT:0` |
| native build | `native-7ec3f5b-83b9885d4b6c built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-hosted-cf60cb5f.log`):

```
== phase 0g: the brown_wool family's variants place and read back ==
== phase 13: the brown_wool group and family isolation ==
  minecraft:brown_wool -> chisel:legacy/brown_wool (chisel block items 0 -> 0)
  chisel:legacy/brown_wool -> chisel:llama/brown_wool
  chisel:llama/brown_wool -> minecraft:brown_wool
  minecraft:blue_wool -> chisel:legacy/blue_wool (the other wool family still converts)
PASS: ... walked the brown_wool group (brown_wool->legacy->llama->brown_wool) with blue_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-cf60cb5f.log`): `FAIL: the chisel left chisel:braid/andesite,
expected chisel:array/andesite` / `EXIT:1`. No screenshots: `tools/e2e.sh` takes none and the run
exported text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`SELFTEST=brownwool` is wired for the all-legs harness; the hosted inverted leg is `SELFTEST=1`.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=16 ok=16` (exit 0).

### Package (0.2.8)

`chisel.hmod` — **143,311 B**, SHA-256
`68ceed1e7899ad395363f5db02e98fdd403985296d631ffdd4a99e959655ef0f`, **383 entries**,
version-inside 0.2.8 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2) | **tested** — unchanged phases |
| **`brown_wool` family, 2 variants** | **tested** — phase 0g (place/read back), phase 13 (walk, wrap, blue cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=brownwool` flips phase 13 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **92 material families** (12 coloured wools at 2 styles each are the smallest left) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.8)

> **0.2.8 — the brown_wool family.** Slice 8 adds the next smallest family by jar census
> — `legacy` and `llama` on the `minecraft:brown_wool` template — so the chisel walks
> brown_wool -> legacy -> llama -> brown_wool without crossing into another colour (blue
> wool still converts in its own family). Content: 375 files (+14); no mineable tag (the
> jar lists none). Version 0.2.8 (main head 0.2.7); pin unchanged at `7ec3f5b`. Same gaps:
> 92 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 9 — the cyan_wool family (0.2.9)

### Gate (this slice)

- Scoped goal: slice 8's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice9-gate.log` (`cyan_wool`, 2 styles: `legacy`, `llama`).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.8 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 143,311 B sha
  `68ceed1e…55ef0f` -> **no recut** (already at pin).
- Merge state: main head 0.2.7; registry PR **#2612** (`Update chisel 0.2.8`) is **OPEN** (not
  merged); no other open PRs; author repo `AdLf0208/chisel_reborn` PUBLIC -> bump **0.2.9
  verified unused**.
- Resume-check: standing hosted green run `cf60cb5f-f886-4067-89be-567d8204323a` on the 0.2.8
  bytes; no in-flight work. Baseline 45 tests.
- Log: `../_shared/evidence/chisel/slice9-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:316-317`: `Reg("cyan_wool", "legacy/cyan_wool")` then
`Reg("cyan_wool", "llama/cyan_wool")`. `EzReg.java:56-57` adds `minecraft:cyan_wool`
(`Registries.BLOCK.get`) to the group before the style and `:79` adds the style, so the group is
`[minecraft:cyan_wool, chisel:legacy/cyan_wool, chisel:llama/cyan_wool]` - the same shape as every
other wool. Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`); the clone was
deleted after recording. The jar carries every input (blockstates, items, item/block models, loot
tables, textures, lang), and lists **no** cyan-wool style in any of its six block tag files (0
hits), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `CYAN_WOOL_FAMILY` (3) + `FAMILIES` now 8; 2 new tests (registration order;
  walk/wrap with a brown cross-check and a green_wool refusal).
- `src/lib.rs`: 1 glue test; the header names the eighth family. `dig()` unchanged.
- `tools/gen_content.py`: the `cyan_wool` family on template `minecraft:cyan_wool`,
  `pickaxe=False`. Content 375 -> 389 files (+14); among the pre-slice files only lang and the
  creative tab changed (the pickaxe tag is byte-identical - `slice9-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0h (both variants place/read back), phase 14 (the cyan walk, the wrap,
  brown_wool still converting), `SELFTEST=cyanwool`, the control leg refuses
  `chisel:legacy/cyan_wool`, the cyan legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the eleventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.9, eight families in the descriptions.
- `README.md`: eight families, 389 content files.

### Red first (hosted)

`ROUTE_DECISION backend=circle kind=full` (spend-Circle-first remaining 19775 > 25% of 30000, GH
core 94%); Circle run **7e7e5cf7-fb32-47cc-9dc6-c72ebbc42cce** (pipeline #11) concluded
**failed**; the ladder's `cargo test` exited 101 and `unit.log` reads:

```
error[E0425]: cannot find value `CYAN_WOOL_FAMILY` in this scope
EXIT:101
```

The untouched e2e job of the same run stayed green (`EXIT:0`, inverted `EXIT:1`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice9-test-red.log`; the run's
logs are mirrored under `../_shared/evidence/github-actions-probes/chisel/run-7e7e5cf7-…/`.

### The ladder (hosted, this slice)

Green run **2dc9d309-841d-4dc4-85cd-c0ec9b6b7d55** (Circle pipeline #12;
`ROUTE_DECISION backend=circle kind=full`, spend-Circle-first remaining 17885 > 25% of 30000,
GH core 88%), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.9` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 48 passed; 0 failed` / `EXIT:0` (baseline 45 + 2 runtime + 1 glue) |
| package build | `no root chisel.hmod; building it in-workflow (harness precondition)` / `EXIT:0` |
| native build | `native-7ec3f5b-81808042d29c built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-2dc9d309.log`):

```
== phase 0h: the cyan_wool family's variants place and read back ==
== phase 14: the cyan_wool group and family isolation ==
  minecraft:cyan_wool -> chisel:legacy/cyan_wool (chisel block items 0 -> 0)
  chisel:legacy/cyan_wool -> chisel:llama/cyan_wool
  chisel:llama/cyan_wool -> minecraft:cyan_wool
  minecraft:brown_wool -> chisel:legacy/brown_wool (the other wool family still converts)
PASS: ... walked the cyan_wool group (cyan_wool->legacy->llama->cyan_wool) with brown_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-2dc9d309.log`): `FAIL: the chisel left chisel:braid/andesite,
expected chisel:array/andesite` / `EXIT:1`. No screenshots: `tools/e2e.sh` takes none and the run
exported text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`SELFTEST=cyanwool` is wired for the all-legs harness; the hosted inverted leg is `SELFTEST=1`.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=18 ok=18` (exit 0).

### Package (0.2.9)

`chisel.hmod` — **147,411 B**, SHA-256
`113318f736027a497507830c6019de90da6a0726e3b07907e1c5f559c5079267`, **397 entries**,
version-inside 0.2.9 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2) | **tested** — unchanged phases |
| **`cyan_wool` family, 2 variants** | **tested** — phase 0h (place/read back), phase 14 (walk, wrap, brown cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=cyanwool` flips phase 14 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **92 material families** (11 coloured wools at 2 styles each are the smallest left) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.9)

> **0.2.9 — the cyan_wool family.** Slice 9 adds the next smallest family by jar census
> — `legacy` and `llama` on the `minecraft:cyan_wool` template — so the chisel walks
> cyan_wool -> legacy -> llama -> cyan_wool without crossing into another colour (brown
> wool still converts in its own family, green wool is left alone). Content: 389 files
> (+14); no mineable tag (the jar lists none). Version 0.2.9 (main head 0.2.7, the 0.2.8
> PR #2612 still open); pin unchanged at `7ec3f5b`. Same gaps: 92 material families, the
> sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 10 — the green_wool family (0.2.10)

### Gate (this slice)

- Scoped goal: slice 9's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice10-gate.log` (`green_wool`, 2 styles: `legacy`, `llama`).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.9 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 147,411 B sha
  `113318f7…c5079267` (matches the 0.2.9 record on PR #2612's branch) -> **no recut** (already at
  pin).
- Merge state: main head **0.2.7**; registry PR **#2612** (`Update chisel 0.2.9`, branch
  `submit/chisel-0.2.8`) is **OPEN** (not merged; it carries the 0.2.8 and 0.2.9 records); no other
  open PRs; author repo `AdLf0208/chisel_reborn` PUBLIC -> bump **0.2.10 verified unused**.
- Resume-check: standing hosted green run `2dc9d309-841d-4dc4-85cd-c0ec9b6b7d55` (Circle pipeline
  #12) on the 0.2.9 bytes; no in-flight work. Baseline 48 tests.
- Log: `../_shared/evidence/chisel/slice10-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:632-633`: `Reg("green_wool", "legacy/green_wool")` then
`Reg("green_wool", "llama/green_wool")`. `EzReg.java:54-57` splits the style id, uses the material
segment as the group key and `Registries.BLOCK.get("minecraft:"+material)` as the base block, so
`minecraft:green_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:green_wool, chisel:legacy/green_wool, chisel:llama/green_wool]` - the same shape as
every other wool. Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`); the
clone was deleted after recording. The jar carries every input (blockstates, items, item/block
models, loot tables, textures, lang), and lists **no** green-wool style in any of its block tag
files (0 hits), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `GREEN_WOOL_FAMILY` (3) + `FAMILIES` now 9; 2 new tests (registration order;
  walk/wrap with a cyan cross-check). The cyan test's uncarried colour moved from `green_wool` to
  `lime_wool` (green is carried now) and the family-count assert says 9.
- `src/lib.rs`: 1 glue test; the header names the ninth family. `dig()` unchanged.
- `tools/gen_content.py`: the `green_wool` family on template `minecraft:green_wool`,
  `pickaxe=False`. Content 389 -> 403 files (+14: 2 blockstates, 2 declarations, 2 loot tables,
  2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice files only
  lang and the creative tab changed (the pickaxe tag is byte-identical - `slice10-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0i (both variants place/read back), phase 15 (the green walk, the wrap,
  cyan_wool still converting), `SELFTEST=greenwool`, the control leg refuses
  `chisel:legacy/green_wool`, the green legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the twelfth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.10, nine families in the descriptions.
- `README.md`: nine families, 403 content files. `CONTENT.md`: new carried-content inventory.

### Red first (hosted)

Circle pipeline **#13** (run `4e780d99-7523-420d-a690-d8c42cfe55a3`;
`ROUTE_DECISION backend=circle kind=full`, spend-Circle-first remaining 10333 > 25% of 30000, GH
core 95%) concluded **failed**; the ladder's `cargo test` exited 101 and `unit.log` reads:

```
error[E0425]: cannot find value `GREEN_WOOL_FAMILY` in this scope
EXIT:101
```

The untouched e2e job of the same run stayed green (`EXIT:0`, inverted `EXIT:1`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice10-test-red.log`; the run's
logs are mirrored under `../_shared/evidence/github-actions-probes/chisel/run-4e780d99-…/`.

### The ladder (hosted, this slice)

Green run **49854063758** (GitHub Actions; `ROUTE_DECISION backend=github kind=full` - Circle below
25 % reserve, ledger 4810/30000, GH core 88 %), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.10` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 51 passed; 0 failed` / `EXIT:0` (baseline 48 + 2 runtime + 1 glue) |
| package build | `no root chisel.hmod; building it in-workflow (harness precondition)` / `EXIT:0` |
| native build | `native-7ec3f5b-3016dbee9bf6 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=greenwool | `FAIL: vanilla green_wool became chisel:legacy/green_wool, expected minecraft:green_wool` + `EXIT:1` |

The inverted leg's env was adapted on the branch from the template's `SELFTEST=1` to
`SELFTEST=greenwool` (the one-line workflow edit, committed on `test/github-actions-chisel`), so the
inverted proof names **this** slice's assertion.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49854063758.log`):

```
== phase 0i: the green_wool family's variants place and read back ==
== phase 15: the green_wool group and family isolation ==
  minecraft:green_wool -> chisel:legacy/green_wool (chisel block items 0 -> 0)
  chisel:legacy/green_wool -> chisel:llama/green_wool
  chisel:llama/green_wool -> minecraft:green_wool
  minecraft:cyan_wool -> chisel:legacy/cyan_wool (the other wool family still converts)
PASS: ... the two cyan-wool variants and the two green-wool variants placed and read back; ... and walked the green_wool group (green_wool->legacy->llama->green_wool) with cyan_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49854063758.log`):

```
(selftest: asserting the chisel leaves minecraft:green_wool in place)
FAIL: vanilla green_wool became chisel:legacy/green_wool, expected minecraft:green_wool
EXIT:1
```

**The 0.2.9 package would fail every phase-15 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/green_wool` / `chisel:llama/green_wool`, so phase 0i's `setblock`
is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 15 cannot convert. The `SELFTEST=greenwool` leg is the
proof the assertion is alive on the new package (it fails there while every other phase stays
green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made. `check-e2e-logs.py chisel-e2e --strict` ->
`logs=20 ok=20` (exit 0).

### Package (0.2.10)

`chisel.hmod` — **151,441 B**, SHA-256
`c11d29a9f889ea049308be9a4ac41942a982a750fbebfc6c72d0cff665544c1e`, **411 entries**,
version-inside 0.2.10 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (51 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2) | **tested** — unchanged phases |
| **`green_wool` family, 2 variants** | **tested** — phase 0i (place/read back), phase 15 (walk, wrap, cyan cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=greenwool` flips phase 15 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **91 material families** (10 coloured wools at 2 styles each are the smallest left) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.10)

> **0.2.10 — the green_wool family.** Slice 10 adds the next smallest family by jar census
> — `legacy` and `llama` on the `minecraft:green_wool` template — so the chisel walks
> green_wool -> legacy -> llama -> green_wool without crossing into another colour (cyan
> wool still converts in its own family). Content: 403 files (+14); no mineable tag (the
> jar lists none). Version 0.2.10 (main head 0.2.7, the 0.2.9 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 91 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

- Family: `gray_wool` (2 styles: `legacy`, `llama`; the remaining 10 coloured wools all have
  2 styles each, and `gray_wool` is the alphabetical first among them: gray, light_blue,
  light_gray, lime, magenta, orange, pink, purple, red, yellow). Tier fit: `data` carry + the
  existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 11 — the gray_wool family (0.2.11)

### Gate (this slice)

- Scoped goal: slice 10's `## Next slice`, quoted verbatim in the report: `gray_wool`
  (2 styles: `legacy`, `llama`; the alphabetical first of the 10 remaining coloured wools).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.10 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 151,441 B sha
  `c11d29a9…665544c1e` (matches the 0.2.10 record on PR #2612's branch) -> **no recut** (already at
  pin).
- Merge state: main head **0.2.7**; registry PR **#2612** (`Update chisel 0.2.10`, branch
  `submit/chisel-0.2.8`) is **OPEN** (not merged; it carries the 0.2.8, 0.2.9 and 0.2.10 records);
  no other open PRs; author repo `AdLf0208/chisel_reborn` PUBLIC -> bump **0.2.11 verified
  unused**.
- Resume-check: standing hosted green run `49854063758` on the 0.2.10 bytes; no in-flight work.
  Baseline 51 tests (29 runtime + 22 glue).
- Log: `../_shared/evidence/chisel/slice11-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:598-599`: `Reg("gray_wool", "legacy/gray_wool")` then
`Reg("gray_wool", "llama/gray_wool")`. `EzReg.java:54-57` splits the style id, uses the material
segment as the group key and `Registries.BLOCK.get("minecraft:"+material)` as the base block, so
`minecraft:gray_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:gray_wool, chisel:legacy/gray_wool, chisel:llama/gray_wool]` - the same shape as
every other wool. Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`); the
clone was deleted after recording. The jar carries every input (blockstates, items, item/block
models, loot tables, textures, lang), and lists **no** gray-wool style in any of its block tag
files (0 hits), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `GRAY_WOOL_FAMILY` (3) + `FAMILIES` now 10; 2 new tests (registration order;
  walk/wrap with a green cross-check and a lime refusal). The module header names the tenth family
  and the family-count assert says 10.
- `src/lib.rs`: 1 glue test; the header names the tenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `gray_wool` family on template `minecraft:gray_wool`,
  `pickaxe=False`. Content 403 -> 417 files (+14: 2 blockstates, 2 declarations, 2 loot tables,
  2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice files only
  lang and the creative tab changed (the pickaxe tag is byte-identical -
  `slice11-pre/post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0j (both variants place/read back), phase 16 (the gray walk, the wrap,
  green_wool still converting), `SELFTEST=graywool`, the control leg refuses
  `chisel:legacy/gray_wool`, the gray legacy loot in the counterfactual, PASS lines. The
  creative-tab assertion list also gained the two green ids slice 10 had left out of it (a
  harness gap, not a product change). `tools/e2e-all.sh` gains the thirteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.11, ten families in the descriptions.
- `README.md`: ten families, 417 content files. `CONTENT.md`: new carried-content inventory.

### Red first (hosted)

Run **49862045909** (`test/github-actions-chisel` @ `d589c80`; GitHub Actions,
`ROUTE_DECISION backend=github kind=ladder` - the push-triggered workflow was reused) concluded
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `GRAY_WOOL_FAMILY` in this scope
EXIT:101
```

`fmt.log` is `EXIT:0`, and the same run's e2e job stayed green (`EXIT:0`, inverted `EXIT:1`) -
the red is the new tests and nothing else (the const is referenced only under `#[cfg(test)]`).
Log: `../_shared/evidence/chisel/slice11-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-49862045909/`.

### The ladder (hosted, this slice)

First full dispatch routed Circle: `ROUTE_DECISION backend=circle kind=full`, spend-Circle-first
remaining 372768 > 25% of 400000, GH core 88% -> Circle pipeline **#14** (workflow
`a8793a2f-38ae-4fdc-9bd3-3b0b66c27e48`): the **ladder was green** (fmt/clippy `EXIT:0`, `54
passed; 0 failed`), and the **e2e job failed in environment setup** with
`/bin/bash: line 20: E2E_HOME: unbound variable` (a template env defect, not the port). Recorded,
then re-dispatched `--backend github` on the same branch.

Green run **49867498806** (`test/github-actions-chisel` @ `d31ba57`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full override=--backend`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 54 passed; 0 failed` / `EXIT:0` (baseline 51 + 2 runtime + 1 glue) |
| package build | `Built ./target/horizon-mod/chisel.hmod` / `EXIT:0` |
| native build | `native-7ec3f5b-27dce60f8479 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=graywool | `FAIL: vanilla gray_wool became chisel:legacy/gray_wool, expected minecraft:gray_wool` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49867498806.log`):

```
== phase 0j: the gray_wool family's variants place and read back ==
== phase 16: the gray_wool group and family isolation ==
  minecraft:gray_wool -> chisel:legacy/gray_wool (chisel block items 0 -> 0)
  chisel:legacy/gray_wool -> chisel:llama/gray_wool
  chisel:llama/gray_wool -> minecraft:gray_wool
  minecraft:green_wool -> chisel:legacy/green_wool (the other wool family still converts)
PASS: ... the two green-wool variants and the two gray-wool variants placed and read back; ... and walked the gray_wool group (gray_wool->legacy->llama->gray_wool) with green_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49867498806.log`):

```
(selftest: asserting the chisel leaves minecraft:gray_wool in place)
FAIL: vanilla gray_wool became chisel:legacy/gray_wool, expected minecraft:gray_wool
EXIT:1
```

**The 0.2.10 package would fail every phase-16 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/gray_wool` / `chisel:llama/gray_wool`, so phase 0j's `setblock`
is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 16 cannot convert. The `SELFTEST=graywool` leg is the
proof the assertion is alive on the new package (it fails there while every other phase stays
green). `check-e2e-logs.py chisel-e2e --strict` -> `logs=23 ok=23` (exit 0).

### Package (0.2.11)

`chisel.hmod` — **155,560 B**, SHA-256
`40a62d66450eae2bb7d2cf283e001f68f1900af0f76d79dba589f868dce1d38c`, **425 entries**,
version-inside 0.2.11 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (54 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2) | **tested** — unchanged phases |
| **`gray_wool` family, 2 variants** | **tested** — phase 0j (place/read back), phase 16 (walk, wrap, green cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=graywool` flips phase 16 |
| the chisel item + recipe, bundle lock | **tested** — unchanged phases 6, 8 |
| the other **90 material families** (9 coloured wools at 2 styles each are the smallest left) | **not ported** — the slice boundary |
| wool mineable tags | **not ported (upstream has none)** — 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.11)

> **0.2.11 — the gray_wool family.** Slice 11 adds the next smallest family by jar census
> — `legacy` and `llama` on the `minecraft:gray_wool` template — so the chisel walks
> gray_wool -> legacy -> llama -> gray_wool without crossing into another colour (green
> wool still converts in its own family). Content: 417 files (+14); no mineable tag (the
> jar lists none). Version 0.2.11 (main head 0.2.7, the 0.2.10 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 90 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh runs --offscreen but does not support ctl screenshot: it takes no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend); first tried circle -> failed: E2E_HOME: unbound variable (pipeline #14, workflow a8793a2f-38ae-4fdc-9bd3-3b0b66c27e48, e2e job 16; ladder green); fallback github

## Next slice

- Family: `light_blue_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 9
  remaining coloured wools: light_blue, light_gray, lime, magenta, orange, pink, purple, red,
  yellow). Tier fit: `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 12 — the light_blue_wool family (0.2.12)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim: `light_blue_wool` (2 styles:
  `legacy`, `llama`; the alphabetical next of the 9 remaining coloured wools).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.11 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 155,560 B sha
  `40a62d66…d1d38c` (matches the 0.2.11 record on PR #2612's branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.11`, branch
  `submit/chisel-0.2.8`) is **OPEN, not merged** (`mergedAt: null`); no other open PRs; the fork head
  `chisel.toml` lists 0.2.11 as newest, so **0.2.12 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Log: `../_shared/evidence/chisel/slice12-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:736-737`: `Reg("light_blue_wool", "legacy/light_blue_wool")` then
`Reg("light_blue_wool", "llama/light_blue_wool")`. `EzReg.java:54-57` splits the style id, uses the
material segment as the group key and `Registries.BLOCK.get("minecraft:"+material)` as the base
block, so `minecraft:light_blue_wool` joins the group before the style (`:79` adds the style): the
group is `[minecraft:light_blue_wool, chisel:legacy/light_blue_wool, chisel:llama/light_blue_wool]` -
the same shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`); the clone was deleted after recording. The jar
carries every input (blockstates, items, item/block models, loot tables, textures, lang), and lists
**no** light_blue-wool style in any of its six block tag files (0 hits), so the family joins no
mineable tag.

### What changed

- `src/runtime.rs`: `LIGHT_BLUE_WOOL_FAMILY` (3) + `FAMILIES` now 11; 2 new tests (registration
  order; walk/wrap with a gray cross-check and a lime refusal). The module header names the
  eleventh family and the family-count assert says 11.
- `src/lib.rs`: 1 glue test; the header names the eleventh family. `dig()` unchanged.
- `tools/gen_content.py`: the `light_blue_wool` family on template `minecraft:light_blue_wool`,
  `pickaxe=False`. Content 417 -> 431 files (+14: 2 blockstates, 2 declarations, 2 loot tables,
  2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice files only
  lang and the creative tab changed (the pickaxe tag is byte-identical - `slice12-pre-hashes.txt`
  / `slice12-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0k (both variants place/read back), phase 17 (the light-blue walk, the
  wrap, gray_wool still converting), `SELFTEST=lightbluewool`, the control leg refuses
  `chisel:legacy/light_blue_wool`, the light-blue legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the fourteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.12, eleven families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: eleven families, 431 content files, the 0.2.12 receipt.

### Red first (hosted)

Run **49877211910** (`test/github-actions-chisel` @ `437b95f`; GitHub Actions,
`ROUTE_DECISION backend=github kind=ladder` - the push-triggered workflow was reused) concluded
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `LIGHT_BLUE_WOOL_FAMILY` in this scope
EXIT:101
```

The baseline was 54 passed (0.2.11); the red run's failure is the new tests and nothing else -
the const is referenced only under `#[cfg(test)]`.
Log: `../_shared/evidence/chisel/slice12-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-49877211910/`.

### The ladder (hosted, this slice)

Green run **49879891078** (`test/github-actions-chisel` @ `fa03c72`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full`, `ROUTE_RATIONALE=circle token invalid/suspended -> GH
(probe /me failed; owner action to restore Circle account/token)`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 57 passed; 0 failed` / `EXIT:0` (baseline 54 + 2 runtime + 1 glue) |
| package build | `Built ./target/horizon-mod/chisel.hmod` / `EXIT:0` |
| native build | `native-7ec3f5b-45154e821299 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=lightbluewool | `FAIL: vanilla light_blue_wool became chisel:legacy/light_blue_wool, expected minecraft:light_blue_wool` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49879891078.log`):

```
== phase 0k: the light_blue_wool family's variants place and read back ==
== phase 17: the light_blue_wool group and family isolation ==
  minecraft:light_blue_wool -> chisel:legacy/light_blue_wool (chisel block items 0 -> 0)
  chisel:legacy/light_blue_wool -> chisel:llama/light_blue_wool
  chisel:llama/light_blue_wool -> minecraft:light_blue_wool
  minecraft:gray_wool -> chisel:legacy/gray_wool (the other wool family still converts)
PASS: ... the two gray-wool variants and the two light-blue-wool variants placed and read back; ... and walked the light_blue_wool group (light_blue_wool->legacy->llama->light_blue_wool) with gray_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49879891078.log`):

```
(selftest: asserting the chisel leaves minecraft:light_blue_wool in place)
FAIL: vanilla light_blue_wool became chisel:legacy/light_blue_wool, expected minecraft:light_blue_wool
EXIT:1
```

**The 0.2.11 package would fail every phase-17 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/light_blue_wool` / `chisel:llama/light_blue_wool`, so phase 0k's
`setblock` is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 17 cannot convert. The `SELFTEST=lightbluewool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase stays
green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made. `check-e2e-logs.py chisel-e2e --strict` ->
`logs=24 ok=24` (exit 0).

### Package (0.2.12)

`chisel.hmod` - **160,438 B**, SHA-256
`8513393ad813cdd67a5aa54d4bef9a2908f7e299622283876aee3a06200df7e3`, **439 entries**,
version-inside 0.2.12 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (57 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2) | **tested** - unchanged phases |
| **`light_blue_wool` family, 2 variants** | **tested** - phase 0k (place/read back), phase 17 (walk, wrap, gray cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=lightbluewool` flips phase 17 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **89 material families** (9 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.12)

> **0.2.12 - the light_blue_wool family.** Slice 12 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:light_blue_wool` template - so the chisel walks
> light_blue_wool -> legacy -> llama -> light_blue_wool without crossing into another colour
> (gray wool still converts in its own family). Content: 431 files (+14); no mineable tag (the
> jar lists none). Version 0.2.12 (main head 0.2.7, the 0.2.11 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 89 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49879891078); single backend: no other backend tried (Circle token invalid/suspended at routing - probe /me failed, no Circle pipeline created)

## Next slice

- Family: `light_gray_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 8
  remaining coloured wools: light_gray, lime, magenta, orange, pink, purple, red, yellow).
  Tier fit: `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 13 — the light_gray_wool family (0.2.13)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim: `light_gray_wool` (2 styles:
  `legacy`, `llama`; the alphabetical next of the 8 remaining coloured wools: light_gray, lime,
  magenta, orange, pink, purple, red, yellow).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.12 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 160,438 B sha
  `8513393a…00df7e3` (matches the 0.2.12 record on PR #2612's branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.12`, branch
  `submit/chisel-0.2.8`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2612 --json state,mergedAt`); no other open PRs; the fork branch lists 0.2.12 as
  newest, so **0.2.13 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Resume-check: standing hosted green run 49879891078 on the 0.2.12 bytes; no in-flight work.
  Baseline 57 tests (31 runtime + 26 glue).
- Log: `../_shared/evidence/chisel/slice13-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:770-771`: `Reg("light_gray_wool", "legacy/light_gray_wool");` then
`Reg("light_gray_wool", "llama/light_gray_wool");`. `EzReg.java:54-57` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:light_gray_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:light_gray_wool, chisel:legacy/light_gray_wool, chisel:llama/light_gray_wool]` - the
same shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`); the clone was deleted after recording. The jar
carries every input (blockstates, items, item/block models, loot tables, textures, lang), and lists
**no** light-gray-wool style in any of its six block tag files (0 hits), so the family joins no
mineable tag.

### What changed

- `src/runtime.rs`: `LIGHT_GRAY_WOOL_FAMILY` (3) + `FAMILIES` now 12; 2 new tests (registration
  order; walk/wrap with a light_blue cross-check and a lime refusal). The module header names the
  twelfth family and the family-count assert says 12.
- `src/lib.rs`: 1 glue test; the header names the twelfth family. `dig()` unchanged.
- `tools/gen_content.py`: the `light_gray_wool` family on template `minecraft:light_gray_wool`,
  `pickaxe=False`. Content 431 -> 445 files (+14: 2 blockstates, 2 declarations, 2 loot tables,
  2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice files only
  lang and the creative tab changed (the pickaxe tag is byte-identical - `slice13-pre-hashes.txt`
  / `slice13-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0l (both variants place/read back), phase 18 (the light-gray walk, the
  wrap, light_blue still converting), `SELFTEST=lightgraywool`, the control leg refuses
  `chisel:legacy/light_gray_wool`, the light-gray legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the fifteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.13, twelve families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twelve families, 445 content files, the 0.2.13
  receipt.

### Red first (hosted)

Run **49893763128** (`test/github-actions-chisel` @ `0e5ca91`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - GH core 88%) concluded **failure**; its `unit.log`
reads:

```
error[E0425]: cannot find value `LIGHT_GRAY_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the new
tests and nothing else (the const is referenced only under `#[cfg(test)]`).
Log: `../_shared/evidence/chisel/slice13-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-49893763128/`.

### The ladder (hosted, this slice)

Green run **49899791648** (`test/github-actions-chisel` @ `b3b3351`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 98%), conclusion
**success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.13` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 60 passed; 0 failed` / `EXIT:0` (baseline 57 + 2 runtime + 1 glue) |
| package build | `Built ./target/horizon-mod/chisel.hmod` / `EXIT:0` |
| native build | `native-7ec3f5b-bc87e0b0ba08 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=lightgraywool | `FAIL: vanilla light_gray_wool became chisel:legacy/light_gray_wool, expected minecraft:light_gray_wool` + `EXIT:1` |

The inverted leg's env was adapted on the branch from the template's `SELFTEST=1` to
`SELFTEST=lightgraywool` (the one-line workflow edit, committed on `test/github-actions-chisel`),
so the inverted proof names **this** slice's assertion.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49899791648.log`):

```
== phase 0l: the light_gray_wool family's variants place and read back ==
== phase 18: the light_gray_wool group and family isolation ==
  minecraft:light_gray_wool -> chisel:legacy/light_gray_wool (chisel block items 0 -> 0)
  chisel:legacy/light_gray_wool -> chisel:llama/light_gray_wool
  chisel:llama/light_gray_wool -> minecraft:light_gray_wool
  minecraft:light_blue_wool -> chisel:legacy/light_blue_wool (the other wool family still converts)
PASS: ... walked the light_gray_wool group (light_gray_wool->legacy->llama->light_gray_wool) with light_blue_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49899791648.log`):

```
(selftest: asserting the chisel leaves minecraft:light_gray_wool in place)
FAIL: vanilla light_gray_wool became chisel:legacy/light_gray_wool, expected minecraft:light_gray_wool
EXIT:1
```

**The 0.2.12 package would fail every phase-18 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/light_gray_wool` / `chisel:llama/light_gray_wool`, so phase 0l's
`setblock` is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 18 cannot convert. The `SELFTEST=lightgraywool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase stays
green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made. `check-e2e-logs.py chisel-e2e --strict` ->
`logs=26 ok=26` (exit 0).

### Package (0.2.13)

`chisel.hmod` - **165,068 B**, SHA-256
`7fd153283cdc52016f19701bb711f4b602c1fd0927b636c96809c7fc63599f31`, **453 entries**,
version-inside 0.2.13 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (60 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2) | **tested** - unchanged phases |
| **`light_gray_wool` family, 2 variants** | **tested** - phase 0l (place/read back), phase 18 (walk, wrap, light_blue cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=lightgraywool` flips phase 18 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **88 material families** (7 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.13)

> **0.2.13 - the light_gray_wool family.** Slice 13 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:light_gray_wool` template - so the chisel walks
> light_gray_wool -> legacy -> llama -> light_gray_wool without crossing into another colour
> (light-blue wool still converts in its own family). Content: 445 files (+14); no mineable tag
> (the jar lists none). Version 0.2.13 (main head 0.2.7, the 0.2.12 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 88 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49899791648); single backend: no other backend tried (queue order GitHub first, GH core 98% - no Circle pipeline created)

## Next slice

- Family: `lime_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 7
  remaining coloured wools: lime, magenta, orange, pink, purple, red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 14 - the lime_wool family (0.2.14)

### Gate (this slice)

- Scoped goal: slice 13's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice14-gate.log`: `lime_wool` (2 styles: `legacy`, `llama`;
  the alphabetical next of the 7 remaining coloured wools: lime, magenta, orange, pink,
  purple, red, yellow).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.13 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 165,068 B sha
  `7fd15328…599f31` (matches the 0.2.13 record on PR #2612's branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.13`, branch
  `submit/chisel-0.2.8`, head `a814a2cc`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2612 --json state,mergedAt`); no other open PRs; the fork branch lists 0.2.13 as
  newest, so **0.2.14 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Resume-check: standing hosted green run 49899791648 on the 0.2.13 bytes; no in-flight work and
  no other live session on the port (no process, no lock, no write after the finished report).
  Baseline 60 tests (33 runtime + 27 glue).
- Version note: the dispatched brief (`var/migration/brief-slice-chisel-topup.md`) was written
  before slice 13 landed and names 0.2.13 as this slice's version; the port's own notes/report
  already record 0.2.13 as delivered for light_gray_wool, so this slice is **0.2.14** - the
  brief's version line is stale, and the notes tail and the dispatch message (lime_wool, next
  version 0.2.14 unused) are the authority.

### The family (upstream cites)

`GeneratedRegister.java:804-805`: `Reg("lime_wool", "legacy/lime_wool");` then
`Reg("lime_wool", "llama/lime_wool");`. `EzReg.java:55-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:lime_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:lime_wool, chisel:legacy/lime_wool, chisel:llama/lime_wool]` - the same shape as
every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-upstream`, deleted after the findings were recorded). The jar carries
every input (blockstates, items, item/block models, loot tables, textures, lang), and lists
**no** lime-wool style in any of its six block tag files (0 hits in all six), so the family
joins no mineable tag.

### What changed

- `src/runtime.rs`: `LIME_WOOL_FAMILY` (3) + `FAMILIES` now 13; 2 new tests (registration
  order; walk/wrap with a light_gray cross-check and a magenta refusal). Four older tests'
  uncarried-colour case moved `lime_wool` -> `magenta_wool` (lime is carried now) and the
  family-count assert says 13.
- `src/lib.rs`: 1 glue test; the header names the thirteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `lime_wool` family on template `minecraft:lime_wool`,
  `pickaxe=False`. Content 445 -> 459 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice
  files only lang and the creative tab changed (the pickaxe tag is byte-identical -
  `slice14-pre-hashes.txt` / `slice14-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0m (both variants place/read back), phase 19 (the lime walk, the
  wrap, light_gray still converting), `SELFTEST=limewool`, the control leg refuses
  `chisel:legacy/lime_wool`, the lime legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the sixteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.14, thirteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirteen families, 459 content files, the
  0.2.14 receipt.

### Red first (hosted)

Tests-only branch commit `89bb0c4` (the const missing; no implementation, content or harness
change): run **49910843637** (`ROUTE_DECISION backend=github kind=full`, GH core 87%),
conclusion **failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `LIME_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the
new tests and nothing else (the const is referenced only under `#[cfg(test)]`). Log:
`../_shared/evidence/chisel/slice14-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-49910843637/`.

### The ladder (hosted, this slice)

Green run **49912953695** (`test/github-actions-chisel` @ `89d7fe5`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 93%, ledger
372611/400000), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 63 passed; 0 failed` / `EXIT:0` (baseline 60 + 2 runtime + 1 glue) |
| package build | `EXIT:0` (built in-workflow at the branch pin) |
| native build | `native-7ec3f5b-5c194d3ce176 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=limewool | `FAIL: vanilla lime_wool became chisel:legacy/lime_wool, expected minecraft:lime_wool` + `EXIT:1` |

The inverted leg's env was adapted on the branch from the template's `SELFTEST=1` to
`SELFTEST=limewool` (the one-line workflow edit, committed on `test/github-actions-chisel` as
`89d7fe5`), so the inverted proof names **this** slice's assertion.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49912953695.log`):

```
== phase 0m: the lime_wool family's variants place and read back ==
== phase 19: the lime_wool group and family isolation ==
  minecraft:lime_wool -> chisel:legacy/lime_wool (chisel block items 0 -> 0)
  chisel:legacy/lime_wool -> chisel:llama/lime_wool
  chisel:llama/lime_wool -> minecraft:lime_wool
  minecraft:light_gray_wool -> chisel:legacy/light_gray_wool (the other wool family still converts)
PASS: ... the two lime-wool variants placed and read back; ... and walked the lime_wool group (lime_wool->legacy->llama->lime_wool) with light_gray_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49912953695.log`):

```
(selftest: asserting the chisel leaves minecraft:lime_wool in place)
FAIL: vanilla lime_wool became chisel:legacy/lime_wool, expected minecraft:lime_wool
EXIT:1
```

**The 0.2.13 package would fail every phase-19 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/lime_wool` / `chisel:llama/lime_wool`, so phase 0m's
`setblock` is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 19 cannot convert. The `SELFTEST=limewool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase
stays green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=28 ok=28` (exit 0).

### Package (0.2.14)

`chisel.hmod` - **169,683 B**, SHA-256
`16bb2bc50235c0838326fc48ac1eaf35298118e98123c44b1842c98563803869`, **467 entries**,
version-inside 0.2.14 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (63 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2) | **tested** - unchanged phases |
| **`lime_wool` family, 2 variants** | **tested** - phase 0m (place/read back), phase 19 (walk, wrap, light_gray cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=limewool` flips phase 19 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **87 material families** (6 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.14)

> **0.2.14 - the lime_wool family.** Slice 14 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:lime_wool` template - so the chisel walks
> lime_wool -> legacy -> llama -> lime_wool without crossing into another colour (light-gray
> wool still converts in its own family). Content: 459 files (+14); no mineable tag (the jar
> lists none). Version 0.2.14 (main head 0.2.7, the 0.2.13 PR #2612 still open); pin unchanged
> at `7ec3f5b`. Same gaps: 87 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49912953695); single backend: no other backend tried (queue order GitHub first, GH core 93% - no Circle pipeline created)

## Next slice

- Family: `magenta_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 6
  remaining coloured wools: magenta, orange, pink, purple, red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 15 - the magenta_wool family (0.2.15)

### Gate (this slice)

- Scoped goal: slice 14's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice15-gate.log`: `magenta_wool` (2 styles: `legacy`, `llama`;
  the alphabetical next of the 6 remaining coloured wools: magenta, orange, pink, purple,
  red, yellow). The dispatched brief (`var/migration/brief-slice-chisel-topup.md`) was
  written before slice 13 landed and still names 0.2.13/light_gray_wool; as at slice 14, the
  notes tail and the dispatch message (magenta_wool, next version 0.2.15) are the authority.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.14 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 169,683 B sha
  `16bb2bc5…803869` (matches the 0.2.14 record on PR #2612's branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.14`, branch
  `submit/chisel-0.2.8`, head `871e7ead`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2612 --json state,mergedAt`); no other open PRs; the PR branch lists 0.2.14 as
  newest, so **0.2.15 is unused** (0 hits on `main` and on the branch); author repo
  `AdLf0208/chisel_reborn` PUBLIC, branch `test/github-actions-chisel` at `1e5da4e` at the gate.
- Resume-check: standing hosted green run 49912953695 on the 0.2.14 bytes; no in-flight work and
  no other live session on the port (no process, no lock, no write after the finished report).
  Baseline 63 tests (the 0.2.14 package's `verify-sdk-package` count).

### The family (upstream cites)

`GeneratedRegister.java:838-839`: `Reg("magenta_wool", "legacy/magenta_wool");` then
`Reg("magenta_wool", "llama/magenta_wool");`. `EzReg.java:54-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:magenta_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:magenta_wool, chisel:legacy/magenta_wool, chisel:llama/magenta_wool]` - the same
shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from the campaign's analysis clone
(`ports/_shared/upstream/chisel`). The jar carries every input (blockstates, items,
item/block models, loot tables, textures, lang), and lists **no** magenta-wool style in any of
its six block tag files (0 hits), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `MAGENTA_WOOL_FAMILY` (3) + `FAMILIES` now 14; 2 new tests (registration
  order; walk/wrap with a lime cross-check and an orange refusal). Five older tests'
  uncarried-colour case moved `magenta_wool` -> `orange_wool` (magenta is carried now) and the
  family-count assert says 14.
- `src/lib.rs`: 1 glue test; the header names the fourteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `magenta_wool` family on template `minecraft:magenta_wool`,
  `pickaxe=False`. Content 459 -> 473 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures); among the pre-slice
  files only lang and the creative tab changed (the pickaxe tag is byte-identical -
  `slice15-pre-hashes.txt` / `slice15-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0n (both variants place/read back), phase 20 (the magenta walk, the
  wrap, lime still converting), `SELFTEST=magentawool`, the control leg refuses
  `chisel:legacy/magenta_wool`, the magenta legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the seventeenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.15, fourteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fourteen families, 473 content files, the 0.2.15
  receipt.

### Red first (hosted)

Tests-only branch commit `8fde24e` (the const missing; no implementation, content or harness
change): run **49926701178** (`ROUTE_DECISION backend=github kind=full`, GH core 91%),
conclusion **failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `MAGENTA_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the
new tests and nothing else (the const is referenced only under `#[cfg(test)]`). Log:
`../_shared/evidence/chisel/slice15-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-49926701178/`.

### The ladder (hosted, this slice)

Green run **49934330579** (`test/github-actions-chisel` @ `7abee10`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 94%),
conclusion **success**. The prepare run on `705ee97` (49934262702) was cancelled by this run's
push of the one-line SELFTEST edit, as the template's concurrency intends.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 66 passed; 0 failed` / `EXIT:0` (baseline 63 + 2 runtime + 1 glue) |
| package build | `EXIT:0` (built in-workflow at the branch pin) |
| native build | `native-7ec3f5b-302b65bd526c built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=magentawool | `FAIL: vanilla magenta_wool became chisel:legacy/magenta_wool, expected minecraft:magenta_wool` + `EXIT:1` |

The inverted leg's env was adapted on the branch from the template's `SELFTEST=1` to
`SELFTEST=magentawool` (the one-line workflow edit, committed on `test/github-actions-chisel` as
`7abee10`), so the inverted proof names **this** slice's assertion.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-49934330579.log`):

```
== phase 0n: the magenta_wool family's variants place and read back ==
== phase 20: the magenta_wool group and family isolation ==
  minecraft:magenta_wool -> chisel:legacy/magenta_wool (chisel block items 0 -> 0)
  chisel:legacy/magenta_wool -> chisel:llama/magenta_wool
  chisel:llama/magenta_wool -> minecraft:magenta_wool
  minecraft:lime_wool -> chisel:legacy/lime_wool (the other wool family still converts)
PASS: ... the two magenta-wool variants placed and read back; ... and walked the magenta_wool group (magenta_wool->legacy->llama->magenta_wool) with lime_wool still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-hosted-selftest-49934330579.log`):

```
(selftest: asserting the chisel leaves minecraft:magenta_wool in place)
FAIL: vanilla magenta_wool became chisel:legacy/magenta_wool, expected minecraft:magenta_wool
EXIT:1
```

**The 0.2.14 package would fail every phase-20 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/magenta_wool` / `chisel:llama/magenta_wool`, so phase 0n's
`setblock` is refused (the control leg prints exactly the message such a run gets -
`{"error":"unknown block name"}`) and phase 20 cannot convert. The `SELFTEST=magentawool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase
stays green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=30 ok=30` (exit 0).

### Package (0.2.15)

`chisel.hmod` - **173,997 B**, SHA-256
`a6179438059cc7e2c7ad55bdacd76fc099f93cbe535b063d6b1222d7dd93b53e`, **481 entries**,
version-inside 0.2.15 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (66 tests).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2), `lime_wool` (2) | **tested** - unchanged phases |
| **`magenta_wool` family, 2 variants** | **tested** - phase 0n (place/read back), phase 20 (walk, wrap, lime cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=magentawool` flips phase 20 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **86 material families** (5 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.15)

> **0.2.15 - the magenta_wool family.** Slice 15 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:magenta_wool` template - so the chisel walks
> magenta_wool -> legacy -> llama -> magenta_wool without crossing into another colour (lime
> wool still converts in its own family). Content: 473 files (+14); no mineable tag (the jar
> lists none). Version 0.2.15 (main head 0.2.7, the 0.2.14 PR #2612 still open); pin unchanged
> at `7ec3f5b`. Same gaps: 86 material families, the sound, CTM.

Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49934330579); single backend: no other backend tried (queue order GitHub first, GH core 94% - no Circle pipeline created)

## Next slice

- Family: `orange_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 5
  remaining coloured wools: orange, pink, purple, red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 16 - the orange_wool family (0.2.16)

### Gate (this slice)

- Scoped goal: slice 15's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice16-gate.log`: `orange_wool` (2 styles: `legacy`, `llama`;
  the alphabetical next of the 5 remaining coloured wools: orange, pink, purple, red, yellow).
  `var/migration/brief-slice-chisel-topup.md` was refreshed to this slice before dispatch.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.15 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 173,997 B sha
  `a6179438…93b53e` (matches the 0.2.15 record on PR #2612's branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.15`, branch
  `submit/chisel-0.2.8`, head `6cbea433`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2612 --json state,mergedAt`); no other open PRs; the PR branch lists 0.2.15 as
  newest, so **0.2.16 is unused** (0 hits on `main` and on the branch); author repo
  `AdLf0208/chisel_reborn` PUBLIC, branch `test/github-actions-chisel` at `97de7b70` at the gate.
- Resume-check: previous hosted green run 49934330579 on the 0.2.15 bytes; no in-flight work and
  no other live session on the port (no process, no lock, no write after the finished report).
  Baseline 66 tests (the 0.2.15 package's `verify-sdk-package` count).

### The family (upstream cites)

`GeneratedRegister.java:889-890`: `Reg("orange_wool", "legacy/orange_wool");` then
`Reg("orange_wool", "llama/orange_wool");`. `EzReg.java:54-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:orange_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:orange_wool, chisel:legacy/orange_wool, chisel:llama/orange_wool]` - the same
shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from the campaign's analysis clone
(`ports/_shared/upstream/chisel`). The jar carries every input (blockstates, items,
item/block models, loot tables, textures, lang), and lists **no orange-wool style in any of
its six block tag files** (0 hits), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `ORANGE_WOOL_FAMILY` (3) + `FAMILIES` now 15; 2 new tests (registration
  order; walk/wrap with a magenta cross-check and a pink refusal). Six older tests'
  uncarried-colour case moved `orange_wool` -> `pink_wool` (orange is carried now) and the
  family-count assert says 15.
- `src/lib.rs`: 1 glue test; the header names the fifteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `orange_wool` family on template `minecraft:orange_wool`,
  `pickaxe=False`. Content 473 -> 487 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures). Diffed against the
  0.2.15 release asset: 0 removed, and among the 473 pre-slice files only `lang/en_us.json`
  and the creative tab changed (`../_shared/evidence/chisel/slice16-content-diff.txt`).
- `tools/e2e.sh`: phase 0o (both variants place/read back), phase 21 (the orange walk, the
  wrap, magenta still converting), `SELFTEST=orangewool`, the control leg refuses
  `chisel:legacy/orange_wool`, the orange legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the eighteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.16, fifteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifteen families, 487 content files, the 0.2.16
  receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **49948278591** (`ROUTE_DECISION backend=github kind=full`, GH core 85%), conclusion
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `ORANGE_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the
new tests and nothing else. Log: `../_shared/evidence/chisel/slice16-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-49948278591/`. (A first attempt,
run 49945892242, failed on an unclosed delimiter left by the test edit itself - a malformed
edit, not the TDD red - and was discarded; the fixed tree was re-run.)

### The ladder (hosted, this slice)

Green run **49953021245** (`test/github-actions-chisel` @ `0ebd1f1`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 96%),
conclusion **success** (31m47s total). The dispatched run on the prepare head
(49952914034) was cancelled by this run's push of the one-line SELFTEST edit, as the
template's concurrency intends.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 69 passed; 0 failed` / `EXIT:0` (baseline 66 + 2 runtime + 1 glue) |
| package build | `EXIT:0` (built in-workflow at the branch pin) |
| native build | `native-7ec3f5b-cee5b037be03 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=orangewool | `FAIL: vanilla orange_wool became chisel:legacy/orange_wool, expected minecraft:orange_wool` + `EXIT:1` |

The inverted leg's env was adapted on the branch from the template's `SELFTEST=1` to
`SELFTEST=orangewool` (the one-line workflow edit, committed on `test/github-actions-chisel` as
`0ebd1f1`), so the inverted proof names **this** slice's assertion.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`. Exact
lines from the default leg (`e2e-human.log`):

```
== phase 0o: the orange_wool family's variants place and read back ==
== phase 21: the orange_wool group and family isolation ==
  minecraft:orange_wool -> chisel:legacy/orange_wool (chisel block items 0 -> 0)
  chisel:legacy/orange_wool -> chisel:llama/orange_wool
  chisel:llama/orange_wool -> minecraft:orange_wool
  minecraft:magenta_wool -> chisel:legacy/magenta_wool (the other wool family still converts)
PASS: ... the two magenta-wool variants and the two orange-wool variants placed and read back; ...
and walked the orange_wool group (orange_wool->legacy->llama->orange_wool) with magenta_wool
still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
(selftest: asserting the chisel leaves minecraft:orange_wool in place)
FAIL: vanilla orange_wool became chisel:legacy/orange_wool, expected minecraft:orange_wool
EXIT:1
```

**The 0.2.15 package would fail every phase-21 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/orange_wool` / `chisel:llama/orange_wool`, so phase 0o's
`setblock` is refused (the control leg prints the message such a run gets - `{"error":"unknown
block name"}`) and phase 21 cannot convert. The `SELFTEST=orangewool` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays green). No
screenshots: `tools/e2e.sh` takes none and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=32 ok=32` (exit 0).

### Package (0.2.16)

`chisel.hmod` - **178,593 B**, SHA-256
`a4322f2672f3b8df365881b6e5a427bed42ce91f39b9666994e22e5a1e8924fe`, **495 entries**,
version-inside 0.2.16 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (it reads the historical `sdk-test.log`: 66 tests; this
slice's own hosted unit log is `slice16-test.log`, `69 passed`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2), `lime_wool` (2), `magenta_wool` (2) | **tested** - unchanged phases |
| **`orange_wool` family, 2 variants** | **tested** - phase 0o (place/read back), phase 21 (walk, wrap, magenta cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=orangewool` flips phase 21 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **85 material families** (4 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.16)

> **0.2.16 - the orange_wool family.** Slice 16 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:orange_wool` template - so the chisel walks
> orange_wool -> legacy -> llama -> orange_wool without crossing into another colour (magenta
> wool still converts in its own family). Content: 487 files (+14); no mineable tag (the jar
> lists none). Version 0.2.16 (main head 0.2.7, the 0.2.15 PR #2612 still open); pin unchanged
> at `7ec3f5b`. Same gaps: 85 material families, the sound, CTM.

Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49953021245); single backend: no other backend tried (queue order GitHub first, GH core 96% - no Circle pipeline created)

## Next slice

- Family: `pink_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 4
  remaining coloured wools: pink, purple, red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 17 - the pink_wool family (0.2.17)

### Gate (this slice)

- Scoped goal: slice 16's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice17-gate.log`: `pink_wool` (2 styles: `legacy`, `llama`;
  the alphabetical next of the 4 remaining coloured wools: pink, purple, red, yellow).
  `var/migration/brief-slice-chisel-topup.md` was refreshed to this slice before dispatch.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.16 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod` 178,593 B sha
  `a4322f26…8924fe` (matches the 0.2.16 record on PR #2612's branch head `5e3ce26e`) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.16`, branch
  `submit/chisel-0.2.8`, head `5e3ce26e`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2612 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open PRs; the PR
  branch lists 0.2.16 and 0.2.15 as newest, so **0.2.17 is unused** (0 hits on `main` and on the
  branch); author repo `AdLf0208/chisel_reborn` PUBLIC, branch `test/github-actions-chisel` at
  `a8fdf0e0` at the gate.
- Resume-check: previous hosted green run 49953021245 on the 0.2.16 bytes; no in-flight work and
  no other live session on the port (no process, no lock, no write after the finished report).
  Baseline 69 tests (the 0.2.16 hosted unit log).

### The family (upstream cites)

`GeneratedRegister.java:923-924`: `Reg("pink_wool", "legacy/pink_wool");` then
`Reg("pink_wool", "llama/pink_wool");`. `EzReg.java:53-57` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:pink_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:pink_wool, chisel:legacy/pink_wool, chisel:llama/pink_wool]` - the same
shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from the campaign's analysis clone
(`ports/_shared/upstream/chisel`). The jar carries every input (blockstates, items,
item/block models, loot tables, textures, lang), and lists **no pink-wool style in any of
its five block tag files** (0 hits; the 32 raw "pink" hits in `mineable/pickaxe.json` are
`chisel:<style>/pink_concrete`), so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `PINK_WOOL_FAMILY` (3) + `FAMILIES` now 16; 2 new tests (registration
  order; walk/wrap with an orange cross-check and a purple refusal). Seven older tests'
  uncarried-colour case moved `pink_wool` -> `purple_wool` (pink is carried now) and the
  family-count assert says 16.
- `src/lib.rs`: 1 glue test; the header names the sixteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `pink_wool` family on template `minecraft:pink_wool`,
  `pickaxe=False`. Content 487 -> 501 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures). Diffed against the
  pre-slice tree: 0 removed, and among the 487 pre-slice files only `lang/en_us.json`
  and the creative tab changed.
- `tools/e2e.sh`: phase 0p (both variants place/read back), phase 22 (the pink walk, the
  wrap, orange still converting), `SELFTEST=pinkwool`, the control leg refuses
  `chisel:legacy/pink_wool`, the pink legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the nineteenth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.17, sixteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: sixteen families, 501 content files, the 0.2.17
  receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **49963626542** (`ROUTE_DECISION backend=github kind=full`, GH core 87%), conclusion
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `PINK_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the
new tests and nothing else. Log: `../_shared/evidence/chisel/slice17-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-49963626542/`.

### The ladder (hosted, this slice)

Green run **49970288772** (`test/github-actions-chisel` @ `cc4ba40`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 94%),
conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 72 passed; 0 failed` / `EXIT:0` (baseline 69 + 2 runtime + 1 glue) |
| package build | `EXIT:0` (built in-workflow at the branch pin) |
| native build | `native-7ec3f5b-81a4ff02f6ba built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=pinkwool | `FAIL: vanilla pink_wool became chisel:legacy/pink_wool, expected minecraft:pink_wool` + `EXIT:1` |

The green run was dispatched from the manual template form
(`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f selftest_name=pinkwool`)
so the inverted proof names **this** slice's assertion; `gh-slice.sh route chisel --kind full
--dry-run` at that moment printed `ROUTE_BACKEND=github` (GH core 94%). The prepared branch's
inverted-leg marker was adapted (one-line branch edit, `cc4ba40`) from the template's
`(selftest: must fail)` to the harness's own `(selftest:` announcement, because chisel's
selftest lines read `(selftest: asserting …)`; the leg still requires a non-zero exit.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`. Exact
lines from the default leg (`e2e-human.log`):

```
== phase 0p: the pink_wool family's variants place and read back ==
== phase 22: the pink_wool group and family isolation ==
  minecraft:pink_wool -> chisel:legacy/pink_wool (chisel block items 0 -> 0)
  chisel:legacy/pink_wool -> chisel:llama/pink_wool
  chisel:llama/pink_wool -> minecraft:pink_wool
  minecraft:orange_wool -> chisel:legacy/orange_wool (the other wool family still converts)
PASS: ... the two orange-wool variants and the two pink-wool variants placed and read back; ...
and walked the orange_wool group (orange_wool->legacy->llama->orange_wool) with magenta_wool
still converting in its own family, and walked the pink_wool group
(pink_wool->legacy->llama->pink_wool) with orange_wool still converting in its own family;
nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
(selftest: asserting the chisel leaves minecraft:pink_wool in place)
FAIL: vanilla pink_wool became chisel:legacy/pink_wool, expected minecraft:pink_wool
EXIT:1
```

**The 0.2.16 package would fail every phase-22 assertion, by construction** (not re-run against
it): it carries no `chisel:legacy/pink_wool` / `chisel:llama/pink_wool`, so phase 0p's
`setblock` is refused (the control leg prints the message such a run gets -
`{"error":"unknown block name"}`) and phase 22 cannot convert. The `SELFTEST=pinkwool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase
stays green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=34 ok=34` (exit 0).

### Package (0.2.17)

`chisel.hmod` - **183,153 B**, SHA-256
`325a275f0a023a3c34d042a1eb00556c5ccdc685154bb0bf43a78654b495504d`, **509 entries**,
version-inside 0.2.17 at pin `7ec3f5b…`, deployed at the port root. Built twice byte-identical
(`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1 (it reads the historical `sdk-test.log`: 66 tests; this
slice's own hosted unit log is `slice17-test.log`, `72 passed`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2), `lime_wool` (2), `magenta_wool` (2), `orange_wool` (2) | **tested** - unchanged phases |
| **`pink_wool` family, 2 variants** | **tested** - phase 0p (place/read back), phase 22 (walk, wrap, orange cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=pinkwool` flips phase 22 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **84 material families** (3 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all five tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.17)

> **0.2.17 - the pink_wool family.** Slice 17 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:pink_wool` template - so the chisel walks
> pink_wool -> legacy -> llama -> pink_wool without crossing into another colour (orange
> wool still converts in its own family). Content: 501 files (+14); no mineable tag (the jar
> lists none). Version 0.2.17 (main head 0.2.7, the 0.2.16 PR #2612 still open); pin unchanged
> at `7ec3f5b`. Same gaps: 84 material families, the sound, CTM.

Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49970288772); single backend: no other backend tried (queue order GitHub first, GH core 94% - no Circle pipeline created)

## Next slice

- Family: `purple_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 3
  remaining coloured wools: purple, red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 18 - the purple_wool family (0.2.18)

### Gate (this slice)

- Scoped goal: slice 17's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice18-gate.log`: `purple_wool` (2 styles: `legacy`,
  `llama`; the alphabetical next of the 3 remaining coloured wools: purple, red, yellow).
  `var/migration/brief-slice-chisel-topup.md` was refreshed to this slice before dispatch
  (brief gate `check-skills.py --brief` PASS).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.17 at pin `7ec3f5b…`/`e59da909…`; delivered `chisel.hmod`
  183,153 B sha `325a275f…55044d` (matches the 0.2.17 record on PR #2612's branch head
  `9545b566`) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.17`,
  branch `submit/chisel-0.2.8`, head `9545b566`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2612 -R horizon-rust/horizon-mods --json state,mergedAt`); no other
  open PRs; the PR branch lists 0.2.17 and 0.2.16 as newest, so **0.2.18 is unused**
  (0 hits on `main` and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC,
  branch `test/github-actions-chisel` at `4f62d382` at the gate.
- Resume-check: previous hosted green run 49970288772 on the 0.2.17 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 72 tests
  (the 0.2.17 hosted unit log).

### The family (upstream cites)

`GeneratedRegister.java:989-990`: `Reg("purple_wool", "legacy/purple_wool");` then
`Reg("purple_wool", "llama/purple_wool");`. `EzReg.java:54-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:purple_wool` joins the group before the style (`:79` adds the style): the group
is `[minecraft:purple_wool, chisel:legacy/purple_wool, chisel:llama/purple_wool]` - the
same shape as every other wool. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from the campaign's analysis clone
(`ports/_shared/upstream/chisel`, deleted after these findings). The jar carries every
input (blockstates, items, item/block models, loot tables, textures, lang), and lists **no
purple-wool style in any of its six block tag files** (0 hits; the 32 raw "purple" hits in
`mineable/pickaxe.json` are `chisel:<style>/purple_concrete`), so the family joins no
mineable tag.

### What changed

- `src/runtime.rs`: `PURPLE_WOOL_FAMILY` (3) + `FAMILIES` now 17; 2 new tests (registration
  order; walk/wrap with a pink cross-check and a red refusal). Eight older tests'
  uncarried-colour case moved `purple_wool` -> `red_wool` (purple is carried now) and the
  family-count assert says 17.
- `src/lib.rs`: 1 glue test; the header names the seventeenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `purple_wool` family on template `minecraft:purple_wool`,
  `pickaxe=False`. Content 501 -> 515 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures). Diffed against
  the pre-slice tree: 0 removed, and among the 501 pre-slice files only `lang/en_us.json`
  and the creative tab changed.
- `tools/e2e.sh`: phase 0q (both variants place/read back), phase 23 (the purple walk, the
  wrap, pink still converting), `SELFTEST=purplewool`, the control leg refuses
  `chisel:legacy/purple_wool`, the purple legacy loot in the counterfactual, PASS lines.
  `tools/e2e-all.sh` gains the twentieth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.18, seventeen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: seventeen families, 515 content files, the
  0.2.18 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **49980814971** (`ROUTE_DECISION backend=github kind=full`, GH core 86%), conclusion
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `PURPLE_WOOL_FAMILY` in this scope
EXIT:101
```

The same run's e2e job stayed green (`PASS:` + `EXIT:0`, inverted `EXIT:1`) - the red is the
new tests and nothing else. Log: `../_shared/evidence/chisel/slice18-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-49980814971/`.

### The ladder (hosted, this slice)

Green run **49986529900** (`test/github-actions-chisel` @ `0ac5bdd`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full` - queue order GitHub first, GH core 95% at the
route probe), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 75 passed; 0 failed` / `EXIT:0` (baseline 72 + 2 runtime + 1 glue) |
| package build | `EXIT:0` (`Built ./target/horizon-mod/chisel.hmod`, built in-workflow at the branch pin) |
| native build | `native-7ec3f5b-66ab2369def2 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=purplewool | `FAIL: vanilla purple_wool became chisel:legacy/purple_wool, expected minecraft:purple_wool` + `EXIT:1` |

The green run was dispatched from the manual template form
(`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f selftest_name=purplewool`)
so the inverted proof names **this** slice's assertion; `gh-slice.sh route chisel --kind full
--dry-run` at that moment printed `ROUTE_BACKEND=github` (GH core 95%). The prepared branch's
inverted-leg marker was adapted (one-line branch edit, `0ac5bdd`, `[skip ci]`) from the
template's `(selftest: must fail)` to the harness's own `(selftest:` announcement, because
chisel's selftest lines read `(selftest: asserting …)`; the leg still requires a non-zero exit.

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`):

```
== phase 0q: the purple_wool family's variants place and read back ==
== phase 23: the purple_wool group and family isolation ==
  minecraft:purple_wool -> chisel:legacy/purple_wool (chisel block items 0 -> 0)
  chisel:legacy/purple_wool -> chisel:llama/purple_wool
  chisel:llama/purple_wool -> minecraft:purple_wool
  minecraft:pink_wool -> chisel:legacy/pink_wool (the other wool family still converts)
PASS: ... the two orange-wool variants and the two pink-wool variants and the two purple-wool
variants placed and read back; ... and walked the pink_wool group
(pink_wool->legacy->llama->pink_wool) with orange_wool still converting in its own family,
and walked the purple_wool group (purple_wool->legacy->llama->purple_wool) with pink_wool
still converting in its own family; nothing was mined or dropped
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
(selftest: asserting the chisel leaves minecraft:purple_wool in place)
FAIL: vanilla purple_wool became chisel:legacy/purple_wool, expected minecraft:purple_wool
EXIT:1
```

**The 0.2.17 package would fail every phase-23 assertion, by construction** (not re-run
against it): it carries no `chisel:legacy/purple_wool` / `chisel:llama/purple_wool`, so
phase 0q's `setblock` is refused (the control leg prints the message such a run gets -
`{"error":"unknown block name"}`) and phase 23 cannot convert. The `SELFTEST=purplewool`
leg is the proof the assertion is alive on the new package (it fails there while every
other phase stays green). No screenshots: `tools/e2e.sh` takes none and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=36 ok=36` (exit 0).

### Package (0.2.18)

`chisel.hmod` - **187,521 B**, SHA-256
`1e990280310338c02cb8d90774381b8366aba95443b7d2bd38e417ff10dc12b7`, **523 entries**,
version-inside 0.2.18 at pin `7ec3f5b…`, deployed at the port root. Built twice
byte-identical (`cmp`), `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints
`made for`, `verify-sdk-package.py chisel` 1/1 (it reads the historical `sdk-test.log`:
66 tests, and `slice17-clippy.log`; this slice's own hosted unit log is `unit.log`,
75 passed).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2), `lime_wool` (2), `magenta_wool` (2), `orange_wool` (2), `pink_wool` (2) | **tested** - unchanged phases |
| **`purple_wool` family, 2 variants** | **tested** - phase 0q (place/read back), phase 23 (walk, wrap, pink cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=purplewool` flips phase 23 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **83 material families** (2 coloured wools at 2 styles each are the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.18)

> **0.2.18 - the purple_wool family.** Slice 18 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:purple_wool` template - so the chisel walks
> purple_wool -> legacy -> llama -> purple_wool without crossing into another colour (pink
> wool still converts in its own family). Content: 515 files (+14); no mineable tag (the
> jar lists none). Version 0.2.18 (main head 0.2.7, the 0.2.17 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 83 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=49986529900); single backend: no other backend tried (queue order GitHub first, GH core 95% - no Circle pipeline created)

## Next slice

- Family: `red_wool` (2 styles: `legacy`, `llama`; the alphabetical next of the 2
  remaining coloured wools: red, yellow). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 19 - the red_wool family (0.2.19)

### Gate (this slice)

- Scoped goal: slice 18's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice19-gate.log`: `red_wool` (2 styles: `legacy`, `llama`; the
  alphabetical next of the 2 remaining coloured wools: red, yellow).
  `var/migration/brief-slice-chisel-topup.md` was refreshed to this slice before dispatch
  (brief gate `check-skills.py --brief` PASS).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.18 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  187,521 B sha `1e990280...dc12b7` (matches the 0.2.18 record on PR #2612's branch head
  `aca7943b`) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.7**; PR **#2612** (`Update chisel 0.2.18`,
  branch `submit/chisel-0.2.8`, head `aca7943b`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2612 -R horizon-rust/horizon-mods --json state,mergedAt`); no other
  open PRs; the PR branch lists 0.2.18 as newest, so **0.2.19 is unused** (0 hits on `main`
  and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC, branch
  `test/github-actions-chisel` at `e2e525d` at the gate.
- Resume-check: previous hosted green run 49986529900 on the 0.2.18 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 75 tests
  (the 0.2.18 hosted unit log).
- Log: `../_shared/evidence/chisel/slice19-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:1122-1123`: `Reg("red_wool", "legacy/red_wool");` then
`Reg("red_wool", "llama/red_wool");`. `EzReg.java:55-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:red_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:red_wool, chisel:legacy/red_wool, chisel:llama/red_wool]` - the same shape as
every other wool. Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from
the campaign's analysis clone (`ports/_shared/upstream/chisel`, deleted after these findings).
The jar carries every input (blockstates, items, item/block models, loot tables, textures,
lang), and lists **no red-wool style in any of its six block tag files** (0 hits; the raw "red"
hits in `mineable/pickaxe.json` are `red_concrete`/`red_sandstone`/`redstone_block`), so the
family joins no mineable tag.

### What changed

- `src/runtime.rs`: `RED_WOOL_FAMILY` (3) + `FAMILIES` now 18; 2 new tests (registration
  order; walk/wrap with a purple cross-check and a yellow refusal). Eleven older tests'
  uncarried-colour case moved `red_wool` -> `yellow_wool` (red is carried now) and the
  family-count assert says 18.
- `src/lib.rs`: 1 glue test; the header names the eighteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `red_wool` family on template `minecraft:red_wool`,
  `pickaxe=False`. Content 515 -> 529 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures). Diffed against
  the pre-slice tree: 0 removed, and among the 515 pre-slice files only `lang/en_us.json`
  and the creative tab changed (hash diff `slice19-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0r (both variants place/read back), phase 24 (the red walk, the
  wrap, purple still converting), `SELFTEST=redwool`, the control leg refuses
  `chisel:legacy/red_wool`, the red legacy loot in the counterfactual, PASS lines; phase 10's
  uncarried-colour cross-check moved `red_wool` -> `yellow_wool` (red is carried now).
  `tools/e2e-all.sh` gains the twenty-first leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.19, eighteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: eighteen families, 529 content files, the
  0.2.19 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50140606330** (`test/github-actions-chisel` @ `785c1b2`, push-triggered),
conclusion **failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `RED_WOOL_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice19-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50140606330/`.

### The ladder (hosted, this slice)

Two green runs, the second the final one. Both were dispatched from the manual template
form (`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f
selftest_name=redwool`) so the inverted proof names **this** slice's assertion; the
prepared branch's inverted-leg marker was adapted (one-line branch edit, `704a6ec`,
`[skip ci]`) from the template's `(selftest: must fail)` to the harness's own `(selftest:`
announcement, because chisel's selftest lines read `(selftest: asserting ...)`; the leg
still requires a non-zero exit.

1. Run **50142933485** (`test/github-actions-chisel` @ `704a6ec`,
   `ROUTE_DECISION backend=github kind=full`, GH queued: active 46 >= limit 20): conclusion
   **success**, package 191,354 B sha `48f74165...`. Its `verify-sdk-package` check then
   failed on README drift: the packed README was the author repo main's stale one (prepare
   never copies README), so the package did not match the tree.
2. The drift was fixed the way the owner ruling requires - the port's README committed to
   the hosted test branch (`35e71e5`, `[skip ci]`) and the package workflow re-run - not by a
   host-side rebuild. Final run **50151300815** (`test/github-actions-chisel` @ `35e71e5`;
   GitHub Actions, `ROUTE_DECISION backend=github kind=full`, `ROUTE_RATIONALE=GH queued:
   active 61 >= limit 20; Cloudflare ineligible (platform boundary); Sengi at capacity
   (12/8); Groundbox at capacity (6/4); BuildPulse unavailable (API 401); CircleCI token
   invalid/suspended`), conclusion **success**.

| step | result (final run) |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 78 passed; 0 failed` / `EXIT:0` (baseline 75 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `48297dc1...`) |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=redwool | `FAIL: vanilla red_wool became chisel:legacy/red_wool, expected minecraft:red_wool` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the final default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50151300815.log`):

```
== phase 0r: the red_wool family's variants place and read back ==
== phase 24: the red_wool group and family isolation ==
  minecraft:red_wool -> chisel:legacy/red_wool (chisel block items 0 -> 0)
  chisel:legacy/red_wool -> chisel:llama/red_wool
  chisel:llama/red_wool -> minecraft:red_wool
  minecraft:purple_wool -> chisel:legacy/purple_wool (the other wool family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50151300815.log`):

```
(selftest: asserting the chisel leaves minecraft:red_wool in place)
FAIL: vanilla red_wool became chisel:legacy/red_wool, expected minecraft:red_wool
EXIT:1
```

**The 0.2.18 package would fail every phase-24 assertion, by construction** (not re-run
against it): it carries no `chisel:legacy/red_wool` / `chisel:llama/red_wool`, so phase 0r's
`setblock` is refused (the control leg prints the message such a run gets -
`{"error":"unknown block name"}`) and phase 24 cannot convert. The `SELFTEST=redwool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase
stays green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=40 ok=40` (exit 0).

One summary-string defect, disclosed: both green runs' PASS line still said "walked the
white_wool group ... leaving red_wool alone" (the previous slice's wording) while phase 10
actually cross-checked `yellow_wool` (the log's own line `minecraft:yellow_wool ->
minecraft:yellow_wool (another wool colour, another family)`); the string was corrected in
the port tree after the run, and no assertion changed.

### Package (0.2.19)

`chisel.hmod` - **191,496 B**, SHA-256
`48297dc13af9da5a3a297b814660d6cc87744fb86915027f5f0b84972b4fbf16`, **537 entries**,
version-inside 0.2.19 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
(hosted `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| `andesite` (32), `blackstone` (1), `nether_brick` (3), `white_wool` (2), `black_wool` (2), `blue_wool` (2), `brown_wool` (2), `cyan_wool` (2), `green_wool` (2), `gray_wool` (2), `light_blue_wool` (2), `light_gray_wool` (2), `lime_wool` (2), `magenta_wool` (2), `orange_wool` (2), `pink_wool` (2), `purple_wool` (2) | **tested** - unchanged phases |
| **`red_wool` family, 2 variants** | **tested** - phase 0r (place/read back), phase 24 (walk, wrap, purple cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=redwool` flips phase 24 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **82 material families** (1 coloured wool at 2 styles is the smallest left) | **not ported** - the slice boundary |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all six tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.19)

> **0.2.19 - the red_wool family.** Slice 19 adds the next smallest family by jar census
> - `legacy` and `llama` on the `minecraft:red_wool` template - so the chisel walks
> red_wool -> legacy -> llama -> red_wool without crossing into another colour (purple
> wool still converts in its own family). Content: 529 files (+14); no mineable tag (the
> jar lists none). Version 0.2.19 (main head 0.2.7, the 0.2.18 PR #2612 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 82 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50151300815); single backend: no other backend tried (queue overflowed every backend - GH queued fallback per ROUTE_RATIONALE; no Circle pipeline created)

## Next slice

- Family: `yellow_wool` (2 styles: `legacy`, `llama`; the last remaining coloured wool).
  Tier fit: `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to the family's first member), with the `SELFTEST=<family>` leg flipping that one
  expectation to `EXIT:1`.

## Slice 20 - the yellow_wool family (0.2.20)

### Gate (this slice)

- Scoped goal: slice 19's `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice20-gate.log`: `yellow_wool` (2 styles: `legacy`, `llama`; the
  last remaining coloured wool).
  `var/migration/brief-slice-chisel-topup.md` was refreshed to this slice before dispatch
  (brief gate `check-skills.py --brief` PASS).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.19 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  191,496 B sha `48297dc1...4fbf16` (matches the 0.2.19 record on registry `main`) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.19**; PR **#2612** (`Update chisel 0.2.19`,
  branch `submit/chisel-0.2.8`, head `134ca0f2`) is **MERGED** (2026-12-17T21:01:49Z, read via
  `gh pr view 2612 -R horizon-rust/horizon-mods --json state,mergedAt`); no open chisel PRs;
  **0.2.20 unused** (0 hits on `main`, no open branch carries it); author repo
  `AdLf0208/chisel_reborn` PUBLIC, branch `test/github-actions-chisel` at `dc7fbf5` at the gate.
- Resume-check: previous hosted green run 50151300815 on the 0.2.19 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 78 tests
  (the 0.2.19 hosted unit log).
- Log: `../_shared/evidence/chisel/slice20-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:1301-1302`: `Reg("yellow_wool", "legacy/yellow_wool");` then
`Reg("yellow_wool", "llama/yellow_wool");`. `EzReg.java:55-56` splits the style id
(`individual[1]` is the material), uses it as the group key and
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` as the base block, so
`minecraft:yellow_wool` joins the group before the style (`:79` adds the style): the group is
`[minecraft:yellow_wool, chisel:legacy/yellow_wool, chisel:llama/yellow_wool]` - the same shape as
every other wool. Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from
the campaign's analysis clone (`ports/_shared/upstream/chisel`, deleted after these findings).
The jar carries every input (blockstates, items, item/block models, loot tables, textures,
lang), and lists **no yellow-wool style in any of its five block tag files** (0 hits in
`mineable/axe`, `mineable/pickaxe`, `mineable/shovel`, `needs_iron_tool`, `needs_stone_tool`),
so the family joins no mineable tag.

### What changed

- `src/runtime.rs`: `YELLOW_WOOL_FAMILY` (3) + `FAMILIES` now 19; 2 new tests (registration
  order; walk/wrap with a red cross-check). Eleven older tests' uncarried-colour case moved
  `yellow_wool` -> `minecraft:dirt` (every wool is carried now) and the family-count assert
  says 19.
- `src/lib.rs`: 1 glue test; the header names the nineteenth family. `dig()` unchanged.
- `tools/gen_content.py`: the `yellow_wool` family on template `minecraft:yellow_wool`,
  `pickaxe=False`. Content 529 -> 543 files (+14: 2 blockstates, 2 declarations, 2 loot
  tables, 2 item definitions, 2 item models, 2 block models, 2 textures). Diffed against
  the pre-slice tree: 0 removed, and among the 529 pre-slice files only `lang/en_us.json`
  and the creative tab changed (hash diff `slice20-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0s (both variants place/read back), phase 25 (the yellow walk, the
  wrap, red still converting), `SELFTEST=yellowwool`, the control leg refuses
  `chisel:legacy/yellow_wool`, the yellow legacy loot in the counterfactual, PASS lines;
  phase 10's cross-check moved `yellow_wool` -> `minecraft:dirt` (yellow is carried now).
  The family selftest announcements were aligned with the hosted template's marker
  contract - `(selftest: must fail) asserting ...` and `(selftest, must fail) asserting ...`
  for the generic leg - because the template requires that literal marker and the
  previous `(selftest: asserting ...)` wording made a correct inverted leg look failed
  (run 50160403899: the FAIL line and `EXIT:1` were right, the marker check was not).
  `tools/e2e-all.sh` gains the twenty-second leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.20, nineteen families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: nineteen families, 543 content files, the
  0.2.20 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50158502241** (`test/github-actions-chisel` @ `1f1317e`, push-triggered),
conclusion **failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `YELLOW_WOOL_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice20-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50158502241/`.

### The ladder (hosted, this slice)

Three runs: the red above, an intermediate full run whose e2e job was rejected by the
template's selftest-marker check (not a port failure), and the final green one.

1. Run **50160403899** (`test/github-actions-chisel` @ `884cb56`, dispatched with
   `-f selftest_name=yellowwool`): ladder **success** (fmt 0, clippy 0 warnings, 81 unit
   tests, package x2 byte-identical 195,639 B, check 0, fits 0) and the default e2e leg
   **PASS + `EXIT:0`**; the inverted leg printed
   `(selftest: asserting the chisel leaves minecraft:yellow_wool in place)` /
   `FAIL: vanilla yellow_wool became chisel:legacy/yellow_wool, expected minecraft:yellow_wool` /
   `EXIT:1` on all three attempts, but the workflow's marker check expects
   `(selftest: must fail)` literally, so the job concluded failure. Fixed in the harness
   (the marker alignment above), not by a branch one-liner that every `prepare` rewrites.
2. Final run **50168002388** (`test/github-actions-chisel` @ `68642fa`,
   `ROUTE_DECISION backend=github kind=full run=50168002388 runner_label=ubuntu-24.04`;
   `ROUTE_RATIONALE=GH queued: active 54 >= limit 20; Cloudflare ineligible (platform
   boundary); Sengi at capacity (8/8); Groundbox at capacity (5/4); CircleCI token
   invalid/suspended`): conclusion **success**.

| step | result (final run) |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 81 passed; 0 failed` / `EXIT:0` (baseline 78 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `5fea6e18...`) |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=yellowwool | `FAIL: vanilla yellow_wool became chisel:legacy/yellow_wool, expected minecraft:yellow_wool` + `EXIT:1` |

### Hosted proof

Exact lines from the final default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50168002388.log`):

```
== phase 0s: the yellow_wool family's variants place and read back ==
== phase 25: the yellow_wool group and family isolation ==
  minecraft:yellow_wool -> chisel:legacy/yellow_wool (chisel block items 0 -> 0)
  chisel:legacy/yellow_wool -> chisel:llama/yellow_wool
  chisel:llama/yellow_wool -> minecraft:yellow_wool
  minecraft:red_wool -> chisel:legacy/red_wool (the other wool family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50168002388.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:yellow_wool in place)
FAIL: vanilla yellow_wool became chisel:legacy/yellow_wool, expected minecraft:yellow_wool
EXIT:1
```

**The 0.2.19 package would fail every phase-25 assertion, by construction** (not re-run
against it): it carries no `chisel:legacy/yellow_wool` / `chisel:llama/yellow_wool`, so phase 0s's
`setblock` is refused (the control leg prints the message such a run gets -
`{"error":"unknown block name"}`) and phase 25 cannot convert. The `SELFTEST=yellowwool` leg is
the proof the assertion is alive on the new package (it fails there while every other phase
stays green). No screenshots: `tools/e2e.sh` takes none and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> see the report's gate table.

### Package (0.2.20)

`chisel.hmod` - **195,639 B**, SHA-256
`5fea6e18a34db33bdcd61a928c92c290c68c401a225b61c8ff28f6a5c12b18c6`, **551 entries**,
version-inside 0.2.20 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
(hosted `check` EXIT 0 with that sha, `fits --build 7ec3f5b` prints `made for`,
`verify-sdk-package.py chisel` 1/1).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| every earlier family (`andesite` 32, `blackstone` 1, `nether_brick` 3, the fifteen earlier wools 2 each) | **tested** - unchanged phases |
| **`yellow_wool` family, 2 variants** | **tested** - phase 0s (place/read back), phase 25 (walk, wrap, red cross-check), counterfactual (legacy loot), control refusal; `SELFTEST=yellowwool` flips phase 25 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the remaining material families | **not ported** - the slice boundary; the jar's blockstate census lists 46 more materials (smallest: `lapis_block`, 9 styles) |
| wool mineable tags | **not ported (upstream has none)** - 0 hits in all five tag files |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.20)

> **0.2.20 - the yellow_wool family.** Slice 20 adds the last coloured wool -
> `legacy` and `llama` on the `minecraft:yellow_wool` template - so the chisel walks
> yellow_wool -> legacy -> llama -> yellow_wool without crossing into another colour (red
> wool still converts in its own family). Every one of the 16 wool colours is now carried.
> Content: 543 files (+14); no mineable tag (the jar lists none). Version 0.2.20 (main head
> 0.2.19); pin unchanged at `7ec3f5b`. Same gaps: the remaining material families, the
> sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50168002388); single backend: no other backend tried (queue overflowed every backend - GH queued fallback per ROUTE_RATIONALE; no Circle pipeline created)

## Next slice

- Family: `lapis_block` (9 styles: `chunky`, `large_tile`, `masonry`, `ornate`, `ornatelayer`,
  `panel`, `panelclassic`, `smooth`, `zelda`), the smallest remaining family by the jar's
  blockstate census (the gap line: the remaining material families are not ported).
  Tier fit: `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to `minecraft:lapis_block`), with the `SELFTEST=lapis` leg flipping that one
  expectation to `EXIT:1`.

## Slice 21 - the lapis_block family (0.2.21)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice21-gate.log`: `lapis_block` (9 styles: `chunky`, `large_tile`,
  `masonry`, `ornate`, `ornatelayer`, `panel`, `panelclassic`, `smooth`, `zelda`), the smallest
  remaining family by the jar's blockstate census. Re-derived at the gate from the jar itself
  (65 materials, 46 remaining): the smallest remaining count is 9, held by exactly one
  material, `lapis_block` (next: `diamond_block` and `dirt` at 12) - the tail's proposal is
  confirmed. The dispatched brief's parity-coverage block still named `yellow_wool` (stale, it
  was slice 20's text); the brief's Goal, the notes tail and this re-derivation agree on
  `lapis_block`.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.20 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  195,639 B sha `5fea6e18...12b18c6` (= main's 0.2.20 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.20**; PR **#2797** (`Update chisel 0.2.20`,
  branch `submit/chisel-0.2.20`) is **MERGED** (2026-12-18T00:35:20Z, read via
  `gh pr view 2797 -R horizon-rust/horizon-mods --json state,mergedAt`); no open chisel PRs;
  **0.2.21 unused** (0 hits among main's version records, no open branch carries it). The brief
  was written while #2797 was still open; it merged before this gate, so main head is 0.2.20.
- Resume-check: standing hosted green run 50168002388 on the 0.2.20 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 81 tests
  (the 0.2.20 hosted unit log).
- Log: `../_shared/evidence/chisel/slice21-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:695-703`: `Reg("lapis_block", "<style>/lapis_block")` for
`chunky`, `large_tile`, `masonry`, `ornate`, `ornatelayer`, `panel`, `panelclassic`, `smooth`,
`zelda`, in that order. `EzReg.java:55-56` splits the style id (`individual[1]` is the
material), adds `minecraft:lapis_block` (`Registries.BLOCK.get`) to the group before the style
and copies its settings as the template, and `:79` adds the style; `VanillaChisel` has no lapis
entry, so the vanilla base is the group's only vanilla member. `ChiselGroupLookup` keeps the
first occurrence of a duplicate, so the group is `[minecraft:lapis_block, chunky, ...,
zelda]` (10). No style name holds `pillar`/`twist`, so all nine are plain blocks (no `axis`).
Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`../_shared/upstream/chisel`, deleted after these findings). The jar lists all nine styles in
`mineable/pickaxe` and in `needs_stone_tool` (the latter is not carried - see the coverage
table) and carries every input (blockstates, item definitions, item models, loot tables,
textures, lang).

### What changed

- `src/runtime.rs`: `LAPIS_BLOCK_FAMILY` (10) + `FAMILIES` now 20; 2 new tests (registration
  order; walk/wrap with a nether-brick cross-check). The family-count assert says 20.
- `src/lib.rs`: header + 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `lapis_block` family on template `minecraft:lapis_block`
  (pickaxe tag kept - the jar lists the nine styles there). Content 543 -> 606 files (+63:
  9 blockstates, 9 declarations, 9 loot tables, 9 item definitions, 9 item models, 9 block
  models, 9 textures); 0 removed, and among the 543 pre-slice files only `lang/en_us.json`,
  the creative tab and the pickaxe tag changed (`slice21-pre/post-hashes.txt`).
- `tools/e2e.sh`: phase 0t (the nine styles place/read back), phase 26 (vanilla -> chunky,
  ornate -> ornatelayer, zelda -> wrap, an andesite member still converts), `SELFTEST=lapis`,
  the control leg refuses `chisel:zelda/lapis_block`, the lapis loot in the counterfactual,
  creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the twenty-third leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.21, twenty families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty families, 606 content files, the 0.2.21
  receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50195529464** (`test/github-actions-chisel` @ `3253277`, push-triggered), conclusion
**failure**; its `unit.log` reads:

```
error[E0425]: cannot find value `LAPIS_BLOCK_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice21-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50195529464/`.

### The ladder (hosted, this slice)

Green run **50196842122** (`test/github-actions-chisel` @ `4be6093`; GitHub Actions, manual
template dispatch `-f selftest_name=lapis -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe at dispatch time said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (...; active 33 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 33/8); Groundbox fourth at capacity
(active 15/4); both ready at/over capacity -> groundbox lower utilization ratio 15/4)`), but
Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build + e2e
harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted). The prepare push had started its own
push-triggered run 50196674151, which the workflow concurrency group **cancelled** as the
manual dispatch superseded it.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 84 passed; 0 failed` / `EXIT:0` (baseline 81 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `069578fe...`) |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=lapis | `FAIL: vanilla lapis_block became chisel:chunky/lapis_block, expected minecraft:lapis_block` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50196842122.log`):

```
== phase 0t: the lapis_block family's variants place and read back ==
== phase 26: the lapis_block group and family isolation ==
  minecraft:lapis_block -> chisel:chunky/lapis_block (chisel block items 0 -> 0)
  chisel:ornate/lapis_block -> chisel:ornatelayer/lapis_block
  chisel:zelda/lapis_block -> minecraft:lapis_block
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50196842122.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:lapis_block in place)
FAIL: vanilla lapis_block became chisel:chunky/lapis_block, expected minecraft:lapis_block
EXIT:1
```

**The 0.2.20 package would fail every phase-26 assertion, by construction** (not re-run
against it): it carries no lapis styles, so phase 0t's `setblock` is refused (the control leg
prints the message such a run gets - `{"error":"unknown block name"}`) and phase 26 cannot
convert. The `SELFTEST=lapis` leg is the proof the assertion is alive on the new package (it
fails there while every other phase stays green). No screenshots: `tools/e2e.sh` takes none
and the run exported text-log artifacts only (no `e2e-shots` artifact), so no visual claim is
made. `check-e2e-logs.py chisel-e2e --strict` -> `logs=44 ok=44` (exit 0).

### Package (0.2.21)

`chisel.hmod` - **216,488 B**, SHA-256
`069578fe5ef3f92b4e8fd727df212b7cab550566a6fd43c281c171d7e65add5a`, version-inside 0.2.21 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` (hosted `check` EXIT 0 with
that sha, `fits --build 7ec3f5b` prints `made for`, `verify-sdk-package.py chisel` 1/1).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each) | **tested** - unchanged phases |
| **`lapis_block` family, 9 variants** | **tested** - phase 0t (place/read back), phase 26 (walk, wrap, andesite cross-check), counterfactual (chunky loot), control refusal; `SELFTEST=lapis` flips phase 26 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **80 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 45 more materials (smallest left: `diamond_block` and `dirt`, 12 styles) |
| `needs_stone_tool` tag (lists the nine lapis styles) | **not ported** - the port carries `mineable/pickaxe` only; a wooden pickaxe therefore still drops these blocks |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.21)

> **0.2.21 - the lapis_block family.** Slice 21 adds the smallest remaining family by the
> jar census - nine styles (`chunky`, `large_tile`, `masonry`, `ornate`, `ornatelayer`,
> `panel`, `panelclassic`, `smooth`, `zelda`) on the `minecraft:lapis_block` template - so
> vanilla lapis walks its nine styles and wraps back. Content: 606 files (+63); the nine
> styles join `mineable/pickaxe` (the jar lists them there). Version 0.2.21 (main head
> 0.2.20); pin unchanged at `7ec3f5b`. Same gaps: 80 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (manual template dispatch selftest_name=lapis runner_label=ubuntu-24.04; the route probe said groundbox but its free-plan 60-min per-job cap does not fit this harness); single backend: no other backend tried

## Next slice

- Family: `diamond_block` (12 styles: `bismuth`, `cells`, `crushed`, `embossed`, `four`,
  `fourornate`, `gem`, `ornatelayer`, `simple`, `space`, `spaceblack`, `zelda`; tied at 12 with
  `dirt`, and the alphabetical first of the two). Tier fit: `data` carry + the existing logic
  walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to `minecraft:diamond_block`), with the `SELFTEST=diamond` leg flipping that one
  expectation to `EXIT:1`.

## Slice 22 - the diamond_block family (0.2.22)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice22-gate.log`: `diamond_block` (12 styles: `bismuth`,
  `cells`, `crushed`, `embossed`, `four`, `fourornate`, `gem`, `ornatelayer`, `simple`,
  `space`, `spaceblack`, `zelda`; tied at 12 with `dirt`, and the alphabetical first of
  the two). Re-derived at the gate from the jar itself (65 materials, 45 remaining): the
  smallest remaining count is 12, held by exactly `diamond_block` and `dirt` - the tail's
  proposal is confirmed. The dispatched brief's parity-coverage block still named
  `yellow_wool` (stale, it was slice 20's text); the brief's Goal, the notes tail and this
  re-derivation agree on `diamond_block`.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.21 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  216,488 B sha `069578fe...65add5a` (= the 0.2.21 bytes on PR #2819's branch) -> **no
  recut** (already at pin).
- Merge state: registry `main` entry head **0.2.20**; PR **#2819** (`Update chisel 0.2.21`,
  branch `submit/chisel-0.2.21`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2819 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; **0.2.22 unused** (main 0.2.20, the one open PR 0.2.21); author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Resume-check: standing hosted green run 50196842122 on the 0.2.21 bytes; no in-flight
  work and no other live session on the port (no chisel process, no lock, no socket).
  Baseline 84 tests (slice 21 hosted unit log).
- Log: `../_shared/evidence/chisel/slice22-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:367-378`: `Reg("diamond_block", "<style>/diamond_block")`
for `bismuth`, `cells`, `crushed`, `embossed`, `four`, `fourornate`, `gem`,
`ornatelayer`, `simple`, `space`, `spaceblack`, `zelda`, in that order.
`EzReg.java:54-57` splits the style id (`individual[1]` is the material), adds
`minecraft:diamond_block` (`Registries.BLOCK.get`) to the group before the style and
copies its settings as the template, and `:79` adds the style; `VanillaChisel` has no
diamond entry, so the vanilla base is the group's only vanilla member. `ChiselGroupLookup`
keeps the first occurrence of a duplicate, so the group is `[minecraft:diamond_block,
bismuth, ..., zelda]` (13). No style name holds `pillar`/`twist`, so all twelve are plain
blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`../_shared/upstream/chisel`, deleted after these findings). The jar lists all twelve
styles in `mineable/pickaxe` and in `needs_iron_tool` (the latter is not carried - see the
coverage table) and carries every input (blockstates, item definitions, item models, loot
tables, textures, lang).

### What changed

- `src/runtime.rs`: `DIAMOND_BLOCK_FAMILY` (13) + `FAMILIES` now 21; 2 new tests (the
  registration order; walk/wrap with a lapis cross-check). The family-count assert says 21.
- `src/lib.rs`: header + 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `diamond_block` family on template `minecraft:diamond_block`
  (pickaxe tag kept - the jar lists the twelve styles there). Content 606 -> 696 files
  (+90: 12 blockstates, 12 declarations, 12 loot tables, 12 item definitions, 12 item
  models, 12 block models, 18 textures - the 12 base ones plus `_top`/`_bottom` for
  `embossed`, `gem` and `simple`); 0 removed, and among the 606 pre-slice files only
  `lang/en_us.json`, the creative tab and the pickaxe tag changed
  (`slice22-pre-hashes.txt` / `slice22-post-hashes.txt`).
- `tools/e2e.sh`: phase 0u (the twelve styles place/read back), phase 27 (vanilla ->
  bismuth, fourornate -> gem, zelda -> wrap, an andesite member still converts),
  `SELFTEST=diamond`, the control leg refuses `chisel:zelda/diamond_block`, the diamond
  loot in the counterfactual branch, creative-tab ids, PASS lines.
  `tools/e2e-all.sh` gains the twenty-fourth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.22, twenty-one families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-one families, 696 content files, the
  0.2.22 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50201780660** (`test/github-actions-chisel` @ `c80e389`, push-triggered),
conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `DIAMOND_BLOCK_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice22-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50201780660/`.

### The ladder (hosted, this slice)

Green run **50205991364** (`test/github-actions-chisel` @ `0229c2b`; GitHub Actions,
manual template dispatch `-f selftest_name=diamond -f runner_label=ubuntu-24.04`),
conclusion **success**. `ROUTE_DECISION backend=github kind=full run=50205991364
runner_label=ubuntu-24.04` - the route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 25 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 53/8); Groundbox fourth at capacity
(active 13/4); both ready at/over capacity -> groundbox lower utilization ratio 13/4)`),
but Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build +
e2e harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted). An earlier green run on the same source
(50203386401 @ `cf51c04`) delivered a package whose embedded README was the branch's
pre-sync copy; the docs commit (`0229c2b`) put the current README on the branch and the
run above rebuilt the delivered package from it.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.22` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 87 passed; 0 failed` / `EXIT:0` (baseline 84 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `74408f5d...`) |
| native build | `native-7ec3f5b-5e427f7e4eef built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=diamond | `FAIL: vanilla diamond_block became chisel:bismuth/diamond_block, expected minecraft:diamond_block` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50205991364.log`):

```
== phase 0u: the diamond_block family's variants place and read back ==
== phase 27: the diamond_block group and family isolation ==
  minecraft:diamond_block -> chisel:bismuth/diamond_block (chisel block items 0 -> 0)
  chisel:fourornate/diamond_block -> chisel:gem/diamond_block
  chisel:zelda/diamond_block -> minecraft:diamond_block
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50205991364.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:diamond_block in place)
FAIL: vanilla diamond_block became chisel:bismuth/diamond_block, expected minecraft:diamond_block
EXIT:1
```

**The 0.2.21 package would fail every phase-27 assertion, by construction** (not re-run
against it): it carries no diamond styles, so phase 0u's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 27 cannot convert. The `SELFTEST=diamond` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none and the run exported text-log artifacts only (no `e2e-shots`
artifact), so no visual claim is made. The counterfactual branch (e2e-all's second leg)
gained the diamond loot check but the hosted workflow runs only the default and inverted
legs, so it is wired, not run. `check-e2e-logs.py chisel-e2e --strict` -> `logs=48 ok=48`
(exit 0).

### Package (0.2.22)

`chisel.hmod` - **246,278 B**, SHA-256
`74408f5d74da4657c028f9cf790034ad9a8c16cc28cb94d3e81f5dc6289fd8b2`, version-inside 0.2.22 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` (hosted `check` EXIT 0
with that sha, `fits --build 7ec3f5b` prints `made for`, `verify-sdk-package.py chisel` 1/1).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-one earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9) | **tested** - unchanged phases |
| **`diamond_block` family, 12 variants** | **tested** - phase 0u (place/read back), phase 27 (walk, wrap, andesite cross-check), control refusal; `SELFTEST=diamond` flips phase 27 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **79 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 44 more materials (smallest left: `dirt`, 12 styles) |
| `needs_iron_tool` tag (lists the twelve diamond styles) | **not ported** - the port carries `mineable/pickaxe` only; a stone pickaxe therefore still drops these blocks |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.22)

> **0.2.22 - the diamond_block family.** Slice 22 adds the next smallest remaining family
> by the jar census - twelve styles (`bismuth`, `cells`, `crushed`, `embossed`, `four`,
> `fourornate`, `gem`, `ornatelayer`, `simple`, `space`, `spaceblack`, `zelda`) on the
> `minecraft:diamond_block` template - so vanilla diamond walks its twelve styles and
> wraps back. Content: 696 files (+90); the twelve styles join `mineable/pickaxe` (the jar
> lists them there). Version 0.2.22 (main head 0.2.20, the 0.2.21 PR #2819 still open);
> pin unchanged at `7ec3f5b`. Same gaps: 79 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50203386401 runner_label=ubuntu-24.04; route said groundbox, whose free-plan 60-min per-job cap does not fit this harness, so the runner label was pinned to GitHub-hosted); single backend: no other backend tried

## Next slice

- Family: `dirt` (12 styles: `bricks`, `bricks2`, `bricks3`, `chunky`, `cobble`, `happy`,
  `horizontal`, `layer`, `panel`, `reinforced`, `reinforcedcobble`, `vertical`; tied at 12
  with `diamond_block`, now carried, so it is the last of the two), the smallest remaining
  family by the jar's blockstate census. Tier fit: `data` carry + the existing logic walk,
  exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to `minecraft:dirt`), with the `SELFTEST=dirt` leg flipping that one expectation to
  `EXIT:1`.

## Slice 23 - the dirt family (0.2.23)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim: `dirt` (12 styles: `bricks`,
  `bricks2`, `bricks3`, `chunky`, `cobble`, `happy`, `horizontal`, `layer`, `panel`,
  `reinforced`, `reinforcedcobble`, `vertical`; tied at 12 with `diamond_block`, now carried,
  so it is the last of the two), the smallest remaining family by the jar's blockstate
  census. Re-derived at the gate from the jar itself (65 material segments in
  `assets/chisel/blockstates/`): `dirt` has exactly 12 blockstates, and no remaining material
  has fewer - after it the smallest is 14.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.22 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  246,278 B sha `74408f5d...9fd8b2` (the slice-22 bytes) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.22`,
  branch `submit/chisel-0.2.22`) is **OPEN, not merged**; no other open chisel PR;
  **0.2.23 unused** (main 0.2.21, the one open PR 0.2.22); author repo `AdLf0208/chisel_reborn`
  PUBLIC.
- Resume-check: standing hosted green run 50205991364 on the 0.2.22 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket). Baseline
  87 tests (slice 22's hosted unit log).
- Log: `../_shared/evidence/chisel/slice23-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:411-422`: `Reg("dirt", "<style>/dirt")` for `bricks`,
`bricks2`, `bricks3`, `chunky`, `cobble`, `happy`, `horizontal`, `layer`, `panel`,
`reinforced`, `reinforcedcobble`, `vertical`, in that order. `EzReg.java:55-57` splits the
style id (`individual[1]` is the material), adds `minecraft:dirt` (`Registries.BLOCK.get`)
to the group before the style and copies its settings as the template, and `:79` adds the
style; `VanillaChisel` has no dirt entry, so the vanilla base is the group's only vanilla
member. `ChiselGroupLookup` keeps the first occurrence of a duplicate, so the group is
`[minecraft:dirt, bricks, ..., vertical]` (13). No style name holds `pillar`/`twist`, so all
twelve are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`../_shared/upstream/chisel`, deleted after these findings). The jar lists all twelve
styles in `mineable/shovel` (not `mineable/pickaxe`) and in no `needs_*_tool` tag, and
carries every input (blockstates, item definitions, item models, loot tables, textures,
lang).

### What changed

- `src/runtime.rs`: `DIRT_FAMILY` (13) + `FAMILIES` now 22; 2 new tests (the registration
  order; walk/wrap with a diamond cross-check). The family-count assert says 22. The
  thirteen "a block outside every family" probes in the older tests moved from
  `minecraft:dirt` (now a family member) to `minecraft:gravel`, and the refusal list's dirt
  line became gravel.
- `src/lib.rs`: header names the twenty-second family; 1 glue test; the outside-family
  refusal probe moved from dirt to gravel. `dig()` unchanged.
- `tools/gen_content.py`: the `dirt` family on template `minecraft:dirt`, `pickaxe=False`
  (the jar lists the twelve styles in `mineable/shovel`). Content 696 -> 780 files (+84:
  12 blockstates, 12 declarations, 12 loot tables, 12 item definitions, 12 item models,
  12 block models, 12 textures); 0 removed, and among the 696 pre-slice files only
  `lang/en_us.json` and the creative tab changed - the pickaxe tag is byte-identical
  (`slice23-pre-hashes.txt` / `slice23-post-hashes.txt`).
- `tools/e2e.sh`: phase 0v (the twelve styles place/read back), phase 28 (vanilla ->
  bricks, bricks -> bricks2, vertical -> wrap, an andesite member still converts),
  `SELFTEST=dirt`, the control leg refuses `chisel:vertical/dirt`, the dirt bricks loot in
  the counterfactual branch, creative-tab ids, PASS lines; phases 3 and 10's outside-family
  block is `minecraft:gravel` now. `tools/e2e-all.sh` gains the twenty-fifth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.23, twenty-two families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-two families, 780 content files, the
  0.2.23 receipt.

### Red first (hosted)

Tests-only branch commit (the new tests - 2 runtime + 1 glue - with the const missing; no
implementation, content or harness change): run **50274587433** (`test/github-actions-chisel` @ `b103dba`,
push-triggered), conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `DIRT_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice23-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50274587433/`.

### The ladder (hosted, this slice)

Green run **50275977799** (`test/github-actions-chisel` @ `614f8fc`; GitHub Actions,
manual template dispatch `-f selftest_name=dirt -f runner_label=ubuntu-24.04`),
conclusion **success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 40 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 23/8); Groundbox fourth at capacity
(active 10/4); both ready at/over capacity -> groundbox lower utilization ratio 10/4)`),
but Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build +
e2e harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted). The README commit `614f8fc` was pushed to the
branch before the dispatch so the embedded README matches the package.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 90 passed; 0 failed` / `EXIT:0` (baseline 87 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `a7ecf8c1...`) |
| check | `chisel 0.2.23 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `7ec3f5b  made for` / `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=dirt | `FAIL: vanilla dirt became chisel:bricks/dirt, expected minecraft:dirt` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50275977799.log`):

```
== phase 0v: the dirt family's variants place and read back ==
== phase 28: the dirt group and family isolation ==
  minecraft:dirt -> chisel:bricks/dirt (chisel block items 0 -> 0)
  chisel:bricks/dirt -> chisel:bricks2/dirt
  chisel:vertical/dirt -> minecraft:dirt
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50275977799.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:dirt in place)
FAIL: vanilla dirt became chisel:bricks/dirt, expected minecraft:dirt
EXIT:1
```

**The 0.2.22 package would fail every phase-28 assertion, by construction** (not re-run
against it): it carries no dirt styles, so phase 0v's `setblock` is refused (the control
leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase 28
cannot convert. The `SELFTEST=dirt` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts
only (no `e2e-shots` artifact), so no visual claim is made. `check-e2e-logs.py chisel-e2e
--strict` -> `logs=50 ok=50` (exit 0).

### Package (0.2.23)

`chisel.hmod` - **274,111 B**, SHA-256
`a7ecf8c1a309f0813d2224d183bab879f5bc04a8fdd780de2f37562b7b8538ef`, version-inside 0.2.23 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50275977799` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-two earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12) | **tested** - unchanged phases (the outside-family probe is gravel now) |
| **`dirt` family, 12 variants** | **tested** - phase 0v (place/read back), phase 28 (walk, wrap, andesite cross-check), counterfactual (bricks loot), control refusal; `SELFTEST=dirt` flips phase 28 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **78 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 43 more material segments (smallest left: 14 styles, shared by `acacia_planks` and seven others) |
| `mineable/shovel` (lists the twelve dirt styles) | **not ported** - the port carries `mineable/pickaxe` only; any tool therefore still drops these blocks |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.23)

> **0.2.23 - the dirt family.** Slice 23 adds the last of the two smallest remaining
> families by the jar census - twelve styles (`bricks`, `bricks2`, `bricks3`, `chunky`,
> `cobble`, `happy`, `horizontal`, `layer`, `panel`, `reinforced`, `reinforcedcobble`,
> `vertical`) on the `minecraft:dirt` template - so vanilla dirt walks its twelve styles
> and wraps back. Content: 780 files (+84); the twelve styles join no carried tag (the jar
> lists them in `mineable/shovel`, not `pickaxe`). Version 0.2.23 (main head 0.2.21, the
> 0.2.22 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps: 78 material families,
> the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50275977799 runner_label=ubuntu-24.04; the route probe said groundbox, whose free-plan 60-min per-job cap does not fit this harness); single backend: no other backend tried

## Next slice

- Family: `acacia_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; 14 is the smallest
  remaining count, shared by eight materials, and it is the alphabetical first). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places the family's first style, digs it
  with the chisel and reads back the next group member by id (and the last style wrapping
  to `minecraft:acacia_planks`), with the `SELFTEST=acaciaplanks` leg flipping that one
  expectation to `EXIT:1`.

## Slice 24 - the acacia_planks family (0.2.24)

### Gate (this slice)

- Scoped goal: slice 23's `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice24-gate.log`: `acacia_planks` (14 styles: `braid`,
  `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
  `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`,
  `stacked`, `vertical`; 14 is the smallest remaining count, shared by eight materials,
  and it is the alphabetical first). Re-derived at the gate from the jar itself
  (65 material segments in `assets/chisel/blockstates/`, 43 remaining): the smallest
  remaining count is 14, shared by **9** materials (`acacia_planks`, `birch_planks`,
  `crimson_planks`, `dark_oak_planks`, `emerald_block`, `gold_block`, `jungle_planks`,
  `oak_planks`, `spruce_planks`); alphabetical first is `acacia_planks` - the tail's
  proposal is confirmed (the tail's "eight" counted one material fewer).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.23 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  274,111 B sha `a7ecf8c1...b8538ef` (= the 0.2.23 bytes on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.23`,
  branch `submit/chisel-0.2.22`, head `13df078a`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; **0.2.24 unused** (0 hits on `main` and on the open branch); author repo
  `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `614f8fc` at the gate.
- Resume-check: standing hosted green run 50275977799 on the 0.2.23 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket). Baseline
  90 tests (slice 23's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:10-23`: `Reg("acacia_planks", "<style>/acacia_planks")` for
`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
`encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`, `stacked`,
`vertical`, in that order. `EzReg.java:54-57` splits the style id (`individual[1]` is the
material), adds `minecraft:acacia_planks` (`Registries.BLOCK.get`) to the group before the
style and copies its settings as the template, and `:79` adds the style; `VanillaChisel` has
no acacia entry, so the vanilla base is the group's only vanilla member.
`ChiselGroupLookup` keeps the first occurrence of a duplicate, so the group is
`[minecraft:acacia_planks, braid, ..., vertical]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-upstream`, deleted after the findings were recorded). The jar lists
thirteen of the fourteen styles in `mineable/axe` and only `braid` in `mineable/pickaxe`
(the axe tag is not carried - see the coverage table), lists them in no `needs_*_tool`
tag, and carries every input (blockstates, item definitions, item/block models, loot
tables, textures, lang).

### What changed

- `src/runtime.rs`: `ACACIA_PLANKS_FAMILY` (15) + `FAMILIES` now 23; 2 new tests (the
  registration order; walk/wrap with a mid-group step, a dirt cross-check). The module
  header names the twenty-third family and the family-count assert says 23.
- `src/lib.rs`: header names the twenty-third family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `acacia_planks` family on template
  `minecraft:acacia_planks`. `Family.pickaxe` is now `bool | tuple[str, ...]` so a family
  can join the carried `mineable/pickaxe` tag with exactly the styles the jar lists there:
  `acacia_planks` passes `("braid",)` (the other thirteen are in `mineable/axe`, not
  carried). Content 780 -> 912 files (+132: 14 blockstates, 14 declarations, 14 loot
  tables, 14 item definitions, 14 item models, 30 block models, 32 textures); 0 removed,
  and among the 780 pre-slice files only `lang/en_us.json`, the creative tab and the
  pickaxe tag changed (`slice24-pre-hashes.txt` / `slice24-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0w (the fourteen styles place/read back), phase 29 (vanilla ->
  braid, crude_horizontal -> crude_paneling, vertical -> wrap, an andesite member still
  converts), `SELFTEST=acaciaplanks`, the control leg refuses
  `chisel:vertical/acacia_planks`, the acacia braid loot in the counterfactual, creative-tab
  ids, PASS lines. `tools/e2e-all.sh` gains the twenty-sixth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.24, twenty-three families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-three families, 912 content files, the
  0.2.24 receipt. The README was committed to the hosted test branch (`edbbe3e`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50280832383** (`test/github-actions-chisel` @ `4e775b3`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `ACACIA_PLANKS_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice24-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50280832383/`.

### The ladder (hosted, this slice)

Green run **50283588617** (`test/github-actions-chisel` @ `edbbe3e`; GitHub Actions, manual
template dispatch `-f selftest_name=acaciaplanks -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 41 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 25/8); Groundbox fourth at capacity
(active 11/4); both ready at/over capacity -> groundbox lower utilization ratio 11/4)`), but
Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build + e2e
harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted). The prepare push run 50283431933 was cancelled
before this dispatch.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 93 passed; 0 failed` / `EXIT:0` (baseline 90 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `91fb3931...`) |
| check | `chisel 0.2.24 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=acaciaplanks | `FAIL: vanilla acacia_planks became chisel:braid/acacia_planks, expected minecraft:acacia_planks` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50283588617.log`):

```
== phase 0w: the acacia_planks family's variants place and read back ==
== phase 29: the acacia_planks group and family isolation ==
  minecraft:acacia_planks -> chisel:braid/acacia_planks (chisel block items 0 -> 0)
  chisel:crude_horizontal/acacia_planks -> chisel:crude_paneling/acacia_planks
  chisel:vertical/acacia_planks -> minecraft:acacia_planks
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50283588617.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:acacia_planks in place)
FAIL: vanilla acacia_planks became chisel:braid/acacia_planks, expected minecraft:acacia_planks
EXIT:1
```

**The 0.2.23 package would fail every phase-29 assertion, by construction** (not re-run
against it): it carries no acacia-plank styles, so phase 0w's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase
29 cannot convert. The `SELFTEST=acaciaplanks` leg is the proof the assertion is alive on the
new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts
only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=52 ok=52` (exit 0).

### Package (0.2.24)

`chisel.hmod` - **329,109 B**, SHA-256
`91fb393160f6cc84f1e81fc83d261e021ddaf0aaeb9e3dcc317143f824a7cb16`, **920 entries**,
version-inside 0.2.24 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50283588617` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-three earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12) | **tested** - unchanged phases |
| **`acacia_planks` family, 14 variants** | **tested** - phase 0w (place/read back), phase 29 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=acaciaplanks` flips phase 29 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **77 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 42 more material segments (smallest left: 14, shared by 8 materials) |
| `mineable/axe` (lists thirteen of the fourteen acacia styles) | **not ported** - the port carries `mineable/pickaxe` only; `braid/acacia_planks` *is* in the carried pickaxe tag (the jar lists it there) |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.24)

> **0.2.24 - the acacia_planks family.** Slice 24 adds the next smallest family by the jar
> census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
> `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
> `shipping_crate`, `smooth`, `stacked`, `vertical`) on the `minecraft:acacia_planks`
> template - so vanilla acacia planks walk their fourteen styles and wrap back. Content:
> 912 files (+132); `braid/acacia_planks` joins `mineable/pickaxe` (the only acacia style the
> jar lists there; the other thirteen are in `mineable/axe`, not carried). Version 0.2.24
> (main head 0.2.21, the 0.2.23 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps:
> 77 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50283588617 runner_label=ubuntu-24.04; the route probe said groundbox, whose free-plan 60-min per-job cap does not fit this harness); single backend: no other backend tried

## Next slice

- Family: `birch_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; the alphabetical next of
  the eight remaining materials tied at 14). Tier fit: `data` carry + the existing logic
  walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/birch_planks`, digs it
  with the chisel and reads back `chisel:crude_horizontal/birch_planks` by id (and
  `chisel:vertical/birch_planks` wrapping to `minecraft:birch_planks`), with the
  `SELFTEST=birchplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 25 - the birch_planks family (0.2.25)

### Gate (this slice)

- Scoped goal: slice 24's `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice25-gate.log`: `birch_planks` (14 styles: `braid`,
  `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
  `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`,
  `stacked`, `vertical`; the alphabetical next of the eight remaining materials tied at 14).
  Re-derived at the gate from the jar itself (`assets/chisel/blockstates/`: 65 material
  segments, 24 carried including birch, 41 remaining): the smallest remaining count is 14,
  shared by 7 materials after this slice (`crimson_planks`, `dark_oak_planks`,
  `emerald_block`, `gold_block`, `jungle_planks`, `oak_planks`, `spruce_planks`) -
  alphabetical first is `birch_planks`, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.24 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  329,109 B sha `91fb3931...a7cb16` (= the 0.2.24 bytes on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.24`,
  branch `submit/chisel-0.2.22`, head `cd8133fd`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; the fork branch lists 0.2.24 as newest, so **0.2.25 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `edbbe3e` at the gate.
- Resume-check: standing hosted green run 50283588617 on the 0.2.24 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket). Baseline
  93 tests (slice 24's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:56-69`: `Reg("birch_planks", "<style>/birch_planks")` for
`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
`encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`, `stacked`,
`vertical`, in that order. `EzReg.java:55-57` splits the style id (`individual[1]` is the
material), adds `minecraft:birch_planks` (`Registries.BLOCK.get`) to the group before the
style and copies its settings as the template, and `:79` adds the style; `VanillaChisel` has
no birch entry, so the vanilla base is the group's only vanilla member.
`ChiselGroupLookup` keeps the first occurrence of a duplicate, so the group is
`[minecraft:birch_planks, braid, ..., vertical]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-upstream`, deleted after the findings were recorded). The jar lists
all fourteen styles in `mineable/axe` and none in `mineable/pickaxe` (the axe tag is not
carried - see the coverage table), lists them in no `needs_*_tool` tag, and carries every
input (blockstates, item definitions, item/block models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `BIRCH_PLANKS_FAMILY` (15) + `FAMILIES` now 24; 2 new tests (the
  registration order; walk/wrap with a mid-group step, an acacia cross-check). The module
  header names the twenty-fourth family and the family-count assert says 24.
- `src/lib.rs`: header names the twenty-fourth family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `birch_planks` family on template
  `minecraft:birch_planks`, `pickaxe=False` (the jar lists no birch style in
  `mineable/pickaxe`). Content 912 -> 1061 files (+149: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 38 block models, 41 block textures); 0
  removed, and among the 912 pre-slice files only `lang/en_us.json` and the creative tab
  changed - the pickaxe tag is byte-identical (`slice25-pre-hashes.txt` /
  `slice25-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0x (the fourteen styles place/read back), phase 30 (vanilla ->
  braid, crude_horizontal -> crude_paneling, vertical -> wrap, an andesite member still
  converts), `SELFTEST=birchplanks`, the control leg refuses
  `chisel:vertical/birch_planks`, the birch braid loot in the counterfactual, creative-tab
  ids, PASS lines. `tools/e2e-all.sh` gains the twenty-seventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.25, twenty-four families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-four families, 1061 content files,
  the 0.2.25 receipt. The README was committed to the hosted test branch (`1475b4a`) with
  the workflow's inverted-leg default set to `SELFTEST=birchplanks` before the final
  dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50293642067** (`test/github-actions-chisel` @ `75a7f3f`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `BIRCH_PLANKS_FAMILY` in this scope
help: a constant with a similar name exists: `ACACIA_PLANKS_FAMILY`
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice25-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50293642067/`.

### The ladder (hosted, this slice)

Green run **50295379081** (`test/github-actions-chisel` @ `1475b4a`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full override=--backend (route said groundbox)`), conclusion
**success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 96 passed; 0 failed` / `EXIT:0` (baseline 93 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `12c87f732946200ff90b7c05c46eb4926b17ac96f41820891e6379b19e557e66`) |
| check | `chisel 0.2.25 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=birchplanks | `FAIL: vanilla birch_planks became chisel:braid/birch_planks, expected minecraft:birch_planks` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50295379081.log`):

```
== phase 0x: the birch_planks family's variants place and read back ==
== phase 30: the birch_planks group and family isolation ==
  minecraft:birch_planks -> chisel:braid/birch_planks (chisel block items 0 -> 0)
  chisel:crude_horizontal/birch_planks -> chisel:crude_paneling/birch_planks
  chisel:vertical/birch_planks -> minecraft:birch_planks
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50295379081.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:birch_planks in place)
FAIL: vanilla birch_planks became chisel:braid/birch_planks, expected minecraft:birch_planks
EXIT:1
```

**The 0.2.24 package would fail every phase-30 assertion, by construction** (not re-run
against it): it carries no birch-plank styles, so phase 0x's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 30 cannot convert. The `SELFTEST=birchplanks` leg is the proof the assertion is alive
on the new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts
only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=54 ok=54` (exit 0).

### Package (0.2.25)

`chisel.hmod` - **394,189 B**, SHA-256
`12c87f732946200ff90b7c05c46eb4926b17ac96f41820891e6379b19e557e66`, **1069 entries**, version-inside 0.2.25 at pin `7ec3f5b...`,
deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50295379081`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha,
`CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-four earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14) | **tested** - unchanged phases |
| **`birch_planks` family, 14 variants** | **tested** - phase 0x (place/read back), phase 30 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=birchplanks` flips phase 30 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **41 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 41 more material segments (smallest left: 14, shared by 7 materials) |
| `mineable/axe` (lists all fourteen birch styles) | **not ported** - the port carries `mineable/pickaxe` only; no birch style is in the jar's pickaxe tag, so the carried tag is unchanged |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.25)

> **0.2.25 - the birch_planks family.** Slice 25 adds the next smallest family by the jar
> census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
> `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
> `shipping_crate`, `smooth`, `stacked`, `vertical`) on the `minecraft:birch_planks`
> template - so vanilla birch planks walk their fourteen styles and wrap back. Content:
> 1061 files (+149); no birch style joins `mineable/pickaxe` (all fourteen are in
> `mineable/axe`, not carried). Version 0.2.25 (main head 0.2.21, the 0.2.24 PR #2829 still
> open); pin unchanged at `7ec3f5b`. Same gaps: 41 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend run=50295379081 runner_label=ubuntu-24.04; the route probe said groundbox at capacity); single backend: no other backend tried

## Next slice

- Family: `crimson_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; the alphabetical first of
  the 7 remaining materials tied at 14). Tier fit: `data` carry + the existing logic walk,
  exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/crimson_planks`, digs it
  with the chisel and reads back `chisel:crude_horizontal/crimson_planks` by id (and
  `chisel:vertical/crimson_planks` wrapping to `minecraft:crimson_planks`), with the
  `SELFTEST=crimsonplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 26 - the crimson_planks family (0.2.26)

### Gate (this slice)

- Scoped goal: slice 25's `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice26-gate.log`: `crimson_planks` (14 styles: `braid`,
  `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
  `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`,
  `stacked`, `vertical`; the alphabetical first of the 7 remaining materials tied at 14).
  Re-derived at the gate from the jar itself (`assets/chisel/blockstates/`: 65 material
  segments, 24 carried, 41 remaining): the smallest remaining count is 14, shared by
  **7** materials (`crimson_planks`, `dark_oak_planks`, `emerald_block`, `gold_block`,
  `jungle_planks`, `oak_planks`, `spruce_planks`) - alphabetical first is
  `crimson_planks`, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.25 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  394,189 B sha `12c87f73...e557e66` (= the 0.2.25 bytes on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.25`,
  branch `submit/chisel-0.2.22`, head `6d192062`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other
  open chisel PR; **0.2.26 unused**; author repo `AdLf0208/chisel_reborn` PUBLIC,
  `test/github-actions-chisel` at `1475b4a` at the gate.
- Resume-check: standing hosted green run 50295379081 on the 0.2.25 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket). Baseline
  96 tests (slice 25's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:270-283`: `Reg("crimson_planks", "<style>/crimson_planks")`
for `braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`,
`encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`,
`smooth`, `stacked`, `vertical`, in that order. `EzReg.java:55-57` splits the style id
(`individual[1]` is the material), adds `minecraft:crimson_planks` (`Registries.BLOCK.get`)
to the group before the style and copies its settings as the template, and `:79` adds the
style; `VanillaChisel` has no crimson entry, so the vanilla base is the group's only
vanilla member. `ChiselGroupLookup` keeps the first occurrence of a duplicate, so the group
is `[minecraft:crimson_planks, braid, ..., vertical]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from the raw upstream source (the same
read-only source analysis the earlier slices recorded; no clone kept). The jar lists all
fourteen styles in `mineable/axe` and none in `mineable/pickaxe` (the axe tag is not
carried - see the coverage table), lists them in no `needs_*_tool` tag, and carries every
input (blockstates, item definitions, item/block models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `CRIMSON_PLANKS_FAMILY` (15) + `FAMILIES` now 25; 2 new tests (the
  registration order; walk/wrap with a mid-group step, a birch cross-check). The module
  header names the twenty-fifth family and the family-count assert says 25.
- `src/lib.rs`: header names the twenty-fifth family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `crimson_planks` family on template
  `minecraft:crimson_planks`, `pickaxe=False` (the jar lists no crimson style in
  `mineable/pickaxe`). Content 1061 -> 1210 files (+149: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 38 block models, 41 block
  textures); 0 removed, and among the 1061 pre-slice files only `lang/en_us.json` and the
  creative tab changed - the pickaxe tag is byte-identical (`slice26-pre-hashes.txt` /
  `slice26-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0y (the fourteen styles place/read back), phase 31 (vanilla ->
  braid, crude_horizontal -> crude_paneling, vertical -> wrap, an andesite member still
  converts), `SELFTEST=crimsonplanks`, the control leg refuses
  `chisel:vertical/crimson_planks`, the crimson braid loot in the counterfactual,
  creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the twenty-eighth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.26, twenty-five families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-five families, 1210 content files,
  the 0.2.26 receipt. The README was committed to the hosted test branch (`56d6327`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50299204774** (`test/github-actions-chisel` @ `6ec1f7d`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `CRIMSON_PLANKS_FAMILY` in this scope
help: a constant with a similar name exists: `BIRCH_PLANKS_FAMILY`
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice26-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50299204774/`.

### The ladder (hosted, this slice)

Green run **50300613805** (`test/github-actions-chisel` @ `22406c4`; GitHub Actions,
`ROUTE_DECISION backend=github kind=full override=--backend (route said groundbox)`), and
the named-selftest run **50302319865** (same branch/sha, manual
`gh workflow run test-pipeline.yml -f selftest_name=crimsonplanks -f runner_label=ubuntu-24.04`),
both conclusion **success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 36 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 38/8); Groundbox fourth at capacity
(active 15/4); both ready at/over capacity -> groundbox lower utilization ratio 15/4)`), but
Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build + e2e
harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`--backend github` (GitHub-hosted `ubuntu-24.04`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 99 passed; 0 failed` / `EXIT:0` (baseline 96 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `7c7d8690...`) |
| check | `chisel 0.2.26 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (both runs) |
| e2e inverted SELFTEST=1 (50300613805) | `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1` |
| e2e inverted SELFTEST=crimsonplanks (50302319865) | `FAIL: vanilla crimson_planks became chisel:braid/crimson_planks, expected minecraft:crimson_planks` + `EXIT:1` |

The first dispatch's inverted leg used the template input's own `default: "1"` (the
workflow's `SELFTEST_NAME` fallback never applies when the input has a default), so the
named crimson inversion was dispatched explicitly and is run 50302319865.

### Hosted proof

Exact lines from the default leg of run 50302319865 (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50302319865.log`):

```
== phase 0y: the crimson_planks family's variants place and read back ==
== phase 31: the crimson_planks group and family isolation ==
  minecraft:crimson_planks -> chisel:braid/crimson_planks (chisel block items 0 -> 0)
  chisel:crude_horizontal/crimson_planks -> chisel:crude_paneling/crimson_planks
  chisel:vertical/crimson_planks -> minecraft:crimson_planks
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
EXIT:0
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50302319865.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:crimson_planks in place)
FAIL: vanilla crimson_planks became chisel:braid/crimson_planks, expected minecraft:crimson_planks
EXIT:1
```

**The 0.2.25 package would fail every phase-31 assertion, by construction** (not re-run
against it): it carries no crimson-plank styles, so phase 0y's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 31 cannot convert. The `SELFTEST=crimsonplanks` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green). No
screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.26)

`chisel.hmod` - **461,725 B**, SHA-256
`7c7d86907e0e404599731171c398fecb4f17599f61a8a0d830d38f7254e17427`, **1218 entries**,
version-inside 0.2.26 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50300613805` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`package-deployed.txt` records the same sha/size; run 50302319865 rebuilt the identical
bytes and its mirror deployed the same sha again).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-five earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14) | **tested** - unchanged phases |
| **`crimson_planks` family, 14 variants** | **tested** - phase 0y (place/read back), phase 31 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=crimsonplanks` flips phase 31 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **40 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 40 more material segments (smallest left: 14, shared by 6 materials) |
| `mineable/axe` (lists all fourteen crimson styles) | **not ported** - the port carries `mineable/pickaxe` only; no crimson style is in the jar's pickaxe tag, so the carried tag is unchanged |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.26)

> **0.2.26 - the crimson_planks family.** Slice 26 adds the next smallest family by the jar
> census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
> `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
> `shipping_crate`, `smooth`, `stacked`, `vertical`) on the `minecraft:crimson_planks`
> template - so vanilla crimson planks walk their fourteen styles and wrap back. Content:
> 1210 files (+149); no crimson style joins `mineable/pickaxe` (all fourteen are in
> `mineable/axe`, not carried). Version 0.2.26 (main head 0.2.21, the 0.2.25 PR #2829 still
> open); pin unchanged at `7ec3f5b`. Same gaps: 40 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend run=50300613805 runner_label=ubuntu-24.04; the named SELFTEST=crimsonplanks leg is manual dispatch run 50302319865 on the same branch/sha; the route probe said groundbox, whose free-plan 60-min per-job cap does not fit this harness); single backend: no other backend tried

## Next slice

- Family: `dark_oak_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; the alphabetical next of
  the 6 remaining materials tied at 14). Tier fit: `data` carry + the existing logic
  walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/dark_oak_planks`, digs
  it with the chisel and reads back `chisel:crude_horizontal/dark_oak_planks` by id (and
  `chisel:vertical/dark_oak_planks` wrapping to `minecraft:dark_oak_planks`), with the
  `SELFTEST=darkoakplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 27 - the dark_oak_planks family (0.2.27)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice27-gate.log`: `dark_oak_planks` (14 styles), the
  alphabetical next of the 6 remaining materials tied at 14. Re-derived at the gate from
  the jar itself (`assets/chisel/blockstates/`: 65 material segments, 25 carried, 40
  remaining): the smallest remaining count is 14, shared by 6 materials
  (`dark_oak_planks`, `emerald_block`, `gold_block`, `jungle_planks`, `oak_planks`,
  `spruce_planks`) - alphabetical first is `dark_oak_planks`, so the tail's proposal is
  confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.26 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  461,725 B sha `7c7d8690...4e17427` (= the 0.2.26 record on PR #2829's branch) -> **no
  recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.26`,
  branch `submit/chisel-0.2.22`, head `4a646aa9`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other
  open chisel PR; the PR's newest record is 0.2.26, so **0.2.27 is unused** (0 hits on
  `main` and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC, branch
  `test/github-actions-chisel` at `22406c4` at the gate.
- Resume-check: standing hosted green run 50302319865 on the 0.2.26 bytes; no in-flight
  work and no other live session on the port (no chisel process, no lock, no socket).
  Baseline 99 tests (slice 26 hosted unit log).
- Log: `../_shared/evidence/chisel/slice27-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:318-331`: `Reg("dark_oak_planks", "<style>/dark_oak_planks")`
for `braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`,
`encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`,
`smooth`, `stacked`, `vertical`, in that order (the line numbers are the Java file's own;
the source was read at tag `1.21.1-2.0.1`, `b399d0f218acae743321d64604fb378c6c7b791c`, via
the raw upstream file - the same read-only source analysis the earlier slices recorded, no
clone kept). `EzReg.java:55-57` splits the style id (`individual[1]` is the material), adds
`minecraft:dark_oak_planks` (`Registries.BLOCK.get`) to the group before the style and
copies its settings as the template, and `:79` adds the style; `VanillaChisel` has no
dark-oak entry, so the vanilla base is the group's only vanilla member.
`ChiselGroupLookup` keeps the first occurrence of a duplicate, so the group is
`[minecraft:dark_oak_planks, braid, ..., vertical]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). The jar lists all fourteen
styles in `mineable/axe` and none in `mineable/pickaxe`, `mineable/shovel`,
`needs_iron_tool` or `needs_stone_tool` (0 hits in each; the axe tag is not carried - see
the coverage table), and carries every input (blockstates, item definitions, item/block
models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `DARK_OAK_PLANKS_FAMILY` (15) + `FAMILIES` now 26; 2 new tests (the
  registration order; walk/wrap with a crimson cross-check). The module header names the
  twenty-sixth family and the family-count assert says 26.
- `src/lib.rs`: header names the twenty-sixth family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `dark_oak_planks` family on template
  `minecraft:dark_oak_planks`, `pickaxe=False` (the jar lists no dark-oak style in
  `mineable/pickaxe`). Content 1210 -> 1359 files (+149: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 38 block models, 41 block
  textures); 0 removed, and among the 1210 pre-slice files only `lang/en_us.json` and the
  creative tab changed - the pickaxe tag is byte-identical (`slice27-pre-hashes.txt` /
  `slice27-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z (the fourteen styles place/read back), phase 32 (vanilla ->
  braid, crude_horizontal -> crude_paneling, vertical -> wrap, an andesite member still
  converts), `SELFTEST=darkoakplanks`, the control leg refuses
  `chisel:vertical/dark_oak_planks`, the dark-oak braid loot in the counterfactual,
  creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the twenty-ninth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.27, twenty-six families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-six families, 1359 content files,
  the 0.2.27 receipt. The README was committed to the hosted test branch (`0b7beef`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50306710206** (`test/github-actions-chisel` @ `6cc63f1`, push-triggered),
conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `DARK_OAK_PLANKS_FAMILY` in this scope
help: a constant with a similar name exists: `ACACIA_PLANKS_FAMILY`
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice27-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50306710206/`.

### The ladder (hosted, this slice)

Green run **50308191256** (`test/github-actions-chisel` @ `0b7beef`; GitHub Actions,
manual template dispatch `-f selftest_name=darkoakplanks -f runner_label=ubuntu-24.04`),
conclusion **success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 48 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 33/8); Groundbox fourth at capacity
(active 13/4); both ready at/over capacity -> groundbox lower utilization ratio 13/4)`),
but Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build +
e2e harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.27` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 102 passed; 0 failed` / `EXIT:0` (baseline 99 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `9562f460...`) |
| check | `chisel 0.2.27 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `7ec3f5b  made for` / `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=darkoakplanks | `FAIL: vanilla dark_oak_planks became chisel:braid/dark_oak_planks, expected minecraft:dark_oak_planks` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50308191256.log`):

```
== phase 0z: the dark_oak_planks family's variants place and read back ==
== phase 32: the dark_oak_planks group and family isolation ==
  minecraft:dark_oak_planks -> chisel:braid/dark_oak_planks (chisel block items 0 -> 0)
  chisel:crude_horizontal/dark_oak_planks -> chisel:crude_paneling/dark_oak_planks
  chisel:vertical/dark_oak_planks -> minecraft:dark_oak_planks
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50308191256.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:dark_oak_planks in place)
FAIL: vanilla dark_oak_planks became chisel:braid/dark_oak_planks, expected minecraft:dark_oak_planks
EXIT:1
```

**The 0.2.26 package would fail every phase-32 assertion, by construction** (not re-run
against it): it carries no dark-oak-planks styles, so phase 0z's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`)
and phase 32 cannot convert. The `SELFTEST=darkoakplanks` leg is the proof the assertion
is alive on the new package (it fails there while every other phase stays green). No
screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.27)

`chisel.hmod` - **525,141 B**, SHA-256
`9562f460bb63f25e1a7d4d727820db25af694ceb260b38e2dcbc2523e50cdbea`, **1367 entries**,
version-inside 0.2.27 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh
mirror` from the `hmod-package-50308191256` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-five earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14) | **tested** - unchanged phases |
| **`dark_oak_planks` family, 14 variants** | **tested** - phase 0z (place/read back), phase 32 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=darkoakplanks` flips phase 32 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **39 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 39 more material segments (smallest left: 14, shared by 5 materials) |
| `mineable/axe` (lists all fourteen dark-oak styles) | **not ported** - the port carries `mineable/pickaxe` only; no dark-oak style is in the jar's pickaxe tag, so the carried tag is unchanged |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.27)

> **0.2.27 - the dark_oak_planks family.** Slice 27 adds the next smallest family by the
> jar census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`,
> `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
> `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`) on the
> `minecraft:dark_oak_planks` template - so vanilla dark oak planks walk their fourteen
> styles and wrap back. Content: 1359 files (+149); no dark-oak style joins
> `mineable/pickaxe` (all fourteen are in `mineable/axe`, not carried). Version 0.2.27
> (main head 0.2.21, the 0.2.26 PR #2829 still open); pin unchanged at `7ec3f5b`. Same
> gaps: 39 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50308191256 runner_label=ubuntu-24.04; the route probe said groundbox, whose free-plan 60-min per-job cap does not fit this harness, so the manual dispatch pinned the GitHub-hosted runner); single backend: no other backend tried

## Next slice

- Family: `emerald_block` (14 styles: `bismuth`, `cells`, `chunky`, `circular`, `four`,
  `fourornate`, `goldborder`, `masonry`, `ornate`, `panel`, `panelclassic`, `prism`,
  `smooth`, `zelda`; the alphabetical first of the 5 remaining materials tied at 14:
  emerald_block, gold_block, jungle_planks, oak_planks, spruce_planks). Tier fit: `data`
  carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:bismuth/emerald_block`, digs
  it with the chisel and reads back `chisel:cells/emerald_block` by id (and
  `chisel:zelda/emerald_block` wrapping to `minecraft:emerald_block`), with the
  `SELFTEST=emerald` leg flipping that one expectation to `EXIT:1`.

## Slice 28 - the emerald_block family (0.2.28)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice28-gate.log`: `emerald_block` (14 styles), the
  alphabetical first of the 5 remaining materials tied at 14. Re-derived at the gate from
  the jar itself (`assets/chisel/blockstates/`: 65 material segments, 26 carried, 39
  remaining): the smallest remaining count is 14, shared by 5 materials (`emerald_block`,
  `gold_block`, `jungle_planks`, `oak_planks`, `spruce_planks`) - alphabetical first is
  `emerald_block`, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.27 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  525,141 B sha `9562f460...0cdbea` (= the 0.2.27 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.27`,
  branch `submit/chisel-0.2.22`, head `9860268c` in fork `AdLf0208/horizon-mods`) is
  **OPEN, not merged** (`mergedAt: null`); no other open chisel PR; the head's newest record
  is 0.2.27, so **0.2.28 is unused** (0 hits on `main` and on the head); author repo
  `AdLf0208/chisel_reborn` PUBLIC, branch `test/github-actions-chisel` at `0b7beef` at the gate.
- Resume-check: standing hosted green run 50308191256 on the 0.2.27 bytes; no in-flight
  work and no other live session on the port. Baseline 102 tests (slice 27 hosted unit log).
- Log: `../_shared/evidence/chisel/slice28-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:423-436`: `Reg("emerald_block", "<style>/emerald_block")`
for `bismuth`, `cells`, `chunky`, `circular`, `four`, `fourornate`, `goldborder`,
`masonry`, `ornate`, `panel`, `panelclassic`, `prism`, `smooth`, `zelda`, in that order (the
line numbers are the Java file's own; the source was read at tag `1.21.1-2.0.1`,
`b399d0f218acae743321d64604fb378c6c7b791c`, via the raw upstream file - the same read-only
source analysis the earlier slices recorded, no clone kept). `EzReg.java` splits the style
id (`individual[1]` is the material), adds `minecraft:emerald_block`
(`Registries.BLOCK.get`) to the group before the style and copies its settings as the
template; `VanillaChisel` has no emerald entry, so the group is
`[minecraft:emerald_block, bismuth, ..., zelda]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). The jar lists all fourteen
styles in `mineable/pickaxe` and in `needs_iron_tool` (not carried), none in
`mineable/axe` or `needs_stone_tool`, and no recipe names an emerald style; the jar
carries every input (blockstates, item definitions, item/block models, loot tables,
textures, lang).

### What changed

- `src/runtime.rs`: `EMERALD_BLOCK_FAMILY` (15) + `FAMILIES` now 27; 2 new tests (the
  registration order; walk/wrap with a dark-oak cross-check). The module header names the
  family and the family-count assert says 27.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `emerald_block` family on template
  `minecraft:emerald_block`, `pickaxe=True` (the jar lists all fourteen styles in
  `mineable/pickaxe`). Content 1359 -> 1457 files (+98: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 14 block models, 14 block
  textures); 0 removed, and among the 1359 pre-slice files only `lang/en_us.json`, the
  creative tab and the pickaxe tag changed (the tag gains the fourteen emerald ids)
  (`slice28-pre-hashes.txt` / `slice28-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z2 (the fourteen styles place/read back), phase 33 (vanilla ->
  bismuth, cells -> chunky, zelda -> wrap, an andesite member still converts),
  `SELFTEST=emerald`, the control leg refuses `chisel:zelda/emerald_block`, the emerald
  bismuth loot in the counterfactual, creative-tab ids, PASS lines. `tools/e2e-all.sh`
  gains the thirtieth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.28, twenty-seven families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-seven families, 1457 content files,
  the 0.2.28 receipt. The README was committed to the hosted test branch (`74105f1`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation or content change): run
**50315535502** (`test/github-actions-chisel` @ `4f198b0`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `EMERALD_BLOCK_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice28-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50315535502/`.

### The ladder (hosted, this slice)

Green run **50368560841** (`test/github-actions-chisel` @ `74105f1`; GitHub Actions,
manual template dispatch `-f selftest_name=emerald -f runner_label=ubuntu-24.04`),
conclusion **success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 90 >= limit 20; Cloudflare ineligible
(platform boundary); Sengi third at capacity (active 20/8); Groundbox fourth at capacity
(active 8/4); both ready at/over capacity -> groundbox lower utilization ratio 8/4)`),
but Groundbox's free-plan 60-minute per-job cap does not fit this port's native-build +
e2e harness (the pipeline doc's own rule for >50-minute harnesses), so the dispatch pinned
`runner_label=ubuntu-24.04` (GitHub-hosted).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 105 passed; 0 failed` / `EXIT:0` (baseline 102 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `5c4f8ffe...`) |
| check | `chisel 0.2.28 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `EXIT:0` |
| fits | `7ec3f5b  made for` / `EXIT:0` |
| native build | `native-7ec3f5b-26e558effc87 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=emerald | `FAIL: vanilla emerald_block became chisel:bismuth/emerald_block, expected minecraft:emerald_block` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50368560841.log`):

```
== phase 0z2: the emerald_block family's variants place and read back ==
== phase 33: the emerald_block group and family isolation ==
  minecraft:emerald_block -> chisel:bismuth/emerald_block (chisel block items 0 -> 0)
  chisel:cells/emerald_block -> chisel:chunky/emerald_block
  chisel:zelda/emerald_block -> minecraft:emerald_block
  chisel:braid/andesite -> chisel:chaotic_bricks/andesite (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50368560841.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:emerald_block in place)
FAIL: vanilla emerald_block became chisel:bismuth/emerald_block, expected minecraft:emerald_block
EXIT:1
```

**The 0.2.27 package would fail every phase-33 assertion, by construction** (not re-run
against it): it carries no emerald-block styles, so phase 0z2's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 33 cannot convert. The `SELFTEST=emerald` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts
only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.28)

`chisel.hmod` - **559,496 B**, SHA-256
`5c4f8ffe436e625bc7fa4971c71b7e89ffa7a01b8f8bbb8fa128074da7e7fdab`, **1465 entries**,
version-inside 0.2.28 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh
mirror` from the `hmod-package-50368560841` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-six earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14) | **tested** - unchanged phases |
| **`emerald_block` family, 14 variants** | **tested** - phase 0z2 (place/read back), phase 33 (walk, wrap, andesite cross-check), counterfactual (bismuth loot), control refusal; `SELFTEST=emerald` flips phase 33 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **38 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 38 more material segments (smallest left: 14, shared by 4 materials) |
| `mineable/pickaxe` (lists all fourteen emerald styles) | **tested** - the carried tag gains them; `needs_iron_tool` (also lists them) is **not carried** |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.28)

> **0.2.28 - the emerald_block family.** Slice 28 adds the next smallest family by the jar
> census - fourteen styles (`bismuth`, `cells`, `chunky`, `circular`, `four`, `fourornate`,
> `goldborder`, `masonry`, `ornate`, `panel`, `panelclassic`, `prism`, `smooth`, `zelda`)
> on the `minecraft:emerald_block` template - so vanilla emerald walks its fourteen styles
> and wraps back. Content: 1457 files (+98); all fourteen join `mineable/pickaxe`
> (`needs_iron_tool` is not carried). Version 0.2.28 (main head 0.2.21, the 0.2.27 PR #2829
> still open); pin unchanged at `7ec3f5b`. Same gaps: 38 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50368560841 runner_label=ubuntu-24.04; the route probe said groundbox, whose free-plan 60-min per-job cap does not fit this harness, so the manual dispatch pinned the GitHub-hosted runner); single backend: no other backend tried

## Next slice

- Family: `gold_block` (14 styles in the jar; the alphabetical first of the 4 remaining
  materials tied at 14: gold_block, jungle_planks, oak_planks, spruce_planks). Tier fit:
  `data` carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:brick/gold_block`, digs it
  with the chisel and reads back the next registered gold style by id (the last style
  wrapping to `minecraft:gold_block`), with the `SELFTEST=gold` leg flipping that one
  expectation to `EXIT:1`.

## Slice 29 - the gold_block family (0.2.29)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim in
  `../_shared/evidence/chisel/slice29-gate.log`: `gold_block` (14 styles in the jar; the
  alphabetical first of the 4 remaining materials tied at 14: gold_block, jungle_planks,
  oak_planks, spruce_planks). Re-derived at the gate from the jar itself
  (`assets/chisel/blockstates/`: 65 material segments, 27 carried before this slice): the
  smallest remaining count is 14, shared by 4 materials - alphabetical first is
  `gold_block`, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.28 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  559,496 B sha `5c4f8ffe...e7fdab` (= the 0.2.28 record on PR #2829's branch) -> **no
  recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.28`,
  branch `submit/chisel-0.2.22`, head `467b1bd2`) is **OPEN, not merged** (`mergedAt: null`);
  no other open chisel PR; the PR branch lists 0.2.28 as newest, so **0.2.29 is unused**
  (0 hits on `main` and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC,
  `test/github-actions-chisel` at `74105f1` at the gate.
- Resume-check: standing hosted green run 50368560841 on the 0.2.28 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 105 tests
  (0.2.28 hosted unit log).
- Log: `../_shared/evidence/chisel/slice29-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:520-533`: `Reg("gold_block", "<style>/gold_block")` for `brick`,
`cart`, `coin_heads`, `coin_tails`, `crate_dark`, `crate_light`, `largeingot`, `plates`,
`rivets`, `simple`, `smallingot`, `space`, `spaceblack`, `star`, in that order. `EzReg.java:55-57`
splits the style id (`individual[1]` is the material), adds `minecraft:gold_block`
(`Registries.BLOCK.get`) to the group before the style and copies its settings as the
template, and `:79` adds the style; `VanillaChisel` has no gold entry, so the vanilla base is
the group's only vanilla member. `ChiselGroupLookup` keeps the first occurrence of a
duplicate, so the group is `[minecraft:gold_block, brick, ..., star]` (15). No style name
holds `pillar`/`twist`, so all fourteen are plain blocks (no `axis`). Read at tag
`1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`ports/_shared/upstream/chisel`, deleted after these findings). The jar lists all fourteen
styles in `mineable/pickaxe` and in `needs_iron_tool` (the latter not carried - see the
coverage table) and carries every input (blockstates, item definitions, item/block models,
loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `GOLD_BLOCK_FAMILY` (15) + `FAMILIES` now 28; 2 new tests (the
  registration order; walk/wrap with an emerald cross-check). The module header names the
  family and the family-count assert says 28.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `gold_block` family on template `minecraft:gold_block`,
  `pickaxe=True` (the jar lists all fourteen styles in `mineable/pickaxe`). Content
  1457 -> 1579 files (+122: 14 blockstates, 14 declarations, 14 loot tables, 14 item
  definitions, 14 item models, 14 block models, 38 block textures - twelve styles name
  three sprites each and `space`/`spaceblack` one); 0 removed, and among the 1457 pre-slice
  files only `lang/en_us.json`, the creative tab and the pickaxe tag changed
  (`slice29-pre-hashes.txt` / `slice29-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z3 (the fourteen styles place/read back), phase 34 (vanilla ->
  brick, brick -> cart, star -> wrap, an andesite member still converts), `SELFTEST=gold`,
  the control leg refuses `chisel:star/gold_block`, the gold brick loot in the
  counterfactual, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the thirty-first
  leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.29, twenty-eight families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-eight families, 1579 content files,
  the 0.2.29 receipt. The README was committed to the hosted test branch (`b243918`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50378604467** (`test/github-actions-chisel` @ `f4e9726`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `GOLD_BLOCK_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice29-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50378604467/`.

### The ladder (hosted, this slice)

Green run **50379826800** (`test/github-actions-chisel` @ `b243918`; GitHub Actions, manual
template dispatch `-f selftest_name=gold -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe said `ROUTE_BACKEND=sengi`
(`ROUTE_RATIONALE=sengi third (... active 50 >= limit 20; Cloudflare ineligible (platform
boundary...); Sengi third at capacity (active 8/8); Groundbox fourth at capacity (active 6/4);
both ready at/over capacity -> sengi lower-or-equal utilization ratio 8/8)`), and this port's
>50-minute native-build + e2e harness pins the GitHub-hosted `ubuntu-24.04` runner.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 108 passed; 0 failed` / `EXIT:0` (baseline 105 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `6919d843...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` |
| native build | `native-7ec3f5b-7afe5812fc44 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=gold | `FAIL: vanilla gold_block became chisel:brick/gold_block, expected minecraft:gold_block` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50379826800.log`):

```
== phase 0z3: the gold_block family's variants place and read back ==
== phase 34: the gold_block group and family isolation ==
  minecraft:gold_block -> chisel:brick/gold_block (chisel block items 0 -> 0)
  chisel:brick/gold_block -> chisel:cart/gold_block
  chisel:star/gold_block -> minecraft:gold_block
```

Inverted leg (`e2e-selftest.log`, saved as `e2e-hosted-selftest-50379826800.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:gold_block in place)
FAIL: vanilla gold_block became chisel:brick/gold_block, expected minecraft:gold_block
EXIT:1
```

**The 0.2.28 package would fail every phase-34 assertion, by construction** (not re-run
against it): it carries no gold-block styles, so phase 0z3's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase
34 cannot convert. The `SELFTEST=gold` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts only
(no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.29)

`chisel.hmod` - **608,826 B**, SHA-256
`6919d843e4e95eb1d131ced153b339bafcbc190456ae1d2180101dacdb049e8a`, version-inside 0.2.29 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50379826800` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-seven earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14) | **tested** - unchanged phases |
| **`gold_block` family, 14 variants** | **tested** - phase 0z3 (place/read back), phase 34 (walk, wrap, andesite cross-check), counterfactual (brick loot), control refusal; `SELFTEST=gold` flips phase 34 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **37 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 37 more material segments (smallest left: 14, shared by `jungle_planks`, `oak_planks`, `spruce_planks`) |
| `mineable/pickaxe` (lists all fourteen gold styles) | **tested** - the carried tag gains them; `needs_iron_tool` (also lists them) is **not carried** |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.29)

> **0.2.29 - the gold_block family.** Slice 29 adds the next smallest family by the jar census
> - fourteen styles (`brick`, `cart`, `coin_heads`, `coin_tails`, `crate_dark`, `crate_light`,
> `largeingot`, `plates`, `rivets`, `simple`, `smallingot`, `space`, `spaceblack`, `star`) on
> the `minecraft:gold_block` template - so vanilla gold walks its fourteen styles and wraps
> back. Content: 1579 files (+122); all fourteen join `mineable/pickaxe` (`needs_iron_tool` is
> not carried). Version 0.2.29 (main head 0.2.21, the 0.2.28 PR #2829 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 37 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50379826800 runner_label=ubuntu-24.04; the route probe said sengi at capacity 8/8, and this port's >50-minute harness pins the GitHub-hosted runner); single backend: no other backend tried

## Next slice

- Family: `jungle_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; the smallest remaining count
  is 14, now shared by `jungle_planks`, `oak_planks` and `spruce_planks`, and it is the
  alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this
  slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/jungle_planks`, digs it
  with the chisel and reads back `chisel:crude_horizontal/jungle_planks` by id (and
  `chisel:vertical/jungle_planks` wrapping to `minecraft:jungle_planks`), with the
  `SELFTEST=jungleplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 30 - the jungle_planks family (0.2.30)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted in `../_shared/evidence/chisel/slice30-gate.log`:
  `jungle_planks` (14 styles; the smallest remaining count is 14, now shared by
  `jungle_planks`, `oak_planks` and `spruce_planks`, and it is the alphabetical first).
  Re-derived at the gate from the jar itself (`assets/chisel/blockstates/`: 65 materials,
  28 carried before this slice, 37 remaining): the smallest remaining count is 14, shared by
  the three materials, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.29 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  608,826 B sha `6919d843...049e8a` (= the 0.2.29 record on PR #2829's branch) -> **no
  recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.29`,
  branch `submit/chisel-0.2.22`, head `8398185d`) is **OPEN, not merged** (`mergedAt: null`);
  no other open chisel PR; the PR branch lists 0.2.29 as newest, so **0.2.30 is unused**
  (0 hits on `main` and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC,
  `test/github-actions-chisel` at `b243918` at the gate.
- Resume-check: standing hosted green run 50379826800 on the 0.2.29 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock). Baseline 108 tests
  (0.2.29 hosted unit log).
- Log: `../_shared/evidence/chisel/slice30-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:681-694`: `Reg("jungle_planks", "<style>/jungle_planks")` for
`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
`encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`, `stacked`,
`vertical`, in that order. `EzReg.java:55-57` splits the style id (`individual[1]` is the
material), adds `minecraft:jungle_planks` (`Registries.BLOCK.get`) to the group before the
style and copies its settings as the template, and `:79` adds the style; `VanillaChisel` has
no jungle entry, so the vanilla base is the group's only vanilla member. `ChiselGroupLookup`
keeps the first occurrence of a duplicate, so the group is
`[minecraft:jungle_planks, braid, ..., vertical]` (15). No style name holds
`pillar`/`twist`, so all fourteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`ports/_shared/upstream/chisel`, deleted after these findings). The jar lists all fourteen
styles in `mineable/axe` (not carried) and none in `mineable/pickaxe` or `needs_iron_tool`
(so `pickaxe=False`) and carries every input (blockstates, item definitions, item/block
models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `JUNGLE_PLANKS_FAMILY` (15) + `FAMILIES` now 29; 2 new tests (the
  registration order; walk/wrap with a dark-oak cross-check). The module header names the
  family and the family-count assert says 29.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `jungle_planks` family on template `minecraft:jungle_planks`,
  `pickaxe=False` (the jar lists all fourteen in `mineable/axe`, none in
  `mineable/pickaxe`). Content 1579 -> 1728 files (+149: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 38 block models, 41 block textures);
  0 removed, and among the 1579 pre-slice files only `lang/en_us.json` and the creative tab
  changed (`slice30-pre-hashes.txt` / `slice30-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z4 (the fourteen styles place/read back), phase 35 (vanilla ->
  braid, braid -> crude_horizontal, vertical -> wrap, an andesite member still converts),
  `SELFTEST=jungleplanks`, the control leg refuses `chisel:vertical/jungle_planks`, the
  jungle braid loot in the counterfactual, creative-tab ids, PASS lines.
  `tools/e2e-all.sh` gains the thirty-second leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.30, twenty-nine families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: twenty-nine families, 1728 content files,
  the 0.2.30 receipt. The README was committed to the hosted test branch (`78c8c3d`,
  `[skip ci]`) before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50385136271** (`test/github-actions-chisel` @ `83787e2`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `JUNGLE_PLANKS_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice30-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50385136271/`.

### The ladder (hosted, this slice)

Green run **50386262085** (`test/github-actions-chisel` @ `78c8c3d`; GitHub Actions, manual
template dispatch `-f selftest_name=jungleplanks -f runner_label=ubuntu-24.04`), conclusion
**success**. `gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`
(`ROUTE_RATIONALE=github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
3 Sengi, 4 Groundbox, 5 CircleCI; GH active 10/20, GH core 89%)`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 111 passed; 0 failed` / `EXIT:0` (baseline 108 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `f8df4f83...`) |
| check | `chisel 0.2.30 (native-mod, format native-1/7ec3f5b46c..., for 26.3)` / `EXIT:0` |
| fits | `7ec3f5b  made for` / `EXIT:0` |
| native build | `native-7ec3f5b-f1ccc12e2be1 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=jungleplanks | `FAIL: vanilla jungle_planks became chisel:braid/jungle_planks, expected minecraft:jungle_planks` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-50386262085.log`):

```
== phase 0z4: the jungle_planks family's variants place and read back ==
== phase 35: the jungle_planks group and family isolation ==
  minecraft:jungle_planks -> chisel:braid/jungle_planks (chisel block items 0 -> 0)
  chisel:braid/jungle_planks -> chisel:crude_horizontal/jungle_planks
  chisel:vertical/jungle_planks -> minecraft:jungle_planks
```

Inverted leg (`e2e-selftest.log`, saved as
`../_shared/evidence/chisel/e2e-hosted-selftest-50386262085.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:jungle_planks in place)
FAIL: vanilla jungle_planks became chisel:braid/jungle_planks, expected minecraft:jungle_planks
EXIT:1
```

**The 0.2.29 package would fail every phase-35 assertion, by construction** (not re-run
against it): it carries no jungle-plank styles, so phase 0z4's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase
35 cannot convert. The `SELFTEST=jungleplanks` leg is the proof the assertion is alive on the
new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts only
(no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.30)

`chisel.hmod` - **675,819 B**, SHA-256
`f8df4f83c8ef5206e827e251deb5fba36fa769a87ed6e126f4a06459e74548ef`, version-inside 0.2.30 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50386262085` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-eight earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14) | **tested** - unchanged phases |
| **`jungle_planks` family, 14 variants** | **tested** - phase 0z4 (place/read back), phase 35 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=jungleplanks` flips phase 35 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **36 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 36 more material segments (smallest left: 14, shared by `oak_planks` and `spruce_planks`) |
| `mineable/axe` (lists all fourteen jungle styles) | **not carried** - the tag is outside this port's scope; `mineable/pickaxe` lists none of them |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.30)

> **0.2.30 - the jungle_planks family.** Slice 30 adds the next smallest family by the jar
> census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
> `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
> `shipping_crate`, `smooth`, `stacked`, `vertical`) on the `minecraft:jungle_planks`
> template - so vanilla jungle planks walk their fourteen styles and wrap back. Content:
> 1728 files (+149); the jar lists all fourteen in `mineable/axe` (not carried). Version
> 0.2.30 (main head 0.2.21, the 0.2.29 PR #2829 still open); pin unchanged at `7ec3f5b`.
> Same gaps: 36 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50386262085 runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

- Family: `oak_planks` (14 styles; the smallest remaining count is 14, now shared by
  `oak_planks` and `spruce_planks`, and it is the alphabetical first). Tier fit: `data`
  carry + the existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/oak_planks`, digs it
  with the chisel and reads back `chisel:crude_horizontal/oak_planks` by id (and
  `chisel:vertical/oak_planks` wrapping to `minecraft:oak_planks`), with the
  `SELFTEST=oakplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 31 - the oak_planks family (0.2.31)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice31-gate.log`: `oak_planks` (14 styles; the smallest
  remaining count is 14, now shared by `oak_planks` and `spruce_planks`, and it is the
  alphabetical first). Re-derived at the gate from the jar itself (`assets/chisel/blockstates/`:
  65 material segments, 29 carried before this slice, 36 remaining): the smallest remaining
  count is 14, held only by `oak_planks` and `spruce_planks` - alphabetical first is
  `oak_planks`, so the tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.30 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  675,819 B sha `f8df4f83...4548ef` (= the 0.2.30 record on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.30`,
  branch `submit/chisel-0.2.22`, head `03bed7c1`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; the PR branch lists 0.2.30 as newest, so **0.2.31 is unused** (0 hits on `main`
  and on the branch); author repo `AdLf0208/chisel_reborn` PUBLIC,
  `test/github-actions-chisel` at `78c8c3d` at the gate.
- Resume-check: standing hosted green run 50386262085 on the 0.2.30 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket; the only
  chisel-named process was the orchestrator's 0.2.30 publish step, which writes no port
  file). Baseline 111 tests (the 0.2.30 hosted unit log).
- Log: `../_shared/evidence/chisel/slice31-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:843-856`: `Reg("oak_planks", "<style>/oak_planks")` for
`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`,
`encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`,
`smooth`, `stacked`, `vertical`, in that order (the line numbers are the Java file's own; the
source was read at tag `1.21.1-2.0.1`, `b399d0f218acae743321d64604fb378c6c7b791c`, via the
raw upstream file - the same read-only source analysis the earlier slices recorded, no clone
kept). `EzReg.java:55-57` splits the style id (`individual[1]` is the material), adds
`minecraft:oak_planks` (`Registries.BLOCK.get`) to the group before the style and copies its
settings as the template, and `:79` adds the style; `VanillaChisel` has no oak entry, so the
vanilla base is the group's only vanilla member. `ChiselGroupLookup` keeps the first
occurrence of a duplicate, so the group is `[minecraft:oak_planks, braid, ..., vertical]`
(15). No style name holds `pillar`/`twist`, so all fourteen are plain blocks (no `axis`).
The jar lists all fourteen styles in `mineable/axe` (not carried) and none in
`mineable/pickaxe`, `mineable/shovel`, `needs_iron_tool` or `needs_stone_tool` (0 hits in
each), so the carried pickaxe tag is unchanged; it carries every input (blockstates, item
definitions, item/block models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `OAK_PLANKS_FAMILY` (15) + `FAMILIES` now 30; 2 new tests (the
  registration order; walk/wrap with a jungle cross-check). The module header names the
  family and the family-count assert says 30.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `oak_planks` family on template `minecraft:oak_planks`,
  `pickaxe=False` (the jar lists all fourteen in `mineable/axe`, none in
  `mineable/pickaxe`). Content 1728 -> 1877 files (+149: 14 blockstates, 14 declarations,
  14 loot tables, 14 item definitions, 14 item models, 38 block models, 41 block textures);
  0 removed, and among the 1728 pre-slice files only `lang/en_us.json` and the creative tab
  changed - the pickaxe tag is byte-identical (`slice31-pre-hashes.txt` /
  `slice31-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z5 (the fourteen styles place/read back), phase 36 (vanilla ->
  braid, braid -> crude_horizontal, vertical -> wrap, an andesite member still converts),
  `SELFTEST=oakplanks`, the control leg refuses `chisel:vertical/oak_planks`, the oak braid
  loot in the counterfactual, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the
  thirty-third leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.31, thirty families in the descriptions.
- `README.md` and `CONTENT.md`: thirty families, 1877 content files. The README was
  committed to the hosted test branch (`260bd3c`, `[skip ci]`) before the final dispatch so
  the embedded copy matches the package.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
the first push (`6f7e7c9`) failed at `fmt` instead of the new tests - one assertion line was
longer than rustfmt allows - so it was discarded as a malformed edit, the line wrapped as
rustfmt asked, and the branch re-pushed (`519b416`). Run **50390910728** (`test/github-actions-chisel`
@ `519b416`, push-triggered), conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `OAK_PLANKS_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice31-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50390910728/`.

### The ladder (hosted, this slice)

Green run **50392352711** (`test/github-actions-chisel` @ `260bd3c`; GitHub Actions, manual
template dispatch `-f selftest_name=oakplanks -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe said `ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (... active 25 >= limit 20; Cloudflare ineligible
(platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi third at capacity
(active 6/8) -> Groundbox fourth (active 0/4 ready; managed GH runner label
groundbox-2vcpu-ubuntu-2404; free plan 60-min per-job cap))`), but this port's long
native-build + e2e harness is exactly the pipeline doc's ">50-minute harness stays on
GitHub/Sengi" case (the 0.2.30 run took ~31 min), so the dispatch pinned `runner_label=ubuntu-24.04`
(GitHub-hosted).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 114 passed; 0 failed` / `EXIT:0` (baseline 111 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `d8df72d0...`) |
| check | `chisel 0.2.31 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)` / `EXIT:0` |
| fits | `7ec3f5b  made for` / `EXIT:0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=oakplanks | `FAIL: vanilla oak_planks became chisel:braid/oak_planks, expected minecraft:oak_planks` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-50392352711.log`):

```
== phase 0z5: the oak_planks family's variants place and read back ==
== phase 36: the oak_planks group and family isolation ==
  minecraft:oak_planks -> chisel:braid/oak_planks (chisel block items 0 -> 0)
  chisel:braid/oak_planks -> chisel:crude_horizontal/oak_planks
  chisel:vertical/oak_planks -> minecraft:oak_planks
```

Inverted leg (`e2e-selftest.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-selftest-50392352711.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:oak_planks in place)
FAIL: vanilla oak_planks became chisel:braid/oak_planks, expected minecraft:oak_planks
EXIT:1
```

**The 0.2.30 package would fail every phase-36 assertion, by construction** (not re-run
against it): it carries no oak-plank styles, so phase 0z5's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 36 cannot convert. The `SELFTEST=oakplanks` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green). No screenshots:
`tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log artifacts
only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=62 ok=62` (exit 0).

### Package (0.2.31)

`chisel.hmod` - **741,171 B**, SHA-256
`d8df72d0beaf7616218bd5f582f9e0be892dc54435a345f1b52aa680f4644912`, **1885 entries**,
version-inside 0.2.31 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50392352711` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the twenty-nine earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14) | **tested** - unchanged phases |
| **`oak_planks` family, 14 variants** | **tested** - phase 0z5 (place/read back), phase 36 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=oakplanks` flips phase 36 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **35 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 35 more material segments (smallest left: `spruce_planks`, 14) |
| `mineable/axe` (lists all fourteen oak styles) | **not carried** - the tag is outside this port's scope; `mineable/pickaxe` lists none of them |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.31)

> **0.2.31 - the oak_planks family.** Slice 31 adds the next smallest family by the jar
> census - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
> `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
> `shipping_crate`, `smooth`, `stacked`, `vertical`) on the `minecraft:oak_planks` template -
> so vanilla oak planks walk their fourteen styles and wrap back. Content: 1877 files
> (+149); the jar lists all fourteen in `mineable/axe` (not carried). Version 0.2.31 (main
> head 0.2.21, the 0.2.30 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps: 35
> material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50392352711 runner_label=ubuntu-24.04; the route probe said groundbox at 25 active GitHub-hosted jobs >= limit 20, and this port's long native-build + e2e harness pins the GitHub-hosted runner); single backend: no other backend tried

## Next slice

- Family: `spruce_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`,
  `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
  `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`; the smallest remaining
  count is 14 and it is the last material at that count). Tier fit: `data` carry + the
  existing logic walk, exactly this slice's shape.
- In-game assertion that would prove it: `ctl` places `chisel:braid/spruce_planks`, digs it
  with the chisel and reads back `chisel:crude_horizontal/spruce_planks` by id (and
  `chisel:vertical/spruce_planks` wrapping to `minecraft:spruce_planks`), with the
  `SELFTEST=spruceplanks` leg flipping that one expectation to `EXIT:1`.

## Slice 32 - the spruce_planks family (0.2.32)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim in the report and in the brief:
  `spruce_planks` (14 styles: `braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`,
  `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`, `paneling`,
  `shipping_crate`, `smooth`, `stacked`, `vertical`; the smallest remaining count is 14 and it is
  the last material at that count). Re-derived at the gate from the jar itself
  (`assets/chisel/blockstates/`: 65 material segments, 30 carried before this slice, 35
  remaining): the smallest remaining count is 14, held only by `spruce_planks` - the tail's
  proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.31 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  741,171 B sha `d8df72d0...f4644912` (= the 0.2.31 record on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.31`,
  branch `submit/chisel-0.2.22`, head `3b98c584`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; the PR branch lists 0.2.31 as newest, so **0.2.32 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `260bd3c` at the gate.
- Resume-check: standing hosted green run 50392352711 on the 0.2.31 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket; the only
  chisel-named process was the orchestrator's 0.2.31 publish step, which writes no port file).
  Baseline 114 tests (slice 31's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:1186-1199`: `Reg("spruce_planks", "<style>/spruce_planks")` for
`braid`, `crude_horizontal`, `crude_paneling`, `crude_vertical`, `encased`, `encased_large`,
`encased_smooth`, `large`, `log_bordered`, `paneling`, `shipping_crate`, `smooth`, `stacked`,
`vertical`, in that order. `EzReg.java:54-57` splits the style id (`individual[1]` is the
material), adds `minecraft:spruce_planks` (`Registries.BLOCK.get`) to the group before the style
and copies its settings as the template, and `:79` adds the style; `VanillaChisel` has no spruce
entry (0 hits), so the vanilla base is the group's only vanilla member. `ChiselGroupLookup`
keeps the first occurrence of a duplicate, so the group is
`[minecraft:spruce_planks, braid, ..., vertical]` (15). No style name holds `pillar`/`twist`,
so all fourteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`../_shared/upstream/chisel`, deleted after these findings). The jar lists all fourteen styles
in `mineable/axe` (not carried) and none in `mineable/pickaxe`, `mineable/shovel`,
`needs_iron_tool` or `needs_stone_tool` (0 hits in each), so the carried pickaxe tag is
unchanged; it carries every input (blockstates, item definitions, item/block models, loot
tables, textures, lang).

### What changed

- `src/runtime.rs`: `SPRUCE_PLANKS_FAMILY` (15) + `FAMILIES` now 31; 2 new tests (the
  registration order; walk/wrap with a mid-group step and an oak cross-check). The module
  header names the family and the family-count assert says 31.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `spruce_planks` family on template `minecraft:spruce_planks`,
  `pickaxe=False` (the jar lists all fourteen in `mineable/axe`, none in `mineable/pickaxe`).
  Content 1877 -> 2026 files (+149: 14 blockstates, 14 declarations, 14 loot tables, 14 item
  definitions, 14 item models, 38 block models, 41 textures); 0 removed, and among the 1877
  pre-slice files only `lang/en_us.json` and the creative tab changed - the pickaxe tag is
  byte-identical (`slice32-pre-hashes.txt` / `slice32-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z6 (the fourteen styles place/read back), phase 37 (vanilla ->
  braid, braid -> crude_horizontal, vertical -> wrap, an andesite member still converts),
  `SELFTEST=spruceplanks`, the control leg refuses `chisel:vertical/spruce_planks`, the spruce
  braid loot in the counterfactual, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the
  thirty-fourth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.32, thirty-one families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-one families, 2026 content files, the
  0.2.32 receipt. The README was committed to the hosted test branch (`1bd31a7`, `[skip ci]`)
  before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

The first push (`5d246bb`) failed at `fmt` (`EXIT:1`): one assertion line in `src/lib.rs` was
longer than rustfmt allows. That is a malformed edit, not the TDD red, so it was discarded, the
line wrapped as rustfmt asks, and the branch re-pushed (`cd2ba80`). The red run is then
**50398334802** (`test/github-actions-chisel` @ `cd2ba80`, push-triggered,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`, GH active 14/20, core
98%), conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads:

```
error[E0425]: cannot find value `SPRUCE_PLANKS_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice32-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50398334802/`.

### The ladder (hosted, this slice)

Green run **50399799401** (`test/github-actions-chisel` @ `1bd31a7`; GitHub Actions, manual
template dispatch `-f selftest_name=spruceplanks -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe printed `ROUTE_BACKEND=github`
(`ROUTE_RATIONALE=github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
3 Sengi, 4 Groundbox, 5 CircleCI; GH active 15/20, GH core 93%)`), so no managed runner was
used.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.32` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 117 passed; 0 failed` / `EXIT:0` (baseline 114 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `08425802...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` |
| native build | `EXIT:0` (game built and selected for its instance) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=spruceplanks | `FAIL: vanilla spruce_planks became chisel:braid/spruce_planks, expected minecraft:spruce_planks` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-50399799401.log`):

```
== phase 0z6: the spruce_planks family's variants place and read back ==
== phase 37: the spruce_planks group and family isolation ==
  minecraft:spruce_planks -> chisel:braid/spruce_planks (chisel block items 0 -> 0)
  chisel:braid/spruce_planks -> chisel:crude_horizontal/spruce_planks
  chisel:vertical/spruce_planks -> minecraft:spruce_planks
```

Inverted leg (`e2e-selftest.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-selftest-50399799401.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:spruce_planks in place)
FAIL: vanilla spruce_planks became chisel:braid/spruce_planks, expected minecraft:spruce_planks
EXIT:1
```

**The 0.2.31 package would fail every phase-37 assertion, by construction** (not re-run against
it): it carries no spruce-plank styles, so phase 0z6's `setblock` is refused (the control leg
prints the message such a run gets - `{"error":"unknown block name"}`) and phase 37 cannot
convert. The `SELFTEST=spruceplanks` leg is the proof the assertion is alive on the new package
(it fails there while every other phase stays green). No screenshots: `tools/e2e.sh` takes none
(0 `screenshot` calls) and the run exported text-log artifacts only (no `e2e-shots` artifact),
so no visual claim is made.

### Package (0.2.32)

`chisel.hmod` - **805,938 B**, SHA-256
`084258022c9535e5949b49a24d29ffb10f1f5b0c0073ee62ffb60bbcb79a5969`, **2034 entries**,
version-inside 0.2.32 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50399799401` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14) | **tested** - unchanged phases |
| **`spruce_planks` family, 14 variants** | **tested** - phase 0z6 (place/read back), phase 37 (walk, wrap, andesite cross-check), counterfactual (braid loot), control refusal; `SELFTEST=spruceplanks` flips phase 37 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **34 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 34 more material segments (smallest left: `iron_block`, 15 styles) |
| `mineable/axe` (lists all fourteen spruce styles) | **not carried** - the tag is outside this port's scope; `mineable/pickaxe` lists none of them |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.32)

> **0.2.32 - the spruce_planks family.** Slice 32 adds the last family at the jar census's
> smallest remaining count - fourteen styles (`braid`, `crude_horizontal`, `crude_paneling`,
> `crude_vertical`, `encased`, `encased_large`, `encased_smooth`, `large`, `log_bordered`,
> `paneling`, `shipping_crate`, `smooth`, `stacked`, `vertical`) on the
> `minecraft:spruce_planks` template - so vanilla spruce planks walk their fourteen styles and
> wrap back. Content: 2026 files (+149); the jar lists all fourteen in `mineable/axe` (not
> carried). Version 0.2.32 (main head 0.2.21, the 0.2.31 PR #2829 still open); pin unchanged at
> `7ec3f5b`. Same gaps: 34 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50399799401 runner_label=ubuntu-24.04; the route probe printed ROUTE_BACKEND=github, GH active 15/20, core 93%); single backend: no other backend tried

## Slice 33 - the iron_block family (0.2.33)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim in the report and in the brief:
  `iron_block` (15 styles: `brick`, `coin_heads`, `coin_tails`, `crate_dark`, `crate_light`,
  `gears`, `largeingot`, `moon`, `plates`, `rivets`, `simple`, `smallingot`, `space`,
  `spaceblack`, `vents`; the smallest remaining count after this slice is 15 and it is the
  only material there - next is `glass` at 19). Re-derived at the gate from the jar itself
  (`assets/chisel/blockstates/`: 65 material segments, 31 carried before this slice, 34
  remaining): the smallest remaining count is 15, held only by `iron_block` - the tail's
  proposal is confirmed; the next smallest is `glass`, 19.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.32 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  805,938 B sha `08425802...a5969` (= the 0.2.32 record on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.32`,
  branch `submit/chisel-0.2.22`, head `060a49b`) is **OPEN, not merged** (`mergedAt: null`,
  read via `gh pr view 2829 -R horizon-rust/horizon-mods --json state,mergedAt`); no other open
  chisel PR; the PR branch lists 0.2.32 as newest, so **0.2.33 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `1bd31a7` at the gate.
- Resume-check: standing hosted green run 50399799401 on the 0.2.32 bytes; no in-flight work
  and no other live session on the port (no chisel process, no target dir). Baseline 117 tests
  (slice 32's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:666-680`: `Reg("iron_block", "<style>/iron_block")` for `brick`,
`coin_heads`, `coin_tails`, `crate_dark`, `crate_light`, `gears`, `largeingot`, `moon`,
`plates`, `rivets`, `simple`, `smallingot`, `space`, `spaceblack`, `vents`, in that order.
`EzReg.java:54-57` splits the style id (`individual[1]` is the material), adds
`minecraft:iron_block` (`Registries.BLOCK.get`) to the group before the style and copies its
settings as the template, and `:79` adds the style; `VanillaChisel` has no iron entry (0
hits), so the vanilla base is the group's only vanilla member. `ChiselGroupLookup` keeps the
first occurrence of a duplicate, so the group is
`[minecraft:iron_block, brick, ..., vents]` (16). No style name holds `pillar`/`twist`, so all
fifteen are plain blocks (no `axis`). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow clone
(`../_shared/upstream/chisel`, deleted after these findings). The jar lists all fifteen styles
in `mineable/pickaxe` (carried) and in `needs_stone_tool` (not carried), and none in
`mineable/axe`, `mineable/shovel` or `needs_iron_tool` (0 hits in each); it carries every
input (blockstates, item definitions, item/block models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `IRON_BLOCK_FAMILY` (16) + `FAMILIES` now 32; 2 new tests (the
  registration order; walk/wrap with a mid-group step and a spruce cross-check). The module
  header names the family and the family-count assert says 32.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `iron_block` family on template `minecraft:iron_block`,
  `pickaxe=True` (the jar lists all fifteen in `mineable/pickaxe`). Content 2026 -> 2153 files
  (+127: 15 blockstates, 15 declarations, 15 loot tables, 15 item definitions, 15 item
  models, 15 block models, 37 textures - three of the forty iron textures were already in
  the tree, shared by path); 0 removed, and among the 2026 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed - the pickaxe tag gains
  the fifteen iron styles because upstream lists them there (`slice33-pre-hashes.txt` /
  `slice33-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z7 (the fifteen styles place/read back), phase 38 (vanilla ->
  brick, brick -> coin_heads, vents -> wrap, an andesite member still converts),
  `SELFTEST=iron`, the control leg refuses `chisel:vents/iron_block`, the iron brick loot in
  the counterfactual, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the
  thirty-fifth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.33, thirty-two families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-two families, 2153 content files, the
  0.2.33 receipt. The README was committed to the hosted test branch (`70787f7`, `[skip ci]`)
  before the final dispatch so the embedded copy matches the package.

### Red first (hosted)

The red is assertion-level, not a compile error: the family constant and both new tests were
pushed while `FAMILIES` still held 31 entries. Run **50406292159** (`test/github-actions-chisel`
@ `c1baf2c`, push-triggered, `runner_label=ubuntu-24.04`), conclusion **failure**; `fmt.log`
is `EXIT:0` and `unit.log` reads:

```
---- runtime::tests::vanilla_iron_block_walks_its_styles_and_wraps stdout ----
assertion `left == right` failed
  left: None
 right: Some("chisel:brick/iron_block")

---- tests::the_chisel_converts_an_iron_block_member_inside_its_own_family stdout ----
assertion `left == right` failed
  left: Refuse
 right: Convert("chisel:brick/iron_block")

test result: FAILED. 118 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice33-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50406292159/`.

### The ladder (hosted, this slice)

Green run **50407341499** (`test/github-actions-chisel` @ `70787f7`; GitHub Actions, manual
template dispatch `-f selftest_name=iron -f runner_label=ubuntu-24.04`), conclusion
**success**. The route probe printed `ROUTE_BACKEND=github`
(`ROUTE_RATIONALE=GH queued: active 21 >= limit 20; Cloudflare ineligible (platform boundary:
cannot run cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox at
capacity (active 4/4); CircleCI token invalid/suspended`, `GH_CORE_PCT=96`), so the GitHub
queued fallback was the only backend.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.33` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 120 passed; 0 failed` / `EXIT:0` (baseline 117 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `39cf06d4...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` |
| native build | `EXIT:0` (`native-7ec3f5b-04369527a152 built and selected for its instance`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=iron | `FAIL: vanilla iron_block became chisel:brick/iron_block, expected minecraft:iron_block` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-50407341499.log`):

```
== phase 0z7: the iron_block family's variants place and read back ==
== phase 38: the iron_block group and family isolation ==
  minecraft:iron_block -> chisel:brick/iron_block (chisel block items 0 -> 0)
  chisel:brick/iron_block -> chisel:coin_heads/iron_block
  chisel:vents/iron_block -> minecraft:iron_block
```

Inverted leg (`e2e-selftest.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-selftest-50407341499.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:iron_block in place)
FAIL: vanilla iron_block became chisel:brick/iron_block, expected minecraft:iron_block
EXIT:1
```

**The 0.2.32 package would fail every phase-38 assertion, by construction** (not re-run
against it): it carries no iron-block styles, so phase 0z7's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase
38 cannot convert. The `SELFTEST=iron` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green). No screenshots: `tools/e2e.sh`
takes none (0 `screenshot` calls) and the run exported text-log artifacts only (no
`e2e-shots` artifact), so no visual claim is made.

### Package (0.2.33)

`chisel.hmod` - **852,307 B**, SHA-256
`39cf06d48be5a835dc462151fd9fc91d2749c88a9c1cc6130b0f6f4b3f52f815`, **2161 entries**,
version-inside 0.2.33 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50407341499` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-one earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14) | **tested** - unchanged phases |
| **`iron_block` family, 15 variants** | **tested** - phase 0z7 (place/read back), phase 38 (walk, wrap, andesite cross-check), counterfactual (brick loot), control refusal; `SELFTEST=iron` flips phase 38 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **33 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 33 more material segments (smallest left: `glass`, 19 styles) |
| `needs_stone_tool` (lists all fifteen iron styles) | **not carried** - the tag is outside this port's scope; `mineable/pickaxe` is carried and lists them |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.33)

> **0.2.33 - the iron_block family.** Slice 33 adds the family at the jar census's smallest
> remaining count - fifteen styles (`brick`, `coin_heads`, `coin_tails`, `crate_dark`,
> `crate_light`, `gears`, `largeingot`, `moon`, `plates`, `rivets`, `simple`, `smallingot`,
> `space`, `spaceblack`, `vents`) on the `minecraft:iron_block` template - so vanilla iron
> block walks its fifteen styles and wraps back. Content: 2153 files (+127); the jar lists
> all fifteen in `mineable/pickaxe` (carried) and in `needs_stone_tool` (not carried).
> Version 0.2.33 (main head 0.2.21, the 0.2.32 PR #2829 still open); pin unchanged at
> `7ec3f5b`. Same gaps: 33 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50407341499 runner_label=ubuntu-24.04; the route probe printed ROUTE_BACKEND=github, GH active 21/20 quoted as queued fallback, core 96%); single backend: no other backend tried

## Next slice

- Family: `glass` (19 styles: `bubble`, `chinese`, `chinese2`, `chrono`, `dungeon`,
  `ironfencemodern`, `japanese`, `japanese2`, `light`, `noborder`, `ornatesteel`,
  `ornatesteel_old`, `screen`, `shale`, `steelframe`, `stone`, `streak`, `thick`, `thin`;
  it is the smallest remaining count now: 19). Tier fit: `data` carry + the existing logic
  walk, this slice's shape, **plus one measured difference**: `EzReg.Reg` special-cases
  glass (`Blocks.GLASS` is the base and the block class is `TransparentBlock`, not a plain
  `Block`), so the declarations must be checked against the jar's own blockstates rather
  than copied from an opaque template.
- In-game assertion that would prove it: `ctl` places `chisel:bubble/glass`, digs it with
  the chisel and reads back `chisel:chinese/glass` by id (and `chisel:thin/glass` wrapping to
  `minecraft:glass`), with the `SELFTEST=glass` leg flipping that one expectation to
  `EXIT:1`.

## Slice 34 - the glass family (0.2.34)

### Gate (this slice)

- Scoped goal: the `## Next slice` above, quoted verbatim in the report and in the brief:
  `glass` (19 styles: `bubble`, `chinese`, `chinese2`, `chrono`, `dungeon`, `ironfencemodern`,
  `japanese`, `japanese2`, `light`, `noborder`, `ornatesteel`, `ornatesteel_old`, `screen`,
  `shale`, `steelframe`, `stone`, `streak`, `thick`, `thin`; it is the smallest remaining
  count now: 19). Re-derived at the gate from the jar itself (`assets/chisel/blockstates/`:
  65 material segments, 32 carried before this slice, 33 remaining): the smallest remaining
  count is 19, held only by `glass` - the tail's proposal is confirmed; the next smallest is
  `redstone_block`, 27.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.33 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  852,307 B sha `39cf06d4...f815` (= the 0.2.33 record on PR #2829's branch) -> **no recut**
  (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.33`,
  branch `submit/chisel-0.2.22`, head `ade4fdb5`) is **OPEN, not merged** (`mergedAt: null`);
  no other open chisel PR; the PR branch lists 0.2.33 as newest, so **0.2.34 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `70787f7` at
  the gate.
- Resume-check: standing hosted green run 50407341499 on the 0.2.33 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket). Baseline 120
  tests (slice 33's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:469-487`: `Reg("glass", "<style>/glass")` for `bubble`,
`chinese`, `chinese2`, `chrono`, `dungeon`, `ironfencemodern`, `japanese`, `japanese2`,
`light`, `noborder`, `ornatesteel`, `ornatesteel_old`, `screen`, `shale`, `steelframe`,
`stone`, `streak`, `thick`, `thin`, in that order. `EzReg.java:44-45,57,68-69` is this
family's measured special case: `glass` is set from the style name, the base block is
`Blocks.GLASS` (not `Registries.BLOCK.get(...)`), and the style block is a `TransparentBlock`
copying glass's settings - so the port's declaration template is the transparent
`minecraft:glass`, the only family whose template is not an opaque block (the pin copies the
template's occlusion and shape, so no `occludes` override is needed). `VanillaChisel` has no
glass entry (0 hits), so the vanilla base is the group's only vanilla member;
`ChiselGroupLookup` keeps the first occurrence, so the group is
`[minecraft:glass, bubble, ..., thin]` (20). No style name holds `pillar`/`twist`, and the
jar's blockstates give all nineteen a single empty variant, so all nineteen are plain
blocks. The jar lists all nineteen in `mineable/pickaxe` (carried), and every glass loot
table is gated on silk touch. It carries every input (blockstates, item definitions,
item/block models, loot tables, textures, lang).

### What changed

- `src/runtime.rs`: `GLASS_FAMILY` (20) + `FAMILIES` now 33; 2 new tests (the registration
  order; walk/wrap with a mid-group step and an iron cross-check). The module header names
  the family and the family-count assert says 33.
- `src/lib.rs`: header names the family; 1 glue test. `dig()` unchanged.
- `tools/gen_content.py`: the `glass` family on template `minecraft:glass`, `pickaxe=True`,
  and a new `silk_touch=True` family flag: the glass loot tables keep the jar's silk-touch
  gate as 26.3's `minecraft:tool/can_silk_touch` predicate (the id vanilla's own glass table
  names), where every other family drops itself under `survives_explosion`. Content 2153 ->
  2286 files (+133: 19 blockstates, 19 declarations, 19 loot tables, 19 item definitions,
  19 item models, 19 block models, 19 textures); 0 removed, and among the 2153 pre-slice
  files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice34-pre-hashes.txt` / `slice34-post-hashes.txt` under `../_shared/evidence/chisel/`).
  Each of the 19 carried blockstates was re-read from the jar with its CTM keys stripped and
  checked equal, and its models, item definition and texture byte-identical.
- `tools/e2e.sh`: phase 0z8 (the nineteen styles place/read back), phase 39 (vanilla ->
  bubble, bubble -> chinese, thin -> wrap, an andesite member still converts), phase 40 (the
  glass loot table in survival: nothing from a plain pickaxe, the style from a silk-touch
  one), `SELFTEST=glass`, the control leg refuses `chisel:thin/glass`, creative-tab ids,
  PASS lines; `tools/e2e-all.sh` gains the thirty-sixth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.34, thirty-three families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-three families, 2286 content files, the
  glass walk, the silk-touch loot row, the 0.2.34 receipt. The README is embedded in the
  package and was part of the final pushed bytes.

### Red first (hosted)

Run **50417495397** (`test/github-actions-chisel` @ `f2edf68`, push-triggered,
`runner_label=ubuntu-24.04` on GitHub-hosted), conclusion **failure**; `fmt.log` is
`EXIT:0` and `unit.log` reads:

```
---- runtime::tests::vanilla_glass_walks_its_styles_and_wraps stdout ----
assertion `left == right` failed: vanilla glass steps to the first glass style
  left: None
 right: Some("chisel:bubble/glass")

---- tests::the_chisel_converts_a_glass_member_inside_its_own_family stdout ----
...
test result: FAILED. 121 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice34-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50417495397/`.

### The ladder (hosted, this slice)

Green run **50423355990** (`test/github-actions-chisel` @ `2e83da4`; manual template dispatch
`-f selftest_name=glass -f runner_label=ubuntu-24.04`, GitHub-hosted), conclusion
**success**. The route probe printed `ROUTE_BACKEND=github`
(`ROUTE_RATIONALE=github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
3 Sengi, 4 Groundbox, 5 CircleCI; GH active 12/20)`). An earlier
green run of the same bytes on Groundbox (50421669991) was superseded: its `.hmod` embedded
the test branch's stale README, so the current README was committed to the branch
(`2e83da4`, `[skip ci]`) and the package re-cut.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.34` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 123 passed; 0 failed` / `EXIT:0` (baseline 120 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `42936053...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` |
| native build | `EXIT:0` (`native-7ec3f5b-241372123a58 built and selected for its instance`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=glass | `FAIL: vanilla glass became chisel:bubble/glass, expected minecraft:glass` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-50423355990.log`):

```
== phase 0z8: the glass family's variants place and read back ==
== phase 39: the glass group and family isolation ==
  minecraft:glass -> chisel:bubble/glass (chisel block items 0 -> 0)
  chisel:bubble/glass -> chisel:chinese/glass
  chisel:thin/glass -> minecraft:glass
== phase 40: the glass loot table is gated on silk touch ==
  chisel:thin/glass with the stone pickaxe: minecraft:air (dropped 0)
  enchant: {"chat":["Applied enchantment Silk Touch to Player25285's item"],"ok":true}
  chisel:bubble/glass with the silk-touch pickaxe: minecraft:air (dropped 1)
```

Inverted leg (`e2e-selftest.log`, saved as
`../_shared/evidence/chisel-e2e/e2e-hosted-selftest-50423355990.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:glass in place)
  minecraft:glass -> chisel:bubble/glass (chisel block items 0 -> 0)
FAIL: vanilla glass became chisel:bubble/glass, expected minecraft:glass
EXIT:1
```

**The 0.2.33 package would fail every phase-39 assertion, by construction** (not re-run
against it): it carries no glass styles, so phase 0z8's `setblock` is refused (the control
leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase 39
cannot convert. The `SELFTEST=glass` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green). Phase 40 is the loot
differential: the 0-drop half would fail if the style dropped unconditionally, and the
1-drop half fails if the silk-touch gate never matched (the enchant reply is quoted above).
The creative-tab assertion is in the harness, but this build writes no
`creative-inventory.json` (recorded skip line), so it asserted nothing in this run. No
screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.34)

`chisel.hmod` - **891,957 B**, SHA-256
`42936053d93487749048c7a217ebe8aeaa7aa069d5190934ad8940e3486da053`, **2294 entries**,
version-inside 0.2.34 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50423355990` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-two earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15) | **tested** - unchanged phases |
| **`glass` family, 19 variants** | **tested** - phase 0z8 (place/read back, including the CTM blockstates the pin cannot load), phase 39 (walk, wrap, andesite cross-check), phase 40 (loot: nothing without silk touch, the style with it); control refusal; `SELFTEST=glass` flips phase 39 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **32 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 32 more material segments (smallest left: `redstone_block`, 27 styles) |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.34)

> **0.2.34 - the glass family.** Slice 34 adds the family at the jar census's smallest
> remaining count - nineteen styles (`bubble`, `chinese`, `chinese2`, `chrono`, `dungeon`,
> `ironfencemodern`, `japanese`, `japanese2`, `light`, `noborder`, `ornatesteel`,
> `ornatesteel_old`, `screen`, `shale`, `steelframe`, `stone`, `streak`, `thick`, `thin`) on
> the `minecraft:glass` template, the one family whose upstream class is a
> `TransparentBlock` - so vanilla glass walks its nineteen styles and wraps back. Content:
> 2286 files (+133); the jar lists all nineteen in `mineable/pickaxe` (carried) and gates
> every glass loot table on silk touch (carried as `minecraft:tool/can_silk_touch`).
> Version 0.2.34 (main head 0.2.21, the 0.2.33 PR #2829 still open); pin unchanged at
> `7ec3f5b`. Same gaps: 32 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50423355990 runner_label=ubuntu-24.04; the route probe printed ROUTE_BACKEND=github, GH active 12/20); single backend for the final run: no other backend tried (the red run 50417495397 also ran on GitHub-hosted; the superseded green 50421669991 ran on Groundbox)

## Next slice

- Family: `redstone_block` (27 styles: `array`, `braid`, `chaotic_medium`, `chaotic_small`,
  `circular`, `cracked`, `cracked_bricks`, `dent`, `encased_bricks`, `french`, `jellybean`,
  `large_tile`, `layer`, `mosaic`, `ornate`, `panel`, `pillar`, `prism`, `road`, `slant`,
  `small_bricks`, `soft_bricks`, `solid_bricks`, `tiles_medium`, `tiles_small`,
  `triple_bricks`, `twist`; the smallest remaining count after this slice is 27 and it is
  the only material there). Tier fit: `data` carry + the existing logic walk, this slice's
  shape, **plus a measured difference**: `EzReg.java` registers this family as
  `RedstoneBlock`/`RedstonePillarBlock` (it is the `redstone` branch), and two styles
  (`pillar`, `twist`) carry `axis`, so the declarations must be checked against the jar's
  own blockstates rather than copied from a plain template.
- In-game assertion that would prove it: `ctl` places `chisel:array/redstone_block`, digs it
  with the chisel and reads back `chisel:braid/redstone_block` by id (and
  `chisel:twist/redstone_block` wrapping to `minecraft:redstone_block`), with the
  `SELFTEST=redstone` leg flipping that one expectation to `EXIT:1`.

## Slice 35 - the redstone_block family (0.2.35)

### Gate (this slice)

- Scoped goal: slice 34's tail `## Next slice`, quoted verbatim: `redstone_block` (27
  styles; the smallest remaining count after glass and the only material there).
  Re-derived at the gate from the jar's own blockstates
  (`assets/chisel/blockstates/*/redstone_block.json`): exactly 27 style files, so the
  tail's census is confirmed. Log: `../_shared/evidence/chisel/slice35-gate.log`.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.34 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  891,957 B sha `42936053...6da053` (= the 0.2.34 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.34`,
  branch `submit/chisel-0.2.22`) is **OPEN, not merged**; no other open chisel PR; the PR
  branch carries 0.2.34 as newest, so **0.2.35 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC, `test/github-actions-chisel` at `2e83da4` at the gate.
- Resume-check: standing hosted green run 50423355990 on the 0.2.34 bytes; no in-flight
  work and no other live session on the port (no chisel process, no lock). Baseline 123
  tests (slice 34's hosted unit log).

### The family (upstream cites)

`block/GeneratedRegister.java:1124-1150`: `Reg("redstone_block", "<style>/redstone_block")`
for `array`, `braid`, `chaotic_medium`, `chaotic_small`, `circular`, `cracked`,
`cracked_bricks`, `dent`, `encased_bricks`, `french`, `jellybean`, `large_tile`, `layer`,
`mosaic`, `ornate`, `panel`, `pillar`, `prism`, `road`, `slant`, `small_bricks`,
`soft_bricks`, `solid_bricks`, `tiles_medium`, `tiles_small`, `triple_bricks`, `twist`, in
that order. `EzReg.java:29-30,55-57` splits the style id, adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` =
`minecraft:redstone_block`) to the group before the style (`:79` adds the style), and
`:62-65` is this family's measured special case: because the style name holds `redstone`,
the block is a `RedstoneBlock` (the vanilla `net.minecraft.block` class the file imports)
or, when the name also holds `pillar`/`twist`, the mod's own `RedstonePillarBlock`
(`extends PillarBlock`, `emitsRedstonePower` true, weak power 15 -
`RedstonePillarBlock.java:9-24`). So every carried style is a power-15 source, and
`pillar`/`twist` also carry `axis`. `VanillaChisel` has no redstone entry (0 hits), so the
group is `[minecraft:redstone_block, array, ..., twist]` (28). The jar's own blockstates
confirm the two axis styles (`axis=x/y/z`) and one empty variant for each of the other
twenty-five; all twenty-seven are listed in `mineable/pickaxe` (27 hits) and in none of the
other carried tags. It carries every input (blockstates, item definitions, item/block
models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag
`1.21.1-2.0.1`, commit `b399d0f218acae743321d64604fb378c6c7b791c`, shallow clone at
`/tmp/opencode/chisel-upstream` (deleted after these findings). Files read:
`GeneratedRegister.java` (the redstone_block registrations), `EzReg.java` (the base block,
the group membership and the RedstoneBlock/RedstonePillarBlock choice),
`RedstonePillarBlock.java` (the power-15 emission), `VanillaChisel.java` (no redstone entry).

### What changed

- `src/runtime.rs`: `REDSTONE_BLOCK_FAMILY` (28) + `FAMILIES` now 34; 2 new tests (the
  registration order; the walk/wrap with a mid-group step and a glass cross-check). The
  family-count assert says 34 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `redstone_block` family on template
  `minecraft:redstone_block` (the template's behaviour is what a content block copies, so
  the declarations carry the vanilla RedstoneBlock semantics; `axis` is declared for
  `pillar`/`twist` only, per the jar's blockstates), `pickaxe=True` (the jar lists all 27).
  Content 2286 -> 2482 files (+196: the 27 styles' blockstate, declaration, loot table,
  item definition, item model, block model(s) and texture, plus `french`'s second model,
  `pillar`/`twist`'s `_horizontal` model and `_top` texture, and the CTM sprites those
  models name); 0 removed, and among the 2286 pre-slice files only `lang/en_us.json`, the
  creative tab and `mineable/pickaxe` changed (`slice35-pre-hashes.txt` /
  `slice35-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z9 (the twenty-seven styles place/read back, the pillar's and
  twist's axis bindings and the pillar's default `axis=y`), phase 41 (vanilla -> array,
  array -> braid, twist -> wrap, an andesite member still converts),
  `SELFTEST=redstone`, the control leg refuses `chisel:array/redstone_block`, the
  redstone loot table in the counterfactual leg, creative-tab ids, PASS lines.
  `tools/e2e-all.sh` gains the thirty-seventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.35, thirty-four families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-four families, 2482 content files, the
  0.2.35 receipt.

### Red first (hosted)

Tests-only branch commit `363a655` (the const missing; no implementation, content or
harness change): run **50428583667** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`),
conclusion **failure**; `unit.log` reads:

```
error[E0425]: cannot find value `REDSTONE_BLOCK_FAMILY` in this scope
    --> src/runtime.rs:2203:13
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. (A first tests-only push, run 50427488445, was red on
`fmt --check` alone - one `assert_eq!` had to be one line - and was discarded; the formatted
tests are run 50428583667.) Log: `../_shared/evidence/chisel/slice35-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50428583667/`.

### The ladder (hosted, this slice)

Green run **50430363614** (`test/github-actions-chisel` @ `1ae554e`; manual template
dispatch `-f selftest_name=redstone -f runner_label=groundbox-2vcpu-ubuntu-2404`, Groundbox
managed runner), conclusion **success** (02:14:43Z -> 02:24:49Z). The route probe printed
`ROUTE_BACKEND=groundbox`
(`ROUTE_RATIONALE=groundbox fourth (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
3 Sengi, 4 Groundbox, 5 CircleCI; GH queued backlog 28 >= 20; Cloudflare ineligible
(platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi unavailable
(sengi health: credits-exhausted ...); Groundbox fourth ready (managed GH runner label
groundbox-2vcpu-ubuntu-2404; free plan 60-min per-job cap) [active 4/10])`.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.35` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 126 passed; 0 failed` / `EXIT:0` (baseline 123 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `4b83d88f...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| native build | `EXIT:0` (the native game built and selected for its instance) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=redstone | `FAIL: vanilla redstone_block became chisel:array/redstone_block, expected minecraft:redstone_block` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-hosted-50430363614.log`):

```
== phase 0z9: the redstone_block family's variants place and read back ==
  chisel:pillar/redstone_block[axis=x] -> chisel:pillar/redstone_block[axis=x]
  chisel:twist/redstone_block[axis=z] -> chisel:twist/redstone_block[axis=z]
  chisel:pillar/redstone_block (no properties) -> chisel:pillar/redstone_block[axis=y]
== phase 41: the redstone_block group and family isolation ==
  minecraft:redstone_block -> chisel:array/redstone_block (chisel block items 0 -> 0)
  chisel:array/redstone_block -> chisel:braid/redstone_block
  chisel:twist/redstone_block -> minecraft:redstone_block minecraft:redstone_block
  minecraft:andesite -> minecraft:polished_andesite (the other family still converts)
```

Inverted leg (`e2e-hosted-selftest-50430363614.log`):

```
(selftest: must fail) asserting the chisel leaves minecraft:redstone_block in place)
FAIL: vanilla redstone_block became chisel:array/redstone_block, expected minecraft:redstone_block
EXIT:1
```

**The 0.2.34 package would fail every phase-41 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/redstone_block`, so phase 0z9's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 41 cannot convert. The `SELFTEST=redstone` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=72 ok=72` (exit 0).

### Package (0.2.35)

`chisel.hmod` - **953,289 B**, SHA-256
`4b83d88f1916523f02da41329cf9ff0b9e043aa2fa178e45ecce50f7226cdacf`, version-inside
0.2.35 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50430363614` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-three earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19) | **tested** - unchanged phases |
| **`redstone_block` family, 27 variants** | **tested** - phase 0z9 (place/read back of all 27, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 41 (vanilla -> array -> braid, twist -> wrap, andesite cross-check); control refusal; `SELFTEST=redstone` flips phase 41 |
| the redstone power emission of the carried blocks (`RedstoneBlock`/`RedstonePillarBlock` behaviour) | **not asserted in game** - carried by the `minecraft:redstone_block` template's behaviour; no phase reads a lamp or comparator. Recorded rather than claimed. |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **31 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 31 more material segments (smallest left: 32 styles, shared by 26 materials, e.g. `black_concrete`) |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.35)

> **0.2.35 - the redstone_block family.** Slice 35 adds the family at the jar census's
> smallest remaining count - twenty-seven styles (`array`, `braid`, ... `twist`) on the
> `minecraft:redstone_block` template - so vanilla redstone walks its twenty-seven styles
> and wraps back, and the `pillar`/`twist` styles keep their `axis` (default `y`). Upstream
> registers every one as a `RedstoneBlock` (and `pillar`/`twist` as its own
> `RedstonePillarBlock` emitting power 15), which is why the template is the redstone block
> itself; the jar lists all twenty-seven in `mineable/pickaxe`. Content: 2482 files
> (+196); the earlier 2286 untouched except lang, creative tab and the pickaxe tag.
> Version 0.2.35 (main head 0.2.21, the 0.2.34 PR #2829 still open); pin unchanged at
> `7ec3f5b`. Same gaps: 31 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=groundbox (ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404 run=50430363614); single backend: no other backend tried (queue order GitHub -> Cloudflare -> Sengi -> Groundbox: GH queued backlog 28 >= 20, Cloudflare platform-ineligible, Sengi credits-exhausted, Groundbox ready 4/10 - no Circle pipeline created)

## Next slice

- Family: `black_concrete` (32 styles; after this slice the smallest remaining count is 32,
  shared by 26 materials - the 16 concretes plus bricks, cobblestone, diorite,
  end_stone, glowstone, granite, ice, prismarine, purpur and quartz - and `black_concrete`
  is the alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly
  this slice's shape. Check `EzReg`'s base block for a concrete (`minecraft:black_concrete`)
  and the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/black_concrete`, digs
  it with the chisel and reads back `chisel:braid/black_concrete` by id (and the family's
  last style wrapping back to `minecraft:black_concrete`), with the `SELFTEST=concrete`
  leg flipping that one expectation to `EXIT:1`.

## Slice 36 - the black_concrete family (0.2.36)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim:
  "Family: `black_concrete` (32 styles; after this slice the smallest remaining count is 32,
  shared by 26 materials - the 16 concretes plus bricks, cobblestone, diorite, end_stone,
  glowstone, granite, ice, prismarine, purpur and quartz - and `black_concrete` is the
  alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this slice's
  shape. Check `EzReg`'s base block for a concrete (`minecraft:black_concrete`) and the jar's
  blockstates for axis styles before declaring."
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.35 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 953,289 B sha
  `4b83d88f...6cdacf` (matches main's 0.2.35 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.35`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs; the PR branch lists 0.2.35
  as newest, so **0.2.36 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 65 materials, 34 carried,
  31 remaining; the smallest remaining count is 32, shared by 26 materials, and
  `black_concrete` (32 styles) is the alphabetical first. No guessing.
- Resume-check: standing hosted green run 50430363614 on the 0.2.35 bytes; no in-flight work and
  no other live session on the port (no chisel process, no lock). Baseline 126 tests.
- Log: `../_shared/evidence/chisel/slice36-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:70-101`: `Reg("black_concrete", "<style>/black_concrete")` for
`array`, `braid`, `chaotic_bricks`, `chaotic_medium`, `chaotic_small`, `circular`, `cracked`,
`cracked_bricks`, `cut`, `dent`, `encased_bricks`, `french`, `jellybean`, `large_tile`, `layer`,
`mosaic`, `ornate`, `panel`, `pillar`, `prism`, `raw`, `road`, `slant`, `small_bricks`,
`soft_bricks`, `solid_bricks`, `tiles_medium`, `tiles_small`, `triple_bricks`, `twist`, `weaver`,
`zag`, in that order. `EzReg.java:55-57` splits the style id, adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:black_concrete`)
to the group before the style (`:79` adds the style) - there is **no special case for concrete**
(unlike glass, nether_brick, purpur, quartz and redstone) - and `:62-65` makes `pillar`/`twist`
the `PillarBlock`s. `VanillaChisel` has no concrete entry (0 hits), so the group is
`[minecraft:black_concrete, array, braid, ..., weaver, zag]` (33). The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z` (3 variants each); the
other thirty have one empty variant. All thirty-two are listed in `mineable/pickaxe` and in none
of the other carried tags (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
`needs_iron_tool`, `c:glass_blocks`: 0 hits each). The jar carries every input (blockstates,
item definitions, item/block models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c`, shallow clone at
`/tmp/opencode/chisel-upstream` (deleted after these findings). Files read:
`GeneratedRegister.java` (the black_concrete registrations), `EzReg.java` (the base block, the
group membership and the PillarBlock choice), `VanillaChisel.java` (no concrete entry).

### What changed

- `src/runtime.rs`: `BLACK_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 35; 2 new tests (the registration order; walk/wrap with
  a redstone cross-check and a `minecraft:white_concrete` refusal). The family-count assert
  says 35 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `black_concrete` family on template `minecraft:black_concrete`
  (the plain vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content
  2482 -> 2761 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 58 block models, 61 textures); 0 removed, and among the 2482
  pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice36-pre-hashes.txt` / `slice36-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z10 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 42 (array -> braid, vanilla concrete ->
  array, `zag` -> wrap, redstone_block still converting), `SELFTEST=concrete`, the control leg
  refuses `chisel:array/black_concrete`, the black-concrete loot table in the counterfactual
  leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the thirty-eighth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.36, thirty-five families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-five families, 2761 content files, the
  0.2.36 receipt.

### Red first (hosted)

Tests-only commit `dc1c4ce` (the const missing; no implementation, content or harness change):
run **50437571306** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `BLACK_CONCRETE_FAMILY` in this scope
    --> src/runtime.rs:2302:13
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice36-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50437571306/`.

### The ladder (hosted, this slice)

Green run **50438661703** (`test/github-actions-chisel` @ `a8d366f`; GitHub-hosted
`ubuntu-24.04`, manual template dispatch with `-f selftest_name=concrete`), conclusion
**success** (03:37:30Z queued -> 04:20:13Z completed); it was followed by the README-only
re-run **50443037864** (`@ 118ea99`, 04:24:05Z -> 05:03:51Z, same dispatch), also **success**,
whose package is the delivered one (`verify-sdk-package.py` caught the stale branch README in
the first package - see *Package*). The route probe printed
`ROUTE_BACKEND=github` (`ROUTE_RATIONALE=GH queued: GH queued backlog 29 >= 20; Cloudflare
ineligible (platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi unavailable
(sengi health: credits-exhausted ...); Groundbox at capacity (active 11/10; queued 1);
CircleCI token invalid/suspended`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.36` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 129 passed; 0 failed` / `EXIT:0` (baseline 126 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `9a6498d2...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| native build | `native-7ec3f5b-757e96498cd2 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=concrete | `FAIL: the chisel left chisel:braid/black_concrete, expected chisel:array/black_concrete` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given`.
Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z10: the black_concrete family's variants place and read back ==
  chisel:pillar/black_concrete[axis=x] -> chisel:pillar/black_concrete[axis=x]
  chisel:twist/black_concrete[axis=z] -> chisel:twist/black_concrete[axis=z]
  chisel:pillar/black_concrete (no properties) -> chisel:pillar/black_concrete[axis=y]
== phase 42: the black_concrete group and family isolation ==
  chisel:array/black_concrete -> chisel:braid/black_concrete (chisel block items 1 -> 1)
  minecraft:black_concrete -> chisel:array/black_concrete
  chisel:zag/black_concrete -> minecraft:black_concrete
  minecraft:redstone_block -> chisel:array/redstone_block (the other family still converts)
PASS: ... the thirty-two black-concrete styles placed and read back; ... walked the
black_concrete group (black_concrete->array->...->zag->black_concrete) with redstone_block
still converting in its own family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
  chisel:array/black_concrete -> chisel:braid/black_concrete (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/black_concrete, expected chisel:array/black_concrete
EXIT:1
```

**The 0.2.35 package would fail every phase-42 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/black_concrete`, so phase 0z10's `setblock` is refused
(the control leg prints exactly the message such a run gets - `{"error":"unknown block name"}`)
and phase 42 cannot convert. The `SELFTEST=concrete` leg is the proof the assertion is alive
on the new package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=74 ok=74` (exit 0).

### Package (0.2.36)

`chisel.hmod` - **1,039,914 B**, SHA-256
`80ce08003cf64d3c1903397bfcb1c780fdf14922ad5fe1a8be5b00f705054a55`, version-inside 0.2.36 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50443037864` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size).

The first green run's package was 1,039,137 B sha
`9a6498d2030e1cab1604097cadad3202adada19e6562a9a6b2b055199f917cfd` (`hmod-package-50438661703`),
and `verify-sdk-package.py` refused it: `package matches the tree differs: README.md`. Cause:
`gh-slice.sh prepare` carries a subset that does not include `README.md`, so the author repo's
stale README rode into the package while the port's README is the tree's. Per the campaign
rule (README drift is fixed on the hosted branch, never by a host-side rebuild), the port's
README was committed to `test/github-actions-chisel` (`118ea99`) and the workflow re-run
(50443037864); its package matches the tree on every packed file.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-four earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27) | **tested** - unchanged phases |
| **`black_concrete` family, 32 variants** | **tested** - phase 0z10 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 42 (array -> braid, vanilla -> array, the `zag` wrap, redstone cross-check); control refusal; `SELFTEST=concrete` flips phase 42; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **30 material families** | **not ported** - the slice boundary; the jar's blockstate census lists 30 more material segments (smallest left: 32 styles, shared by 25 materials, e.g. `blue_concrete`) |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.36)

> **0.2.36 - the black_concrete family.** Slice 36 adds a thirty-two-style concrete family -
> the same style set as andesite (`array`, `braid`, ... `weaver`, `zag`) on the
> `minecraft:black_concrete` template, `EzReg`'s plain vanilla base with `pillar`/`twist`
> as `PillarBlock`s - so vanilla black concrete walks its thirty-two styles and wraps back.
> Content: 2761 files (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier
> 2482 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.36
> (main head 0.2.21, the 0.2.35 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps:
> 30 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (route ROUTE_BACKEND=github kind=full; manual template dispatch runs=50438661703,50443037864 runner_label=ubuntu-24.04); single backend: no other backend tried (queue order GitHub first: GH queued backlog 29 >= 20, Cloudflare platform-ineligible, Sengi credits-exhausted, Groundbox at capacity 11/10, CircleCI token invalid/suspended -> GH queued fallback)

## Next slice

- Family: `blue_concrete` (32 styles; after this slice the smallest remaining count is 32,
  shared by 25 materials - the 15 remaining concretes plus bricks, cobblestone, diorite,
  end_stone, glowstone, granite, ice, prismarine, purpur and quartz - and `blue_concrete` is
  the alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this
  slice's shape. Check `EzReg`'s base block (`minecraft:blue_concrete`) and the jar's
  blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/blue_concrete`, digs it
  with the chisel and reads back `chisel:braid/blue_concrete` by id (and the family's last
  style wrapping back to `minecraft:blue_concrete`), with the `SELFTEST=blueconcrete` leg
  flipping that one expectation to `EXIT:1`.

## Slice 37 - the blue_concrete family (0.2.37)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim:
  "Family: `blue_concrete` (32 styles; after this slice the smallest remaining count is 32,
  shared by 25 materials - the 15 remaining concretes plus bricks, cobblestone, diorite,
  end_stone, glowstone, granite, ice, prismarine, purpur and quartz - and `blue_concrete` is the
  alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this slice's
  shape. Check `EzReg`'s base block (`minecraft:blue_concrete`) and the jar's blockstates for
  axis styles before declaring."
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.36 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,039,914 B
  sha `80ce0800...054a55` -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.36`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs; its branch lists 0.2.36
  as newest, so **0.2.37 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 65 materials, 35 carried,
  30 remaining; the smallest remaining count is 32, shared by 24 materials after this slice -
  the 14 remaining concretes plus bricks, cobblestone, diorite, end_stone, glowstone, granite,
  ice, prismarine, purpur and quartz - and `blue_concrete` (32 styles) was the alphabetical
  first. No guessing.
- Resume-check: standing hosted green run 50443037864 on the 0.2.36 bytes; no in-flight work and
  no other live session on the port (no chisel process, no lock). Baseline 129 tests.
- Log: `../_shared/evidence/chisel/slice37-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:70-101` (the concrete block): `Reg("blue_concrete", "<style>/blue_concrete")`
for `array`, `braid`, `chaotic_bricks`, `chaotic_medium`, `chaotic_small`, `circular`, `cracked`,
`cracked_bricks`, `cut`, `dent`, `encased_bricks`, `french`, `jellybean`, `large_tile`, `layer`,
`mosaic`, `ornate`, `panel`, `pillar`, `prism`, `raw`, `road`, `slant`, `small_bricks`,
`soft_bricks`, `solid_bricks`, `tiles_medium`, `tiles_small`, `triple_bricks`, `twist`, `weaver`,
`zag`, in that order. `EzReg.java:55-57` splits the style id, adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:blue_concrete`)
to the group before the style (`:79` adds the style) - there is **no special case for concrete**
(unlike glass, nether_brick, purpur, quartz and redstone) - and `:62-65` makes `pillar`/`twist`
the `PillarBlock`s. `VanillaChisel` has no concrete entry (0 hits), so the group is
`[minecraft:blue_concrete, array, braid, ..., weaver, zag]` (33). The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z` (3 variants each); the
other thirty have one empty variant. All thirty-two are listed in `mineable/pickaxe` and in none
of the other carried tags (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
`needs_iron_tool`, `c:glass_blocks`: 0 hits each). The jar carries every input (blockstates,
item definitions, item/block models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (read in the slice-36 analysis; the concrete
registration is the same loop for every concrete). Files read: `GeneratedRegister.java` (the
concrete registrations), `EzReg.java` (the base block, the group membership and the PillarBlock
choice), `VanillaChisel.java` (no concrete entry).

### What changed

- `src/runtime.rs`: `BLUE_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 36; 2 new tests (the registration order; walk/wrap with
  a black-concrete cross-check and a `minecraft:white_concrete` refusal). The family-count
  assert says 36 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `blue_concrete` family on template `minecraft:blue_concrete`
  (the plain vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content
  2761 -> 3040 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 58 block models, 61 textures); 0 removed, and among the 2761
  pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice37-pre-hashes.txt` / `slice37-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z11 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 43 (array -> braid, vanilla concrete ->
  array, `zag` -> wrap, black_concrete still converting), `SELFTEST=blueconcrete`, the control
  leg refuses `chisel:array/blue_concrete`, the blue-concrete loot table in the counterfactual
  leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the thirty-ninth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.37, thirty-six families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-six families, 3040 content files, the
  0.2.37 receipt.

### Red first (hosted)

Tests-only commit (`29de177`, the const missing; no implementation, content or harness change):
run **50448093792** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `BLUE_CONCRETE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice37-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50448093792/`.

### The ladder (hosted, this slice)

Green run **50448710301** (`test/github-actions-chisel` @ `ec82451`; GitHub-hosted `ubuntu-24.04`,
manual template dispatch with `-f selftest_name=blueconcrete`), conclusion **success**. Route
decision (queried with `gh-slice.sh route chisel --kind full`):
`ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04
ROUTE_RATIONALE=github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds, 3 Sengi, 4 Groundbox, 5 CircleCI; GH active 17/20, GH core 88%)`.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 132 passed; 0 failed` / `EXIT:0` (baseline 129 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `f2deb33e...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=blueconcrete | `FAIL: the chisel left chisel:braid/blue_concrete, expected chisel:array/blue_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z11: the blue_concrete family's variants place and read back ==
  chisel:pillar/blue_concrete[axis=x] -> chisel:pillar/blue_concrete[axis=x]
  chisel:twist/blue_concrete[axis=z] -> chisel:twist/blue_concrete[axis=z]
  chisel:pillar/blue_concrete (no properties) -> chisel:pillar/blue_concrete[axis=y]
== phase 43: the blue_concrete group and family isolation ==
  chisel:array/blue_concrete -> chisel:braid/blue_concrete (chisel block items 1 -> 1)
  minecraft:blue_concrete -> chisel:array/blue_concrete
  chisel:zag/blue_concrete -> minecraft:blue_concrete
  minecraft:black_concrete -> chisel:array/black_concrete (the other family still converts)
PASS: ... the thirty-two black-concrete styles and the thirty-two blue-concrete styles placed
and read back; ... walked the blue_concrete group (blue_concrete->array->...->zag->blue_concrete)
with black_concrete still converting in its own family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
  chisel:array/blue_concrete -> chisel:braid/blue_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/blue_concrete, expected chisel:array/blue_concrete
EXIT:1
```

**The 0.2.36 package would fail every phase-43 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/blue_concrete`, so phase 0z11's `setblock` is refused
(the control leg prints exactly the message such a run gets - `{"error":"unknown block name"}`)
and phase 43 cannot convert. The `SELFTEST=blueconcrete` leg is the proof the assertion is alive
on the new package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported
text-log artifacts only (no `e2e-shots` artifact), so no visual claim is made.
`check-e2e-logs.py chisel-e2e --strict` -> `logs=74 ok=74` (exit 0) before the slice; the slice's
own logs are the mirrored hosted ones above.

### Package (0.2.37)

`chisel.hmod` - **1,127,982 B**, SHA-256
`f2deb33ecb431024ef6e3a166ba6e3a7ea1000c9b868fdf7d7e3615e281d640c`, version-inside 0.2.37 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50448710301` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-five earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32) | **tested** - unchanged phases |
| **`blue_concrete` family, 32 variants** | **tested** - phase 0z11 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 43 (array -> braid, vanilla -> array, the `zag` wrap, black_concrete cross-check); control refusal; `SELFTEST=blueconcrete` flips phase 43; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **29 material families** | **not ported** - the slice boundary; the jar's 65 material segments, 36 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.37)

> **0.2.37 - the blue_concrete family.** Slice 37 adds a thirty-two-style concrete family - the
> same style set as black concrete (`array`, `braid`, ... `weaver`, `zag`) on the
> `minecraft:blue_concrete` template, `EzReg`'s plain vanilla base with `pillar`/`twist` as
> `PillarBlock`s - so vanilla blue concrete walks its thirty-two styles and wraps back.
> Content: 3040 files (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier
> 2761 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.37
> (main head 0.2.21, the 0.2.36 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps:
> 29 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (route ROUTE_BACKEND=github kind=full; manual template dispatch run=50448710301 runner_label=ubuntu-24.04; route rationale GH active 17/20, GH core 88%); single backend: no other backend tried

## Next slice

- Family: `brown_concrete` (32 styles; the smallest remaining count is 32, shared by 24
  materials - the 14 remaining concretes plus bricks, cobblestone, diorite, end_stone,
  glowstone, granite, ice, prismarine, purpur and quartz - and `brown_concrete` is the
  alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this slice's
  shape. Check `EzReg`'s base block (`minecraft:brown_concrete`) and the jar's blockstates for
  axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/brown_concrete`, digs it
  with the chisel and reads back `chisel:braid/brown_concrete` by id (and the family's last
  style wrapping back to `minecraft:brown_concrete`), with the `SELFTEST=brownconcrete` leg
  flipping that one expectation to `EXIT:1`.

## Slice 38 - the brown_concrete family (0.2.38)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim:
  "Family: `brown_concrete` (32 styles; the smallest remaining count is 32, shared by 24 materials -
  the 14 remaining concretes plus bricks, cobblestone, diorite, end_stone, glowstone, granite, ice,
  prismarine, purpur and quartz - and `brown_concrete` is the alphabetical first). Tier fit: `data`
  carry + the existing logic walk. In-game assertion: place `chisel:array/brown_concrete`, dig it and
  read back `chisel:braid/brown_concrete`, the family's last style wrapping back to
  `minecraft:brown_concrete`, with `SELFTEST=brownconcrete` flipping that one expectation."
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.37 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,127,982 B
  sha `f2deb33e...1d640c` -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.37`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs; its branch carries 0.2.37
  as newest, so **0.2.38 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 65 materials, 37 carried
  after this slice, 28 remaining; the smallest remaining count is 32, shared by 23 materials -
  the 13 remaining concretes plus bricks, cobblestone, diorite, end_stone, glowstone, granite,
  ice, prismarine, purpur and quartz - and `brown_concrete` (32 styles) was the alphabetical
  first. No guessing.
- Resume-check: standing hosted green run 50448710301 on the 0.2.37 bytes; no in-flight work and
  no other live session on the port. Baseline 132 tests.
- Log: `../_shared/evidence/chisel/slice38-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:70-101` (the concrete registration block): `Reg("brown_concrete",
"<style>/brown_concrete")` for `array`, `braid`, `chaotic_bricks`, `chaotic_medium`,
`chaotic_small`, `circular`, `cracked`, `cracked_bricks`, `cut`, `dent`, `encased_bricks`,
`french`, `jellybean`, `large_tile`, `layer`, `mosaic`, `ornate`, `panel`, `pillar`, `prism`,
`raw`, `road`, `slant`, `small_bricks`, `soft_bricks`, `solid_bricks`, `tiles_medium`,
`tiles_small`, `triple_bricks`, `twist`, `weaver`, `zag`, in that order.
`EzReg.java:55-57` splits the style id, adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:brown_concrete`)
to the group before the style (`:79` adds the style) - there is **no special case for concrete**
(unlike glass, nether_brick, purpur, quartz and redstone) - and `:62-65` makes `pillar`/`twist`
the `PillarBlock`s. `VanillaChisel` has no brown-concrete entry, so the group is
`[minecraft:brown_concrete, array, braid, ..., weaver, zag]` (33). The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z` (3 variants each); the
other thirty have one empty variant. All thirty-two are listed in `mineable/pickaxe` and in none
of the other carried tags (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
`needs_iron_tool`, `c:glass_blocks`: 0 hits each). The jar carries every input (blockstates,
item definitions, item/block models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (read in the slice-36/37 analysis; the concrete
registration is the same loop for every concrete). Files read: `GeneratedRegister.java` (the
concrete registrations), `EzReg.java` (the base block, the group membership and the PillarBlock
choice), `VanillaChisel.java` (no concrete entry).

### What changed

- `src/runtime.rs`: `BROWN_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 37; 2 new tests (the registration order; walk/wrap with
  a blue-concrete cross-check and a `minecraft:white_concrete` refusal). The family-count
  assert says 37 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `brown_concrete` family on template `minecraft:brown_concrete`
  (the plain vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content
  3040 -> 3319 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 58 block models, 61 textures); 0 removed, and among the 3040
  pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice38-pre-hashes.txt` / `slice38-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z12 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 44 (array -> braid, vanilla concrete ->
  array, `zag` -> wrap, blue_concrete still converting), `SELFTEST=brownconcrete`, the control
  leg refuses `chisel:array/brown_concrete`, the brown-concrete loot table in the
  counterfactual leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the fortieth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.38, thirty-seven families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-seven families, 3319 content files, the
  0.2.38 receipt.

### Red first (hosted)

Tests-only commit (the const missing; no implementation, content or harness change): run
**50453149373** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `BROWN_CONCRETE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice38-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50453149373/`.

### The ladder (hosted, this slice)

Green run **50457327390** (`test/github-actions-chisel` @ `b27043f`; GitHub-hosted `ubuntu-24.04`,
manual template dispatch with `-f selftest_name=brownconcrete -f runner_label=ubuntu-24.04`),
conclusion **success**. Route decision (queried with `gh-slice.sh route chisel --kind full`):
`ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04
ROUTE_RATIONALE=GH queued: GH queued backlog 27 >= 20; Cloudflare ineligible (platform boundary:
cannot run cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox at
capacity (active 10/10); CircleCI token invalid/suspended`.

An earlier green run **50454140417** (@ `57a8b5a`) passed the same ladder and e2e, but its
package embedded the author repo's stale `README.md`: `gh-slice.sh prepare` carries the slice
bytes without README, so the branch kept `main`'s old copy. The README was committed to the
branch (`b27043f`, `[skip ci]`) and the workflow re-run; 50457327390 is the delivered one and
50454140417's package is superseded (its evidence stays under
`../_shared/evidence/github-actions-probes/chisel/run-50454140417/`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 135 passed; 0 failed` / `EXIT:0` (baseline 132 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `7875a164...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=brownconcrete | `FAIL: the chisel left chisel:braid/brown_concrete, expected chisel:array/brown_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z12: the brown_concrete family's variants place and read back ==
  chisel:pillar/brown_concrete[axis=x] -> chisel:pillar/brown_concrete[axis=x]
  chisel:twist/brown_concrete[axis=z] -> chisel:twist/brown_concrete[axis=z]
  chisel:pillar/brown_concrete (no properties) -> chisel:pillar/brown_concrete[axis=y]
== phase 44: the brown_concrete group and family isolation ==
  chisel:array/brown_concrete -> chisel:braid/brown_concrete (chisel block items 1 -> 1)
  minecraft:brown_concrete -> chisel:array/brown_concrete
  chisel:zag/brown_concrete -> minecraft:brown_concrete
  minecraft:blue_concrete -> chisel:array/blue_concrete (the other family still converts)
PASS: ... the thirty-two black-concrete styles and the thirty-two blue-concrete styles and the
thirty-two brown-concrete styles placed and read back; ... walked the brown_concrete group
(brown_concrete->array->...->zag->brown_concrete) with blue_concrete still converting in its own
family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`):

```
FAIL: the chisel left chisel:braid/brown_concrete, expected chisel:array/brown_concrete
EXIT:1
```

**The 0.2.37 package would fail every phase-44 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/brown_concrete`, so phase 0z12's `setblock` is refused and phase 44
cannot convert. The `SELFTEST=brownconcrete` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.38)

`chisel.hmod` - **1,216,713 B**, SHA-256
`7875a1649658c6e0b1093b71f0878aa71bfc51dac27856f2f775c8f219fed80f`, version-inside 0.2.38 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50457327390` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-six earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32) | **tested** - unchanged phases |
| **`brown_concrete` family, 32 variants** | **tested** - phase 0z12 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 44 (array -> braid, vanilla -> array, the `zag` wrap, blue_concrete cross-check); control refusal; `SELFTEST=brownconcrete` flips phase 44; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **28 material families** | **not ported** - the slice boundary; the jar's 65 material segments, 37 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.38)

> **0.2.38 - the brown_concrete family.** Slice 38 adds a thirty-two-style concrete family - the
> same style set as black and blue concrete (`array`, `braid`, ... `weaver`, `zag`) on the
> `minecraft:brown_concrete` template, `EzReg`'s plain vanilla base with `pillar`/`twist` as
> `PillarBlock`s - so vanilla brown concrete walks its thirty-two styles and wraps back.
> Content: 3319 files (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier
> 3040 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.38
> (main head 0.2.21, the 0.2.37 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps:
> 28 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50457327390 runner_label=ubuntu-24.04; manual template dispatch -f selftest_name=brownconcrete; route rationale GH queued backlog 27 >= 20, Cloudflare ineligible, Sengi unavailable, Groundbox at capacity, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `bricks` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 23 materials - the 13 remaining concretes plus bricks, cobblestone, diorite,
  end_stone, glowstone, granite, ice, prismarine, purpur and quartz - and `bricks` is the
  alphabetical first). Tier fit: `data` carry + the existing logic walk, exactly this slice's
  shape. Check `EzReg`'s base block (`minecraft:bricks`) and the jar's blockstates for axis
  styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/bricks`, digs it with the
  chisel and reads back `chisel:braid/bricks` by id (and the family's last style wrapping back to
  `minecraft:bricks`), with the `SELFTEST=bricks` leg flipping that one expectation to `EXIT:1`.

## Slice 39 - the bricks family (0.2.39)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice39-gate.log`: `bricks` (32 styles; the smallest remaining count
  is 32, shared by 23 materials, and `bricks` is the alphabetical first).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.38 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,216,713 B
  sha `7875a164...` -> **no recut** (already at pin; this slice is a product change, so it bumps).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.38`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs, so **0.2.39 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 65 materials, 37 carried
  before this slice, 28 remaining; the smallest remaining count is 32, shared by 23 materials -
  the 13 remaining concretes plus bricks, cobblestone, diorite, end_stone, glowstone, granite,
  ice, prismarine, purpur and quartz - and `bricks` was the alphabetical first. No guessing.
- Resume-check: standing hosted green run 50457327390 on the 0.2.38 bytes; no in-flight work and
  no other live session on the port. Baseline 135 tests.
- Log: `../_shared/evidence/chisel/slice39-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:139-170`: the thirty-two `Reg("bricks", "<style>/bricks")` calls in
this order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked,
cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate,
panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `EzReg.java:55-57` splits the style id and adds the
material's vanilla block (`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` =
`minecraft:bricks`) to the group before the style (`:79` adds the style); there is **no special
case for bricks** (unlike glass, nether_brick, purpur, quartz and redstone), and `:62-65` makes
`pillar`/`twist` the `PillarBlock`s. `VanillaChisel` has no plain-bricks entry, so the group is
`[minecraft:bricks, array, braid, ..., weaver, zag]` (33). The jar's own blockstates confirm:
32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`; all thirty-two are listed in
`mineable/pickaxe` and in none of the other carried tags (`mineable/axe`, `mineable/shovel`,
`needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`: 0 hits each). The jar carries every
input (blockstates, item definitions, item/block models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-bricks`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `BRICKS_FAMILY` (33: the vanilla block + the 32 styles in registration order)
  + `FAMILIES` now 38; 2 new tests (the registration order; walk/wrap with a brown-concrete
  cross-check and a `minecraft:cracked_stone_bricks` refusal). The family-count assert says 38 and
  the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `bricks` family on template `minecraft:bricks` (the plain vanilla
  base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content 3319 -> 3598 files
  (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item models,
  58 block models, 61 textures); 0 removed, and among the 3319 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice39-pre-hashes.txt` / `slice39-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z13 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 45 (array -> braid, vanilla bricks ->
  array, `zag` -> wrap, brown_concrete still converting), `SELFTEST=bricks`, the control leg
  refuses `chisel:array/bricks`, the bricks array loot table in the counterfactual leg,
  creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the forty-first leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.39, thirty-eight families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-eight families, 3598 content files, the
  0.2.39 receipt.

### Red first (hosted)

Tests-only commit (the const missing; no implementation, content or harness change): run
**50460758337** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `BRICKS_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice39-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50460758337/`.

### The ladder (hosted, this slice)

Green run **50467631559** (`test/github-actions-chisel` @ `af3ecd7`; GitHub-hosted
`ubuntu-24.04`, manual template dispatch with `-f selftest_name=bricks -f runner_label=ubuntu-24.04`),
conclusion **success**. Route decision (queried with `gh-slice.sh route chisel --kind full`
before dispatch - and again right before it, both times with GitHub as the outcome):
`ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04
ROUTE_RATIONALE=GH queued: GH unavailable: circuit-open: queue-stalled ...; Cloudflare
ineligible (platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi unavailable
(credits-exhausted); Groundbox at capacity; CircleCI token invalid/suspended`.

Two earlier attempts were superseded. **50462251168** (@ `054dea2`) passed the ladder (138
tests) but its default e2e leg failed at **phase 41** - a pre-existing harness race, not this
slice's code: phase 40's silk-touch glass drop was still a chisel block item when phase 41 read
its "nothing was mined" delta (`chisel block items 1 -> 0`), while the conversion itself
succeeded; the harness now clears leftover item entities before that count
(`kill @e[type=minecraft:item]` after phase 40's `clear @s`). **50465428697** (@ `a9dc02c`) then
passed every leg, but its package embedded the author repo's stale `README.md`: `gh-slice.sh
prepare` carries the slice bytes without README, so the branch kept main's old copy. The README
was committed to the branch (`af3ecd7`, `[skip ci]`) and the workflow re-dispatched; the run
above is the delivered one.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 138 passed; 0 failed` / `EXIT:0` (baseline 135 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `3773c939...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=bricks | `FAIL: the chisel left chisel:braid/bricks, expected chisel:array/bricks` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z13: the bricks family's variants place and read back ==
  chisel:pillar/bricks[axis=x] -> chisel:pillar/bricks[axis=x]
  chisel:twist/bricks[axis=z] -> chisel:twist/bricks[axis=z]
  chisel:pillar/bricks (no properties) -> chisel:pillar/bricks[axis=y]
== phase 45: the bricks group and family isolation ==
  chisel:array/bricks -> chisel:braid/bricks (chisel block items 0 -> 0)
  minecraft:bricks -> chisel:array/bricks
  chisel:zag/bricks -> minecraft:bricks
  minecraft:brown_concrete -> chisel:array/brown_concrete (the other family still converts)
```

and from the default leg's PASS line (excerpt):

```
PASS: ... the thirty-two brown-concrete styles and the thirty-two bricks styles placed and
read back; ... walked the bricks group (bricks->array->...->zag->bricks) with brown_concrete
still converting in its own family; the chisel phases mined and dropped nothing; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=bricks`):

```
  chisel:array/bricks -> chisel:braid/bricks (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/bricks, expected chisel:array/bricks
EXIT:1
```

**The 0.2.38 package would fail every phase-45 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/bricks`, so phase 0z13's `setblock` is refused and phase 45 cannot
convert. The `SELFTEST=bricks` leg is the proof the assertion is alive on the new package (it
fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.39)

`chisel.hmod` - **1,301,766 B**, SHA-256
`3773c939dc420d030586edc2f8f60f72f02023fae263636fb3b1c6c92c38129e`, version-inside 0.2.39 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50467631559` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size).
`verify-sdk-package.py chisel` -> 1/1, every check ok (the earlier 1,300,902 B
`4ba5bef6...` package of run 50465428697 is superseded: its packed README was the author
repo's stale copy).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-seven earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32) | **tested** - unchanged phases |
| **`bricks` family, 32 variants** | **tested** - phase 0z13 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 45 (array -> braid, vanilla -> array, the `zag` wrap, brown_concrete cross-check); control refusal; `SELFTEST=bricks` flips phase 45; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **27 material families** | **not ported** - the slice boundary; the jar's 65 material segments, 38 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.39)

> **0.2.39 - the bricks family.** Slice 39 adds a thirty-two-style family - the same style set as
> the concretes (`array`, `braid`, ... `weaver`, `zag`) on the `minecraft:bricks` template,
> `EzReg`'s plain vanilla base with `pillar`/`twist` as `PillarBlock`s - so vanilla bricks walk
> their thirty-two styles and wrap back. Content: 3598 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe`. The earlier 3319 files are untouched except lang, creative
> tab and the pickaxe tag. Version 0.2.39 (main head 0.2.21, the 0.2.38 PR #2829 still open); pin
> unchanged at `7ec3f5b`. Same gaps: 27 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50467631559 runner_label=ubuntu-24.04; manual template dispatch -f selftest_name=bricks; route rationale GH queued fallback - circuit-open queue-stalled, Cloudflare ineligible, Sengi credits-exhausted, Groundbox at capacity, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `cobblestone` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 22 materials - the 13 remaining concretes plus cobblestone, diorite, end_stone,
  glowstone, granite, ice, prismarine, purpur and quartz - and `cobblestone` is the alphabetical
  first). Tier fit: `data` carry + the existing logic walk, exactly this slice's shape. Check
  `EzReg`'s base block (`minecraft:cobblestone`) and the jar's blockstates for axis styles
  before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/cobblestone`, digs it with
  the chisel and reads back `chisel:braid/cobblestone` by id (and the family's last style
  wrapping back to `minecraft:cobblestone`), with the `SELFTEST=cobblestone` leg flipping that
  one expectation to `EXIT:1`.

## Slice 40 - the cobblestone family (0.2.40)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice40-gate.log`: `cobblestone` (32 styles; the smallest
  remaining count is 32, shared by 22 materials, and `cobblestone` is the alphabetical first).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.39 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,301,766 B
  sha `3773c939...` -> **no recut** (already at pin; this slice is a product change, so it bumps).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.39`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs, so **0.2.40 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 65 materials, 38 carried
  before this slice, 27 remaining; the smallest remaining count is 32, shared by 22 materials -
  the 13 remaining concretes plus cobblestone, diorite, end_stone, glowstone, granite, ice,
  prismarine, purpur and quartz - and `cobblestone` was the alphabetical first. No guessing.
- Resume-check: standing hosted green run 50467631559 on the 0.2.39 bytes; no in-flight work and
  no other live session on the port. Baseline 135 tests.
- Log: `../_shared/evidence/chisel/slice40-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:238-269`: the thirty-two `Reg("cobblestone", "<style>/cobblestone")`
calls in this order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular,
cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic,
ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks,
tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `EzReg.java:55-57` splits the style
id and adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:cobblestone`) to
the group before the style (`:79` adds the style); there is **no special case for cobblestone**
(unlike glass, nether_brick, purpur, quartz and redstone), and `:62-65` makes `pillar`/`twist` the
`PillarBlock`s. `VanillaChisel` has no cobblestone entry, so the group is
`[minecraft:cobblestone, array, braid, ..., weaver, zag]` (33). The jar's own blockstates confirm:
32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`; all thirty-two are listed in
`mineable/pickaxe` and in none of the other carried tags (`mineable/axe`, `mineable/shovel`,
`needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`: 0 hits each). The jar carries every
input (blockstates, item definitions, item/block models, loot tables, textures, lang).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-cobblestone`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `COBBLESTONE_FAMILY` (33: the vanilla block + the 32 styles in registration
  order) + `FAMILIES` now 39; 2 new tests (the registration order; walk/wrap with a bricks
  cross-check and a `minecraft:mossy_cobblestone` refusal). The family-count assert says 39 and
  the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `cobblestone` family on template `minecraft:cobblestone` (the plain
  vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content 3598 -> 3877 files
  (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item models,
  58 block models, 61 textures); 0 removed, and among the 3598 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice40-pre-hashes.txt` / `slice40-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z14 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 46 (array -> braid, vanilla cobblestone ->
  array, `zag` -> wrap, bricks still converting), `SELFTEST=cobblestone`, the control leg refuses
  `chisel:array/cobblestone`, the cobblestone array loot table in the counterfactual leg,
  creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the forty-second leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.40, thirty-nine families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: thirty-nine families, 3877 content files, the
  0.2.40 receipt.

### Red first (hosted)

Tests-only commit (the const missing; no implementation, content or harness change): run
**50471274066** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `COBBLESTONE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice40-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50471274066/`.

### The ladder (hosted, this slice)

Green run **50474938007** (`test/github-actions-chisel` @ `e2659d5`; GitHub-hosted
`ubuntu-24.04`, manual template dispatch with `-f selftest_name=cobblestone -f
runner_label=ubuntu-24.04`), conclusion **success**. Route decision (queried with
`gh-slice.sh route chisel --kind full`):
`ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04
ROUTE_RATIONALE=GH queued: GH unavailable: circuit-open: queue-stalled ...; GH queued backlog
>= 20; Cloudflare ineligible (platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi
unavailable (credits-exhausted); Groundbox unavailable (held: free minutes used); CircleCI token
invalid/suspended`. `gh-slice.sh dispatch` refused admission at the queue cap / open circuit, so
the documented manual template dispatch was used (the same backend).

One earlier run was superseded. **50471976670** (@ `4dd0ff7`) passed the ladder and every e2e
leg, but its package embedded the author repo's stale `README.md`: `gh-slice.sh prepare` carries
the slice bytes without README, so the branch kept `main`'s old copy. The README was committed
to the branch (`e2659d5`, `[skip ci]`) and the workflow dispatched; 50474938007 is the delivered
one and 50471976670's package is superseded (its evidence stays under
`../_shared/evidence/github-actions-probes/chisel/run-50471976670/`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 140 passed; 0 failed` / `EXIT:0` (baseline 135 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `b62c1661...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=cobblestone | `FAIL: the chisel left chisel:braid/cobblestone, expected chisel:array/cobblestone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z14: the cobblestone family's variants place and read back ==
  chisel:pillar/cobblestone[axis=x] -> chisel:pillar/cobblestone[axis=x]
  chisel:twist/cobblestone[axis=z] -> chisel:twist/cobblestone[axis=z]
  chisel:pillar/cobblestone (no properties) -> chisel:pillar/cobblestone[axis=y]
== phase 46: the cobblestone group and family isolation ==
  chisel:array/cobblestone -> chisel:braid/cobblestone (chisel block items 0 -> 0)
  minecraft:cobblestone -> chisel:array/cobblestone
  chisel:zag/cobblestone -> minecraft:cobblestone
  minecraft:bricks -> chisel:array/bricks (the other family still converts)
```

and from the default leg's PASS line (excerpt):

```
PASS: ... the thirty-two brown-concrete styles and the thirty-two bricks styles and the
thirty-two cobblestone styles placed and read back; ... walked the cobblestone group
(cobblestone->array->...->zag->cobblestone) with bricks still converting in its own family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=cobblestone`):

```
  chisel:array/cobblestone -> chisel:braid/cobblestone (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/cobblestone, expected chisel:array/cobblestone
EXIT:1
```

**The 0.2.39 package would fail every phase-46 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/cobblestone`, so phase 0z14's `setblock` is refused and phase 46
cannot convert. The `SELFTEST=cobblestone` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.40)

`chisel.hmod` - **1,389,006 B**, SHA-256
`b62c1661d9f181535ef362ffdc0e3fb50cf292c591becc128f558e8b08b655f9`, version-inside 0.2.40 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50474938007` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size). The
packed `README.md` is byte-identical to the port's (`b691ad5f...`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-eight earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32) | **tested** - unchanged phases |
| **`cobblestone` family, 32 variants** | **tested** - phase 0z14 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 46 (array -> braid, vanilla -> array, the `zag` wrap, bricks cross-check); control refusal; `SELFTEST=cobblestone` flips phase 46; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **26 material families** | **not ported** - the slice boundary; the jar's 65 material segments, 39 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.40)

> **0.2.40 - the cobblestone family.** Slice 40 adds a thirty-two-style family - the same style
> set as the concretes and bricks (`array`, `braid`, ... `weaver`, `zag`) on the
> `minecraft:cobblestone` template, `EzReg`'s plain vanilla base with `pillar`/`twist` as
> `PillarBlock`s - so vanilla cobblestone walks its thirty-two styles and wraps back. Content:
> 3877 files (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier 3598 files
> are untouched except lang, creative tab and the pickaxe tag. Version 0.2.40 (main head 0.2.21,
> the 0.2.39 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps: 26 material families,
> the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50474938007; manual template dispatch after gh-slice admission refused at queue cap; route rationale GH queued - circuit-open queue-stalled, backlog >= 20, Cloudflare ineligible, Sengi credits-exhausted, Groundbox held, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `cyan_concrete` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 21 materials - the 13 remaining concretes plus diorite, end_stone, glowstone,
  granite, ice, prismarine, purpur and quartz - and `cyan_concrete` is the alphabetical first).
  Tier fit: `data` carry + the existing logic walk, exactly this slice's shape. Check `EzReg`'s
  base block (`minecraft:cyan_concrete`) and the jar's blockstates for axis styles before
  declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/cyan_concrete`, digs it with
  the chisel and reads back `chisel:braid/cyan_concrete` by id (and the family's last style
  wrapping back to `minecraft:cyan_concrete`), with the `SELFTEST=cyanconcrete` leg flipping that
  one expectation to `EXIT:1`.

## Slice 41 - the cyan_concrete family (0.2.41)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice41-gate.log`: `cyan_concrete` (32 styles; the smallest
  remaining count is 32, shared by 21 materials, and `cyan_concrete` is the alphabetical first).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.40 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,389,006 B
  sha `b62c1661...` -> **no recut** (already at pin; this slice is a product change, so it bumps).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.40`, branch
  `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs, so **0.2.41 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar's blockstates: 32 cyan_concrete
  blockstates; exactly `pillar` and `twist` carry the `axis` property (three variants each); all
  thirty-two are listed in `mineable/pickaxe` and in no other carried tag (`mineable/axe`,
  `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`: 0 hits each); 445
  jar entries name cyan_concrete (blockstates, item definitions, item/block models, loot tables,
  textures, lang). No guessing.
- Resume-check: standing hosted green run 50474938007 on the 0.2.40 bytes; no in-flight work and
  no other live session on the port. Baseline 140 tests.
- Log: `../_shared/evidence/chisel/slice41-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:284-315`: the thirty-two `Reg("cyan_concrete", "<style>/cyan_concrete")`
calls in this order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular,
cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic,
ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks,
tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `EzReg.java:55-57` splits the style
id and adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:cyan_concrete`)
to the group before the style (`:79` adds the style); there is **no special case for concrete**
(unlike glass, nether_brick, purpur, quartz and redstone), and `:62-65` makes `pillar`/`twist` the
`PillarBlock`s. `VanillaChisel` has no concrete entry (grep `concrete`: 0 hits), so the group is
`[minecraft:cyan_concrete, array, braid, ..., weaver, zag]` (33). The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`; the other thirty have
one empty variant.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-cyan_concrete`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `CYAN_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 40; 2 new tests (the registration order; walk/wrap with a
  cobblestone cross-check and a `minecraft:cyan_terracotta` refusal). The family-count assert
  says 40 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `cyan_concrete` family on template `minecraft:cyan_concrete`
  (the plain vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content
  3877 -> 4156 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions,
  32 item models, 58 block models, 61 textures); 0 removed, and among the 3877 pre-slice files
  only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice41-pre-hashes.txt` / `slice41-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z15 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 47 (array -> braid, vanilla cyan_concrete ->
  array, `zag` -> wrap, cobblestone still converting), `SELFTEST=cyanconcrete`, the control leg
  refuses `chisel:array/cyan_concrete`, the cyan-concrete array loot table in the counterfactual
  leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the forty-third leg (and its
  header count and the missing slice-40 leg comment are repaired).
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.41, forty families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty families, 4156 content files, the 0.2.41
  receipt.

### Red first (hosted)

Tests-only commit (the const missing; no implementation, content or harness change): run
**50478492801** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `CYAN_CONCRETE_FAMILY` in this scope
    --> src/runtime.rs:2862:13
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red is
the new tests and nothing else. Log: `../_shared/evidence/chisel/slice41-test-red.log`; mirrored
under `../_shared/evidence/github-actions-probes/chisel/run-50478492801/`.

### The ladder (hosted, this slice)

Green run **50479166920** (`test/github-actions-chisel` @ `dbb88ca`; GitHub-hosted
`ubuntu-24.04`, manual template dispatch with `-f selftest_name=cyanconcrete -f
runner_label=ubuntu-24.04`), conclusion **success**. Route decision:
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` with the rationale
`GH queued: GH unavailable: circuit-open: queue-stalled backend=github run=50474531464 status=queued
age=1817s; GH queued backlog 35 >= 20; Cloudflare ineligible (platform boundary: cannot run cargo
ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox unavailable
(quota-exhausted); CircleCI token invalid/suspended`. `gh-slice.sh dispatch` refused admission at
the open circuit (`ROUTE_ADMISSION backend=github allowed=no reason=circuit-open: queue-stalled`),
so the documented manual template dispatch was used (the same backend).

One run was superseded: **50479100010** (@ `d6cda5b`, the `prepare` push) was cancelled by the
workflow's concurrency group when the manual dispatch started. `gh-slice.sh prepare` carries the
slice bytes without `README.md`, so the updated README was committed to the branch first
(`dbb88ca`, `[skip ci]`) - the delivered package's README is byte-identical to the port's
(`6d1b5268...`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 143 passed; 0 failed` / `EXIT:0` (baseline 140 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `9895ce60...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| native build | `native-7ec3f5b-681b70bf796d built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=cyanconcrete | `FAIL: the chisel left chisel:braid/cyan_concrete, expected chisel:array/cyan_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z15: the cyan_concrete family's variants place and read back ==
  chisel:pillar/cyan_concrete[axis=x] -> chisel:pillar/cyan_concrete[axis=x]
  chisel:twist/cyan_concrete[axis=z] -> chisel:twist/cyan_concrete[axis=z]
  chisel:pillar/cyan_concrete (no properties) -> chisel:pillar/cyan_concrete[axis=y]
== phase 47: the cyan_concrete group and family isolation ==
  chisel:array/cyan_concrete -> chisel:braid/cyan_concrete (chisel block items 0 -> 0)
  minecraft:cyan_concrete -> chisel:array/cyan_concrete
  chisel:zag/cyan_concrete -> minecraft:cyan_concrete
  minecraft:cobblestone -> chisel:array/cobblestone (the other family still converts)
```

and from the default leg's PASS line (excerpt):

```
PASS: ... the thirty-two brown-concrete styles and the thirty-two bricks styles and the
thirty-two cobblestone styles and the thirty-two cyan-concrete styles placed and read back; ...
walked the cyan_concrete group (cyan_concrete->array->...->zag->cyan_concrete) with cobblestone
still converting in its own family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=cyanconcrete`):

```
  chisel:array/cyan_concrete -> chisel:braid/cyan_concrete (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/cyan_concrete, expected chisel:array/cyan_concrete
EXIT:1
```

**The 0.2.40 package would fail every phase-47 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/cyan_concrete`, so phase 0z15's `setblock` is refused and phase 47
cannot convert. The `SELFTEST=cyanconcrete` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.41)

`chisel.hmod` - **1,477,703 B**, SHA-256
`9895ce60871bc208388a40f6dae001403ce72498ef544d758ec0b64944560a4f`, version-inside 0.2.41 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50479166920` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size). The
packed `README.md` is byte-identical to the port's (`6d1b5268...`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the thirty-nine earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32) | **tested** - unchanged phases |
| **`cyan_concrete` family, 32 variants** | **tested** - phase 0z15 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 47 (array -> braid, vanilla -> array, the `zag` wrap, cobblestone cross-check); control refusal; `SELFTEST=cyanconcrete` flips phase 47; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **25 material families** | **not ported** - the slice boundary; the jar's material segments, 40 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.41)

> **0.2.41 - the cyan_concrete family.** Slice 41 adds a thirty-two-style family - the same style
> set as the concretes and bricks (`array`, `braid`, ... `weaver`, `zag`) on the
> `minecraft:cyan_concrete` template, `EzReg`'s plain vanilla base with `pillar`/`twist` as
> `PillarBlock`s - so vanilla cyan concrete walks its thirty-two styles and wraps back. Content:
> 4156 files (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier 3877 files
> are untouched except lang, creative tab and the pickaxe tag. Version 0.2.41 (main head 0.2.21,
> the 0.2.40 PR #2829 still open); pin unchanged at `7ec3f5b`. Same gaps: 25 material families,
> the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50479166920; manual template dispatch after gh-slice admission refused at the open circuit; route rationale GH queued - circuit-open queue-stalled, backlog >= 20, Cloudflare ineligible, Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `diorite` (32 styles - the same style set just carried for cyan_concrete: array, braid,
  chaotic_bricks, ..., weaver, zag; after this slice the smallest remaining count is still 32,
  shared by 20 materials - the 12 remaining concretes plus diorite, end_stone, glowstone,
  granite, ice, prismarine, purpur and quartz - and `diorite` is the alphabetical first). Tier
  fit: the same `data` carry + existing logic walk. Check `EzReg`'s base block
  (`minecraft:diorite`) and `VanillaChisel`'s diorite entry (it may register polished diorite
  first, as it does for andesite) and the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/diorite`, digs it with the
  chisel and reads back `chisel:braid/diorite` by id (and the family's last style wrapping back
  to the group's first vanilla member), with the `SELFTEST=diorite` leg flipping that one
  expectation to `EXIT:1`.

## Slice 42 - the diorite family (0.2.42)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice42-gate.log`: `diorite` (32 styles; the smallest
  remaining count is 32, shared by 20 materials, and `diorite` is the alphabetical first).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.41 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,477,703 B
  sha `9895ce60...` -> **no recut** (already at pin; this slice is a product change, so it bumps).
- Merge state: registry `main` entry head **0.2.21**; PR **#2829** (`Update chisel 0.2.41`,
  branch `submit/chisel-0.2.22`) is **OPEN, not merged** (`mergedAt: null`, read via
  `gh pr view 2829 --json state,mergedAt`); no other open chisel PRs, so **0.2.42 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar: 447 diorite-named entries; 32 diorite
  blockstates; exactly `pillar` and `twist` carry the `axis` property (three variants each);
  all thirty-two are listed in `mineable/pickaxe` and in no other carried tag (`mineable/axe`,
  `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`: 0 hits each); 32 item definitions,
  32 item models, 61 block models, 146 textures, 32 loot tables. No guessing.
- Resume-check: standing hosted green run 50479166920 on the 0.2.41 bytes; no in-flight work
  and no other live session on the port. Baseline 143 tests.
- Log: `../_shared/evidence/chisel/slice42-gate.log`.

### The family (upstream cites)

`block/GeneratedRegister.java:379-410`: the thirty-two `Reg("diorite", "<style>/diorite")`
calls in this order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular,
cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic,
ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks,
tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java:43` registers
`"diorite", "polished_diorite"` first, so the group starts with both vanilla blocks;
`EzReg.java` splits the style id and adds the material's vanilla block
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:diorite`) to the
group before the style, with **no special case for diorite**, and makes `pillar`/`twist` the
`PillarBlock`s. The jar's own blockstates confirm: 32 files, and exactly `pillar` and `twist`
carry `axis=x/y/z`; the other thirty have one empty variant.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-diorite`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `DIORITE_FAMILY` (34: the two vanilla blocks + the 32 styles in
  registration order) + `FAMILIES` now 41; 2 new tests (the registration order; walk/wrap with
  a cyan_concrete cross-check and a `minecraft:granite` refusal). The family-count assert says
  41 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `diorite` family on template `minecraft:diorite` (the plain
  vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content 4156 -> 4435
  files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item
  models, 58 block models, 61 textures); 0 removed, and among the 4156 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice42-pre-hashes.txt` / `slice42-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z16 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 48 (array -> braid, vanilla diorite ->
  polished diorite -> array, `zag` -> wrap, bricks still converting), `SELFTEST=diorite`, the
  control leg refuses `chisel:array/diorite`, the diorite array loot table in the
  counterfactual leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the forty-fourth
  leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.42, forty-one families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-one families, 4435 content files, the
  0.2.42 receipt.

### Red first (hosted)

Tests-only commit (the const missing; no implementation, content or harness change): run
**50483677294** (push-triggered, GitHub-hosted @ `ab20399`, `fmt.log` `EXIT:0`), conclusion
**failure**; `unit.log` reads:

```
error[E0425]: cannot find value `DIORITE_FAMILY` in this scope
    --> src/runtime.rs:2974:13
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice42-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50483677294/`.

### The ladder (hosted, this slice)

Green run **50485528407** (`test/github-actions-chisel` @ `b002276`; GitHub-hosted
`ubuntu-24.04`, manual template dispatch with `-f selftest_name=diorite -f
runner_label=ubuntu-24.04`), conclusion **success**. Route decision:
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` with the rationale
`GH queued: GH unavailable: circuit-open: queue-stalled backend=github run=50482422101
status=queued age=1819s; GH queued backlog 33 >= 20; Cloudflare ineligible (platform boundary:
cannot run cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox
unavailable (quota-exhausted); CircleCI token invalid/suspended`. `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used on the same backend.

One run was superseded: **50485469986** (@ `f55e447`, the `prepare` push) was cancelled by the
workflow's concurrency group when the manual dispatch started. `gh-slice.sh prepare` carries no
`README.md`, so the updated README was committed to the branch first (`b002276`, `[skip ci]`) -
the delivered package's README is byte-identical to the port's (`6f125047...`).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 146 passed; 0 failed` / `EXIT:0` (baseline 143 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both sha `1d35a43e...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` (`SDK_PIN=7ec3f5b...`) |
| native build | `native-7ec3f5b-6201b9f7e37b built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=diorite | `FAIL: the chisel left chisel:braid/diorite, expected chisel:array/diorite` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z16: the diorite family's variants place and read back ==
  chisel:pillar/diorite[axis=x] -> chisel:pillar/diorite[axis=x]
  chisel:twist/diorite[axis=z] -> chisel:twist/diorite[axis=z]
  chisel:pillar/diorite (no properties) -> chisel:pillar/diorite[axis=y]
== phase 48: the diorite group and family isolation ==
  chisel:array/diorite -> chisel:braid/diorite (chisel block items 0 -> 0)
  minecraft:diorite -> minecraft:polished_diorite
  minecraft:polished_diorite -> chisel:array/diorite
  chisel:zag/diorite -> minecraft:diorite
```

and from the default leg's PASS line (excerpt):

```
PASS: ... the thirty-two cobblestone styles and the thirty-two cyan-concrete styles and the
thirty-two diorite styles placed and read back; ... walked the diorite group
(diorite->polished_diorite->array->...->zag->diorite) with bricks still converting in its own
family; ...
EXIT:0
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=diorite`):

```
  chisel:array/diorite -> chisel:braid/diorite (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/diorite, expected chisel:array/diorite
EXIT:1
```

**The 0.2.41 package would fail every phase-48 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/diorite`, so phase 0z16's `setblock` is refused and phase 48
cannot convert. The `SELFTEST=diorite` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.42)

`chisel.hmod` - **1,562,914 B**, SHA-256
`1d35a43ee6eef35b7d87635c72cdcf7bdbf7bbbbef76e5636f316670c16ee498`, version-inside 0.2.42 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50485528407` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size). The
packed `README.md` is byte-identical to the port's (`6f125047...`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32, cyan_concrete 32) | **tested** - unchanged phases |
| **`diorite` family, 32 variants** | **tested** - phase 0z16 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 48 (array -> braid, vanilla diorite -> polished diorite -> array, the `zag` wrap, bricks cross-check); control refusal; `SELFTEST=diorite` flips phase 48; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **59 material families** | **not ported** - the slice boundary; the jar's material segments, 41 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.42)

> **0.2.42 - the diorite family.** Slice 42 adds a thirty-two-style family - the same style
> set as the concretes and bricks - on the `minecraft:diorite` template, with
> `VanillaChisel`'s `diorite`/`polished_diorite` pair in front of the styles and
> `pillar`/`twist` as `PillarBlock`s, so vanilla diorite walks polished diorite, its
> thirty-two styles and wraps back. Content: 4435 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe`. The earlier 4156 files are untouched except lang,
> creative tab and the pickaxe tag. Version 0.2.42 (main head 0.2.21, the 0.2.41 PR #2829
> still open); pin unchanged at `7ec3f5b`. Same gaps: 59 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50485528407; manual template dispatch with -f selftest_name=diorite after gh-slice's dispatch interface carries no selftest input; route rationale GH queued - circuit-open queue-stalled, backlog >= 20, Cloudflare ineligible, Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `end_stone` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 19 materials - the 12 remaining concretes (gray, green, light_blue, light_gray,
  lime, magenta, orange, pink, purple, red, white, yellow) plus end_stone, glowstone, granite,
  ice, prismarine, purpur and quartz - and `end_stone` is the alphabetical first). Tier fit:
  the same `data` carry + existing logic walk. Check `EzReg`'s base block
  (`minecraft:end_stone`), `VanillaChisel`'s end_stone entry (this slice's upstream pass read
  `"end_stone", "end_stone_bricks"`, so both vanilla blocks join the group first) and the jar's
  blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/end_stone`, digs it with
  the chisel and reads back `chisel:braid/end_stone` by id (and the family's last style
  wrapping back to the group's first vanilla member), with the `SELFTEST=endstone` leg
  flipping that one expectation to `EXIT:1`.

## Slice 43 - the end_stone family (0.2.43)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `end_stone` (32 styles;
  the smallest remaining count is 32, shared by 19 materials, and `end_stone` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.42 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod` 1,562,914 B
  sha `1d35a43e...` (the slice-42 package). Merge state: registry `main` entry head **0.2.21**;
  PR **#2829** (`Update chisel 0.2.42`, branch `submit/chisel-0.2.22`) is **OPEN, not merged**
  (`gh pr view 2829 --json state,mergedAt` -> `mergedAt: null`); no other open chisel PRs, so
  **0.2.43 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar: 455 end_stone-named entries;
  **32 blockstates**; exactly `pillar` and `twist` carry the `axis` property (three variants
  each); 61 block models, 32 item models, 32 item definitions, 32 loot tables, 150 texture
  entries (CTM sprites included); all thirty-two styles are listed in `mineable/pickaxe` and in
  no other carried tag (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
  `needs_iron_tool`, `c:glass_blocks`: 0 hits each). No guessing.
- Resume-check: the standing hosted green run was slice 42's 50485528407 on the previous
  bytes; no in-flight work and no other live session on the port. Baseline 146 tests.
- Log: `../_shared/evidence/chisel/slice43-gate.log`.

### The family (upstream cites)

`VanillaChisel.java:31` registers `"end_stone", "end_stone_bricks"`, so both vanilla blocks
join the `end_stone` group first (in that order). `EzReg.Reg` splits the style id
(`individual = name.split("/", 2)`) and adds `Registries.BLOCK.get(Identifier.of("minecraft",
individual[1]))` - `minecraft:end_stone` - to the group before the style, with **no special
case for end_stone**; the base block is therefore `minecraft:end_stone`, and the styles whose
name holds `pillar`/`twist` are `PillarBlock`s. `GeneratedRegister.java:437-468` registers the
thirty-two styles in file order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small,
circular, cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile,
layer, mosaic, ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks,
solid_bricks, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. The jar's own
blockstates confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-endstone`, deleted after recording). Files read:
`VanillaChisel.java`, `EzReg.java`, `GeneratedRegister.java`, `ChiselGroupLookup.java`.

### What changed

- `src/runtime.rs`: `END_STONE_FAMILY` (34: the two vanilla blocks + the 32 styles in
  registration order) + `FAMILIES` now 42; 2 new tests (the registration order; walk/wrap with
  a diorite cross-check and a `minecraft:granite` refusal). The family-count assert says 42 and
  the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `end_stone` family on template `minecraft:end_stone` (the plain
  vanilla base `EzReg` copies), `pickaxe=True` (the jar lists all 32). Content 4435 -> 4714
  files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item
  models, 58 block models, 61 textures); 0 removed, and among the 4435 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice43-pre-hashes.txt` / `slice43-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z17 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 49 (array -> braid, vanilla end_stone ->
  end_stone_bricks -> array, `zag` -> wrap, diorite still converting), `SELFTEST=endstone`, the
  control leg refuses `chisel:array/end_stone`, the end_stone array loot table in the
  counterfactual leg, creative-tab ids, PASS lines. `tools/e2e-all.sh` gains the forty-fifth
  leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.43, forty-two families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-two families, 4714 content files, the
  0.2.43 receipt.

### Red first (hosted)

Tests-only push (@ `bc517ad`, no implementation, content or harness change): run
**50494651424** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `END_STONE_FAMILY` in this scope
    --> src/runtime.rs:3094:13
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice43-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50494651424/`.

### The ladder (hosted, this slice)

The dispatch helper's admission was circuit-open at gate time (a queue-stalled GH run, GH
backlog >= 20; Cloudflare ineligible - platform boundary; Sengi credits-exhausted; Groundbox
quota-exhausted; CircleCI token invalid/suspended), and `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=endstone -f runner_label=ubuntu-24.04`.
Run **50499691789** (`test/github-actions-chisel` @ `97b1f56`), conclusion **success**.
Two runs were superseded: 50495674342 (@ `b2310b7`) was green but its packed manifest
description was internally inconsistent ("forty-two ... the other 58" while its list still
ended at diorite), so it was re-cut; 50499691072 (the `prepare` push twin) was cancelled by the
workflow's concurrency group when the manual dispatch started.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.43` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 149 passed; 0 failed` / `EXIT:0` (baseline 146 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `c7ab77b0...`) |
| check | `chisel 0.2.43 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-65785e27543a built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=endstone | `FAIL: the chisel left chisel:braid/end_stone, expected chisel:array/end_stone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z17: the end_stone family's variants place and read back ==
  chisel:pillar/end_stone[axis=x] -> chisel:pillar/end_stone[axis=x]
  chisel:twist/end_stone[axis=z] -> chisel:twist/end_stone[axis=z]
  chisel:pillar/end_stone (no properties) -> chisel:pillar/end_stone[axis=y]
...
== phase 49: the end_stone group and family isolation ==
  chisel:array/end_stone -> chisel:braid/end_stone (chisel block items 0 -> 0)
  minecraft:end_stone -> minecraft:end_stone_bricks
  minecraft:end_stone_bricks -> chisel:array/end_stone
  chisel:zag/end_stone -> minecraft:end_stone
  minecraft:diorite -> minecraft:polished_diorite (the other family still converts)
```

The default leg's PASS line (excerpt): `... the thirty-two diorite styles and the thirty-two
end_stone styles placed and read back; ... walked the end_stone group
(end_stone->end_stone_bricks->array->...->zag->end_stone) with bricks still converting in its
own family; ...` / `EXIT:0`.

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=endstone`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/end_stone in place)
FAIL: the chisel left chisel:braid/end_stone, expected chisel:array/end_stone
EXIT:1
```

**The 0.2.42 package would fail every phase-49 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/end_stone`, so phase 0z17's `setblock` is refused and
phase 49 cannot convert. The `SELFTEST=endstone` leg is the proof the assertion is alive on the
new package (it fails there while every other phase stays green).

No screenshots: `tools/e2e.sh` takes none (0 `screenshot` calls) and the run exported text-log
artifacts only (no `e2e-shots` artifact), so no visual claim is made.

### Package (0.2.43)

`chisel.hmod` - **1,649,587 B**, SHA-256
`c7ab77b02857187224765b62578a033c8077068ab14d0f4c57d9622d78503399`, **4,722 entries**,
version-inside 0.2.43 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50499691789` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-one earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32, cyan_concrete 32, diorite 32) | **tested** - unchanged phases |
| **`end_stone` family, 32 variants** | **tested** - phase 0z17 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 49 (array -> braid, vanilla end_stone -> end_stone_bricks -> array, the `zag` wrap, diorite cross-check); control refusal; `SELFTEST=endstone` flips phase 49; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **58 material families** | **not ported** - the slice boundary; the jar's material segments, 42 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.43)

> **0.2.43 - the end_stone family.** Slice 43 adds a thirty-two-style family on the
> `minecraft:end_stone` template, with `VanillaChisel`'s `end_stone`/`end_stone_bricks` pair in
> front of the styles and `pillar`/`twist` as `PillarBlock`s, so vanilla end stone walks its
> brick form, its thirty-two styles and wraps back. Content: 4714 files (+279); the jar lists
> all thirty-two in `mineable/pickaxe`. The earlier 4435 files are untouched except lang,
> creative tab and the pickaxe tag. Version 0.2.43 (main head 0.2.21, the 0.2.42 PR #2829 still
> open); pin unchanged at `7ec3f5b`. Same gaps: 58 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (tools/e2e.sh launches the game --offscreen but does not support ctl screenshot: it captures no frames and asserts parsed block-id replies only), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50499691789; manual template dispatch with -f selftest_name=endstone after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: admission circuit-open on a queue-stalled GH run with backlog >= 20, Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `glowstone` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 18 materials - the 12 remaining concretes (gray, green, light_blue, light_gray,
  lime, magenta, orange, pink, purple, red, white, yellow) plus glowstone, granite, ice,
  prismarine, purpur and quartz - and `glowstone` is the alphabetical first). Tier fit: the
  same `data` carry + existing logic walk. Check `EzReg`'s base block
  (`minecraft:glowstone`), `VanillaChisel`'s glowstone entry (no glowstone pair is expected -
  re-check at the gate) and the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/glowstone`, digs it with
  the chisel and reads back `chisel:braid/glowstone` by id (and the family's last style
  wrapping back to the group's first vanilla member), with the `SELFTEST=glowstone` leg
  flipping that one expectation to `EXIT:1`.

## Slice 44 - the glowstone family (0.2.44)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `glowstone` (32 styles; the
  smallest remaining count is 32, shared by 18 materials, and `glowstone` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.43 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  1,649,587 B sha `c7ab77b0...` (the slice-43 package). Merge state: registry `main` entry
  head **0.2.43** (slice 43 merged); no open chisel PR, so **0.2.44 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC; test branch head `97b1f56`.
- Jar census re-derived at the gate from the exact jar: 313 glowstone-named entries;
  **32 blockstates**; exactly `pillar` and `twist` carry the `axis` property; 36 block models
  (french 3, pillar 2, twist 2, the other 29 one each), 32 item models, 32 item definitions,
  32 loot tables, 91 texture entries (CTM sprites included); `mineable/pickaxe` lists exactly
  one glowstone id (`chisel:neon_panel/glowstone`) and no other carried tag lists any
  (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`:
  0 hits each). No guessing.
- Resume-check: no in-flight work and no other live session on the port; baseline 149 tests.
- Log: `../_shared/evidence/chisel/slice44-gate.log`.

### The family (upstream cites)

`VanillaChisel.java` has **no glowstone entry**, and `EzReg.java` special-cases only `glass`
and `ice`, so `EzReg.Reg` adds `Registries.BLOCK.get(Identifier.of("minecraft",
individual[1]))` - `minecraft:glowstone` - to the group before the style, with no pair in
front. `GeneratedRegister.java:488-519` registers the thirty-two styles in file order: array,
bismuth, braid, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks, dent,
encased_bricks, french, jellybean, large_tile, large_tile_bismuth, layer, mosaic, neon,
neon_panel, ornate, panel, pillar, prism, road, slant, small_bricks, soft_bricks,
solid_bricks, tiles_medium, tiles_medium_bismuth, tiles_small, triple_bricks, twist. The
jar's own blockstates confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`.
This family's style list is not the usual one: it has `bismuth`, `large_tile_bismuth`,
`tiles_medium_bismuth`, `neon` and `neon_panel`, and no `chaotic_bricks`, `cut`, `weaver` or
`zag` - the family is the jar's, never assumed.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-glowstone`, deleted after recording). Files read:
`VanillaChisel.java`, `EzReg.java`, `GeneratedRegister.java`, and the jar's
`data/minecraft/tags/block/mineable/pickaxe.json`.

### What changed

- `src/runtime.rs`: `GLOWSTONE_FAMILY` (33: the base `minecraft:glowstone` + the 32 styles
  in registration order) + `FAMILIES` now 43; 2 new tests (the registration order;
  walk/wrap with a diorite cross-check and a `minecraft:granite` refusal). The family-count
  assert says 43 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `glowstone` family on template `minecraft:glowstone`,
  `pickaxe=("neon_panel",)` (the jar lists exactly that one), and a `dust` loot mode:
  the jar's table is vanilla's (silk touch drops the block, otherwise 2-4
  `minecraft:glowstone_dust` with fortune), written in the pin's own 26.3 shape
  (`data/minecraft/loot_table/blocks/glowstone.json`). Content 4714 -> 4945 files (+231:
  32 blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item models,
  35 block models, 36 textures); 0 removed, and among the 4714 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice44-pre-hashes.txt` / `slice44-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z18 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 50 (array -> bismuth, vanilla glowstone
  -> array, `twist` -> wrap, diorite still converting), phase 51 (the loot table: a plain
  pickaxe drops 2-4 dust and never the block; a silk-touch pickaxe drops the block),
  `SELFTEST=glowstone`, the control leg refuses `chisel:array/glowstone`, creative-tab ids,
  PASS lines, and one vision frame at the end of the default leg (`ctl screenshot` of
  `chisel:pillar/glowstone` into `$SHOT_DIR`, the workflow's uploaded `e2e-shots` artifact).
  `tools/e2e-all.sh` gains the forty-sixth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.44, forty-three families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-three families, 4945 content files, the
  0.2.44 receipt.

### Red first (hosted)

Tests-only push (@ `77d963a`, no implementation, content or harness change): run
**50529339091** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `GLOWSTONE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice44-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50529339091/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` gave `ROUTE_BACKEND=github` with the rationale
`GH queued: active 29 >= limit 20; Cloudflare ineligible (platform boundary: cannot run
cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox unavailable
(quota-exhausted); CircleCI token invalid/suspended`. `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=glowstone -f runner_label=ubuntu-24.04`.
Run **50533659686** (`test/github-actions-chisel` @ `ee55ff0`), conclusion **success**. Two
earlier runs of the same package were superseded: 50530241756 was green but captured no
frame (the harness had no screenshot call then), and 50532107354 failed only in the new
vision step (`cannot aim at the glowstone frame`: the target cell was occluded by the
previous phase's block; the aim now targets the near cell and prints its reply). Each
push-triggered twin was cancelled by the workflow's concurrency group when the manual
dispatch started.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.44` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 152 passed; 0 failed` / `EXIT:0` (baseline 149 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `e747964b...`) |
| check | `chisel 0.2.44 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=glowstone | `FAIL: the chisel left chisel:bismuth/glowstone, expected chisel:array/glowstone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z18: the glowstone family's variants place and read back ==
  chisel:pillar/glowstone[axis=x] -> chisel:pillar/glowstone[axis=x]
  chisel:twist/glowstone[axis=z] -> chisel:twist/glowstone[axis=z]
  chisel:pillar/glowstone (no properties) -> chisel:pillar/glowstone[axis=y]
...
== phase 50: the glowstone group and family isolation ==
  chisel:array/glowstone -> chisel:bismuth/glowstone (chisel block items 0 -> 0)
  minecraft:glowstone -> chisel:array/glowstone
  chisel:twist/glowstone -> minecraft:glowstone
  minecraft:diorite -> minecraft:polished_diorite (the other family still converts)
== phase 51: the glowstone loot table (dust, then silk touch) ==
  chisel:array/glowstone with the stone pickaxe: minecraft:air (block dropped 0, dust 3)
  enchant: {"chat":["Applied enchantment Silk Touch to Player13995's item"],"ok":true}
  chisel:bismuth/glowstone with the silk-touch pickaxe: minecraft:air (block dropped 1)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=glowstone`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/glowstone in place)
FAIL: the chisel left chisel:bismuth/glowstone, expected chisel:array/glowstone
EXIT:1
```

**The 0.2.43 package would fail every phase-50 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/glowstone`, so phase 0z18's `setblock` is refused and
phase 50 cannot convert. The `SELFTEST=glowstone` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green).

Vision: one frame, `e2e-shots/glowstone-pillar.png` (1280x720, 203,435 B, sha256
`f1c8194d...`), captured at the end of the default leg after the block-id assertion, mirrored
to `../_shared/evidence/chisel/shots-50533659686/`, read open against the parsed assertion
(`chisel:pillar/glowstone -> chisel:pillar/glowstone[axis=y]`): the block renders its carried
pillar model and glowstone texture (no missing-texture placeholder), so the verdict is
MATCH. Verdict and hash recorded in `../_shared/evidence/chisel/slice44-visual-verdict.txt`,
the PNG deleted locally afterwards.

### Package (0.2.44)

`chisel.hmod` - **1,720,801 B**, SHA-256
`e747964b9d471de24c414c5829c8908cd53fb60ac028a7f6a87eaba6fddd78e6`, **4,953 entries**,
version-inside 0.2.44 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50533659686` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`, `SHOT_GATE=PASS frames=1`;
`package-deployed.txt` records the same sha/size). The package is identical in run
50530241756 (only the harness changed between them).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-two earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32, cyan_concrete 32, diorite 32, end_stone 32) | **tested** - unchanged phases |
| **`glowstone` family, 32 variants** | **tested** - phase 0z18 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 50 (array -> bismuth, vanilla glowstone -> array, the `twist` wrap, diorite cross-check), phase 51 (the loot table in game: 2-4 dust and no block from a plain pickaxe, the block from a silk-touch one); control refusal; `SELFTEST=glowstone` flips phase 50 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **57 material families** | **not ported** - the slice boundary; the jar's material segments, 43 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.44)

> **0.2.44 - the glowstone family.** Slice 44 adds a thirty-two-style family on the
> `minecraft:glowstone` template (base block first: `VanillaChisel` has no glowstone pair),
> with `pillar`/`twist` as `PillarBlock`s, so vanilla glowstone walks its thirty-two styles
> and wraps back. Its style list is the jar's own (`bismuth`, `neon`, `neon_panel`,
> `large_tile_bismuth`, `tiles_medium_bismuth` present; no `cut`, `zag`, `weaver`,
> `chaotic_bricks`). Content: 4945 files (+231); the jar lists only
> `chisel:neon_panel/glowstone` in `mineable/pickaxe`, so only that style joins the tag. The
> loot table is vanilla's alternatives table: silk touch drops the block, otherwise 2-4
> glowstone dust with fortune - proven in game both ways. The earlier 4714 files are
> untouched except lang, creative tab and the pickaxe tag. Version 0.2.44 (main head 0.2.43);
> pin unchanged at `7ec3f5b`. Same gaps: 57 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 1 frame(s), sha256 f1c8194d59000f059aacb861753eed9c83def879f8a7fbd0e39046a6722149b6, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50533659686; manual template dispatch with -f selftest_name=glowstone after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH queued - active 29 >= limit 20, Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `granite` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 17 materials - the 12 remaining concretes (gray, green, light_blue, light_gray,
  lime, magenta, orange, pink, purple, red, white, yellow) plus granite, ice, prismarine,
  purpur and quartz - and `granite` is the alphabetical first). Tier fit: the same `data`
  carry + existing logic walk. Check `EzReg`'s base block (`minecraft:granite`),
  `VanillaChisel`'s granite entry (it registers `granite` then `polished_granite`) and the
  jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/granite`, digs it with
  the chisel and reads back `chisel:braid/granite` by id (and the family's last style
  wrapping back to the group's first vanilla member), with the `SELFTEST=granite` leg
  flipping that one expectation to `EXIT:1`.

## Slice 45 - the granite family (0.2.45)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `granite` (32 styles; the
  smallest remaining count is 32, shared by 17 materials, and `granite` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.44 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  1,720,801 B sha `e747964b...` (the slice-44 package). Merge state: registry `main` entry
  head **0.2.44** (slice 44 merged, PR #3093); no open chisel PR, so **0.2.45 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC; test branch head `ee55ff0`.
- Jar census re-derived at the gate from the exact jar: 32 granite blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 61 granite-named block models (cut 17,
  chaotic_bricks 10, french 3, pillar 2, twist 2, one each for the rest), 32 item models,
  32 item definitions, 32 loot tables, 146 texture entries (CTM sprites included);
  `mineable/pickaxe` lists **all 32** granite ids and no other carried tag lists any
  (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`:
  0 hits each). The jar's loot tables are the plain self-drop (no silk-touch or dust
  branches). No guessing.
- Resume-check: no in-flight work and no other live session on the port (no `target/` in
  the port tree, no open chisel PR); baseline 152 tests.

### The family (upstream cites)

`VanillaChisel.java:37` registers `"granite", "polished_granite"`, and `EzReg.java` has no
special case for granite, so `EzReg.Reg` adds `Registries.BLOCK.get(Identifier.of("minecraft",
individual[1]))` - `minecraft:granite` (already first, duplicate dropped) - to the group
before the style. `GeneratedRegister.java:534-565` registers the thirty-two styles in file
order: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked,
cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic,
ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks,
tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` carry `axis=x/y/z`.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream-granite`, deleted after recording). Files read:
`VanillaChisel.java`, `EzReg.java`, `GeneratedRegister.java`, and the jar's
`data/minecraft/tags/block/mineable/pickaxe.json` and `data/chisel/loot_table/blocks/array/granite.json`.

### What changed

- `src/runtime.rs`: `GRANITE_FAMILY` (34: `minecraft:granite`, `minecraft:polished_granite`,
  then the 32 styles in registration order) + `FAMILIES` now 44; 2 new tests (the
  registration order; walk/wrap with a diorite cross-check and a `minecraft:gravel`
  refusal). The family-count assert says 44 and the module header names the family. The
  three earlier tests that used `minecraft:granite` as the no-family control now use
  `minecraft:gravel` (granite is a family now - the control block moved, no assertion
  weakened).
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `granite` family on template `minecraft:granite`, default
  pickaxe (the jar lists all 32) and the plain self-drop loot mode. Content 4945 -> 5224
  files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions,
  32 item models, 58 block models, 61 textures); 0 removed, and among the 4945 pre-slice
  files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice45-pre-hashes.txt` / `slice45-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z19 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 52 (array -> braid, vanilla granite
  -> polished granite -> array, the `zag` wrap, diorite still converting),
  `SELFTEST=granite`, the control leg refuses `chisel:array/granite`, creative-tab ids,
  PASS lines, and one vision frame at the end of the default leg (`ctl screenshot` of
  `chisel:pillar/granite` into `$SHOT_DIR`, the workflow's uploaded `e2e-shots` artifact).
  `tools/e2e-all.sh` gains the forty-seventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.45, forty-four families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-four families, 5224 content files, the
  0.2.45 receipt.

### Red first (hosted)

Tests-only push (@ `f49aa27`, no implementation, content or harness change): run
**50539843780** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`), conclusion **failure**;
`unit.log` reads:

```
error[E0425]: cannot find value `GRANITE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the red
is the new tests and nothing else. Mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50539843780/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` gave `ROUTE_BACKEND=github` with the rationale
`GH queued: active 25 >= limit 20; Cloudflare ineligible (platform boundary: cannot run
cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox unavailable
(quota-exhausted); CircleCI token invalid/suspended`. `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=granite -f runner_label=ubuntu-24.04`.
Run **50540746467** (`test/github-actions-chisel` @ `2955f39`), conclusion **success**; its
push-triggered twin 50540728283 was cancelled by the workflow's concurrency group.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.45` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 155 passed; 0 failed` / `EXIT:0` (baseline 152 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `a4220955...`) |
| check | `chisel 0.2.45 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=granite | `FAIL: the chisel left chisel:braid/granite, expected chisel:array/granite` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, copied as
`../_shared/evidence/chisel/e2e-hosted-50540746467.log`):

```
== phase 0z19: the granite family's variants place and read back ==
  chisel:pillar/granite[axis=x] -> chisel:pillar/granite[axis=x]
  chisel:twist/granite[axis=z] -> chisel:twist/granite[axis=z]
  chisel:pillar/granite (no properties) -> chisel:pillar/granite[axis=y]
...
== phase 52: the granite group and family isolation ==
  chisel:array/granite -> chisel:braid/granite (chisel block items 1 -> 1)
  minecraft:granite -> minecraft:polished_granite
  minecraft:polished_granite -> chisel:array/granite
  chisel:zag/granite -> minecraft:granite
  minecraft:diorite -> minecraft:polished_diorite (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=granite`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/granite in place)
FAIL: the chisel left chisel:braid/granite, expected chisel:array/granite
EXIT:1
```

The `SELFTEST=granite` leg is the proof the assertion is alive: it fails there while every
other phase stays green, and the same package's default leg passes it.

Vision: one frame, `e2e-shots/granite-pillar.png` (1280x720, 218,672 B, sha256
`0151130c...`), captured at the end of the default leg after the block-id assertion, mirrored
to `../_shared/evidence/chisel/shots-50540746467/`, read open against the parsed assertion
(`chisel:pillar/granite -> chisel:pillar/granite[axis=y]`): the block renders its carried
pillar model and granite texture (no missing-texture placeholder), so the verdict is MATCH.
Verdict and hash recorded in
`../_shared/evidence/chisel/slice45-visual-verdict-50540746467.txt`, the PNG deleted locally
afterwards.

### Package (0.2.45)

`chisel.hmod` - **1,808,466 B**, SHA-256
`a4220955c0cf6919fa203eb478561ec260aef9db0328d79cf13f2f97e17ee422`, **5,232 entries**,
version-inside 0.2.45 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50540746467` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=1`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-three earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32, cyan_concrete 32, diorite 32, end_stone 32, glowstone 32) | **tested** - unchanged phases |
| **`granite` family, 32 variants** | **tested** - phase 0z19 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 52 (array -> braid, vanilla granite -> polished granite -> array, the `zag` wrap, diorite cross-check); control refusal; `SELFTEST=granite` flips phase 52; the plain self-drop loot table is the same shape the counterfactual leg mines and drops (one item) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **56 material families** | **not ported** - the slice boundary; the jar's material segments, 44 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.45)

> **0.2.45 - the granite family.** Slice 45 adds a thirty-two-style family on the
> `minecraft:granite` template, with `VanillaChisel`'s `granite`/`polished_granite` pair in
> front of the styles and `pillar`/`twist` as `PillarBlock`s, so vanilla granite walks
> polished granite, its thirty-two styles and wraps back. Its style list is the jar's own
> (`chaotic_bricks`, `cut`, `raw`, `weaver`, `zag` present; no `bismuth`, `neon` or
> `large_tile_bismuth`). Content: 5224 files (+279); the jar lists all thirty-two in
> `mineable/pickaxe`, so every style joins the tag. The loot table is the plain self-drop.
> The earlier 4945 files are untouched except lang, creative tab and the pickaxe tag.
> Version 0.2.45 (main head 0.2.44); pin unchanged at `7ec3f5b`. Same gaps: 56 material
> families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 1 frame(s), sha256 0151130c752d061a2f9bb65623ea9ac25178f13c689ce331d667f03d954f5e2f, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50540746467; manual template dispatch with -f selftest_name=granite after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH queued - active 25 >= limit 20, Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `gray_concrete` (32 styles; after this slice the smallest remaining count is still
  32, shared by 16 materials - the 11 remaining concretes (gray, green, light_blue,
  light_gray, lime, magenta, orange, pink, purple, red, white) plus ice, prismarine, purpur
  and quartz - and `gray_concrete` is the alphabetical first). Tier fit: the same `data`
  carry + existing logic walk. Check `EzReg`'s base block (`minecraft:gray_concrete`),
  `VanillaChisel`'s gray_concrete entry (if any) and the jar's blockstates for axis styles
  before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/gray_concrete`, digs it
  with the chisel and reads back `chisel:braid/gray_concrete` by id (and the family's last
  style wrapping back to the group's first vanilla member), with the `SELFTEST=grayconcrete`
  leg flipping that one expectation to `EXIT:1`.

## Slice 46 - the gray_concrete family (0.2.46)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `gray_concrete` (32 styles;
  the smallest remaining count is 32, shared by 16 materials, and `gray_concrete` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.45 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  1,808,466 B sha `a4220955...` (the slice-45 package). Merge state: registry `main` entry
  head **0.2.45** (slice 45 merged); no open chisel PR, so **0.2.46 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC; test branch head `2955f39`.
- Jar census re-derived at the gate from the exact jar: 890 gray_concrete-named entries;
  **32 blockstates**; exactly `pillar` and `twist` carry the `axis` property; 34 block
  models (pillar 2 incl. `_horizontal`, twist 2, one each for the other 30), 32 item models,
  32 item definitions, 32 loot tables (plain self-drop, `survives_explosion`), 34
  gray_concrete-named texture files (CTM sprites among the 890 entries); `mineable/pickaxe`
  lists all 32 gray_concrete ids and no other carried tag lists any (`mineable/axe`,
  `mineable/shovel`, `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`: 0 hits each).
  No guessing.
- Resume-check: no in-flight work and no other live session on the port (no chisel
  process, no `target/`, no lock); baseline 155 tests (the slice-45 hosted unit log).
- Log: `../_shared/evidence/chisel/slice46-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:566-597` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java` has **no concrete
entry** (grep `concrete`: 0 hits), and `EzReg.java` special-cases only glass, ice,
nether_brick, purpur, quartz and redstone, so `EzReg.Reg` adds
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:gray_concrete` - to the group before the style, and the styles whose name
holds `pillar`/`twist` are `PillarBlock`s. The jar's own blockstates confirm: 32 files,
and exactly `pillar` and `twist` carry `axis=x/y/z`.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag
`1.21.1-2.0.1`, commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`../_shared/upstream/chisel`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `GRAY_CONCRETE_FAMILY` (33: the base `minecraft:gray_concrete` + the
  32 styles in registration order) + `FAMILIES` now 45; 2 new tests (the registration
  order; walk/wrap with a granite cross-check and a `minecraft:green_concrete` refusal).
  The family-count assert says 45 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `gray_concrete` family on template `minecraft:gray_concrete`
  (the plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 32) and the
  plain self-drop loot mode. Content 5224 -> 5503 files (+279: 32 blockstates, 32
  declarations, 32 loot tables, 32 item definitions, 32 item models, 58 block models,
  61 textures); 0 removed, and among the 5224 pre-slice files only `lang/en_us.json`, the
  creative tab and `mineable/pickaxe` changed (`slice46-pre-hashes.txt` /
  `slice46-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z20 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 53 (array -> braid, vanilla
  gray_concrete -> array, the `zag` wrap, diorite still converting), `SELFTEST=grayconcrete`,
  the control leg refuses `chisel:array/gray_concrete`, the gray-concrete array loot table
  in the counterfactual leg, creative-tab ids, PASS lines, and a vision frame
  (`ctl screenshot` of `chisel:pillar/gray_concrete` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the forty-eighth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.46, forty-five families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-five families, 5503 content files, the
  0.2.46 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50545988559** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`),
conclusion **failure**; `unit.log` reads:

```
error[E0425]: cannot find value `GRAY_CONCRETE_FAMILY` in this scope
    --> src/runtime.rs:3437:15
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice46-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50545988559/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` gave `ROUTE_BACKEND=github` with the rationale
`GH queued: GH queued backlog 21 >= 20; Cloudflare ineligible (platform boundary: cannot
run cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox
unavailable (quota-exhausted); CircleCI token invalid/suspended`
(`../_shared/evidence/chisel/slice46-route-green.log`). `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=grayconcrete -f runner_label=ubuntu-24.04`.
Run **50549813498** (`test/github-actions-chisel` @ `43950cd`), conclusion **success**.
One run was superseded: 50548626400 was cancelled on purpose after the manifest header
comment was found still saying "forty-four block families" (the packed `horizon-mod.toml`
carries its comments), so the delivered package and the port agree; its push-triggered
twin 50549805028 was cancelled by the workflow's concurrency group.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 158 passed; 0 failed` / `EXIT:0` (baseline 155 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `d2c6a352...`) |
| check | `chisel 0.2.46 (native-mod, format native-1/7ec3f5b.../e59da909..., for 26.3)` / `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=grayconcrete | `FAIL: the chisel left chisel:braid/gray_concrete, expected chisel:array/gray_concrete` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be
given`. Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z20: the gray_concrete family's variants place and read back ==
  chisel:pillar/gray_concrete[axis=x] -> chisel:pillar/gray_concrete[axis=x]
  chisel:twist/gray_concrete[axis=z] -> chisel:twist/gray_concrete[axis=z]
  chisel:pillar/gray_concrete (no properties) -> chisel:pillar/gray_concrete[axis=y]
...
== phase 53: the gray_concrete group and family isolation ==
  chisel:array/gray_concrete -> chisel:braid/gray_concrete (chisel block items 0 -> 0)
  minecraft:gray_concrete -> chisel:array/gray_concrete
  chisel:zag/gray_concrete -> minecraft:gray_concrete
  minecraft:diorite -> minecraft:polished_diorite (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=grayconcrete`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/gray_concrete in place)
FAIL: the chisel left chisel:braid/gray_concrete, expected chisel:array/gray_concrete
EXIT:1
```

**The 0.2.45 package would fail every phase-53 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/gray_concrete`, so phase 0z20's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 53 cannot convert. The `SELFTEST=grayconcrete` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: two frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50549813498/`: `gray-concrete-pillar.png` (1280x720,
185,899 B, sha256 `b9212da2...`) and `granite-pillar.png` (201,407 B, sha256 `fe777da4...`),
both read open against their parsed assertions (the pillar places and reads back by id;
the gray-concrete pillar draws its carried gray texture and banded model, the granite one
its speckled granite texture, no missing-texture placeholder): verdict MATCH for both,
recorded in `../_shared/evidence/chisel/slice46-visual-verdict.txt`, the PNGs deleted
locally afterwards.

### Package (0.2.46)

`chisel.hmod` - **1,896,362 B**, SHA-256
`d2c6a352e3d22277078ea9a9810fb950f4271a9d9a3ed42be7c4989861a8b7e7`, **5,511 entries**,
version-inside 0.2.46 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50549813498` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=2`;
`package-deployed.txt` records the same sha/size). The packed `README.md` is
byte-identical to the port's (`a53846ac...`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-four earlier families (andesite 32, blackstone 1, nether_brick 3, the sixteen wools 2 each, lapis_block 9, diamond_block 12, dirt 12, acacia_planks 14, birch_planks 14, crimson_planks 14, dark_oak_planks 14, emerald_block 14, gold_block 14, jungle_planks 14, oak_planks 14, spruce_planks 14, iron_block 15, glass 19, redstone_block 27, black_concrete 32, blue_concrete 32, brown_concrete 32, bricks 32, cobblestone 32, cyan_concrete 32, diorite 32, end_stone 32, glowstone 32, granite 32) | **tested** - unchanged phases |
| **`gray_concrete` family, 32 variants** | **tested** - phase 0z20 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 53 (array -> braid, vanilla gray_concrete -> array, the `zag` wrap, diorite cross-check); control refusal; `SELFTEST=grayconcrete` flips phase 53; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **55 material families** | **not ported** - the slice boundary; the jar's material segments, 45 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.46)

> **0.2.46 - the gray_concrete family.** Slice 46 adds a thirty-two-style family on the
> `minecraft:gray_concrete` template (the plain vanilla base `EzReg` copies; `VanillaChisel`
> has no concrete pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla gray concrete
> walks its thirty-two styles and wraps back. Content: 5503 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe`. The earlier 5224 files are untouched except lang,
> creative tab and the pickaxe tag. Version 0.2.46 (main head 0.2.45); pin unchanged at
> `7ec3f5b`. Same gaps: 55 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 2 frame(s), sha256 b9212da259d28c070542441c7f76f96df7884c5b4a82dfa9ea6d833cd719bda4 fe777da49285cdfa80bb336acb0607ee5a91db1d309f8b30bbad27fd9727c119, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50549813498; manual template dispatch with -f selftest_name=grayconcrete after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH queued - backlog 21 >= 20, Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `green_concrete` (32 styles; after this slice the smallest remaining count is
  still 32, shared by 15 materials - the 10 remaining concretes (green, light_blue,
  light_gray, lime, magenta, orange, pink, purple, red, white) plus ice, prismarine, purpur
  and quartz - and `green_concrete` is the alphabetical first). Tier fit: the same `data`
  carry + existing logic walk. Check `EzReg`'s base block (`minecraft:green_concrete`),
  `VanillaChisel`'s green_concrete entry (if any) and the jar's blockstates for axis
  styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/green_concrete`, digs
  it with the chisel and reads back `chisel:braid/green_concrete` by id (and the family's
  last style wrapping back to the group's first vanilla member), with the
  `SELFTEST=greenconcrete` leg flipping that one expectation to `EXIT:1`.

## Slice 47 - the green_concrete family (0.2.47)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `green_concrete` (32 styles;
  the smallest remaining count is 32, shared by 15 materials, and `green_concrete` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.46 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  1,896,362 B sha `d2c6a352...` (the slice-46 package). Merge state: registry `main` entry
  head **0.2.46**; no open chisel PR (`gh pr list --repo horizon-rust/horizon-mods --state
  open --search chisel` -> `[]`), so **0.2.47 is unused**; author repo `AdLf0208/chisel_reborn`
  PUBLIC; test branch head `43950cd`.
- Jar census at the gate from the exact jar: 445 green_concrete-named entries; **32
  blockstates**; exactly `pillar` and `twist` carry the `axis` property; 32 item
  definitions, 32 loot tables (plain self-drop), 32 item models, 58 block models, 61
  textures (CTM sprites among the 445); `mineable/pickaxe` lists all 32 ids and no other
  carried tag lists any (`mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
  `needs_iron_tool`, `c:glass_blocks`: 0 hits each). No guessing.
- Resume-check: no in-flight work and no other live session on the port; baseline 158
  tests (the slice-46 hosted unit log).
- Log: `../_shared/evidence/chisel/slice47-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:600-631` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java` has **no concrete
entry** (grep `green_concrete`: 0 hits), and `EzReg.java` special-cases only glass, ice,
nether_brick, purpur, quartz and redstone, so `EzReg.Reg` adds
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:green_concrete` - to the group before the style, and the styles whose name
holds `pillar`/`twist` are `PillarBlock`s. The jar's own blockstates confirm: 32 files,
and exactly `pillar` and `twist` carry `axis=x/y/z`.

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag
`1.21.1-2.0.1`, commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`/tmp/opencode/chisel-upstream`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `GREEN_CONCRETE_FAMILY` (33: the base `minecraft:green_concrete` + the
  32 styles in registration order) + `FAMILIES` now 46; 2 new tests (the registration
  order; walk/wrap with a granite cross-check and a `minecraft:red_concrete` refusal).
  The gray-concrete walk test's uncarried concrete moved from green to red (green is
  carried now), the family-count assert says 46 and the module header names the family.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `green_concrete` family on template
  `minecraft:green_concrete`, default pickaxe (the jar lists all 32). Content 5503 ->
  5782 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 58 block models, 61 textures); 0 removed, and among the
  5503 pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe`
  changed (`slice47-pre-hashes.txt` / `slice47-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z21 (all 32 styles place/read back, the pillar's and twist's
  axis bindings and the pillar's default `axis=y`), phase 54 (array -> braid, vanilla
  green_concrete -> array, the `zag` wrap, diorite still converting),
  `SELFTEST=greenconcrete`, the control leg refuses `chisel:array/green_concrete`, the
  green-concrete array loot table in the counterfactual leg, creative-tab ids, PASS
  lines, and a vision frame (`ctl screenshot` of `chisel:pillar/green_concrete` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the forty-ninth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.47, forty-six families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-six families, 5782 content files, the
  0.2.47 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50564355987** (push-triggered, GitHub-hosted, `fmt.log` `EXIT:0`),
conclusion **failure**; `unit.log` reads:

```
error[E0425]: cannot find value `GREEN_CONCRETE_FAMILY` in this scope
EXIT:101
```

The e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice47-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50564355987/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` gave `ROUTE_BACKEND=github` with the rationale
`GH queued: active 27 >= limit 20; Cloudflare ineligible (platform boundary: cannot run
cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted ...); Groundbox
unavailable (quota-exhausted ...); CircleCI token invalid/suspended`. `gh-slice.sh
dispatch` has no `selftest_name` input, so the documented manual template dispatch was
used: `gh workflow run test-pipeline.yml -f selftest_name=greenconcrete -f
runner_label=ubuntu-24.04` (it superseded the push-triggered twin 50565053173 through the
workflow's concurrency group). Run **50565059900** (`test/github-actions-chisel` @
`3c52671`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 161 passed; 0 failed` / `EXIT:0` (baseline 158 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `6a158b98...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=greenconcrete | `FAIL: the chisel left chisel:braid/green_concrete, expected chisel:array/green_concrete` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==` /
`without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be
given`. Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z21: the green_concrete family's variants place and read back ==
  chisel:pillar/green_concrete[axis=x] -> chisel:pillar/green_concrete[axis=x]
  chisel:twist/green_concrete[axis=z] -> chisel:twist/green_concrete[axis=z]
  chisel:pillar/green_concrete (no properties) -> chisel:pillar/green_concrete[axis=y]
== phase 54: the green_concrete group and family isolation ==
  chisel:array/green_concrete -> chisel:braid/green_concrete (chisel block items 1 -> 1)
  minecraft:green_concrete -> chisel:array/green_concrete
  chisel:zag/green_concrete -> minecraft:green_concrete
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=greenconcrete`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/green_concrete in place)
FAIL: the chisel left chisel:braid/green_concrete, expected chisel:array/green_concrete
EXIT:1
```

**The 0.2.46 package would fail every phase-54 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/green_concrete`, so phase 0z21's `setblock` is
refused (the control leg prints the message such a run gets - `{"error":"unknown block
name"}`) and phase 54 cannot convert. The `SELFTEST=greenconcrete` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays
green).

Vision: three frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50565059900/`: `green-concrete-pillar.png`
(sha256 `3681574d...`), `gray-concrete-pillar.png` (`f4667d88...`) and
`granite-pillar.png` (`308b5489...`), all read open against their parsed assertions
(the pillar places and reads back by id; each draws its carried texture and banded
column model, no missing-texture placeholder): verdict MATCH for all three, recorded in
`../_shared/evidence/chisel/slice47-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=3`).

### Package (0.2.47)

`chisel.hmod` - **1,984,746 B**, SHA-256
`6a158b983d92ef3f989680b93fd605686ee72cd74a45f0a143b0a3a7988a6652`, **5,790 entries**,
version-inside 0.2.47 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh
mirror` from the `hmod-package-50565059900` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`SHOT_GATE=PASS frames=3`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-five earlier families | **tested** - unchanged phases |
| **`green_concrete` family, 32 variants** | **tested** - phase 0z21 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 54 (array -> braid, vanilla green_concrete -> array, the `zag` wrap, diorite cross-check); control refusal; `SELFTEST=greenconcrete` flips phase 54; the loot table is asserted in the counterfactual leg (wired, run by the all-legs harness - the hosted pipeline runs default + inverted only) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **54 material families** | **not ported** - the slice boundary; the jar's material segments, 46 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.47)

> **0.2.47 - the green_concrete family.** Slice 47 adds a thirty-two-style family on the
> `minecraft:green_concrete` template (the plain vanilla base `EzReg` copies;
> `VanillaChisel` has no concrete pair), with `pillar`/`twist` as `PillarBlock`s, so
> vanilla green concrete walks its thirty-two styles and wraps back. Content: 5782 files
> (+279); the jar lists all thirty-two in `mineable/pickaxe`. The earlier 5503 files are
> untouched except lang, creative tab and the pickaxe tag. Version 0.2.47 (main head
> 0.2.46); pin unchanged at `7ec3f5b`. Same gaps: 54 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 3 frame(s), sha256 3681574dafac0a53c18809e2a5a19a508016b480037f4da18af216186467de57 f4667d882964190407e8f5d7d2f5ab518732b5f05f8e3bcf007c155210f90af3 308b54898f4e04792bd84676ee60ac2ad73450f5076b2b57c2fda98977eeea96, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50565059900; manual template dispatch with -f selftest_name=greenconcrete after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH queued - active 27 >= limit 20, Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `ice` (32 styles; after this slice the smallest remaining count is still 32,
  shared by 14 materials - the 10 remaining concretes (light_blue, light_gray, lime,
  magenta, orange, pink, purple, red, white, yellow) plus ice, prismarine, purpur and
  quartz - and `ice` is the alphabetical first). Tier fit: the same `data` carry +
  existing logic walk, but `EzReg` special-cases iceness (`Chisel.translucentBlocks`), so
  the gate must check the jar's blockstate/model shape and whether the
  `minecraft:ice` template (a transparent block) is the right declaration before
  declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/ice`, digs it with
  the chisel and reads back `chisel:braid/ice` by id (and the family's last style
  wrapping back to `minecraft:ice`), with the `SELFTEST=ice` leg flipping that one
  expectation to `EXIT:1`.

## Slice 48 - the ice family (0.2.48)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `ice` (32 styles; the
  smallest remaining count is still 32, shared by 14 materials, and `ice` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: the expected continuation verdict (`already ported - not a new dispatch`;
  `already in the horizon-mods registry - ... work only continuation slices`).
- Manifest at gate: 0.2.47 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  1,984,746 B sha `6a158b98...8a6652` (matches the registry `main` 0.2.47 record) ->
  **no recut** (already at pin). Merge state: registry `main` entry head **0.2.47**;
  `gh pr list --repo horizon-rust/horizon-mods --state open --search chisel` -> `[]`,
  so **0.2.48 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC, test branch head
  `3c52671` at the gate.
- Jar census at the gate from the exact jar: 32 ice blockstates; exactly `pillar` and
  `twist` carry the `axis` property; 32 item definitions, 32 item models, 32 loot tables
  (**all 32 gated on silk touch**), 58 block models, 61 textures named by the models (32
  base + 2 `_top` + 27 CTM sprites); `mineable/pickaxe` lists all 32 ids, no other carried
  tag lists any (0 hits in all five others). No guessing.
- Resume-check: standing hosted green run 50565059900 on the 0.2.47 bytes; no in-flight
  work and no other live session on the port. Baseline 161 tests (the 0.2.47 hosted
  unit log).

### The family (upstream cites)

`GeneratedRegister.java:634-665` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java` has **no ice entry**
(grep `ice`: 0 hits), and `EzReg.Reg` builds the base from
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` - `minecraft:ice` -
which the group lookup puts first, then each style. The `ice` material is one of the two
`EzReg` special-cases besides glass (`EzReg.java:50-51`):

```java
if (group.equals("ice")) {
    Chisel.translucentBlocks.add(name);
}
```

That list is **client render-layer only**: `ChiselNeoforge.java:48-49` sets
`RenderLayers.setRenderLayer(block, RenderLayer.getTranslucent())` for every name in it
(`Chisel.java:43` declares it). It does not change the block class: ice styles are plain
`Block`s copying `Blocks.ICE` (the `pillar`/`twist` ones the usual `PillarBlock`s).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag
`1.21.1-2.0.1`, commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in
`ports/_shared/upstream/chisel`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `Chisel.java`, `VanillaChisel.java`,
`ChiselNeoforge.java`, `ClientRegister.java`.

### The template, and what the translucent special case becomes

The declaration template is **`minecraft:ice`**: `EzReg` copies ice's settings, and at
this pin the template also carries the render half. The mesher reads the block's class,
not a mod-side render-layer list - `crates/horizon-client-render/src/mesher.rs:1403-1404`:

```rust
ice: s.has_class("IceBlock"),
opaque_ice: s.has_class("IceBlock") && !s.has_class("FrostedIceBlock"),
```

A content block inherits its template's behaviour class, so `{"template":
"minecraft:ice"}` is the pin's equivalent of `translucentBlocks` *and* of
`Settings.copy(Blocks.ICE)`. The declaration was verified in the hosted e2e: the frame of
`chisel:pillar/ice` renders the carried ice texture through the ice material (lighter
than the opaque granite/concrete frames; read-open, `slice48-visual-verdict.txt`).

**Mapping difference (recorded, not a defect).** `IceBlock`'s melt behaviours come with
the template and upstream's plain `Block` has neither: a random tick in bright block light
melts the block to water, and `IceBlock.playerDestroy` turns mined ice into water unless
the tool prevents melting (silk touch) - the pin implements exactly that
(`crates/horizon-world/src/level/mod.rs:1671-1685`). The e2e asserts the
vanilla-ice-consistent result (`minecraft:water` from a plain pickaxe, the style from a
silk-touch one); a player placing chisel ice in a torch-lit room could see it melt where
upstream's would not. The alternative template (`minecraft:packed_ice`) would lose the
translucency, which is the property upstream explicitly sets, so it was not taken.

### What changed

- `src/runtime.rs`: `ICE_FAMILY` (33: the base `minecraft:ice` + the 32 styles in
  registration order) + `FAMILIES` now 47; 2 new tests (the registration order;
  walk/wrap with a granite cross-check and a `minecraft:packed_ice` refusal). The module
  header names the family and the family-count assert says 47.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `ice` family on template `minecraft:ice`,
  `silk_touch=True` (all 32 jar loot tables are silk-touch gated), default pickaxe (the
  jar lists all 32). Content 5782 -> 6061 files (+279: 32 blockstates, 32 declarations,
  32 loot tables, 32 item definitions, 32 item models, 58 block models, 61 textures);
  0 removed, and among the 5782 pre-slice files only `lang/en_us.json`, the creative tab
  and `mineable/pickaxe` changed (`/tmp/opencode/chisel-ice/pre-hashes.txt` /
  `post-hashes.txt`; the diff is `slice48-pre/post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z22 (all 32 styles place/read back, the pillar's and twist's
  axis bindings and the pillar's default `axis=y`), phase 55 (array -> braid, vanilla ice
  -> array, the `zag` wrap, diorite still converting), `SELFTEST=ice`, the control leg
  refuses `chisel:array/ice`, phase 56 (the silk-touch-gated ice loot: water and 0 drops
  from a plain pickaxe, the style from a silk-touch one), creative-tab ids, PASS lines,
  and a vision frame (`ctl screenshot` of `chisel:pillar/ice` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the fiftieth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.48, forty-seven families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-seven families, 6061 content files,
  the 0.2.48 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50570814194** (push-triggered, GitHub-hosted), conclusion **failure**;
`fmt.log` `EXIT:0`, `unit.log` reads:

```
error[E0425]: cannot find value `ICE_FAMILY` in this scope
```

`EXIT:101`; the e2e job was skipped (the template gates it on the ladder with
`needs: ladder`), so the red is the new test and nothing else. Log:
`../_shared/evidence/chisel/slice48-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50570814194/`.
Two earlier red attempts were discarded: 50568878628 failed `fmt` on two blank lines
left by removing the const, and 50569312422 still carried the 47 length annotation
(`E0308`) beside the `E0425`; the fixed tree was re-run and the final red is the one
above.

### The ladder (hosted, this slice)

`gh-slice.sh dispatch chisel` printed `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04` (GH core 85%; Sengi credits-exhausted, Groundbox
quota-exhausted, Circle token invalid/suspended) and then refused admission
(`queue-backlog`: running 16/20, queued 21 >= 20). `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=ice -f runner_label=ubuntu-24.04`
(it superseded the push-triggered twin 50572708518 through the workflow's concurrency
group). Run **50572709456** (`test/github-actions-chisel` @ `d866e8c`), conclusion
**success** (25m).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.48` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 164 passed; 0 failed` / `EXIT:0` (baseline 161 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `4998e91c...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=ice | `FAIL: the chisel left chisel:braid/ice, expected chisel:array/ice` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z22: the ice family's variants place and read back ==
  chisel:pillar/ice[axis=x] -> chisel:pillar/ice[axis=x]
  chisel:twist/ice[axis=z] -> chisel:twist/ice[axis=z]
  chisel:pillar/ice (no properties) -> chisel:pillar/ice[axis=y]
== phase 55: the ice group and family isolation ==
  chisel:array/ice -> chisel:braid/ice (chisel block items 1 -> 1)
  minecraft:ice -> chisel:array/ice
  chisel:zag/ice -> minecraft:ice
== phase 56: the ice loot table is gated on silk touch ==
  chisel:array/ice with the stone pickaxe: minecraft:water (dropped 0)
  enchant: {"chat":["Applied enchantment Silk Touch to Player21638's item"],"ok":true}
  chisel:braid/ice with the silk-touch pickaxe: minecraft:air (dropped 1)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=ice`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/ice in place)
FAIL: the chisel left chisel:braid/ice, expected chisel:array/ice
EXIT:1
```

**The 0.2.47 package would fail every phase-55 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/ice`, so phase 0z22's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 55 cannot convert. The `SELFTEST=ice` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green).

Vision: four frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50572709456/`: `ice-pillar.png` (sha256
`a2923a53...`), `granite-pillar.png` (`96d683e7...`), `gray-concrete-pillar.png`
(`12497817...`) and `green-concrete-pillar.png` (`ed035f33...`), all read open against
their parsed assertions (each pillar places and reads back by id; the ice frame renders
the carried ice texture through the ice material, visibly lighter than the opaque
frames, no missing-texture placeholder): verdict MATCH for all four, recorded in
`../_shared/evidence/chisel/slice48-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=4`).

### Package (0.2.48)

`chisel.hmod` - **2,070,991 B**, SHA-256
`4998e91c2edda24ac1933e38077f9f58305129ba8dc5a2faba1b86873d2ef11e`, 6,069 entries,
version-inside 0.2.48 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh
mirror` from the `hmod-package-50572709456` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`SHOT_GATE=PASS frames=4`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-six earlier families | **tested** - unchanged phases |
| **`ice` family, 32 variants** | **tested** - phase 0z22 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 55 (array -> braid, vanilla ice -> array, the `zag` wrap, diorite cross-check); control refusal; `SELFTEST=ice` flips phase 55; phase 56 proves the silk-touch-gated loot table |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **53 material families** | **not ported** - the slice boundary; the jar's material segments, 47 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.48)

> **0.2.48 - the ice family.** Slice 48 adds a thirty-two-style family on the
> `minecraft:ice` template (the translucent base `EzReg` copies; `VanillaChisel` has no
> ice pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla ice walks its thirty-two
> styles and wraps back. The template carries upstream's `translucentBlocks` client
> render layer at this pin (the mesher reads the `IceBlock` class), and with it ice's melt
> behaviours, which upstream's plain block lacks - recorded as a mapping difference.
> Content: 6061 files (+279); the jar lists all thirty-two in `mineable/pickaxe` and
> gates all thirty-two loot tables on silk touch. The earlier 5782 files are untouched
> except lang, creative tab and the pickaxe tag. Version 0.2.48 (main head 0.2.47); pin
> unchanged at `7ec3f5b`. Same gaps: 53 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 4 frame(s), sha256 a2923a535dbd20aee97cd5c8e1c994a6aa0a6548238dbd0eaf73d479dac332f1 96d683e7f9a5d9281e7843982e171f20383035307438190914035e1ed460dbe9 124978179e78773b79f654cbfdacb1e17eac8eb51677f3ee9a05042bbf94d764 ed035f33788e1255add8e1e99c9b019e142debea356f912e1d9939998e56d5b5, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50572709456; manual template dispatch with -f selftest_name=ice after gh-slice's dispatch interface carries no selftest input and its admission refused the queue backlog; route rationale at dispatch: GH core 85%, Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `light_blue_concrete` (32 styles; after this slice the smallest remaining count is
  still 32, shared by 13 materials - the 9 remaining concretes (light_blue, light_gray,
  lime, magenta, orange, pink, purple, red, white) plus prismarine, purpur and quartz -
  and `light_blue_concrete` is the alphabetical first). Tier fit: the same `data` carry +
  existing logic walk. Check `EzReg`'s base block (`minecraft:light_blue_concrete`),
  `VanillaChisel`'s light_blue_concrete entry (if any; the concretes have none so far) and
  the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/light_blue_concrete`,
  digs it with the chisel and reads back `chisel:braid/light_blue_concrete` by id (and the
  family's last style wrapping back to `minecraft:light_blue_concrete`), with the
  `SELFTEST=lightblueconcrete` leg flipping that one expectation to `EXIT:1`.

## Slice 49 - the light_blue_concrete family (0.2.49)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `light_blue_concrete` (32 styles;
  the smallest remaining count is still 32, shared by 13 materials, and `light_blue_concrete`
  is the alphabetical first). Jar census re-derived at the gate from the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.48 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,070,991 B sha `4998e91c...ef11e` (matches the registry `main` 0.2.48 record) -> **no recut**
  (already at pin). Merge state: registry `main` entry head **0.2.48** (PR #3188 merged
  2026-12-20T03:33:06Z); `gh pr list --repo horizon-rust/horizon-mods --state open --search chisel`
  -> `[]`, so **0.2.49 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC, test branch head
  `d866e8c` at the gate.
- Port ownership: two sessions are titled `chisel topup slice`; the joined session list showed
  only this one running, so there is one live owner.
- Jar census at the gate from the exact jar: 32 light_blue_concrete blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 32 item definitions, 32 item models, 32 loot
  tables (**all plain self-drop with `survives_explosion`**), 61 block models, 145
  light_blue_concrete-named textures, 111 `optifine/` CTM entries; `mineable/pickaxe` lists all
  32 ids, no other carried tag lists any (0 hits in `mineable/axe`, `mineable/shovel`,
  `needs_stone_tool`, `needs_iron_tool`). No guessing.
- Resume-check: standing hosted green run 50572709456 on the 0.2.48 bytes; no in-flight work and
  no other live session on the port. Baseline 164 tests (the 0.2.48 hosted unit log).
- Log: `../_shared/evidence/chisel/slice49-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:704-735` registers the thirty-two styles in file order: array, braid,
chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks, cut, dent,
encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel, pillar, prism, raw,
road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium, tiles_small, triple_bricks,
twist, weaver, zag. `VanillaChisel.java` has **no concrete entry** (grep `concrete`: 0 hits), and
`EzReg.java:57` special-cases only glass, ice, nether_brick, purpur and quartz, so the base is
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` - `minecraft:light_blue_concrete`
- and the styles whose name holds `pillar`/`twist` are `PillarBlock`s. The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` bind `axis=x/y/z` (default y).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in `/tmp/opencode/chisel-topup`,
deleted after recording). Files read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `LIGHT_BLUE_CONCRETE_FAMILY` (33: the base `minecraft:light_blue_concrete` +
  the 32 styles in registration order) + `FAMILIES` now 48; 2 new tests (the registration order;
  walk/wrap with a granite cross-check and a `minecraft:red_concrete` refusal). The module header
  names the family and the family-count assert says 48.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `light_blue_concrete` family on template
  `minecraft:light_blue_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the jar
  lists all 32) and the plain self-drop loot mode. Content 6061 -> 6340 files (+279: 32
  blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item models, 58 block
  models, 61 textures); 0 removed, and among the 6061 pre-slice files only `lang/en_us.json`, the
  creative tab and `mineable/pickaxe` changed (`slice49-pre-hashes.txt` /
  `slice49-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z23 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 57 (array -> braid, vanilla
  light_blue_concrete -> array, the `zag` wrap, ice still converting), `SELFTEST=lightblueconcrete`,
  the control leg refuses `chisel:array/light_blue_concrete`, creative-tab ids, PASS lines, and a
  vision frame (`ctl screenshot` of `chisel:pillar/light_blue_concrete` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the fifty-first leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.49, forty-eight families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-eight families, 6340 content files, the 0.2.49
  receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50576365004** (push-triggered, GitHub-hosted), conclusion **failure**; `fmt.log`
`EXIT:0`, `unit.log` reads:

```
error[E0425]: cannot find value `LIGHT_BLUE_CONCRETE_FAMILY` in this scope
```

`EXIT:101`; the e2e job was skipped (the template gates it on the ladder with `needs: ladder`),
so the red is the new test and nothing else. Log: `../_shared/evidence/chisel/slice49-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50576365004/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_DECISION`-class lines
`ROUTE_BACKEND=github`, `ROUTE_KIND=full`, `ROUTE_RUNNER_LABEL=ubuntu-24.04`
(`ROUTE_RATIONALE=github primary ... GH active 18/20, GH core 89%`). `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=lightblueconcrete -f runner_label=ubuntu-24.04`
(the branch was re-prepared with `GHSLICE_PREPARE_SKIP_CI=1`, so no push-triggered twin existed).
Run **50577544616** (`test/github-actions-chisel` @ `fa5fa9b`), conclusion **success** (~20 min in
progress; the watcher measured 30 min elapsed including the queue).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.49` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 167 passed; 0 failed` / `EXIT:0` (baseline 164 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `fe1d1b99...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | built and selected for its instance |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=lightblueconcrete | `FAIL: the chisel left chisel:braid/light_blue_concrete, expected chisel:array/light_blue_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z23: the light_blue_concrete family's variants place and read back ==
  chisel:pillar/light_blue_concrete[axis=x] -> chisel:pillar/light_blue_concrete[axis=x]
  chisel:twist/light_blue_concrete[axis=z] -> chisel:twist/light_blue_concrete[axis=z]
  chisel:pillar/light_blue_concrete (no properties) -> chisel:pillar/light_blue_concrete[axis=y]
== phase 57: the light_blue_concrete group and family isolation ==
  chisel:array/light_blue_concrete -> chisel:braid/light_blue_concrete (chisel block items 1 -> 1)
  minecraft:light_blue_concrete -> chisel:array/light_blue_concrete
  chisel:zag/light_blue_concrete -> minecraft:light_blue_concrete
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=lightblueconcrete`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/light_blue_concrete in place)
FAIL: the chisel left chisel:braid/light_blue_concrete, expected chisel:array/light_blue_concrete
EXIT:1
```

**The 0.2.48 package would fail every phase-57 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/light_blue_concrete`, so phase 0z23's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and phase 57
cannot convert. The `SELFTEST=lightblueconcrete` leg is the proof the assertion is alive on the new
package (it fails there while every other phase stays green).

Vision: five frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50577544616/`: `granite-pillar.png`,
`gray-concrete-pillar.png`, `green-concrete-pillar.png`, `ice-pillar.png` and
`light-blue-concrete-pillar.png` (sha256 in `slice49-visual-verdict.txt`), all read open against
their parsed assertions (each pillar places and reads back by id; every frame renders its carried
texture, no missing-texture placeholder): verdict MATCH for all five, recorded in
`../_shared/evidence/chisel/slice49-visual-verdict.txt`, the PNGs deleted locally afterwards
(`SHOT_GATE=PASS frames=5`).

### Package (0.2.49)

`chisel.hmod` - **2,162,874 B**, SHA-256
`fe1d1b991a8affd2402d19a83a01aaf7563003e568a4627316d36dcfda2ac419`, version-inside 0.2.49 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50577544616`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`,
`FITS_EXIT=0`; `SHOT_GATE=PASS frames=5`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-seven earlier families | **tested** - unchanged phases |
| **`light_blue_concrete` family, 32 variants** | **tested** - phase 0z23 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 57 (array -> braid, vanilla -> array, the `zag` wrap, ice cross-check); control refusal; `SELFTEST=lightblueconcrete` flips phase 57 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **52 material families** | **not ported** - the slice boundary; the jar's material segments, 48 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.49)

> **0.2.49 - the light_blue_concrete family.** Slice 49 adds a thirty-two-style family on
> `minecraft:light_blue_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete pair),
> with `pillar`/`twist` as `PillarBlock`s, so vanilla light blue concrete walks its thirty-two
> styles and wraps back. Content: 6340 files (+279); the jar lists all thirty-two in
> `mineable/pickaxe` and every loot table is a plain self-drop. The earlier 6061 files are
> untouched except lang, creative tab and the pickaxe tag. Version 0.2.49 (main head 0.2.48);
> pin unchanged at `7ec3f5b`. Same gaps: 52 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 5 frame(s), sha256 09cbe774d37b037d0608f305f421f64d9fce6de6646d9140f881e8abe3c82e48 d119a9f03d198371c739a91622939e0622152343a63a924bf8c9758323d9c388 37bf05517d37fb0683826657238d461162ae0072ae9efb8371d7000e2c7a0c25 af19a5989ff3f350005f1ef9a7cf39e7a75fff1e6497cea4d2d859a1b48ba5f5 cf067e04a4268e428a477c679ab78892348dad1989195bbad31a7b2b02850432, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50577544616; manual template dispatch with -f selftest_name=lightblueconcrete after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH active 18/20, GH core 89%); single backend: no other backend tried

## Next slice

- Family: `light_gray_concrete` (32 styles; after this slice the smallest remaining count is
  still 32, shared by 12 materials - the 8 remaining concretes (light_gray, lime, magenta,
  orange, pink, purple, red, white) plus prismarine, purpur and quartz - and
  `light_gray_concrete` is the alphabetical first). Tier fit: the same `data` carry +
  existing logic walk. Check `EzReg`'s base block (`minecraft:light_gray_concrete`),
  `VanillaChisel`'s light_gray_concrete entry (if any; the concretes have none so far) and
  the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/light_gray_concrete`,
  digs it with the chisel and reads back `chisel:braid/light_gray_concrete` by id (and the
  family's last style wrapping back to `minecraft:light_gray_concrete`), with the
  `SELFTEST=lightgrayconcrete` leg flipping that one expectation to `EXIT:1`.

## Slice 50 - the light_gray_concrete family (0.2.50)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `light_gray_concrete` (32
  styles; the smallest remaining count is still 32, shared by 12 materials, and
  `light_gray_concrete` is the alphabetical first). Jar census re-derived at the gate from
  the exact jar (below).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.49 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,162,874 B sha `fe1d1b99...2ac419` (matches the 0.2.49 record carried by the open PR).
  Merge state: registry `main` entry head **0.2.48**; PR **#3200** (`Update chisel 0.2.49`,
  branch `submit/chisel-0.2.49`) is **OPEN**, so **0.2.50 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC, test branch head `fa5fa9b` at the gate.
- Jar census at the gate from the exact jar: 32 light_gray_concrete blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 32 item definitions, 32 item models, 32
  loot tables (**all plain self-drop with `survives_explosion`**), 61 block models, 145
  light_gray_concrete-named textures, 111 `optifine/` CTM entries; `mineable/pickaxe` lists
  all 32 ids, no other carried tag lists any (0 hits in `mineable/axe`, `mineable/shovel`,
  `needs_stone_tool`, `needs_iron_tool`, `c:glass_blocks`). No guessing.
- Resume-check: standing hosted green run 50577544616 on the 0.2.49 bytes; no in-flight
  work. Baseline 167 tests (the 0.2.49 hosted unit log).

### The family (upstream cites)

`GeneratedRegister.java:738-769` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java` has **no concrete
entry** (grep `concrete`: 0 hits), and `EzReg.java` special-cases only glass and ice, so the
base is `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:light_gray_concrete` - and the styles whose name holds `pillar`/`twist` are
`PillarBlock`s. The jar's own blockstates confirm: 32 files, and exactly `pillar` and
`twist` bind `axis=x/y/z` (default y).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (the three files fetched into
`/tmp/opencode/chisel-topup`, deleted after recording). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `LIGHT_GRAY_CONCRETE_FAMILY` (33: the base `minecraft:light_gray_concrete` +
  the 32 styles in registration order) + `FAMILIES` now 49; 2 new tests (the registration order;
  walk/wrap with a granite cross-check and a `minecraft:red_concrete` refusal). The module header
  names the family and the family-count assert says 49.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `light_gray_concrete` family on template
  `minecraft:light_gray_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the jar
  lists all 32) and the plain self-drop loot mode. Content 6340 -> 6619 files (+279: 32
  blockstates, 32 declarations, 32 loot tables, 32 item definitions, 32 item models, 58 block
  models, 61 textures); 0 removed, and among the 6340 pre-slice files only `lang/en_us.json`, the
  creative tab and `mineable/pickaxe` changed (`slice50-pre-hashes.txt` /
  `slice50-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z24 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 58 (array -> braid, vanilla
  light_gray_concrete -> array, the `zag` wrap, light_blue_concrete still converting),
  `SELFTEST=lightgrayconcrete`, the control leg refuses `chisel:array/light_gray_concrete`,
  creative-tab ids, PASS lines, and a vision frame (`ctl screenshot` of
  `chisel:pillar/light_gray_concrete` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the
  fifty-first leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.50, forty-nine families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: forty-nine families, 6619 content files, the
  0.2.50 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50581201192** (push-free prepare, manual dispatch, GitHub-hosted), conclusion
**failure**; `fmt.log` `EXIT:0`, `unit.log` reads:

```
error[E0425]: cannot find value `LIGHT_GRAY_CONCRETE_FAMILY` in this scope
```

`EXIT:101`; the e2e job was skipped (the template gates it on the ladder with `needs: ladder`),
so the red is the new test and nothing else. Log: `../_shared/evidence/chisel/slice50-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50581201192/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`, `ROUTE_KIND=full`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE=github primary ... GH active 16/20, GH
core 99%`). `gh-slice.sh dispatch` has no `selftest_name` input, so the documented manual
template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=lightgrayconcrete -f runner_label=ubuntu-24.04` (the branch was re-prepared
with `GHSLICE_PREPARE_SKIP_CI=1`, so no push-triggered twin existed). Run **50582111270**
(`test/github-actions-chisel` @ `ebe2f56`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 170 passed; 0 failed` / `EXIT:0` (baseline 167 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `2c879444...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | built and selected for its instance |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=lightgrayconcrete | `FAIL: the chisel left chisel:braid/light_gray_concrete, expected chisel:array/light_gray_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z24: the light_gray_concrete family's variants place and read back ==
  chisel:pillar/light_gray_concrete[axis=x] -> chisel:pillar/light_gray_concrete[axis=x]
  chisel:twist/light_gray_concrete[axis=z] -> chisel:twist/light_gray_concrete[axis=z]
  chisel:pillar/light_gray_concrete (no properties) -> chisel:pillar/light_gray_concrete[axis=y]
== phase 58: the light_gray_concrete group and family isolation ==
  chisel:array/light_gray_concrete -> chisel:braid/light_gray_concrete (chisel block items 1 -> 1)
  minecraft:light_gray_concrete -> chisel:array/light_gray_concrete
  chisel:zag/light_gray_concrete -> minecraft:light_gray_concrete
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=lightgrayconcrete`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/light_gray_concrete in place)
FAIL: the chisel left chisel:braid/light_gray_concrete, expected chisel:array/light_gray_concrete
EXIT:1
```

**The 0.2.49 package would fail every phase-58 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/light_gray_concrete`, so phase 0z24's `setblock` is
refused (the control leg prints the message such a run gets - `{"error":"unknown block
name"}`) and phase 58 cannot convert. The `SELFTEST=lightgrayconcrete` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays green).

Vision: six frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50582111270/`: `granite-pillar.png`,
`gray-concrete-pillar.png`, `green-concrete-pillar.png`, `ice-pillar.png`,
`light-blue-concrete-pillar.png` and `light-gray-concrete-pillar.png` (sha256 in
`slice50-visual-verdict.txt`), all read open against their parsed assertions (each pillar
places and reads back by id; every frame renders its carried texture, no
missing-texture placeholder): verdict MATCH for all six, recorded in
`../_shared/evidence/chisel/slice50-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=6`).

### Package (0.2.50)

`chisel.hmod` - **2,254,792 B**, SHA-256
`2c8794442ed23115339b9905b397aed811215f1c6ca4ad89d77b1d0d66e0cf02`, version-inside 0.2.50 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50582111270`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`,
`FITS_EXIT=0`; `SHOT_GATE=PASS frames=6`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-eight earlier families | **tested** - unchanged phases |
| **`light_gray_concrete` family, 32 variants** | **tested** - phase 0z24 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 58 (array -> braid, vanilla -> array, the `zag` wrap, light_blue_concrete cross-check); control refusal; `SELFTEST=lightgrayconcrete` flips phase 58 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **51 material families** | **not ported** - the slice boundary; the jar's material segments, 49 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.50)

> **0.2.50 - the light_gray_concrete family.** Slice 50 adds a thirty-two-style family on
> `minecraft:light_gray_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla light gray concrete walks its
> thirty-two styles and wraps back. Content: 6619 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 6340 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.50
> (main head 0.2.48, the 0.2.49 PR #3200 still open); pin unchanged at `7ec3f5b`. Same
> gaps: 51 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 6 frame(s), sha256 55c3c2b585025a2b51c2e647688ae58597722db0a4c6ee80b269c30414351882 10181753e51aa8a3bf3cf7d7eb538844ea7d0675beb7bde25a19c6668ce0af3d 16a0166ed5e5d5e0aef7347dc684cb20592097924caad7e561c2fb2f92e4211c 782fa6a8d698e79458c9de0027fb3f195ac5fb7c3404581c3d997fe81b2fa0ad 4f11b2e3bd3a049e7dad5e4910770001d909a57397153c7ec0be66a5d1226878 9d02b52f57305b135b9968f7f2fe45a93f413ed75fb15065fc2e074f53c2d02f, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50582111270; manual template dispatch with -f selftest_name=lightgrayconcrete after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH active 16/20, GH core 99%); single backend: no other backend tried

## Next slice

- Family: `lime_concrete` (32 styles; after this slice the smallest remaining count is still
  32, shared by 11 materials - the 7 remaining concretes (lime, magenta, orange, pink,
  purple, red, white) plus prismarine, purpur and quartz - and `lime_concrete` is the
  alphabetical first). Tier fit: the same `data` carry + existing logic walk. Check
  `EzReg`'s base block (`minecraft:lime_concrete`), `VanillaChisel`'s lime_concrete entry
  (if any; the concretes have none so far) and the jar's blockstates for axis styles before
  declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/lime_concrete`, digs it
  with the chisel and reads back `chisel:braid/lime_concrete` by id (and the family's last
  style wrapping back to `minecraft:lime_concrete`), with the `SELFTEST=limeconcrete` leg
  flipping that one expectation to `EXIT:1`.

## Slice 51 - the lime_concrete family (0.2.51)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `lime_concrete` (32 styles; the
  smallest remaining count is still 32, shared by 11 materials, and `lime_concrete` is the
  alphabetical first). Jar census re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.50 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,254,792 B sha `2c879444...cf02` (matches the 0.2.50 record carried by open PR #3212) ->
  **no recut** (already at pin). Merge state: registry `main` entry head **0.2.49**; PR
  **#3212** (`Update chisel 0.2.50`, branch `submit/chisel-0.2.50`) is **OPEN**, so
  **0.2.51 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC, main `817604b`, test
  branch head `ebe2f56` at the gate.
- Jar census at the gate from the exact jar: 32 lime_concrete blockstates; exactly `pillar`
  and `twist` carry the `axis` property; 32 item definitions, 32 item models, 32 loot tables
  (**all plain self-drop with `survives_explosion`**), 61 block models, 145 texture entries
  under `textures/block` (119 PNGs + 13 CTM `.properties` + 13 CTM directory entries), 111
  `optifine/` CTM entries; `mineable/pickaxe` lists all 32 ids, no other carried tag lists
  any. No guessing.
- Resume-check: standing hosted green run 50582111270 on the 0.2.50 bytes; no in-flight work.
  Baseline 170 tests (the 0.2.50 hosted unit log).
- Log: `../_shared/evidence/chisel/slice51-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:772-803` registers the thirty-two styles in file order: array, braid,
chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks, cut, dent,
encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel, pillar, prism, raw,
road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium, tiles_small, triple_bricks,
twist, weaver, zag. `VanillaChisel.java` has **no concrete entry** (grep `concrete`: 0 hits), and
`EzReg.java` special-cases only glass, ice, nether_brick, purpur and quartz, so the base is
`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` - `minecraft:lime_concrete` -
and the styles whose name holds `pillar`/`twist` are `PillarBlock`s. The jar's own blockstates
confirm: 32 files, and exactly `pillar` and `twist` bind `axis=x/y/z` (default y).

Upstream analysis (public repo, clean-room): `matthewperiut/Chisel-Fabric` tag `1.21.1-2.0.1`,
commit `b399d0f218acae743321d64604fb378c6c7b791c` (shallow clone in `/tmp/opencode/chisel-topup`,
deleted after recording). Files read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `LIME_CONCRETE_FAMILY` (33: the base `minecraft:lime_concrete` + the 32
  styles in registration order) + `FAMILIES` now 50; 2 new tests (the registration order;
  walk/wrap with a granite cross-check and a `minecraft:purple_concrete` refusal). The module
  header names the family and the family-count assert says 50.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `lime_concrete` family on template `minecraft:lime_concrete`
  (the plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 32) and the plain
  self-drop loot mode. Content 6619 -> 6898 files (+279: 32 blockstates, 32 declarations, 32
  loot tables, 32 item definitions, 32 item models, 58 block models, 61 textures); 0 removed,
  and among the 6619 pre-slice files only `lang/en_us.json`, the creative tab and
  `mineable/pickaxe` changed (`slice51-pre-hashes.txt` / `slice51-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z25 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 59 (array -> braid, vanilla
  lime_concrete -> array, the `zag` wrap, light_gray_concrete still converting),
  `SELFTEST=limeconcrete`, the control leg refuses `chisel:array/lime_concrete`, creative-tab
  ids, PASS lines, and a vision frame (`ctl screenshot` of `chisel:pillar/lime_concrete` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the fifty-second leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.51, fifty families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty families, 6898 content files, the 0.2.51
  receipt.

### Red first (hosted)

Tests-first branch commit (the const missing, the harness phases added; no implementation or
content change): run **50586468087** (manual dispatch, GitHub-hosted, `@ 4315c1e`),
conclusion **failure**; `fmt.log` `EXIT:0`, `unit.log` reads:

```
error[E0425]: cannot find value `LIME_CONCRETE_FAMILY` in this scope
```

`EXIT:101`; the e2e job was skipped (the template gates it on the ladder with `needs: ladder`),
so the red is the new test and nothing else. Log: `../_shared/evidence/chisel/slice51-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50586468087/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`, `ROUTE_KIND=full`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE=GH queued: GH queued backlog 21 >= 20; ...
GH_CORE_PCT=98`). `gh-slice.sh dispatch` has no `selftest_name` input, so the documented manual
template dispatch was used: `gh workflow run test-pipeline.yml -f selftest_name=limeconcrete -f
runner_label=ubuntu-24.04` (the branch was prepared with `GHSLICE_PREPARE_SKIP_CI=1`, so no
push-triggered twin existed). Run **50587411278** (`test/github-actions-chisel` @ `962390b`),
conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.51` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 173 passed; 0 failed` / `EXIT:0` (baseline 170 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `fcc9ae0f...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | built and selected for its instance |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=limeconcrete | `FAIL: the chisel left chisel:braid/lime_concrete, expected chisel:array/lime_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z25: the lime_concrete family's variants place and read back ==
  chisel:pillar/lime_concrete[axis=x] -> chisel:pillar/lime_concrete[axis=x]
  chisel:twist/lime_concrete[axis=z] -> chisel:twist/lime_concrete[axis=z]
  chisel:pillar/lime_concrete (no properties) -> chisel:pillar/lime_concrete[axis=y]
== phase 59: the lime_concrete group and family isolation ==
  chisel:array/lime_concrete -> chisel:braid/lime_concrete (chisel block items 0 -> 0)
  minecraft:lime_concrete -> chisel:array/lime_concrete
  chisel:zag/lime_concrete -> minecraft:lime_concrete
  minecraft:light_gray_concrete -> chisel:array/light_gray_concrete (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=limeconcrete`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/lime_concrete in place)
  chisel:array/lime_concrete -> chisel:braid/lime_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/lime_concrete, expected chisel:array/lime_concrete
EXIT:1
```

**The 0.2.50 package would fail every phase-59 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/lime_concrete`, so phase 0z25's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 59 cannot convert. The `SELFTEST=limeconcrete` leg is the proof the assertion is alive
on the new package (it fails there while every other phase stays green).

Vision: seven frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50587411278/`: `granite-pillar.png`,
`gray-concrete-pillar.png`, `green-concrete-pillar.png`, `ice-pillar.png`,
`light-blue-concrete-pillar.png`, `light-gray-concrete-pillar.png` and
`lime-concrete-pillar.png` (sha256 in `slice51-visual-verdict.txt`), all read open against
their parsed assertions (each pillar places and reads back by id; every frame renders its
carried texture, no missing-texture placeholder): verdict MATCH for all seven, recorded in
`../_shared/evidence/chisel/slice51-visual-verdict.txt`, the PNGs deleted locally afterwards
(`SHOT_GATE=PASS frames=7`).

### Package (0.2.51)

`chisel.hmod` - **2,342,918 B**, SHA-256
`fcc9ae0f68fa5e69f71c557c5cfc725da97ebc21c7190fbafc8df504298c6459`, version-inside 0.2.51 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50587411278`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`,
`FITS_EXIT=0`; `SHOT_GATE=PASS frames=7`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the forty-nine earlier families | **tested** - unchanged phases |
| **`lime_concrete` family, 32 variants** | **tested** - phase 0z25 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 59 (array -> braid, vanilla -> array, the `zag` wrap, light_gray_concrete cross-check); control refusal; `SELFTEST=limeconcrete` flips phase 59 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **50 material families** | **not ported** - the slice boundary; the jar's material segments, 50 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.51)

> **0.2.51 - the lime_concrete family.** Slice 51 adds a thirty-two-style family on
> `minecraft:lime_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete pair),
> with `pillar`/`twist` as `PillarBlock`s, so vanilla lime concrete walks its thirty-two
> styles and wraps back. Content: 6898 files (+279); the jar lists all thirty-two in
> `mineable/pickaxe` and every loot table is a plain self-drop. The earlier 6619 files are
> untouched except lang, creative tab and the pickaxe tag. Version 0.2.51 (main head 0.2.49,
> the 0.2.50 PR #3212 still open); pin unchanged at `7ec3f5b`. Same gaps: 50 material
> families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 7 frame(s), sha256 fe36de17c61aecc06cace7c49d736fb96e1178c4feb49fc0cec832efd71b6e5f cf1e2aaa24e24e636d4fd6503f3873813db9a49269360b00df23b67fda5d03a6 c9a9192915c6ee1f181793fb41f27f856e3b422606aa8b05020eae850a600c70 ada070aef55a4fd424a41b10ef52159746ac7ef50a7454983f289dcb051ad1d1 fcc1bd42dc0d39197cb0e677dfafb8f09fde880ed23731a16a27dc1902cbf6d3 67b348d5c9f4e4d3f02dde1ba49c130308b13a06ca0955a12635cb32dafe7553 a6dd74015420dd74b39cd13965a3d8329514df1148a42c000ef540b695513927, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; run=50587411278; manual template dispatch with -f selftest_name=limeconcrete -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH primary with queued backlog 21>=20, GH core 98%, Sengi/Groundbox unavailable, CircleCI token invalid/suspended); single backend: no other backend tried

## Next slice

- Family: `magenta_concrete` (32 styles; after this slice the smallest remaining count is
  still 32, shared by 10 materials - the 6 remaining concretes (magenta, orange, pink,
  purple, red, white) plus prismarine, purpur and quartz - and `magenta_concrete` is the
  alphabetical first). Tier fit: the same `data` carry + existing logic walk. Check
  `EzReg`'s base block (`minecraft:magenta_concrete`), `VanillaChisel`'s magenta_concrete
  entry (if any; the concretes have none so far) and the jar's blockstates for axis styles
  before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/magenta_concrete`, digs
  it with the chisel and reads back `chisel:braid/magenta_concrete` by id (and the family's
  last style wrapping back to `minecraft:magenta_concrete`), with the
  `SELFTEST=magentaconcrete` leg flipping that one expectation to `EXIT:1`.

## Slice 52 - the magenta_concrete family (0.2.52)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `magenta_concrete` (32 styles;
  the smallest remaining count is still 32, shared by 10 materials, and it is the
  alphabetical first). Jar census re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.51 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,342,918 B sha `fcc9ae0f...` (matches the 0.2.51 record carried by then-open PR #3226) ->
  **no recut** (already at pin). Merge state at the gate check: registry `main` entry head
  **0.2.50**, PR **#3226** (`Update chisel 0.2.51`, branch `submit/chisel-0.2.51`) **OPEN**;
  it merged at 2026-12-20T06:22:39Z, after the check, so now `main` is 0.2.51 with no open
  chisel PR and **0.2.52 is unused**. Author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 magenta_concrete blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 32 item definitions, 32 item models,
  32 loot tables (plain self-drop), 61 block models, 145 texture entries under
  `textures/block`, 111 `optifine/` CTM entries; 445 jar entries name magenta_concrete;
  `mineable/pickaxe` lists all 32 ids and no other carried tag lists any. No guessing.
- The jar's 32-style census (blockstates with a `style/material` path, counted per
  material): 26 materials have the full 32-style set; 8 remain uncarried after this slice -
  `orange_concrete`, `pink_concrete`, `prismarine`, `purple_concrete`, `purpur`, `quartz`,
  `red_concrete`, `white_concrete`.
- Resume-check: standing hosted green run 50587411278 on the 0.2.51 bytes; no in-flight
  work. Baseline 173 tests (the 0.2.51 hosted unit log).
- Log: `../_shared/evidence/chisel/slice52-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:806-837` registers the thirty-two styles in file order: array, braid,
chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks, cut, dent,
encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel, pillar, prism, raw,
road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium, tiles_small, triple_bricks,
twist, weaver, zag. `EzReg.java:54-57` splits the style id (`individual[1]` is the material) and
adds `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:magenta_concrete` - to the group before the style (`:79` adds the style);
`VanillaChisel.java` has no magenta_concrete entry (grep `concrete`: 0 hits), and `EzReg`
special-cases only glass, ice, nether_brick, purpur and quartz, so the group is
`[minecraft:magenta_concrete, array, braid, ..., weaver, zag]` (33), and `:62-65` makes
`pillar`/`twist` the `PillarBlock`s. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-magentaconcrete`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `MAGENTA_CONCRETE_FAMILY` (33: the base `minecraft:magenta_concrete` +
  the 32 styles in registration order) + `FAMILIES` now 51; 2 new tests (the registration
  order; walk/wrap with a lime cross-check and a `minecraft:purple_concrete` refusal). The
  module header names the family and the family-count assert says 51.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `magenta_concrete` family on template
  `minecraft:magenta_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the
  jar lists all 32). Content 6898 -> 7177 files (+279: 32 blockstates, 32 declarations,
  32 loot tables, 32 item definitions, 32 item models, 58 block models, 61 textures);
  0 removed, and among the 6898 pre-slice files only `lang/en_us.json`, the creative tab
  and `mineable/pickaxe` changed (`slice52-pre-hashes.txt` / `slice52-post-hashes.txt`
  under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z26 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 60 (array -> braid, vanilla
  magenta_concrete -> array, the `zag` wrap, lime_concrete still converting),
  `SELFTEST=magentaconcrete`, the control leg refuses `chisel:array/magenta_concrete`,
  creative-tab ids, PASS lines, and a vision frame (`ctl screenshot` of
  `chisel:pillar/magenta_concrete` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the
  fifty-fourth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.52, fifty-one families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-one families, 7177 content files, the
  0.2.52 receipt.

### Red first (hosted)

Run **50591073030** (`test/github-actions-chisel` @ `b7ba0a9`, push-triggered, GitHub-hosted):
conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `MAGENTA_CONCRETE_FAMILY` in this scope
    --> src/runtime.rs:4079:13
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice52-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50591073030/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`, `ROUTE_KIND=full`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE=github primary ... GH active 18/20,
GH core 98%`). `gh-slice.sh dispatch` has no `selftest_name` input, so the documented manual
template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=magentaconcrete -f runner_label=ubuntu-24.04` (the branch was prepared with
`GHSLICE_PREPARE_SKIP_CI=1`, so no push-triggered twin existed). Run **50591919852**
(`test/github-actions-chisel` @ `d76c1a7`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.52` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 176 passed; 0 failed` / `EXIT:0` (baseline 173 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `58ec4919...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=magentaconcrete | `FAIL: the chisel left chisel:braid/magenta_concrete, expected chisel:array/magenta_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z26: the magenta_concrete family's variants place and read back ==
  chisel:pillar/magenta_concrete[axis=x] -> chisel:pillar/magenta_concrete[axis=x]
  chisel:twist/magenta_concrete[axis=z] -> chisel:twist/magenta_concrete[axis=z]
  chisel:pillar/magenta_concrete (no properties) -> chisel:pillar/magenta_concrete[axis=y]
== phase 60: the magenta_concrete group and family isolation ==
  chisel:array/magenta_concrete -> chisel:braid/magenta_concrete (chisel block items 0 -> 0)
  minecraft:magenta_concrete -> chisel:array/magenta_concrete
  chisel:zag/magenta_concrete -> minecraft:magenta_concrete
  minecraft:lime_concrete -> chisel:array/lime_concrete (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=magentaconcrete`):

```
  chisel:array/magenta_concrete -> chisel:braid/magenta_concrete (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/magenta_concrete, expected chisel:array/magenta_concrete
EXIT:1
```

**The 0.2.51 package would fail every phase-60 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/magenta_concrete`, so phase 0z26's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 60 cannot convert. The `SELFTEST=magentaconcrete` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: eight frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50591919852/` (granite, gray-concrete, green-concrete, ice,
light-blue-concrete, light-gray-concrete, lime-concrete and magenta-concrete pillars), all
read open against their parsed assertions (each pillar places and reads back by id; every
frame renders its carried texture, no missing-texture placeholder): verdict MATCH for all
eight, recorded in `../_shared/evidence/chisel/slice52-visual-verdict.txt`, the PNGs deleted
locally afterwards (`SHOT_GATE=PASS frames=8`).

### Package (0.2.52)

`chisel.hmod` - **2,432,893 B**, SHA-256
`58ec49199afdb9e27293518c5340536070080fe4b77c1965f6be7811ea1c4a5c`, version-inside 0.2.52 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50591919852`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`,
`FITS_EXIT=0`; `SHOT_GATE=PASS frames=8`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty earlier families | **tested** - unchanged phases |
| **`magenta_concrete` family, 32 variants** | **tested** - phase 0z26 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 60 (array -> braid, vanilla -> array, the `zag` wrap, lime_concrete cross-check); control refusal; `SELFTEST=magentaconcrete` flips phase 60 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **49 material families** | **not ported** - the slice boundary; the jar's material segments, 51 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.52)

> **0.2.52 - the magenta_concrete family.** Slice 52 adds a thirty-two-style family on
> `minecraft:magenta_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla magenta concrete walks its
> thirty-two styles and wraps back. Content: 7177 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 6898 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.52
> (main head 0.2.51 after PR #3226 merged, no open chisel PRs); pin unchanged at `7ec3f5b`.
> Same gaps: 49 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 8 frame(s), sha256 6d418cd375c8c5c01e13da982df5239b51caef755d6bd116b3298fec9187b66e c6694dadfd08be8dd28a385897c83d47b8ec3350f04afdbed71124bba2cebb6b 12025036971f7632d0cdc9b7b95cc9925f5d7a48317305fb8c7dacfc1800e007 914530739344a875409972ba7edfd05df577b96a6a4a3d4dc714bbe21538f168 c33d609c6cd7766f6bdfb97498aad5b8a292cc19fbbdf34c1024259a8262e2a7 e4bc4b3135eaa91665004a141111d0e78c65a4a52251d5517f2406eccebe41d4 ea6cf2445c8e6c861046b7fc38f98db2bb47f7d9c283e8539c5dcce5e1048888 f11c7633459a1983ce982ff6b9e52f541de60fc998da8bde58ca2c38d5d9c263, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; run=50591919852; manual template dispatch with -f selftest_name=magentaconcrete -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input; route rationale at dispatch: GH active 18/20, GH core 98%); single backend: no other backend tried

## Next slice

- Family: `orange_concrete` (32 styles; the jar's 32-style census leaves 8 materials -
  `orange_concrete`, `pink_concrete`, `prismarine`, `purple_concrete`, `purpur`, `quartz`,
  `red_concrete`, `white_concrete` - and `orange_concrete` is the alphabetical first). Tier
  fit: the same `data` carry + existing logic walk. Check `EzReg`'s base block
  (`minecraft:orange_concrete`), `VanillaChisel`'s orange_concrete entry (if any; the
  concretes have none so far) and the jar's blockstates for axis styles before declaring.
- In-game assertion that would prove it: `ctl` places `chisel:array/orange_concrete`, digs
  it with the chisel and reads back `chisel:braid/orange_concrete` by id (and the family's
  last style wrapping back to `minecraft:orange_concrete`), with the `SELFTEST=orangeconcrete`
  leg flipping that one expectation to `EXIT:1`.

## Slice 53 - the orange_concrete family (0.2.53)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `orange_concrete` (32 styles;
  the remaining materials all still carry 32, and it is the alphabetical first). Jar census
  re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.52 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,432,893 B sha `58ec4919...` (matches the 0.2.52 record carried by open PR #3240) ->
  **no recut** (already at pin). Merge state at the gate check: registry `main` entry head
  **0.2.51**, PR **#3240** (`Update chisel 0.2.52`, branch `submit/chisel-0.2.52`) **OPEN** ->
  **0.2.52 is taken, this slice is 0.2.53**. Author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 orange_concrete blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 32 item definitions, 32 item models,
  32 loot tables (plain self-drop), 61 block models, 145 texture entries under
  `textures/block`, 111 `optifine/` CTM entries; 445 jar entries name orange_concrete;
  `mineable/pickaxe` lists all 32 ids and no other carried tag lists any. No guessing.
- The jar's 32-style census (blockstates with a `style/material` path, counted per
  material): 27 materials have the full 32-style set; 7 remain uncarried after this slice -
  `pink_concrete`, `prismarine`, `purple_concrete`, `purpur`, `quartz`, `red_concrete`,
  `white_concrete`.
- Resume-check: standing hosted green run 50591919852 on the 0.2.52 bytes; no in-flight
  work. Baseline 176 tests (the 0.2.52 hosted unit log).
- Log: `../_shared/evidence/chisel/slice53-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:857-888` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `EzReg` splits the style id (`individual[1]`
is the material) and adds `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:orange_concrete` - to the group before the style; `VanillaChisel.java` has no
orange_concrete entry (grep: 0 hits), and `EzReg` special-cases only glass, ice, nether_brick,
purpur and quartz, so the group is `[minecraft:orange_concrete, array, braid, ..., weaver,
zag]` (33), and `EzReg.java:32-33,62-66` makes `pillar`/`twist` the `PillarBlock`s. Read at
tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-orangeconcrete`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `ORANGE_CONCRETE_FAMILY` (33: the base `minecraft:orange_concrete` +
  the 32 styles in registration order) + `FAMILIES` now 52; 2 new tests (the registration
  order; walk/wrap with a lime cross-check and a `minecraft:pink_concrete` refusal). The
  module header names the family and the family-count assert says 52.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `orange_concrete` family on template
  `minecraft:orange_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the
  jar lists all 32). Content 7177 -> 7456 files (+279: 32 blockstates, 32 declarations,
  32 loot tables, 32 item definitions, 32 item models, 58 block models, 61 textures);
  0 removed, and among the 7177 pre-slice files only `lang/en_us.json`, the creative tab
  and `mineable/pickaxe` changed (`slice53-pre-hashes.txt` / `slice53-post-hashes.txt`
  under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z27 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 61 (array -> braid, vanilla
  orange_concrete -> array, the `zag` wrap, magenta_concrete still converting),
  `SELFTEST=orangeconcrete`, the control leg refuses `chisel:array/orange_concrete`,
  creative-tab ids, PASS lines, and a vision frame (`ctl screenshot` of
  `chisel:pillar/orange_concrete` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the
  fifty-fifth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.53, fifty-two families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-two families, 7456 content files, the
  0.2.53 receipt (and CONTENT.md's family list now also names `magenta_concrete`, which the
  previous slice's list had omitted).

### Red first (hosted)

Run **50595676849** (`test/github-actions-chisel` @ `8f6c423`, push-triggered, GitHub-hosted):
conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `ORANGE_CONCRETE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice53-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50595676849/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`, `ROUTE_KIND=full`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE=github primary ... GH active 18/20,
GH core 81%`). `gh-slice.sh dispatch` has no `selftest_name` input, so the documented manual
template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=orangeconcrete -f runner_label=ubuntu-24.04`. Run **50597079707**
(`test/github-actions-chisel` @ `57fc12f`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.53` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 179 passed; 0 failed` / `EXIT:0` (baseline 176 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `801ffe52...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=orangeconcrete | `FAIL: the chisel left chisel:braid/orange_concrete, expected chisel:array/orange_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z27: the orange_concrete family's variants place and read back ==
  chisel:pillar/orange_concrete[axis=x] -> chisel:pillar/orange_concrete[axis=x]
  chisel:twist/orange_concrete[axis=z] -> chisel:twist/orange_concrete[axis=z]
  chisel:pillar/orange_concrete (no properties) -> chisel:pillar/orange_concrete[axis=y]
== phase 61: the orange_concrete group and family isolation ==
  chisel:array/orange_concrete -> chisel:braid/orange_concrete (chisel block items 0 -> 0)
  minecraft:orange_concrete -> chisel:array/orange_concrete
  chisel:zag/orange_concrete -> minecraft:orange_concrete
  minecraft:magenta_concrete -> chisel:array/magenta_concrete (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=orangeconcrete`):

```
  chisel:array/orange_concrete -> chisel:braid/orange_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/orange_concrete, expected chisel:array/orange_concrete
EXIT:1
```

**The 0.2.52 package would fail every phase-61 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/orange_concrete`, so phase 0z27's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 61 cannot convert. The `SELFTEST=orangeconcrete` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: nine frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50597079707/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete and
orange-concrete pillars), all read open against their parsed assertions (each pillar places
and reads back by id; every frame renders its carried texture, no missing-texture
placeholder): verdict MATCH for all nine, recorded in
`../_shared/evidence/chisel/slice53-visual-verdict.txt`, the PNGs deleted locally afterwards
(`SHOT_GATE=PASS frames=9`).

### Package (0.2.53)

`chisel.hmod` - **2,521,919 B**, SHA-256
`801ffe52653d3975da016d206c39bab948350f817b58e8eebde374d3175396a1`, version-inside 0.2.53 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the `hmod-package-50597079707`
artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds that sha, `CHECK_EXIT=0`,
`FITS_EXIT=0`; `SHOT_GATE=PASS frames=9`; `package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-one earlier families | **tested** - unchanged phases |
| **`orange_concrete` family, 32 variants** | **tested** - phase 0z27 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 61 (array -> braid, vanilla -> array, the `zag` wrap, magenta_concrete cross-check); control refusal; `SELFTEST=orangeconcrete` flips phase 61 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **48 material families** | **not ported** - the slice boundary; the jar's material segments, 52 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.53)

> **0.2.53 - the orange_concrete family.** Slice 53 adds a thirty-two-style family on
> `minecraft:orange_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla orange concrete walks its
> thirty-two styles and wraps back. Content: 7456 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 7177 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.53
> (registry main head 0.2.51; 0.2.52 is carried by the open PR #3240); pin unchanged at
> `7ec3f5b`. Same gaps: 48 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 9 frame(s), sha256 c77a510c1ca82dec48559c3b7ed6549272cea9294ea4b25dd79a3601bb5facad c9942eee7e56dfc57588e36fdc4d3290bbe95de6062236e406496bbeae8d4172 9d3f2de3f52ee17b8ff5a84d21c5ace75467a4e5cfd489d01ebf14bdfb7b7a9f 91a1f17375d79e2690c3a1a8581861a0a02fb57d6c14730362037273091188bb ae59df740811e79afb6a6420f3d74ebac119de1b9d5fd9ff3c92f85cc215424e 858cddf1b4c97e77ff9a6c0a6bf4f1728eedfefdcdae86e6e0e4a7dff19b3133 891956da95bb7110482c8e3c1d1830ec0b28b49cd5814749b4b98f1b87367368 e1e2e181f1a935164bb99b6a5ad5d1be5faa185a2b65df27f37ec2f5e5e53383 fd53b05a5654eb1ae588ea5e00ad2bf965526c922eeff3cc9ad88cc152f1e7df, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: github primary, GH active 18/20, GH core 81%; run=50597079707; manual template dispatch with -f selftest_name=orangeconcrete -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `pink_concrete` (32 styles; the jar's 32-style census leaves 7 materials -
  `pink_concrete`, `prismarine`, `purple_concrete`, `purpur`, `quartz`, `red_concrete`,
  `white_concrete` - and `pink_concrete` is the alphabetical first). Tier fit: the same
  `data` carry + existing logic walk. Re-derive at the gate: `EzReg`'s base block
  (`minecraft:pink_concrete`), `VanillaChisel`'s pink_concrete entry (if any), the jar's
  blockstates for axis styles, and whether the package must be recut.
- In-game assertion that would prove it: `ctl` places `chisel:array/pink_concrete`, digs
  it with the chisel and reads back `chisel:braid/pink_concrete` by id (and the family's
  last style wrapping back to `minecraft:pink_concrete`), with the `SELFTEST=pinkconcrete`
  leg flipping that one expectation to `EXIT:1`.

## Slice 54 - the pink_concrete family (0.2.54)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `pink_concrete` (32 styles;
  the remaining materials all still carry 32, and it is the alphabetical first). Jar census
  re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.53 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,521,919 B sha `801ffe52...` (the 0.2.53 record) -> no recut (already at pin). Merge state at
  the gate check: registry `main` entry head **0.2.53** (PR #3258 merged 2026-12-20T08:13:10Z),
  no open chisel PR -> **0.2.54 is unused**. Author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 pink_concrete blockstates; exactly `pillar`
  and `twist` carry the `axis` property; 32 item definitions, 32 item models, 61 block
  models, 32 loot tables (plain self-drop), 145 texture entries under `textures/block`,
  111 `optifine/` CTM entries; 445 jar entries name pink_concrete; `mineable/pickaxe` lists
  all 32 ids and no other carried tag lists any. No guessing.
- The jar's 32-style census (blockstates with a `style/material` path, counted per
  material): 28 materials have the full 32-style set; 6 remain uncarried after this slice -
  `prismarine`, `purple_concrete`, `purpur`, `quartz`, `red_concrete`, `white_concrete`.
- Resume-check: standing hosted green run 50597079707 on the 0.2.53 bytes; no in-flight
  work. Baseline 179 tests (the 0.2.53 hosted unit log).
- Log: `../_shared/evidence/chisel/slice54-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:891-922` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `EzReg` splits the style id (`individual[1]`
is the material) and adds `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:pink_concrete` - to the group before the style; `VanillaChisel.java` has no
pink_concrete entry (grep: 0 hits), and `EzReg` special-cases only glass, ice, nether_brick,
purpur and quartz, so the group is `[minecraft:pink_concrete, array, braid, ..., weaver,
zag]` (33), and `EzReg.java:32-33,62-66` makes `pillar`/`twist` the `PillarBlock`s. Read at
tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-pinkconcrete`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `PINK_CONCRETE_FAMILY` (33: the base `minecraft:pink_concrete` + the 32
  styles in registration order) + `FAMILIES` now 53; 2 new tests (the registration order;
  walk/wrap with an orange cross-check and a `minecraft:purple_concrete` refusal). The
  module header names the family, the family-count assert says 53, and the orange walk
  test's "uncarried" example moved from pink to purple.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `pink_concrete` family on template
  `minecraft:pink_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the
  jar lists all 32). Content 7456 -> 7735 files (+279: 32 blockstates, 32 declarations,
  32 loot tables, 32 item definitions, 32 item models, 58 block models, 61 textures);
  0 removed, and among the 7456 pre-slice files only `lang/en_us.json`, the creative tab
  and `mineable/pickaxe` changed (`slice54-pre-hashes.txt` / `slice54-post-hashes.txt`
  under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z28 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 62 (array -> braid, vanilla
  pink_concrete -> array, the `zag` wrap, orange_concrete still converting),
  `SELFTEST=pinkconcrete`, the control leg refuses `chisel:array/pink_concrete`,
  creative-tab ids, PASS lines, and a vision frame (`ctl screenshot` of
  `chisel:pillar/pink_concrete` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the
  fifty-sixth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.54, fifty-three families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-three families, 7735 content files, the
  0.2.54 receipt.

### Red first (hosted)

Run **50600927002** (`test/github-actions-chisel` @ `f876d50`, push-triggered, GitHub-hosted):
conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `PINK_CONCRETE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice54-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50600927002/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` printed `ROUTE_BACKEND=github`, `ROUTE_KIND=full`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE`: GH queued, its circuit open on a
queue-stalled run, and no other backend available - Cloudflare ineligible at the platform
boundary, Sengi credits exhausted, Groundbox quota exhausted, CircleCI token
invalid/suspended). `gh-slice.sh dispatch` has no `selftest_name` input, so the documented
manual template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=pinkconcrete -f runner_label=ubuntu-24.04`. Run **50601898858**
(`test/github-actions-chisel` @ `8a0c268`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 182 passed; 0 failed` / `EXIT:0` (baseline 179 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `a8ac6ed0...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-c625f4e17044 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=pinkconcrete | `FAIL: the chisel left chisel:braid/pink_concrete, expected chisel:array/pink_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z28: the pink_concrete family's variants place and read back ==
  chisel:pillar/pink_concrete[axis=x] -> chisel:pillar/pink_concrete[axis=x]
  chisel:twist/pink_concrete[axis=z] -> chisel:twist/pink_concrete[axis=z]
  chisel:pillar/pink_concrete (no properties) -> chisel:pillar/pink_concrete[axis=y]
== phase 62: the pink_concrete group and family isolation ==
  chisel:array/pink_concrete -> chisel:braid/pink_concrete (chisel block items 1 -> 1)
  minecraft:pink_concrete -> chisel:array/pink_concrete
  chisel:zag/pink_concrete -> minecraft:pink_concrete
  minecraft:orange_concrete -> chisel:array/orange_concrete (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=pinkconcrete`):

```
  chisel:array/pink_concrete -> chisel:braid/pink_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/pink_concrete, expected chisel:array/pink_concrete
EXIT:1
```

**The 0.2.53 package would fail every phase-62 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/pink_concrete`, so phase 0z28's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 62 cannot convert. The `SELFTEST=pinkconcrete` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: ten frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50601898858/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete,
orange-concrete and pink-concrete pillars), all read open against their parsed assertions
(each pillar places and reads back by id; every frame renders its carried texture, no
missing-texture placeholder): verdict MATCH for all ten, recorded in
`../_shared/evidence/chisel/slice54-visual-verdict.txt`, the PNGs deleted locally afterwards
(`SHOT_GATE=PASS frames=10`).

### Package (0.2.54)

`chisel.hmod` - **2,610,658 B**, SHA-256
`a8ac6ed0e6a85fd7d061a2b3a2c04367b4b482e19842bcbf60b4fe34fd243183`, version-inside 0.2.54 at pin
`7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50601898858` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=10`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-two earlier families | **tested** - unchanged phases |
| **`pink_concrete` family, 32 variants** | **tested** - phase 0z28 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 62 (array -> braid, vanilla -> array, the `zag` wrap, orange_concrete cross-check); control refusal; `SELFTEST=pinkconcrete` flips phase 62 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **47 material families** | **not ported** - the slice boundary; the jar's material segments, 53 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.54)

> **0.2.54 - the pink_concrete family.** Slice 54 adds a thirty-two-style family on
> `minecraft:pink_concrete` (the base `EzReg` copies; `VanillaChisel` has no concrete
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla pink concrete walks its
> thirty-two styles and wraps back. Content: 7735 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 7456 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.54
> (registry main head 0.2.53 after PR #3258 merged, no open chisel PR); pin unchanged at
> `7ec3f5b`. Same gaps: 47 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 10 frame(s), sha256 898e8aff66bfc798a7d37b599c3cd7a0f6a17c98c0f947464afcb8ddc7537a17 441dddc539f645b9293735e1d96fc1dc5b824c88416f406de74e9c9c26b36928 e13dac443d3aeadb3ef8226646e236a4c8ddc129645221ef8f319417637eeb3c c963c0bc2c1c5f2134cf3a9471689c85a6e7a84380c3d72acbb2b7c4d9c3c894 ffb7a02faa1f89513032bdeaa275eba33cad19a96fa33529db1232729dddba5a 368466822db3d6158b4a318863c758c71bfa92a183552610b0c3fb4064f211fc c2a84592bec5e7de97a3298b98c108dc12299668c118fa57ffc40e7e9130bd39 45fdeddc2caa60dfa91e11b2b8a6a2cb35960413a0e71580a56120ce77f52ec8 0e55d17b464610818e9fca3d0fae4c742cbe6d5d1dc9a68f7df430b340a62673 e1356dacf304c38a4dd4f9ca3e7cf8693296d25fa3f85d7bdd3706a8e9a0f972, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: GH queued with its circuit open on a queue-stalled run and no other backend available - Cloudflare ineligible (platform boundary), Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid/suspended; run=50601898858; manual template dispatch with -f selftest_name=pinkconcrete -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `prismarine` (32 styles; the jar's 32-style census leaves 6 materials -
  `prismarine`, `purple_concrete`, `purpur`, `quartz`, `red_concrete`, `white_concrete` - and
  `prismarine` is the alphabetical first). Tier fit: the same `data` carry + existing logic
  walk. Re-derive at the gate: `EzReg`'s base block (`minecraft:prismarine`), `VanillaChisel`'s
  prismarine entry (if any), the jar's blockstates for axis styles, and whether the package
  must be recut.
- In-game assertion that would prove it: `ctl` places `chisel:array/prismarine`, digs it
  with the chisel and reads back `chisel:braid/prismarine` by id (and the family's last style
  wrapping back to `minecraft:prismarine`), with the `SELFTEST=prismarine` leg flipping that
  one expectation to `EXIT:1`.

## Slice 55 - the prismarine family (0.2.55)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `prismarine` (32 styles;
  the jar's 32-style census leaves 6 materials - `prismarine`, `purple_concrete`, `purpur`,
  `quartz`, `red_concrete`, `white_concrete` - and `prismarine` is the alphabetical first).
  Jar census re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.54 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,610,658 B sha `a8ac6ed0...` (the 0.2.54 record) -> no recut (already at pin). Merge state at
  the gate check: registry `main` entry head **0.2.53**, PR **#3273** (`Update chisel 0.2.54`)
  OPEN; it **merged during this slice's gate work** (2026-12-20T09:02:23Z), so `main` carries
  0.2.54 and no open chisel PR remains -> **0.2.55 is unused**. Author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 prismarine blockstates; exactly `pillar`
  and `twist` carry the `axis` property; 32 item definitions, 32 item models, 32 block
  models, 32 loot tables (plain self-drop), 119 texture entries under `textures/block`,
  111 `optifine/` CTM entries; 445 jar entries name prismarine; `mineable/pickaxe` lists
  all 32 ids and no other carried tag lists any. No guessing.
- The jar's 32-style census: 29 materials have the full 32-style set after this slice;
  5 remain uncarried - `purple_concrete`, `purpur`, `quartz`, `red_concrete`, `white_concrete`.
- Resume-check: standing hosted green run 50601898858 on the 0.2.54 bytes; no in-flight
  work and no other live session on the port. Baseline 182 tests (the 0.2.54 hosted unit log).
- Log: `../_shared/evidence/chisel/slice55-gate.log` (census commands and counts).

### The family (upstream cites)

`GeneratedRegister.java:925-956` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `EzReg` splits the style id (`individual[1]`
is the material) and adds `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:prismarine` - to the group before the style; `VanillaChisel.java` has no
prismarine entry (grep: 0 hits), and `EzReg` special-cases only glass, ice, nether_brick,
purpur and quartz, so the group is `[minecraft:prismarine, array, braid, ..., weaver,
zag]` (33), and `EzReg.java:32-33,62-66` makes `pillar`/`twist` the `PillarBlock`s. Read at
tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-prismarine`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `PRISMARINE_FAMILY` (33: the base `minecraft:prismarine` + the 32
  styles in registration order) + `FAMILIES` now 54; 2 new tests (the registration order;
  walk/wrap with a pink-concrete cross-check and a `minecraft:quartz` refusal). The
  module header names the family and the family-count assert says 54.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `prismarine` family on template `minecraft:prismarine` (the
  plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 32). Content
  7735 -> 8014 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 32 block models, 32 textures); 0 removed, and among the
  7735 pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe`
  changed (`slice55-pre-hashes.txt` / `slice55-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z29 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 63 (array -> braid, vanilla
  prismarine -> array, the `zag` wrap, pink_concrete still converting),
  `SELFTEST=prismarine`, the control leg refuses `chisel:array/prismarine`, creative-tab
  ids, PASS lines, and a vision frame (`ctl screenshot` of `chisel:pillar/prismarine` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the fifty-seventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.55, fifty-four families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-four families, 8014 content files, the
  0.2.55 receipt.

### Red first (hosted)

Run **50605466025** (`test/github-actions-chisel` @ `adb34f2`, push-triggered,
GitHub-hosted): conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `PRISMARINE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice55-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50605466025/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full --dry-run` printed `ROUTE_BACKEND=github`,
`ROUTE_KIND=full`, `ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE`: github primary,
pipeline order GitHub Actions -> Cloudflare Builds -> Sengi -> Groundbox -> CircleCI; GH
active 18/20, GH core 87%). `gh-slice.sh dispatch` has no `selftest_name` input, so the
documented manual template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=prismarine -f runner_label=ubuntu-24.04`. Run **50606339305**
(`test/github-actions-chisel` @ `8176076`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 185 passed; 0 failed` / `EXIT:0` (baseline 182 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `1cdc898c...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-d51c7a311a27 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=prismarine | `FAIL: the chisel left chisel:braid/prismarine, expected chisel:array/prismarine` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z29: the prismarine family's variants place and read back ==
  chisel:pillar/prismarine[axis=x] -> chisel:pillar/prismarine[axis=x]
  chisel:twist/prismarine[axis=z] -> chisel:twist/prismarine[axis=z]
  chisel:pillar/prismarine (no properties) -> chisel:pillar/prismarine[axis=y]
== phase 63: the prismarine group and family isolation ==
  chisel:array/prismarine -> chisel:braid/prismarine (chisel block items 1 -> 1)
  minecraft:prismarine -> chisel:array/prismarine
  chisel:zag/prismarine -> minecraft:prismarine
  minecraft:pink_concrete -> chisel:array/pink_concrete (the other family still converts)
```

Inverted leg (`e2e-selftest.log`, the run dispatched with `selftest_name=prismarine`):

```
  chisel:array/prismarine -> chisel:braid/prismarine (chisel block items 2 -> 2)
FAIL: the chisel left chisel:braid/prismarine, expected chisel:array/prismarine
EXIT:1
```

**The 0.2.54 package would fail every phase-63 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/prismarine`, so phase 0z29's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`)
and phase 63 cannot convert. The `SELFTEST=prismarine` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: eleven frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50606339305/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete,
orange-concrete, pink-concrete and prismarine pillars), all read open against their parsed
assertions (each pillar places and reads back by id; every frame renders its carried
texture, no missing-texture placeholder): verdict MATCH for all eleven, recorded in
`../_shared/evidence/chisel/slice55-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=11`).

### Package (0.2.55)

`chisel.hmod` - **2,705,871 B**, SHA-256
`1cdc898cbb4d3dc54a8404df160067092e3b7d63715d56db14fae846f7efd8fe`, version-inside 0.2.55 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50606339305` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=11`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-three earlier families | **tested** - unchanged phases |
| **`prismarine` family, 32 variants** | **tested** - phase 0z29 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 63 (array -> braid, vanilla -> array, the `zag` wrap, pink_concrete cross-check); control refusal; `SELFTEST=prismarine` flips phase 63 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **46 material families** | **not ported** - the slice boundary; the jar's material segments, 54 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.55)

> **0.2.55 - the prismarine family.** Slice 55 adds a thirty-two-style family on
> `minecraft:prismarine` (the base `EzReg` copies; `VanillaChisel` has no prismarine
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla prismarine walks its
> thirty-two styles and wraps back. Content: 8014 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 7735 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.55
> (registry main head 0.2.54 after PR #3273 merged during the gate, no open chisel PR);
> pin unchanged at `7ec3f5b`. Same gaps: 46 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 11 frame(s), sha256 078f25f9c04f06fc91c012a514b9a6a53204efc11644441cdaa64bf362c958aa 86b5fbda6f81bad6747b8db0ee86c70ad5b5ab9a547a24660e3c3871f5de57bf c6e11daf7cce17de20c36f6dfe215ffcd6a9940c77ea0c883705bd50d8ca127a fe16afee53ed29422ef0697ab5e07ef77145dbb00b6d46446c55085d3aed69de 832d6a4b57f885dd77bbbea38dcfa66d8b6532ab1c990315f3f485df0c678ada e89a1cb9298e01f82b0f09335f930612cb27ea3367bc317214e8872b605d8210 68c1b61d60bcb554287abd529921a0320ade3c20852571deba4f51073568b2c0 e46e04c1d34fdafb8c2666577804ceae371d56591ceade9b4b6e211a87c0dccf 3ac9b6e573f744504103cc2de22bb3934364275591614e989b9e099b5e280916 49b6ad0c460279b51780d7261f7ed27fcc4131aca227c36bd87558883e5486dc 81cd9df0e35724051d9d0baddb8df16bda5a28739bab170654abceeff4fdc888, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: github primary, pipeline order GitHub Actions -> Cloudflare Builds -> Sengi -> Groundbox -> CircleCI; GH active 18/20, GH core 87%; run=50606339305; manual template dispatch with -f selftest_name=prismarine -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `purple_concrete` (32 styles; the jar's 32-style census leaves 5 materials -
  `purple_concrete`, `purpur`, `quartz`, `red_concrete`, `white_concrete` - and
  `purple_concrete` is the alphabetical first). Tier fit: the same `data` carry + existing
  logic walk. Re-derive at the gate: `EzReg`'s base block (`minecraft:purple_concrete`),
  `VanillaChisel`'s purple_concrete entry (if any), the jar's blockstates for axis styles,
  and whether the package must be recut.
- In-game assertion that would prove it: `ctl` places `chisel:array/purple_concrete`, digs
  it with the chisel and reads back `chisel:braid/purple_concrete` by id (and the family's
  last style wrapping back to `minecraft:purple_concrete`), with the
  `SELFTEST=purpleconcrete` leg flipping that one expectation to `EXIT:1`.

## Slice 56 - the purple_concrete family (0.2.56)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `purple_concrete` (32 styles;
  the jar's 32-style census leaves 5 materials - `purple_concrete`, `purpur`, `quartz`,
  `red_concrete`, `white_concrete` - and `purple_concrete` is the alphabetical first).
  Jar census re-derived at the gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.55 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,705,871 B sha `1cdc898c...` (the 0.2.55 record) -> no recut (already at pin). Merge state at
  the gate check: registry `main` entry head **0.2.54**, PR **#3287** (`Update chisel 0.2.55`)
  OPEN -> 0.2.55 is carried by an open PR, so **0.2.56 is the next unused version**. Author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 purple_concrete blockstates; exactly `pillar`
  and `twist` carry the `axis` property; 32 item definitions, 32 item models, 61 block models
  (32 flat + the weighted `chaotic_bricks`/`cut`/`french` sets), 32 loot tables (plain
  self-drop), 145 texture entries under `textures/block`, 111 `optifine/` CTM entries; 445 jar
  entries name purple_concrete; `mineable/pickaxe` lists all 32 ids and no other carried tag
  lists any. No guessing.
- The jar's 32-style census: 30 materials have the full 32-style set after this slice;
  4 remain uncarried - `purpur`, `quartz`, `red_concrete`, `white_concrete`.
- Resume-check: standing hosted green run 50611976836 is this slice's own; the baseline is
  slice 55's 185 tests (run 50606339305's unit log). No in-flight work and no other live
  session on the port.
- Log: `../_shared/evidence/chisel/slice56-gate.log` (census commands and counts).

### The family (upstream cites)

`GeneratedRegister.java:957-988` registers the thirty-two styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks,
cut, dent, encased_bricks, french, jellybean, large_tile, layer, mosaic, ornate, panel,
pillar, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks, tiles_medium,
tiles_small, triple_bricks, twist, weaver, zag. `EzReg` splits the style id (`individual[1]`
is the material) and adds `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` -
`minecraft:purple_concrete` - to the group before the style; `VanillaChisel.java` has no
purple_concrete entry (grep: 0 hits), and `EzReg` special-cases only glass, ice, nether_brick,
purpur and quartz, so the group is `[minecraft:purple_concrete, array, braid, ..., weaver,
zag]` (33), and `EzReg.java:32-33,62-66` makes `pillar`/`twist` the `PillarBlock`s. Read at
tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-purple-concrete`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`.

### What changed

- `src/runtime.rs`: `PURPLE_CONCRETE_FAMILY` (33: the base `minecraft:purple_concrete` + the
  32 styles in registration order) + `FAMILIES` now 55; 2 new tests (the registration order;
  walk/wrap with a prismarine cross-check and a `minecraft:white_concrete` refusal). The
  module header names the family and the family-count assert says 55. Four earlier concrete
  walk tests used `minecraft:purple_concrete` as their uncarried example; they now use
  `minecraft:red_concrete` (still uncarried).
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `purple_concrete` family on template `minecraft:purple_concrete`
  (the plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 32). Content
  8014 -> 8293 files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item
  definitions, 32 item models, 32 block models, 32 textures); 0 removed, and among the
  8014 pre-slice files only `lang/en_us.json`, the creative tab and `mineable/pickaxe`
  changed (`slice56-pre-hashes.txt` / `slice56-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z30 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 64 (array -> braid, vanilla
  purple_concrete -> array, the `zag` wrap, prismarine still converting),
  `SELFTEST=purpleconcrete`, the control leg refuses `chisel:array/purple_concrete`, creative-tab
  ids, PASS lines, and a vision frame (`ctl screenshot` of `chisel:pillar/purple_concrete` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the fifty-seventh leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.56, fifty-five families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-five families, 8293 content files, the
  0.2.56 receipt.

### Red first (hosted)

Run **50610636354** (`test/github-actions-chisel` @ `7c367da`, push-triggered,
GitHub-hosted): conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `PURPLE_CONCRETE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice56-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50610636354/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full --dry-run` printed `ROUTE_BACKEND=github`,
`ROUTE_KIND=full`, `ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE`: github primary,
pipeline order GitHub Actions -> Cloudflare Builds -> Sengi -> Groundbox -> CircleCI; GH
active 13/20, GH core 91%). `gh-slice.sh dispatch` has no `selftest_name` input, so the
documented manual template dispatch was used: `gh workflow run test-pipeline.yml -f
selftest_name=purpleconcrete -f runner_label=ubuntu-24.04`. Run **50611976836**
(`test/github-actions-chisel` @ `3976890`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 188 passed; 0 failed` / `EXIT:0` (baseline 185 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `ba18be5f...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-e616f44a105f built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=purpleconcrete | `FAIL: the chisel left chisel:braid/purple_concrete, expected chisel:array/purple_concrete` + `EXIT:1` (run 50614631130, the re-dispatch below) |

The first inverted attempt inside run 50611976836 failed **earlier**, in the pre-existing
phase 56 ice-loot leg (`FAIL: the silk-touch pickaxe dropped 0 of the ice style, expected 1
(loot table)`), so it proved nothing about the new phase. The leg was re-dispatched
(run **50614631130**, same branch head, `gh workflow run ... -f selftest_name=purpleconcrete`),
whose log fails exactly at the new assertion:

```
== phase 64: the purple_concrete group and family isolation ==
  chisel:array/purple_concrete -> chisel:braid/purple_concrete (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/purple_concrete, expected chisel:array/purple_concrete
EXIT:1
```

The ice-loot failure is a pre-existing harness flake (the same phase passes in the default
leg of the same run and in the re-dispatch); it is recorded here as a gap for a harness
hardening slice, not "fixed" by this family slice.

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z30: the purple_concrete family's variants place and read back ==
  chisel:pillar/purple_concrete[axis=x] -> chisel:pillar/purple_concrete[axis=x]
  chisel:twist/purple_concrete[axis=z] -> chisel:twist/purple_concrete[axis=z]
  chisel:pillar/purple_concrete (no properties) -> chisel:pillar/purple_concrete[axis=y]
== phase 64: the purple_concrete group and family isolation ==
  chisel:array/purple_concrete -> chisel:braid/purple_concrete (chisel block items 1 -> 1)
  minecraft:purple_concrete -> chisel:array/purple_concrete
  chisel:zag/purple_concrete -> minecraft:purple_concrete
  minecraft:prismarine -> chisel:array/prismarine (the other family still converts)
```

Inverted leg (`e2e-selftest.log` of run 50614631130, the run dispatched with
`selftest_name=purpleconcrete`): the three lines quoted in the ladder table above.

**The 0.2.55 package would fail every phase-64 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/purple_concrete`, so phase 0z30's `setblock` is refused
(the control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 64 cannot convert. The `SELFTEST=purpleconcrete` leg is the proof the assertion is
alive on the new package (it fails there while every other phase stays green).

Vision: twelve frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50611976836/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete,
orange-concrete, pink-concrete, prismarine and purple-concrete pillars), all read open
against their parsed assertions (each pillar places and reads back by id; every frame renders
its carried texture, no missing-texture placeholder): verdict MATCH for all twelve, recorded
in `../_shared/evidence/chisel/slice56-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=12`). The re-dispatch's frames carry the same twelve
sha256 hashes, so they are byte-identical and were deleted without a second claim.

### Package (0.2.56)

`chisel.hmod` - **2,794,894 B**, SHA-256
`ba18be5f91cb0ecdd22b0a73d3a9194dd4764587b46b693418c5bc75e722ebbf`, version-inside 0.2.56 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50611976836` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=12`;
`package-deployed.txt` records the same sha/size; the re-dispatch re-deployed the same sha).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-four earlier families | **tested** - unchanged phases |
| **`purple_concrete` family, 32 variants** | **tested** - phase 0z30 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 64 (array -> braid, vanilla -> array, the `zag` wrap, prismarine cross-check); control refusal; `SELFTEST=purpleconcrete` flips phase 64 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **45 material families** | **not ported** - the slice boundary; the jar's material segments, 55 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.56)

> **0.2.56 - the purple_concrete family.** Slice 56 adds a thirty-two-style family on
> `minecraft:purple_concrete` (the base `EzReg` copies; `VanillaChisel` has no purple_concrete
> pair), with `pillar`/`twist` as `PillarBlock`s, so vanilla purple concrete walks its
> thirty-two styles and wraps back. Content: 8293 files (+279); the jar lists all
> thirty-two in `mineable/pickaxe` and every loot table is a plain self-drop. The earlier
> 8014 files are untouched except lang, creative tab and the pickaxe tag. Version 0.2.56
> (registry main head 0.2.54, 0.2.55 carried by open PR #3287); pin unchanged at `7ec3f5b`.
> Same gaps: 45 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 12 frame(s), sha256 72e5ec7b852be7d7b174dbe7d33a9cec46f6ab33d5e2bab388c619fcfa866f07 9bd2a0751a6ec3a0a693b99cae82e027842c252cd1b9556185d97c62e29443c1 52745e0263ebd96d0a7ae9678082cf54758be593d1a37328f29c1becfcf3e1e5 a40a5f5833db69ea589d584b279d659e3b8d08766a65e92caa0b76088bf4b342 6f7afc5cc737ac227ddaadf92add9e520f45f917beab15f210fa0a1732afef38 6266078ad4e00d94a1948b2e012d04c924c099c09efd7403eb52964b11d97afc 61dbb2270453896d0a659874915492eebad102f62208a7e7d3b0d747e9dfda31 3465a3c88542091a96a372c7323d5cb4680fc27ae91b53570edf00678e96a775 13343640328f840357261b5f719262938e79176b2479b31750cb7740207a05e2 1944d65b7fe7a09c1709c9242572596e1bdb252571ada485343e62e00e70b18f 2c53dc761ef4674817833859733228b5ecdbe67280543e55723e775753cd2cf0 604fb84fcc3424ef106b6ca972995b110f28a32003eed25b676aa11668daa261, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: github primary, pipeline order GitHub Actions -> Cloudflare Builds -> Sengi -> Groundbox -> CircleCI; GH active 13/20, GH core 91%; run=50611976836; manual template dispatch with -f selftest_name=purpleconcrete -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input; the inverted leg re-dispatched as run 50614631130); single backend: no other backend tried

## Next slice

- Family: `purpur` (32 styles; the jar's 32-style census leaves 4 materials - `purpur`,
  `quartz`, `red_concrete`, `white_concrete` - and `purpur` is the alphabetical first).
  Tier fit: the same `data` carry + existing logic walk. Re-derive at the gate, but this one
  differs from the plain concretes: `EzReg` special-cases purpur (`baseBlock =
  Blocks.PURPUR_BLOCK`), `VanillaChisel` registers a pair (`purpur_block`, `purpur_pillar`),
  and `GeneratedRegister.java:991-1022` registers the 32 styles under group `purpur_block` -
  so the group is 34 members, like andesite's, and `pillar`/`twist` are `PillarBlock`s.
- In-game assertion that would prove it: `ctl` places `chisel:array/purpur`, digs it with the
  chisel and reads back `chisel:braid/purpur` by id, walks `minecraft:purpur_pillar` ->
  `minecraft:purpur_block` -> `chisel:array/purpur`, and the family's last style wraps back
  to `minecraft:purpur_block`, with the `SELFTEST=purpur` leg flipping that one expectation
  to `EXIT:1`.

## Slice 57 - the purpur family (0.2.57)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `purpur` (32 styles; the
  jar's 32-style census leaves 4 materials - `purpur`, `quartz`, `red_concrete`,
  `white_concrete` - and `purpur` is the alphabetical first). Jar census re-derived at the
  gate from the exact jar.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.56 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,794,894 B sha `ba18be5f...` (the 0.2.56 record) -> no recut.
- Merge state at the gate check: registry `main` entry head **0.2.55**, PR **#3312**
  (`Update chisel 0.2.56`) OPEN -> 0.2.56 is carried by an open PR, so **0.2.57 is the next
  unused version**. Author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 purpur blockstates; exactly `pillar` and
  `twist` carry the `axis` property; 32 item definitions, 32 item models, 61 block models,
  32 loot tables (plain self-drop), 149 texture entries under `textures/block`, 115
  `optifine/` CTM entries; 453 jar entries name purpur; `mineable/pickaxe` lists all 32 ids
  and no other carried tag lists any.
- The jar's 32-style census: 31 materials have the full 32-style set after this slice;
  3 remain uncarried - `quartz`, `red_concrete`, `white_concrete`.
- Resume-check: the standing hosted run is this slice's own; no in-flight work and no
  other live session on the port.
- Log: `../_shared/evidence/chisel/slice57-gate.log` (census commands and counts).

### The family (upstream cites)

`GeneratedRegister.java:991-1022` registers the thirty-two styles in file order under group
`purpur_block`: array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular,
cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer,
mosaic, ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks,
solid_bricks, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `EzReg.java:24,35-36`
special-cases purpur and `:55-57` sets `baseBlock = Blocks.PURPUR_BLOCK` (the template), and
pre-adds `minecraft:purpur` to a group keyed `purpur` - nothing else feeds that group and
`minecraft:purpur` is no item, so `ChiselGroup.getItems`'s AIR filter drops it.
`VanillaChisel.java:34` registers the pair `purpur_block`, `purpur_pillar` into group
`purpur_block` before the styles, so the group is **34 members**:
`[minecraft:purpur_block, minecraft:purpur_pillar, array, braid, ..., weaver, zag]`, and
`EzReg.java:62-67` makes `pillar`/`twist` the `PillarBlock`s. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-purpur`, deleted after the findings were recorded). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`, `ChiselGroupLookup.java`.

### What changed

- `src/runtime.rs`: `PURPUR_FAMILY` (34: the vanilla pair + the 32 styles in registration
  order) + `FAMILIES` now 56; 2 new tests (the registration order; walk/wrap with a
  prismarine cross-check and a `minecraft:quartz_block` refusal). The module header names the
  family and the family-count assert says 56.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `purpur` family on template `minecraft:purpur_block`
  (`EzReg`'s special case), default pickaxe (the jar lists all 32). Content 8293 -> 8572
  files (+279: the same 32-style set as a concrete, with the weighted `chaotic_bricks`/
  `cut`/`french` model sets and the pillar/twist `_horizontal` model + `_top` texture);
  0 removed, and among the 8293 pre-slice files only `lang/en_us.json`, the creative tab and
  `mineable/pickaxe` changed (`slice57-pre-hashes.txt` / `slice57-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z31 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 65 (array -> braid, purpur_block ->
  purpur_pillar -> array, the `zag` wrap to purpur_block, prismarine still converting),
  `SELFTEST=purpur`, the control leg refuses `chisel:array/purpur`, PASS lines, and a
  vision frame (`ctl screenshot` of `chisel:pillar/purpur` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the fifty-eighth leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.57, fifty-six families in the descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-six families, 8572 content files, the
  0.2.57 receipt.

### Red first (hosted)

Run **50619432084** (`test/github-actions-chisel` @ `def7723`, push-triggered,
GitHub-hosted): conclusion **failure**. `fmt.log` `EXIT:0`; `unit.log` reads

```
error[E0425]: cannot find value `PURPUR_FAMILY` in this scope
    --> src/runtime.rs:4609:13
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/github-actions-probes/chisel/run-50619432084/unit.log`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full --dry-run` (the same rule read at record time) printed
`ROUTE_BACKEND=github`, `ROUTE_KIND=full`, `ROUTE_RUNNER_LABEL=ubuntu-24.04`
(`ROUTE_RATIONALE`: github primary, pipeline order GitHub Actions -> Cloudflare Builds ->
Sengi -> Groundbox -> CircleCI; GH active 15/20, GH core 85%). `gh-slice.sh dispatch` has no
`selftest_name` input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml -f selftest_name=purpur -f runner_label=ubuntu-24.04`.
Run **50620507249** (`test/github-actions-chisel` @ `4084cdf`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 191 passed; 0 failed` / `EXIT:0` (baseline 188 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `04104683...`) |
| check | `CHECK_EXIT=0` |
| fits | `FITS_EXIT=0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=purpur | `FAIL: the chisel left chisel:braid/purpur, expected chisel:array/purpur` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z31: the purpur family's variants place and read back ==
  chisel:pillar/purpur[axis=x] -> chisel:pillar/purpur[axis=x]
  chisel:twist/purpur[axis=z] -> chisel:twist/purpur[axis=z]
  chisel:pillar/purpur (no properties) -> chisel:pillar/purpur[axis=y]
== phase 65: the purpur group and family isolation ==
  chisel:array/purpur -> chisel:braid/purpur (chisel block items 1 -> 1)
  minecraft:purpur_block -> minecraft:purpur_pillar
  minecraft:purpur_pillar -> chisel:array/purpur
  chisel:zag/purpur -> minecraft:purpur_block
  minecraft:prismarine -> chisel:array/prismarine (the other family still converts)
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=purpur`):

```
== phase 65: the purpur group and family isolation ==
  chisel:array/purpur -> chisel:braid/purpur (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/purpur, expected chisel:array/purpur
EXIT:1
```

**The 0.2.56 package would fail every phase-65 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/purpur`, so phase 0z31's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 65 cannot convert. The `SELFTEST=purpur` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green).

Vision: thirteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50620507249/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete,
orange-concrete, pink-concrete, prismarine, purple-concrete and purpur pillars), all read
open against their parsed assertions (each pillar places and reads back by id; every frame
renders its carried texture, no missing-texture placeholder): verdict MATCH for all
thirteen, recorded in `../_shared/evidence/chisel/slice57-visual-verdict.txt`, the PNGs
deleted locally afterwards (`SHOT_GATE=PASS frames=13`).

### Package (0.2.57)

`chisel.hmod` - **2,879,890 B**, SHA-256
`04104683e97bf435fb669ca94b58ba59f726d4b4c5e7f44a9fd2052f853c88f9`, version-inside 0.2.57 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50620507249` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=13`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-five earlier families | **tested** - unchanged phases |
| **`purpur` family, 32 variants** | **tested** - phase 0z31 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 65 (array -> braid, purpur_block -> purpur_pillar -> array, the `zag` wrap, prismarine cross-check); control refusal; `SELFTEST=purpur` flips phase 65 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **44 material families** | **not ported** - the slice boundary; the jar's material segments, 56 carried |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.57)

> **0.2.57 - the purpur family.** Slice 57 adds a thirty-two-style family on
> `minecraft:purpur_block` (`EzReg`'s special case), with `pillar`/`twist` as
> `PillarBlock`s, and the group is the vanilla pair `purpur_block`, `purpur_pillar`
> followed by the thirty-two styles, so vanilla purpur walks its pair and styles and wraps
> back. Content: 8572 files (+279); the jar lists all thirty-two in `mineable/pickaxe` and
> every loot table is a plain self-drop. The earlier 8293 files are untouched except lang,
> creative tab and the pickaxe tag. Version 0.2.57 (registry main head 0.2.55, 0.2.56
> carried by open PR #3312); pin unchanged at `7ec3f5b`. Same gaps: 44 material families,
> the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 13 frame(s), sha256 42aa28aa762c767c3eaffd9c236f3219bf7175404ef58919e9adfc06d932cb1c 1b057f7deff5766efa2753f2999ed1fa3621121246ace4ce57318526de621fba 8c72f62591fc635c9eb6c03adb26baf64252876df6b4593ab8378f8b3250fc73 7592b23016bd760e1757be7efd986206d57ef01fa78eced3d1f116f1f7fc09b2 5e989d004ad88c9eee64abc212b1f700917dbb24c182b40c3c2ef2980d0c7c44 5b08e2f4ed0722267698ff81cc1878153ae90390ba2b020ced5a972ea2d9b0ff 2d128cfd050f00386ca53d281eaf6640da2f5e503b126ced102ff8a4308df1d0 06c95edde1bf062a44232258b6494528afe21af072722159ddf1fec5d219c73d 76a5e200e339d80c6854f68d98f924de515752b209f0ddeb079c030d45b21cbe da5dc2ce6fc079f91cc190e633396d551467cd4f25e6283749fbe18939b2bf07 36b899fe9bc7c29b62501068de33435cdb5818d2e90c122199f28fa05a89fc7c 8dff51015062e1872484efc8a088d857f49c940de0d3cea2c972d3f618e14d3b fe3c54a7389b4d1377b8884b37e831e3bb9fbd68c8e815d5318b7dc9315f4317, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: github primary, pipeline order GitHub Actions -> Cloudflare Builds -> Sengi -> Groundbox -> CircleCI; GH active 15/20, GH core 85%; run=50620507249; manual template dispatch with -f selftest_name=purpur -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `quartz` (32 styles; the jar's 32-style census leaves 3 materials - `quartz`,
  `red_concrete`, `white_concrete` - and `quartz` is the alphabetical first).
  Tier fit: the same `data` carry + existing logic walk. It differs like purpur does:
  `EzReg` special-cases quartz (`baseBlock = Blocks.QUARTZ_BLOCK`) and `VanillaChisel`
  registers five quartz forms (`quartz_block`, `chiseled_quartz_block`, `quartz_bricks`,
  `quartz_pillar`, `smooth_quartz`), so the group is 5 + 32 = 37 members before `EzReg`'s
  duplicate base is dropped; `pillar`/`twist` stay `PillarBlock`s. Re-derive all of it at
  the gate.
- In-game assertion that would prove it: `ctl` places `chisel:array/quartz`, digs it with
  the chisel and reads back `chisel:braid/quartz` by id, walks
  `minecraft:quartz_block` -> `minecraft:chiseled_quartz_block` -> `minecraft:quartz_bricks`
  -> `minecraft:quartz_pillar` -> `minecraft:smooth_quartz` -> `chisel:array/quartz`, and
  the family's last style wraps back to `minecraft:quartz_block`, with the
  `SELFTEST=quartz` leg flipping the array->braid expectation to `EXIT:1`.

## Slice 58 - the quartz family (0.2.58)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `quartz` (32
  styles; the jar's 32-style census leaves 3 materials - `quartz`,
  `red_concrete`, `white_concrete` - and `quartz` is the alphabetical first).
  Re-derived at the gate from the exact jar (`assets/chisel/blockstates/`: 65
  material segments, 31 materials at the full 32-style set carried before this
  slice): the smallest remaining count is 32, shared by `quartz`,
  `red_concrete` and `white_concrete` - alphabetical first is `quartz`, so the
  tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.57 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,879,890 B sha `04104683...53c88f9` (= the 0.2.57 record carried by open PR #3312's
  branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.57`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged** (`gh pr view 3312 -R
  horizon-rust/horizon-mods --json state,mergedAt` -> `OPEN`, `mergedAt: null`); no other
  open chisel PR; the PR branch's newest record is 0.2.57, so **0.2.58 is unused**;
  author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 quartz blockstates; exactly `pillar` and
  `twist` carry the `axis` property; 32 item definitions, 32 item models, 61 block models,
  32 loot tables (plain self-drop), 34 texture entries under `textures/block`, **0**
  `optifine/` CTM entries; 449 jar entries name quartz; `mineable/pickaxe` lists all 32 ids
  and no other carried tag lists any.
- Resume-check: standing hosted run 50620507249 on the 0.2.57 bytes; no in-flight work and
  no other live session on the port (no chisel process, no lock, no socket). Baseline 191
  tests (the 0.2.57 hosted unit log).

### The family (upstream cites)

`GeneratedRegister.java:1023-1054` registers the thirty-two styles in file order under
group `quartz_block`: array, braid, chaotic_bricks, chaotic_medium, chaotic_small,
circular, cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean,
large_tile, layer, mosaic, ornate, panel, pillar, prism, raw, road, slant, small_bricks,
soft_bricks, solid_bricks, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag.
`EzReg.java:41-42,55-57` special-cases quartz (`baseBlock = Blocks.QUARTZ_BLOCK`, the
template) and pre-adds `minecraft:quartz` to a group keyed `quartz` - no block item
resolves to that id, so that group is unreachable.
`VanillaChisel.java:28` registers the five forms `quartz_block`, `chiseled_quartz_block`,
`quartz_bricks`, `quartz_pillar`, `smooth_quartz` into group `quartz_block` before the
styles, so the group is **37 members**:
`[minecraft:quartz_block, minecraft:chiseled_quartz_block, minecraft:quartz_bricks,
minecraft:quartz_pillar, minecraft:smooth_quartz, array, braid, ..., weaver, zag]`, and
`EzReg.java:62-67` makes `pillar`/`twist` the `PillarBlock`s. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-quartz`, deleted after the findings were recorded). Files read:
`GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`, `ChiselGroupLookup.java`,
`BlockRegister.java`.

### What changed

- `src/runtime.rs`: `QUARTZ_FAMILY` (37: the five vanilla forms + the 32 styles in
  registration order) + `FAMILIES` now 57; 2 new tests (the registration order;
  walk/wrap with a purpur cross-check and a `minecraft:red_concrete` refusal). The module
  header names the family and the family-count assert says 57. The purpur walk test's
  uncarried-material probe moved from `minecraft:quartz_block` (now carried) to
  `minecraft:red_concrete`.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `quartz` family on template `minecraft:quartz_block`
  (`EzReg`'s special case), default pickaxe (the jar lists all 32). Content 8572 -> 8851
  files (+279: 32 blockstates, 32 declarations, 32 loot tables, 32 item definitions,
  90 models - 32 item + 58 block, the weighted and `_horizontal` sets included - and 61
  block textures); 0 removed, and among the 8572 pre-slice files only `lang/en_us.json`,
  the creative tab and `mineable/pickaxe` changed (`slice58-pre-hashes.txt` /
  `slice58-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z32 (all 32 styles place/read back, the pillar's and twist's
  axis bindings and the pillar's default `axis=y`), phase 66 (array -> braid,
  quartz_block -> chiseled_quartz_block -> quartz_bricks -> quartz_pillar ->
  smooth_quartz -> array, the `zag` wrap to quartz_block, purpur still converting),
  `SELFTEST=quartz`, the control leg refuses `chisel:array/quartz`, the quartz loot in
  the counterfactual branch, PASS lines, and a vision frame (`ctl screenshot` of
  `chisel:pillar/quartz` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the quartz
  selftest leg (57 selftest legs).
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.58, fifty-seven families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-seven families, 8851 content files,
  the 0.2.58 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50626422629** (`test/github-actions-chisel` @ `a8beb25`, push-triggered),
conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `QUARTZ_FAMILY` in this scope
    --> src/runtime.rs:4729:13
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice58-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50626422629/`. (A first push,
run 50625897934, failed at `fmt` on an unclosed delimiter left by the test edit itself - a
malformed edit, not the TDD red - and was discarded and re-pushed.)

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full --dry-run` printed `ROUTE_BACKEND=github`,
`ROUTE_KIND=full`, `ROUTE_RUNNER_LABEL=ubuntu-24.04` (`ROUTE_RATIONALE=GH queued: active
22 >= limit 20; Cloudflare ineligible (platform boundary: cannot run cargo
ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox unavailable
(quota-exhausted); CircleCI token invalid/suspended`; GH core 89%). `gh-slice.sh
dispatch` carries no `selftest_name`, so the documented manual template dispatch was
used: `gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f
selftest_name=quartz -f runner_label=ubuntu-24.04`. Run **50627752280**
(`test/github-actions-chisel` @ `a66de04`), conclusion **success**; the prepare push's
twin run 50627673553 was cancelled by the workflow concurrency group.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 194 passed; 0 failed` / `EXIT:0` (baseline 191 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `41a43eeb...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-d47809d49a4a built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=quartz | `FAIL: the chisel left chisel:braid/quartz, expected chisel:array/quartz` + `EXIT:1` |

### Hosted proof

The control leg inside the default log: `== control: a game built without the package ==`.
Exact lines from the default leg (`e2e-human.log`, copied to
`../_shared/evidence/chisel-e2e/e2e-hosted-50627752280.log`):

```
== phase 0z32: the quartz family's variants place and read back ==
  chisel:pillar/quartz[axis=x] -> chisel:pillar/quartz[axis=x]
  chisel:twist/quartz[axis=z] -> chisel:twist/quartz[axis=z]
  chisel:pillar/quartz (no properties) -> chisel:pillar/quartz[axis=y]
== phase 66: the quartz group and family isolation ==
  chisel:array/quartz -> chisel:braid/quartz (chisel block items 0 -> 0)
  minecraft:quartz_block -> minecraft:chiseled_quartz_block
  minecraft:chiseled_quartz_block -> minecraft:quartz_bricks
  minecraft:quartz_bricks -> minecraft:quartz_pillar
  minecraft:quartz_pillar -> minecraft:smooth_quartz
  minecraft:smooth_quartz -> chisel:array/quartz
  chisel:zag/quartz -> minecraft:quartz_block
  minecraft:purpur_block -> minecraft:purpur_pillar (the other family still converts)
  frame: .../e2e-shots/quartz-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=quartz`,
copied to `../_shared/evidence/chisel-e2e/e2e-hosted-selftest-50627752280.log`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/quartz in place)
FAIL: the chisel left chisel:braid/quartz, expected chisel:array/quartz
EXIT:1
```

**The 0.2.57 package would fail every phase-66 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/quartz`, so phase 0z32's `setblock` is refused (the
control leg prints the message such a run gets - `{"error":"unknown block name"}`) and
phase 66 cannot convert. The `SELFTEST=quartz` leg is the proof the assertion is alive on
the new package (it fails there while every other phase stays green).

Vision: fourteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50627752280/` (granite, gray-concrete, green-concrete,
ice, light-blue-concrete, light-gray-concrete, lime-concrete, magenta-concrete,
orange-concrete, pink-concrete, prismarine, purple-concrete, purpur and quartz pillars),
all read open against their parsed assertions (each pillar places and reads back by id;
every frame renders its carried texture, no missing-texture placeholder): verdict MATCH
for all fourteen, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice58-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=14`).

### Package (0.2.58)

`chisel.hmod` - **2,962,603 B**, SHA-256
`41a43eeb33b6872963ef5915a2160f00f2822cfa1627f3da6af49ba75abb49e7`, version-inside 0.2.58 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50627752280` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=14`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-seven earlier families | **tested** - unchanged phases |
| **`quartz` family, 32 variants** | **tested** - phase 0z32 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 66 (array -> braid, the five vanilla forms -> array, the `zag` wrap, purpur cross-check); counterfactual (array loot); control refusal; `SELFTEST=quartz` flips phase 66 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **43 material families** | **not ported** - the slice boundary; 2 materials remain uncarried at 32 styles (`red_concrete`, `white_concrete`) |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.58)

> **0.2.58 - the quartz family.** Slice 58 adds a thirty-two-style family on
> `minecraft:quartz_block` (`EzReg`'s special case), with `pillar`/`twist` as
> `PillarBlock`s, and the group is the five vanilla forms `quartz_block`,
> `chiseled_quartz_block`, `quartz_bricks`, `quartz_pillar`, `smooth_quartz` followed by
> the thirty-two styles, so vanilla quartz walks its five forms and styles and wraps
> back. Content: 8851 files (+279); the jar lists all thirty-two in `mineable/pickaxe`
> and every loot table is a plain self-drop. The earlier 8572 files are untouched except
> lang, creative tab and the pickaxe tag. Version 0.2.58 (registry main head 0.2.55,
> 0.2.57 carried by open PR #3312); pin unchanged at `7ec3f5b`. Same gaps: 43 material
> families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 14 frame(s), sha256 2019b471c8d20cd9028ad5320cdc9d3264998eaad9c63ff2b5bcc49e00fcbc55 f6df82b521faf2f9aa13321a1724edd188e407b2ded1c4465df2bbc69d40fc91 f073023da2d8998d912614fd323aa272e5c4b65405cdce55b110b0c0bce21891 dbc4852add84db0c5f5368d710b6c53b5c15265baf20b87c02c81d22860c5cfa cae7d08797acf6a2dc15f0616bf5a0f60a72995ce6ecf336ff39247c6719537d 6313ecd5d42f75c19192cdf68495939e60d1539a8089125c0eb92016bfff136f 3ffb9f9417f9f0c54e67902f8aa7e25954bd20de4ec629ddfb89d3ce8ca47f52 12527825f0adb034a5d200513d5fcb3dc0c5910d338f6f0b077f986714c7ddb7 bd953564e4a6597c2d05a668e4c80a167c7e83b442b3da297ebb87f6a905c6f6 176f5e1dadf873896973d4429c148b7e123adc40864967b8dbc19549d8b54763 a47aa7bb576f63a5ab5ae335ba886377a208647bcec15b647bca55688e494cff 5229b041a2ab260580e0a6a29443d40b5c4d19184a0d463d2533346cbb5d0a9e f4b3fc2fd3dda3a500e48d2145c125cd40dff3067717349d5e1351b52d3d770f 9555eb7c23d09e833459639ffd43b43737c5d541c4f0b35aeefa632599740204, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_BACKEND=github ROUTE_KIND=full ROUTE_RUNNER_LABEL=ubuntu-24.04, route rationale: GH queued - active 22 >= limit 20; Cloudflare ineligible (platform boundary); Sengi unavailable (credits-exhausted); Groundbox unavailable (quota-exhausted); CircleCI token invalid/suspended; GH core 89%; run=50627752280; manual template dispatch with -f selftest_name=quartz -f runner_label=ubuntu-24.04 after gh-slice's dispatch interface carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `red_concrete` (32 styles; after this slice 2 materials remain uncarried at the
  full 32-style set - `red_concrete`, `white_concrete` - and `red_concrete` is the
  alphabetical first). Tier fit: the same `data` carry + existing logic walk.
- In-game assertion that would prove it: `ctl` places `chisel:array/red_concrete`, digs
  it with the chisel and reads back `chisel:braid/red_concrete` by id, walks
  `minecraft:red_concrete` -> `chisel:array/red_concrete`, the last style (`zag`) wraps
  back to `minecraft:red_concrete`, with the `SELFTEST=redconcrete` leg flipping the
  array->braid expectation to `EXIT:1`.


## Slice 59 - the red_concrete family (0.2.59)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` above, quoted verbatim: `red_concrete` (32
  styles; after this slice 2 materials remain uncarried at the full 32-style set -
  `red_concrete`, `white_concrete` - and `red_concrete` is the alphabetical first).
  Re-derived at the gate from the exact jar (`assets/chisel/blockstates/`): 32
  `red_concrete` blockstates, so the smallest remaining count (32) is shared by
  `red_concrete` and `white_concrete`, and `red_concrete` is alphabetical first - the
  tail's proposal is confirmed.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 in verdict (`DO NOT DISPATCH - already ported ... continue it,
  do not scaffold anew`; the expected continuation verdict).
- Manifest at gate: 0.2.58 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  2,962,603 B sha `41a43eeb...abb49e7` (= the 0.2.58 record carried by open PR #3312's
  branch) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel
  0.2.58`, branch `submit/chisel-0.2.56`) is **OPEN, not merged** (`gh pr view 3312
  --repo horizon-rust/horizon-mods --json state,mergedAt` -> `OPEN`, `mergedAt: null`);
  no other open chisel PR; the PR branch's newest record is 0.2.58, so **0.2.59 is
  unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 red_concrete blockstates; exactly
  `pillar` and `twist` carry the `axis` property; 32 item definitions, 32 item models,
  61 block models, 32 loot tables (plain self-drop), 145 texture entries under
  `textures/block`, 111 `optifine/` CTM entries; 445 jar entries name red_concrete;
  `mineable/pickaxe` lists all 32 ids and no other carried tag lists any.
- Resume-check: standing hosted run 50627752280 on the 0.2.58 bytes; no in-flight work
  and no other live session on the port (no chisel process, no lock, no socket).
  Baseline 194 tests (the 0.2.58 hosted unit log).

### The family (upstream cites)

`GeneratedRegister.java:1055-1086` registers the thirty-two styles in file order:
array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked,
cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile, layer,
mosaic, ornate, panel, pillar, prism, raw, road, slant, small_bricks, soft_bricks,
solid_bricks, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag.
`EzReg.java:55-57` derives the base block from the material name
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` =
`minecraft:red_concrete`), adds it to the group before the style (`:79`), and has
**no special case for concrete** (unlike glass, nether_brick, purpur, quartz and
redstone); `:62-67` makes `pillar`/`twist` the `PillarBlock`s. `VanillaChisel` has no
concrete entry (0 hits), so the group is `[minecraft:red_concrete, array, ..., zag]`
(33). The jar's own blockstates confirm: 32 files, and exactly `pillar` and `twist`
carry `axis=x/y/z`. All thirty-two are listed in `mineable/pickaxe` and in none of the
other carried tags. Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-redconcrete`, deleted after the findings were recorded). Files
read: `GeneratedRegister.java`, `EzReg.java`, `VanillaChisel.java`, `BlockRegister.java`.

### What changed

- `src/runtime.rs`: `RED_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 58; 2 new tests (the registration order;
  walk/wrap with a quartz cross-check and a `minecraft:white_concrete` refusal). The
  module header names the family and the family-count assert says 58. The ten
  "uncarried material" probes that used `minecraft:red_concrete` moved to
  `minecraft:white_concrete`.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `red_concrete` family on template
  `minecraft:red_concrete` (the plain vanilla base `EzReg` copies), default pickaxe
  (the jar lists all 32). Content 8851 -> 9130 files (+279: 32 blockstates, 32
  declarations, 32 loot tables, 32 item definitions, 32 item models, 58 block
  models and 61 block textures); 0 removed, and among the 8851 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice59-pre-hashes.txt` / `slice59-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z33 (all 32 styles place/read back, the pillar's and twist's
  axis bindings and the pillar's default `axis=y`), phase 67 (array -> braid,
  red_concrete -> array, the `zag` wrap to red_concrete, quartz still converting),
  `SELFTEST=redconcrete`, the control leg refuses `chisel:array/red_concrete`, the
  red-concrete loot in the counterfactual branch, PASS lines, and a vision frame
  (`ctl screenshot` of `chisel:pillar/red_concrete` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the red_concrete selftest leg (58 selftest legs).
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.59, fifty-eight families in the
  descriptions.
- `README.md`, `CONTENT.md` and `RECEIPT.md`: fifty-eight families, 9130 content
  files, the 0.2.59 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50632142222** (`test/github-actions-chisel` @ `ec175a5`,
push-triggered), conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `RED_CONCRETE_FAMILY` in this scope
    --> src/runtime.rs:4867:13
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`),
so the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice59-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50632142222/`.

### The ladder (hosted, this slice)

`gh-slice.sh dispatch` was refused by the admission gate on a full GitHub queue
(`ROUTE_ADMISSION backend=github allowed=no reason=queue-backlog (running 17/20
queued 21 >= 20)`), so the documented manual template dispatch was used (as in slice
58): `gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f
selftest_name=redconcrete -f runner_label=ubuntu-24.04`; the prepare push's twin run
was cancelled by the workflow concurrency group. Final run **50638202549**
(`test/github-actions-chisel` @ `e45705f`), conclusion **success**. A first green run
on the same sources (50633129297) had a PASS-digest line that omitted the red-concrete
styles from its placement list (the phase 0z33 assertions themselves ran); the
one-line summary was corrected and the final run above re-proved it (the package bytes
are unchanged: `tools/` is not packed).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 197 passed; 0 failed` / `EXIT:0` (baseline 194 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `498fe104...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-268b19920f4a built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=redconcrete | `FAIL: the chisel left chisel:braid/red_concrete, expected chisel:array/red_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z33: the red_concrete family's variants place and read back ==
  chisel:pillar/red_concrete[axis=x] -> chisel:pillar/red_concrete[axis=x]
  chisel:twist/red_concrete[axis=z] -> chisel:twist/red_concrete[axis=z]
  chisel:pillar/red_concrete (no properties) -> chisel:pillar/red_concrete[axis=y]
== phase 67: the red_concrete group and family isolation ==
  chisel:array/red_concrete -> chisel:braid/red_concrete (chisel block items 2 -> 2)
  minecraft:red_concrete -> chisel:array/red_concrete
  chisel:zag/red_concrete -> minecraft:red_concrete
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  frame: .../e2e-shots/red-concrete-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with
`selftest_name=redconcrete`):

```
  chisel:array/red_concrete -> chisel:braid/red_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/red_concrete, expected chisel:array/red_concrete
EXIT:1
```

**The 0.2.58 package would fail every phase-67 assertion, by construction** (not
re-run against it): it carries no `chisel:*_/red_concrete`, so phase 0z33's `setblock`
is refused (the control leg prints the message such a run gets -
`{"error":"unknown block name"}`) and phase 67 cannot convert. The `SELFTEST=redconcrete`
leg is the proof the assertion is alive on the new package (it fails there while every
other phase stays green).

Vision: fifteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50638202549/` (the standing per-family pillar frames
plus the new red-concrete one), all byte-identical to the set read open in the first
green run 50633129297 (manifest diff: only the header line differs) and the
red-concrete frame read open again in this run - a full red block with its carried
texture, no missing-texture placeholder - against phase 0z33's parsed read-back.
Verdict MATCH for all fifteen, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice59-visual-verdict-final.txt` (and the first run's set
in `slice59-visual-verdict.txt`), the PNGs deleted locally afterwards
(`SHOT_GATE=PASS frames=15`).

### Package (0.2.59)

`chisel.hmod` - **3,049,895 B**, SHA-256
`498fe1045228e87d7a992ca1feaafad7fd480d9bb826d394f74307d61792a4be`, version-inside
0.2.59 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50638202549` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=15`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-eight earlier families | **tested** - unchanged phases |
| **`red_concrete` family, 32 variants** | **tested** - phase 0z33 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 67 (array -> braid, vanilla -> array, the `zag` wrap, quartz cross-check); counterfactual (array loot); control refusal; `SELFTEST=redconcrete` flips phase 67 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **42 material families** | **not ported** - the slice boundary; 1 material remains uncarried at 32 styles (`white_concrete`) |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 |

### Changelog (0.2.59)

> **0.2.59 - the red_concrete family.** Slice 59 adds the thirty-second-style
> `red_concrete` family on the plain `minecraft:red_concrete` base `EzReg` copies
> (no special case for concrete, no `VanillaChisel` entry), so the group is the
> vanilla block followed by the thirty-two styles and the chisel walks
> red_concrete -> array -> ... -> zag -> red_concrete without leaving it.
> `pillar`/`twist` keep their `axis` and default to `axis=y`. Content: 9130 files
> (+279); the jar lists all thirty-two in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 8851 files are untouched except lang, creative tab and
> the pickaxe tag. Version 0.2.59 (registry main head 0.2.55, 0.2.58 carried by open PR
> #3312); pin unchanged at `7ec3f5b`. Same gaps: 42 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 15 frame(s), sha256 5922269591f173f0574858dbebc2e9814ed3a35c26e71e2b48d0b2bb72b5d89b 69eeec43393aeae6e70449c193c319f396dae9a070d913c6c2ed8b372c8cd237 8ea9352367b88fab7dd2af6ffa2d494193ae54c9cc452af0bbed2b2d348f0686 23f94a81a3a5c62a381797fd98c7c98634ccba6cd4263f49a0e0248052651861 bbae6d9c84bdcd5fdb3ab5dcadc78d6ce4e5aa271982ecbd3c84e6f71de57b82 4874ab54499625b911f0ffeeeebaa0d7b7962217ceacd173fc82748f03434d8d d4b8ae12abcecc052c56b5f186457a23cab0cd16157ceffb96eda65c059d14d1 1514be65464d8dcaa025c9dd5922bb178c1ccf17612902c904fca8d2cbf85c29 11907856bcc04c926faa4edbc4aab7419c9e9608788aaa68b3f745fd8b006daf 5675a22e84c30c691ea2f8a07ca190f8e9e5e810f116b211cbc27808733d96a2 aee170556facd3dfb26e53e5512cf650149080bbefd2504bddd90265b6616753 324c21d710e307eeab9b2bf690ea086e61439edb66a5bc3fe9ddaeeeb76dd31a 4a5773df88da835c3804eacb727fc58bf72e87221bba7e9aa5ed37f0673e71e3 63661279d8917708699f4fec69a24d5c4c4b825323b943948a69eac7963e560e 52019a06b865b03e1649818cbdb919ed4adbcf66a1fc4259781c790f37269da8, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50638202549; manual template dispatch after gh-slice's admission gate refused on queue backlog; the prepare push twin was cancelled by the workflow concurrency group); single backend: no other backend tried

## Next slice

- Family: `white_concrete` (32 styles; the last material uncarried at the full 32-style
  set - the 32-style census after this slice is exactly `white_concrete`). Tier fit: the
  same `data` carry + existing logic walk. Same shape as the concretes: `EzReg` copies
  `minecraft:white_concrete`, `VanillaChisel` has no concrete entry, `pillar`/`twist`
  are `PillarBlock`s, and every style is in `mineable/pickaxe` - re-derive all of it at
  the gate.
- In-game assertion that would prove it: `ctl` places `chisel:array/white_concrete`,
  digs it with the chisel and reads back `chisel:braid/white_concrete` by id, walks
  `minecraft:white_concrete` -> `chisel:array/white_concrete`, the last style (`zag`)
  wraps back to `minecraft:white_concrete`, with the `SELFTEST=whiteconcrete` leg
  flipping the array->braid expectation to `EXIT:1`.

## Slice 60 - the white_concrete family (0.2.60)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 59, quoted verbatim: `white_concrete` (32
  styles; "the last material uncarried at the full 32-style set"). Re-derived at the gate
  from the exact jar (`assets/chisel/blockstates/`): 32 `white_concrete` blockstates. The
  "last at 32 styles" claim was **wrong** and is corrected below: `yellow_concrete` also has
  32 styles and is not carried.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (the expected continuation verdict: already ported, continue).
- Manifest at gate: 0.2.59 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,049,895 B sha `498fe104...a4be` (= the 0.2.59 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.59`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the PR
  branch's newest record is 0.2.59, so **0.2.60 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 blockstates (only `pillar`/`twist` carry
  `axis`), 32 item definitions, 32 item models, 61 block models, 32 loot tables
  (`data/chisel/loot_table/blocks/<style>/white_concrete.json`, plain self-drop), 145
  texture entries under `textures/block`, 111 `optifine/` CTM entries, 445 jar entries
  naming white_concrete; `mineable/pickaxe` lists all 32 ids and no other carried tag
  lists any.
- Resume-check: standing hosted green run 50638202549 on the 0.2.59 bytes; no in-flight
  work and no other live session on the port (no chisel process, no lock, no socket).
  Baseline 197 tests (the 0.2.59 hosted unit log).
- Log: `../_shared/evidence/chisel/slice60-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:1235-1266` registers the thirty-two styles in file order
(array, braid, chaotic_bricks, ... twist, weaver, zag). `EzReg.java:55-57` derives the base
block from the material name (`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))`
= `minecraft:white_concrete`), adds it to the group before the style (`:79`), and has **no
special case for concrete** (unlike glass, nether_brick, purpur, quartz, redstone);
`:62-67` makes `pillar`/`twist` the `PillarBlock`s. `VanillaChisel` has no concrete entry
(0 hits), so the group is `[minecraft:white_concrete, array, ..., zag]` (33). Read at tag
`1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-whiteconcrete`, deleted after the findings were recorded).

### What changed

- `src/runtime.rs`: `WHITE_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 59; 2 new tests (the registration order; walk/wrap
  with a quartz cross-check and a `minecraft:sandstone` refusal). The fifteen "uncarried
  material" probes that used `minecraft:white_concrete` moved to
  `minecraft:sandstone` (white_concrete is carried now). The module header names the
  family and the family-count assert says 59.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `white_concrete` family on template
  `minecraft:white_concrete` (the plain vanilla base `EzReg` copies), default pickaxe
  (the jar lists all 32). Content 9130 -> 9409 files (+279: 32 blockstates, 32
  declarations, 32 loot tables, 32 item definitions, 32 item models, 58 block models and
  61 block textures); 0 removed, and among the 9130 pre-slice files only
  `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice60-pre-hashes.txt` / `slice60-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z34 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 68 (array -> braid,
  white_concrete -> array, the `zag` wrap to white_concrete, quartz still converting),
  `SELFTEST=whiteconcrete`, the control leg refuses `chisel:array/white_concrete`, the
  white-concrete loot in the counterfactual branch, PASS lines, the creative-tab assertion
  list, and a vision frame (`ctl screenshot` of `chisel:pillar/white_concrete` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the white_concrete selftest leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.60, fifty-nine families in the manifest
  text and descriptions.
- `README.md`, `CONTENT.md`: fifty-nine families, 9409 content files.
- `RECEIPT.md`: the 0.2.60 receipt.

### Census correction (a measured fact, not a slice feature)

The exact jar has **1,293 blockstate files, 116 styles and 65 materials** (counted from
`assets/chisel/blockstates/`; `GeneratedRegister` makes 1,293 `Reg` calls over the same 65
material keys). `FINDINGS.md` §2's older "1,409 blockstates, 117 styles, 100 materials" is
the figure the port descriptions inherited, so every "42 families left" line was wrong:
at slice 59 **7** remained, and after this slice **6** do - `yellow_concrete` (32),
`coal_block` (33) and `stone`, `sandstone`, `red_sandstone`, `deepslate` (35 each). The
manifest description and `CONTENT.md` now say "fifty-nine of the 65 material families ...
the other 6". The delivered 0.2.60 package carries that text; run 50645914315 was a first
green on the previous "41" wording and is superseded by the final run below (description
text only - the code, content and harness are identical).

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness
change): run **50644136537** (`test/github-actions-chisel` @ `e7deba2`, push-triggered),
conclusion **failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `WHITE_CONCRETE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`),
so the red is the new tests and nothing else. Log:
`../_shared/evidence/chisel/slice60-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50644136537/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` decided `ROUTE_BACKEND=github` (GitHub queued
fallback: GH queued backlog 21 >= 20; Cloudflare platform-ineligible; Sengi
credits-exhausted; Groundbox quota-exhausted; CircleCI token invalid/suspended).
`gh-slice.sh dispatch` carries no selftest input, so the documented manual template
dispatch was used: `gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f
selftest_name=whiteconcrete -f runner_label=ubuntu-24.04`; the prepare push twin was
cancelled by the workflow concurrency group. Final run **50650423493**
(`test/github-actions-chisel` @ `ffc1872`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.60` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 200 passed; 0 failed` / `EXIT:0` (baseline 197 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `8b50202e...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-a289a0942745 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=whiteconcrete | `FAIL: the chisel left chisel:braid/white_concrete, expected chisel:array/white_concrete` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z34: the white_concrete family's variants place and read back ==
  chisel:pillar/white_concrete[axis=x] -> chisel:pillar/white_concrete[axis=x]
  chisel:twist/white_concrete[axis=z] -> chisel:twist/white_concrete[axis=z]
  chisel:pillar/white_concrete (no properties) -> chisel:pillar/white_concrete[axis=y]
== phase 68: the white_concrete group and family isolation ==
  chisel:array/white_concrete -> chisel:braid/white_concrete (chisel block items 1 -> 1)
  minecraft:white_concrete -> chisel:array/white_concrete
  chisel:zag/white_concrete -> minecraft:white_concrete
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  frame: .../e2e-shots/white-concrete-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with
`selftest_name=whiteconcrete`):

```
  chisel:array/white_concrete -> chisel:braid/white_concrete (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/white_concrete, expected chisel:array/white_concrete
EXIT:1
```

**The 0.2.59 package would fail every phase-68 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/white_concrete`, so phase 0z34's `setblock` is
refused (the control leg prints the message such a run gets - `{"error":"unknown block
name"}`) and phase 68 cannot convert. The `SELFTEST=whiteconcrete` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays green).

Vision: sixteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50650423493/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new
`white-concrete-pillar.png` for phase 0z34's `chisel:pillar/white_concrete[axis=y]`.
Verdict MATCH for all sixteen, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice60-visual-verdict-final.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=16`).

### Package (0.2.60)

`chisel.hmod` - **3,139,301 B**, SHA-256
`8b50202e9e904dabb4bbf0251790c6260581463b23acd6549a5e17735d1aaf45`, version-inside
0.2.60 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50650423493` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=16`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the fifty-nine earlier families | **tested** - unchanged phases |
| **`white_concrete` family, 32 variants** | **tested** - phase 0z34 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 68 (array -> braid, vanilla -> array, the `zag` wrap, quartz cross-check); counterfactual (array loot); control refusal; `SELFTEST=whiteconcrete` flips phase 68 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **6 material families** | **not ported** - `yellow_concrete` (32), `coal_block` (33), `stone`/`sandstone`/`red_sandstone`/`deepslate` (35 each); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.60)

> **0.2.60 - the white_concrete family.** Slice 60 adds the thirty-second-style
> `white_concrete` family on the plain `minecraft:white_concrete` base `EzReg` copies
> (no special case for concrete, no `VanillaChisel` entry), so the group is the vanilla
> block followed by the thirty-two styles and the chisel walks
> white_concrete -> array -> ... -> zag -> white_concrete without leaving it.
> `pillar`/`twist` keep their `axis` and default to `axis=y`. Content: 9409 files
> (+279); the jar lists all thirty-two in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 9130 files are untouched except lang, creative tab and the
> pickaxe tag. Version 0.2.60 (registry main head 0.2.55, 0.2.59 carried by open PR
> #3312); pin unchanged at `7ec3f5b`. The family census is corrected to the exact jar's
> 65 materials: 6 remain (yellow_concrete, coal_block, stone, sandstone, red_sandstone,
> deepslate).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 16 frame(s), sha256 2b1825084d376e53cbfceae20db1f35729af81981a85ecbb6bd8fa53dceb5da1 e92211218d2ec8a8b8e7417d80e11145931a182aa0f2ad3722678119936852ff 5663c11d5a5856b12d76967583172483e96034bf8e07b6534dcbffa2666110f8 bb5ab3d07ee7b89d4f141de097015f5e35a2d209a01a06f8f512f9f793a3d42f bed1f7af5d43b739609064e8365800fa6ca224d4faea8270103972332d3389cd b1ed937e513708b996c08fed58ced1c04cf1b2ee3943e028b473988167c2ca87 17d94bde39b5732876ec1d1f265b250e7485d4082324551304e75ac59b630099 26723f643fa79a6bebc5060ddba5696feaf673802d9e2b6cabcffdff489a474f 733e1e1ba8afb3f78a90c3ebeb7cd8cc0a0f8bd1f07bafc5a60255e3cc3f4452 9052a2de77526fe40c93ad1daa44dd12e6449c47612910c998e7f5e1d892790c 5731923ed725e34ab94d38ed2e3d5298ef2107a9effe675978caa2295b1075ff 48d2d487c218f750499eb0ff014c36e49a683f514010483beffc196d091aa4f0 b9df75f30c86225ba2f1dff31e651f923c5b893171494d6775a6081beb3d5d83 9751b1bb6396058ec28567666559d2a1caf06a54ba7dc246be71a410a5a2bb17 16436191b483d8297b6f9346149a0e5649d3b945ae391f8aa0f5abd63f89da1d 4c15e1bf2dc08c9f29506e7cee18be692a3031b2c48419587acc37c25819339a, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50650423493; manual template dispatch after gh-slice's dispatch interface carried no selftest input; the prepare push twin was cancelled by the workflow concurrency group); single backend: no other backend tried

## Next slice

- Family: `yellow_concrete` (32 styles; the exact jar's remaining census is
  yellow_concrete 32, coal_block 33, stone/sandstone/red_sandstone/deepslate 35 each, so
  yellow_concrete is the smallest left - and the last at the full 32-style set). Tier fit:
  the same `data` carry + existing logic walk. Re-derive at the gate: `EzReg` copies
  `minecraft:yellow_concrete`, `VanillaChisel` has no concrete entry, `pillar`/`twist`
  are `PillarBlock`s, and every style's tag membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/yellow_concrete`,
  digs it with the chisel and reads back `chisel:braid/yellow_concrete` by id, walks
  `minecraft:yellow_concrete` -> `chisel:array/yellow_concrete`, the last style (`zag`)
  wraps back to `minecraft:yellow_concrete`, with the `SELFTEST=yellowconcrete` leg
  flipping the array->braid expectation to `EXIT:1`.

## Slice 61 - the yellow_concrete family (0.2.61)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 60, quoted verbatim: `yellow_concrete` (32
  styles; the exact jar's remaining census is yellow_concrete 32, coal_block 33,
  stone/sandstone/red_sandstone/deepslate 35 each). Re-derived at the gate from the exact jar
  (`assets/chisel/blockstates/`): 32 `yellow_concrete` blockstates, the same style list as
  every concrete.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (the expected continuation verdict: already ported, continue).
- Manifest at gate: 0.2.60 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,139,301 B sha `8b50202e...` (= the 0.2.60 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.60`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the PR
  branch's newest record is 0.2.60, so **0.2.61 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 32 blockstates (only `pillar`/`twist` carry
  `axis`), 32 item definitions, 32 item models, 61 block models, 32 loot tables
  (`data/chisel/loot_table/blocks/<style>/yellow_concrete.json`, plain self-drop), 119 texture
  files under `textures/block` naming it, 111 `optifine/` CTM entries, 445 jar entries naming
  yellow_concrete; `mineable/pickaxe` lists all 32 ids and no other carried tag lists any.
- Resume-check: standing hosted green run 50650423493 on the 0.2.60 bytes; no in-flight work
  and no other live session on the port. Baseline 200 tests (the 0.2.60 hosted unit log).
- Log: `../_shared/evidence/chisel/slice61-gate.log`.

### The family (upstream cites)

`GeneratedRegister` registers the thirty-two styles in file order (array, braid,
chaotic_bricks, ... twist, weaver, zag - the jar's blockstates are the census). `EzReg.java:55-57`
derives the base block from the material name
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:yellow_concrete`),
adds it to the group before the style (`:79`), and has **no special case for concrete** (unlike
glass, nether_brick, purpur, quartz and redstone); `:62-67` makes `pillar`/`twist` the
`PillarBlock`s. `VanillaChisel` has no concrete entry (0 hits), so the group is
`[minecraft:yellow_concrete, array, ..., zag]` (33).

### What changed

- `src/runtime.rs`: `YELLOW_CONCRETE_FAMILY` (33: the vanilla block + the 32 styles in
  registration order) + `FAMILIES` now 60; 2 new tests (the registration order; walk/wrap
  with a quartz cross-check and a `minecraft:sandstone` refusal). The module header names the
  family and the family-count assert says 60.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `yellow_concrete` family on template
  `minecraft:yellow_concrete` (the plain vanilla base `EzReg` copies), default pickaxe (the
  jar lists all 32). Content 9409 -> 9688 files (+279: 32 blockstates, 32 declarations,
  32 loot tables, 32 item definitions, 32 item models, 58 block models and 61 block
  textures); 0 removed, and among the 9409 pre-slice files only `lang/en_us.json`, the
  creative tab and `mineable/pickaxe` changed (`slice61-pre-hashes.txt` /
  `slice61-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z35 (all 32 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 69 (array -> braid,
  yellow_concrete -> array, the `zag` wrap to yellow_concrete, quartz still converting),
  `SELFTEST=yellowconcrete`, the control leg refuses `chisel:array/yellow_concrete`, the
  yellow-concrete loot in the counterfactual branch, PASS lines, the creative-tab assertion
  list, and a vision frame (`ctl screenshot` of `chisel:pillar/yellow_concrete` into
  `$SHOT_DIR`). `tools/e2e-all.sh` gains the yellow_concrete selftest leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.61, sixty families in the manifest text and
  descriptions.
- `README.md`, `CONTENT.md`: sixty families, 9688 content files.
- `RECEIPT.md`: the 0.2.61 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50656896606** (`test/github-actions-chisel` @ `c7b4f3e`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `YELLOW_CONCRETE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice61-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50656896606/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` decided `ROUTE_BACKEND=github` (GitHub primary:
GH active 14/20, GH core 81%). `gh-slice.sh dispatch` carries no selftest input, so the
documented manual template dispatch was used: `gh workflow run test-pipeline.yml --ref
test/github-actions-chisel -f selftest_name=yellowconcrete -f runner_label=ubuntu-24.04`; the
prepare push twin was cancelled by the workflow concurrency group. Final run **50667924751**
(`test/github-actions-chisel` @ `323c24a`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.61` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 203 passed; 0 failed` / `EXIT:0` (baseline 200 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `2734373b...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-5c1fbb7fd109 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=yellowconcrete | `FAIL: the chisel left chisel:braid/yellow_concrete, expected chisel:array/yellow_concrete` + `EXIT:1` |

Two earlier full runs on the same bytes (50658002702, 50660870310) were ladder-green but
default-e2e-red at the **pre-existing ice silk-touch drop read** (phase 56: the block mined,
the drop read 0), and run 50664293659's inverted leg hit the same phase - none of them failed
in a yellow_concrete assertion. The read now samples a window and re-attempts the ice style
once (diagnostics printed on a double miss); run 50667924751 passed it in both legs. That is
a harness measurement fix, not a product change.

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z35: the yellow_concrete family's variants place and read back ==
  chisel:pillar/yellow_concrete[axis=x] -> chisel:pillar/yellow_concrete[axis=x]
  chisel:twist/yellow_concrete[axis=z] -> chisel:twist/yellow_concrete[axis=z]
  chisel:pillar/yellow_concrete (no properties) -> chisel:pillar/yellow_concrete[axis=y]
```

```
== phase 69: the yellow_concrete group and family isolation ==
  chisel:array/yellow_concrete -> chisel:braid/yellow_concrete (chisel block items 1 -> 1)
  minecraft:yellow_concrete -> chisel:array/yellow_concrete
  chisel:zag/yellow_concrete -> minecraft:yellow_concrete
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  frame: .../e2e-shots/yellow-concrete-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with
`selftest_name=yellowconcrete`):

```
  chisel:array/yellow_concrete -> chisel:braid/yellow_concrete (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/yellow_concrete, expected chisel:array/yellow_concrete
EXIT:1
```

**The 0.2.60 package would fail every phase-69 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/yellow_concrete`, so phase 0z35's `setblock` is
refused (the control leg prints the message such a run gets - `{"error":"unknown block
name"}`) and phase 69 cannot convert. The `SELFTEST=yellowconcrete` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays green).

Vision: seventeen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50667924751/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new
`yellow-concrete-pillar.png` for phase 0z35's `chisel:pillar/yellow_concrete[axis=y]`.
Verdict MATCH for all seventeen, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice61-visual-verdict.txt`, the PNGs deleted locally
afterwards (`SHOT_GATE=PASS frames=17`).

### Package (0.2.61)

`chisel.hmod` - **3,228,576 B**, SHA-256
`2734373bf71b5cfe00159358b6f909e1c9edf8b3b3f58d376fb868a9ff0788df`, version-inside
0.2.61 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50667924751` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=17`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty earlier families | **tested** - unchanged phases |
| **`yellow_concrete` family, 32 variants** | **tested** - phase 0z35 (place/read back of all 32, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 69 (array -> braid, vanilla -> array, the `zag` wrap, quartz cross-check); counterfactual (array loot); control refusal; `SELFTEST=yellowconcrete` flips phase 69 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **5 material families** | **not ported** - `coal_block` (33), `stone`/`sandstone`/`red_sandstone`/`deepslate` (35 each); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.61)

> **0.2.61 - the yellow_concrete family.** Slice 61 adds the last thirty-two-style
> family: `yellow_concrete` on the plain `minecraft:yellow_concrete` base `EzReg` copies
> (no special case for concrete, no `VanillaChisel` entry), so the group is the vanilla
> block followed by the thirty-two styles and the chisel walks
> yellow_concrete -> array -> ... -> zag -> yellow_concrete without leaving it.
> `pillar`/`twist` keep their `axis` and default to `axis=y`. Content: 9688 files
> (+279); the jar lists all thirty-two in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 9409 files are untouched except lang, creative tab and the
> pickaxe tag. Version 0.2.61 (registry main head 0.2.55, 0.2.60 carried by open PR
> #3312); pin unchanged at `7ec3f5b`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 17 frame(s), sha256 e8f9279e087f7cc9a99b6f75f65a6672dc6faa6d372eae7e02a2edf678fbcd27 344a2065399adc37b8ef5be5114f1c81cdd28d916e6e87fbaec9de9cdfda5842 e7f5639bbe8dd69d87c72304f68a712307b118d71d32c4db1e09e1f388048014 9c5c9573f89e2d9ad71404e6fa3caf1dddee8ff2b1431599422cfdc7dda82914 755e46444b6e932a481e421d883947c3a329ada39365213a5bd78beb228fb95f 3f665e0cf801dbac91c2527da9bd8bc552c97980b87f97662124b9df29bdfb79 21cb9c64dcac924d924e44fd7c41ec29391c9db57d74f56f156f2b6a5436995a 5052f00a47acd2d1e7f91ee5e492d655124c37f2f7a13707278e1a48af79186a caf26db2f4fd5c01a2e1496bdbb9fb96ad150728fa8ce7f1d5409d12c805bc83 f99686c98d92523684a4d8abbd826ea1ae006952d72f4ccc784df47762953225 9930dacb06ae4cd15bc02a10724edf3befbc7dc9af31e8905b77d1eb8077a435 1aaf481b953313316ab758419d01414d7b29f87e36397fec7242f8bc48c419d0 d4113550dc12225ccf7a7f33141c18cd1d261fd47fcc604c690afe8dd1c67d08 257b09aabd277993352e6726a82b209986ef178817bb54e14d9a98ca5d5ebf1f 46245ecf2448498c64d6c767267be4fdd87068b8205c309124522a8653a9d16b 1692cbbcb9b0811c5c00fd9760919bc7a9c3be514b9dcd6cc4d8e45053886652 cb158ef0813ec593d00d9cf6087352ffd88eec0cf3bcb350b128e2db2cc36afd, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50667924751; manual template dispatch after gh-slice's dispatch interface carried no selftest input; the prepare push twin was cancelled by the workflow concurrency group); single backend: no other backend tried

## Next slice

- Family: `coal_block` (33 members: the vanilla base + 32 styles; the exact jar's remaining
  census after this slice is coal_block 33 and stone/sandstone/red_sandstone/deepslate 35
  each, so coal_block is the smallest left). Tier fit: the same `data` carry + existing logic
  walk. Re-derive at the gate: `EzReg` copies `minecraft:coal_block`, whether `VanillaChisel`
  has a coal entry, which styles are `PillarBlock`s, and every style's tag membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/coal_block`, digs it with
  the chisel and reads back `chisel:braid/coal_block` by id, walks
  `minecraft:coal_block` -> `chisel:array/coal_block`, the last style wraps back to
  `minecraft:coal_block`, with the `SELFTEST=coalblock` leg flipping the array->braid
  expectation to `EXIT:1`.

## Slice 62 - the coal_block family (0.2.62)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 61, quoted verbatim: `coal_block` (33
  members: the vanilla base + 32 styles; the exact jar's remaining census is coal_block 33
  and stone/sandstone/red_sandstone/deepslate 35 each). Re-derived at the gate from the exact
  jar (`assets/chisel/blockstates/`): **33** `coal_block` styles, not 32 - the earlier census
  line counted styles, and the group is 33 styles + `minecraft:coal_block` = **34** members.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (the expected continuation verdict: already ported, continue).
- Manifest at gate: 0.2.61 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,228,576 B sha `2734373b...` (= the 0.2.61 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.61`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the PR
  branch's newest record is 0.2.61, so **0.2.62 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 33 blockstates (only `pillar`/`twist` carry
  `axis`), 33 item definitions, 33 item models, 75 block models, 33 loot tables
  (`data/chisel/loot_table/blocks/<style>/coal_block.json`, plain self-drop), 171 texture
  entries, 136 `optifine/` CTM entries, 514 jar entries naming coal_block;
  `mineable/pickaxe` lists all 33 ids and no other carried tag lists any.
- Resume-check: standing hosted green run 50667924751 on the 0.2.61 bytes; no in-flight work
  and no other live session on the port. Baseline 203 tests (the 0.2.61 hosted unit log).
- Log: `../_shared/evidence/chisel/slice62-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:205-237` registers the thirty-three styles in file order (array,
braid, chaotic_bricks, ... twist, weaver, zag - the jar's blockstates are the census).
`EzReg.java:55-57` derives the base block from the material name
(`Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:coal_block`),
adds it to the group before the style, and has **no special case for coal** (unlike glass,
nether_brick, purpur and quartz); `:62-67` makes `pillar`/`twist` the `PillarBlock`s.
`VanillaChisel.java` has no coal entry (0 hits), so the group is
`[minecraft:coal_block, array, ..., zag]` (34). Note the coal style set is not the concrete
one: it has `large_bricks` and `masonry` and no `layer`.

### What changed

- `src/runtime.rs`: `COAL_BLOCK_FAMILY` (34: the vanilla block + the 33 styles in
  registration order) + `FAMILIES` now 61; 2 new tests (the registration order; walk/wrap
  with a quartz cross-check and a `minecraft:sandstone` refusal). The module header names the
  family and the family-count assert says 61.
- `src/lib.rs`: 1 glue test; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `coal_block` family on template `minecraft:coal_block` (the
  plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 33). Content
  9688 -> 9998 files (+310: 33 blockstates, 33 declarations, 33 loot tables, 33 item
  definitions, 33 item models, 70 block models and 75 block textures); 0 removed, and among
  the 9688 pre-slice files only `lang/en_us.json`, the creative tab and
  `mineable/pickaxe` changed (`slice62-pre-hashes.txt` / `slice62-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z36 (all 33 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 70 (array -> braid, coal_block -> array,
  the `zag` wrap to coal_block, quartz still converting), `SELFTEST=coalblock`, the control
  leg refuses `chisel:array/coal_block`, the coal-block loot in the counterfactual branch,
  PASS lines, the creative-tab assertion list, and a vision frame (`ctl screenshot` of
  `chisel:pillar/coal_block` into `$SHOT_DIR`). `tools/e2e-all.sh` gains the coal_block
  selftest leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.62, sixty-one families in the manifest text
  and descriptions.
- `README.md`, `CONTENT.md`: sixty-one families, 9998 content files.
- `RECEIPT.md`: the 0.2.62 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50673792453** (`test/github-actions-chisel` @ `67b36e5`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `COAL_BLOCK_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice62-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50673792453/`.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` decided `ROUTE_BACKEND=github` (GitHub primary: GH
active 11/20 jobs, GH core 84%; Cloudflare platform-ineligible, Sengi/Groundbox unavailable,
CircleCI token invalid). `gh-slice.sh dispatch` carries no selftest input, so the documented
manual template dispatch was used: `gh workflow run test-pipeline.yml --ref
test/github-actions-chisel -f selftest_name=coalblock -f runner_label=ubuntu-24.04`; the
prepare push twin (50675536063) was cancelled by the workflow concurrency group. Final run
**50675555731** (`test/github-actions-chisel` @ `c0573ab`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.62` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 206 passed; 0 failed` / `EXIT:0` (baseline 203 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `91bb8c76...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-afc33e690208 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=coalblock | `FAIL: the chisel left chisel:braid/coal_block, expected chisel:array/coal_block` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z36: the coal_block family's variants place and read back ==
  chisel:pillar/coal_block[axis=x] -> chisel:pillar/coal_block[axis=x]
  chisel:twist/coal_block[axis=z] -> chisel:twist/coal_block[axis=z]
  chisel:pillar/coal_block (no properties) -> chisel:pillar/coal_block[axis=y]
```

```
== phase 70: the coal_block group and family isolation ==
  chisel:array/coal_block -> chisel:braid/coal_block (chisel block items 2 -> 2)
  minecraft:coal_block -> chisel:array/coal_block
  chisel:zag/coal_block -> minecraft:coal_block
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  frame: .../e2e-shots/coal-block-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=coalblock`):

```
  chisel:array/coal_block -> chisel:braid/coal_block (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/coal_block, expected chisel:array/coal_block
EXIT:1
```

**The 0.2.61 package would fail every phase-70 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/coal_block`, so phase 0z36's `setblock` is refused (the
control leg prints the message such a run gets) and phase 70 cannot convert. The
`SELFTEST=coalblock` leg is the proof the assertion is alive on the new package (it fails
there while every other phase stays green).

Vision: eighteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50675555731/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new `coal-block-pillar.png` for
phase 0z36's `chisel:pillar/coal_block[axis=y]`. Verdict MATCH for all eighteen, recorded
with the sha256 hashes in `../_shared/evidence/chisel/slice62-visual-verdict.txt`, the PNGs
deleted afterwards (`SHOT_GATE=PASS frames=18`).

### Package (0.2.62)

`chisel.hmod` - **3,325,508 B**, SHA-256
`91bb8c769246c35ce22437952d6444057f9d91394e24d0c2465d74894d75e061`, version-inside 0.2.62 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50675555731` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=18`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty earlier families | **tested** - unchanged phases |
| **`coal_block` family, 33 variants** | **tested** - phase 0z36 (place/read back of all 33, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 70 (array -> braid, vanilla -> array, the `zag` wrap, quartz cross-check); counterfactual (array loot); control refusal; `SELFTEST=coalblock` flips phase 70 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **4 material families** | **not ported** - `stone`/`sandstone`/`red_sandstone`/`deepslate` (35 styles each); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.62)

> **0.2.62 - the coal_block family.** Slice 62 adds the thirty-three-style `coal_block`
> family on the plain `minecraft:coal_block` base `EzReg` copies (no special case for coal,
> no `VanillaChisel` entry), so the group is the vanilla block followed by the thirty-three
> styles and the chisel walks coal_block -> array -> ... -> zag -> coal_block without leaving
> it. `pillar`/`twist` keep their `axis` and default to `axis=y`. Content: 9998 files
> (+310); the jar lists all thirty-three in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 9688 files are untouched except lang, creative tab and the
> pickaxe tag. Version 0.2.62 (registry main head 0.2.55, 0.2.61 carried by open PR #3312);
> pin unchanged at `7ec3f5b`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 18 frame(s), sha256 43e33900be843ec132eeada005ac9748cf7b0dc1155510e1d0a86fc5163d809d 11a681019acf2cded4c04eb1cc3754110f6fee46152b2f12b46e640f16dc027c 2535b318c36f1bc07848ee7f51938f492fe9c0fbdca782ca5929b6368fdf36c2 e6b404b87d68a30d3de6cbaf7104c73c647b0e5fa0e18150dfc9c2431b07a886 9393557f209fcbc2f0f8769bc02c5c24e1883fce0d883f1c71ea542cc48544d8 d86c87a779cbadd673ea246d704e4723a30a1bf18719bcfe0c6e7fdc832e5177 3049d6b8176b1dedecb4b03ccc649acb1d9bbabbb468fc0f44c6ab225a995119 7ba23d9df5a64bd81e7efc1e7063ca844b8f7e6e1886d971abda58421adc578e 3941d47a72027d4146b7eca00e286852d96e796db606f946df45cee96c12f1af fed6604da960a76120d3c3965032156fca82ff144c2529c052fc47d4fc7d838c 6db8fdbfd8f07b27d8a653e58b78160fa66e779cddeeaadcaad09d526054dda6 dd66197176a043de6bc8ab01e0d7b697a3c7c4a2676c14f737a3de201b67eb0f e8d43ee9a5ca6f68ad9aa7de168f9261db16fe935ce6ddd81bb600100b7ad34c 97ea779f55c915161567771250e4b086f3e4d18bc95f04034d74e5b534f244ab 01738fbad31912ae11200224aabb6432951bc989d5fcaecad0a28f2f9dbd1389 3bebf9d72c156be62aae28ca29bf2d3a94544ad97bcb7a769499f5e40ce330fc 8a9ac67150e42b4908ccf1accfe51fd1ece4a669f519d1918687b55ae4bea877 540a58aa2db0f1de87222d8c10644376bdf6cfdd409c004874df4fd60f20c07d, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50675555731; manual template dispatch after gh-slice's dispatch interface carried no selftest input; the prepare push twin 50675536063 was cancelled by the workflow concurrency group); single backend: no other backend tried

## Next slice

- Family: `stone` (35 styles; the exact jar's remaining census after this slice is stone,
  sandstone, red_sandstone and deepslate 35 each, so stone is the next one). It is not a
  plain carry: `VanillaChisel.java` registers six vanilla stone forms (`stone`,
  `smooth_stone`, `stone_bricks`, `chiseled_stone_bricks`, `cracked_stone_bricks`,
  `mossy_stone_bricks`) into the group before the styles, so the group is 6 + 35 = 41.
  Tier fit: the same `data` carry + existing logic walk. Re-derive at the gate: the jar's
  35 stone blockstates (it has the extra `largeornate`, `poison` and `sunken` styles),
  which styles are `PillarBlock`s, and every style's tag membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/stone`, digs it with the
  chisel and reads back `chisel:braid/stone` by id, walks `minecraft:stone` ->
  `minecraft:smooth_stone` -> `minecraft:stone_bricks` -> `minecraft:chiseled_stone_bricks`
  -> `minecraft:cracked_stone_bricks` -> `minecraft:mossy_stone_bricks` ->
  `chisel:array/stone`, the last style wraps back to `minecraft:stone`, with the
  `SELFTEST=stone` leg flipping the array->braid expectation to `EXIT:1`.

## Slice 63 - the stone family (0.2.63)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 62, quoted verbatim: `stone` (35 styles; the
  exact jar's remaining census after this slice is stone, sandstone, red_sandstone and
  deepslate 35 each). Re-derived at the gate from the exact jar
  (`assets/chisel/blockstates/`): **35** `stone` styles, so the group is 6 vanilla stone
  forms + 35 styles = **41**.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- Manifest at gate: 0.2.62 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,325,508 B sha `91bb8c76...` (= the 0.2.62 record) -> no recut needed.
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.62`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the PR
  branch's newest record is 0.2.62, so **0.2.63 is unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Jar census at the gate from the exact jar: 35 blockstates (only `pillar`/`twist` carry
  `axis`), 35 item definitions, 35 item models, 61 block models, 64 textures named by those
  models, 35 loot tables (`data/chisel/loot_table/blocks/<style>/stone.json`, plain
  self-drop), 35 lang keys; `mineable/pickaxe` lists all 35 ids and `needs_stone_tool` /
  `needs_iron_tool` list none of them.
- Resume-check: standing hosted green run 50688060956 on the 0.2.62 bytes; no in-flight work
  and no other live session on the port. Baseline 206 tests (the 0.2.62 hosted unit log).
- Log: `../_shared/evidence/chisel/slice63-gate.log` (the gate command outputs of this
  section).

### The family (upstream cites)

`GeneratedRegister.java:1200-1234` registers the thirty-five styles in file order: array,
braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked, cracked_bricks, cut,
dent, encased_bricks, french, jellybean, large_tile, **largeornate**, layer, mosaic, ornate,
panel, pillar, **poison**, prism, raw, road, slant, small_bricks, soft_bricks, solid_bricks,
**sunken**, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. The jar listing
sorts `largeornate` before `large_tile`, but the source lists `large_tile` first - the
source order is what `ChiselGroupLookup` stores and what the walk follows.
`VanillaChisel.java:16` registers `stone`, `smooth_stone`, `stone_bricks`,
`chiseled_stone_bricks`, `cracked_stone_bricks`, `mossy_stone_bricks` first; `EzReg.java:55-57`
adds `minecraft:stone` again (dropped as a duplicate, `ChiselGroupLookup.java:141-166`) and
`:62-67` makes `pillar`/`twist` the `PillarBlock`s. The group is therefore
`[stone, smooth_stone, stone_bricks, chiseled_stone_bricks, cracked_stone_bricks,
mossy_stone_bricks, array, ..., zag]` (41).

### What changed

- `src/runtime.rs`: `STONE_FAMILY` (41: the six vanilla forms + the 35 styles in
  registration order) + `FAMILIES` now 62; 2 new tests (the registration order; the
  six-member vanilla walk, the array->braid step and the zag wrap, with a quartz
  cross-check and a `minecraft:netherrack` refusal). The module header names the family and
  the family-count assert says 62. Three pre-existing tests used `minecraft:stone` /
  `chisel:array/stone` / `minecraft:cracked_stone_bricks` as their "outside the family"
  example; they now use `minecraft:netherrack` / `chisel:array/netherrack` (a stale fixture,
  not a product change).
- `src/lib.rs`: 1 glue test (array->braid, vanilla stone->smooth stone, the zag wrap); the
  refusal test's example is now `chisel:array/netherrack`; the header names the family.
  `dig()` unchanged.
- `tools/gen_content.py`: the `stone` family on template `minecraft:stone` (the plain vanilla
  base `EzReg` copies), default pickaxe (the jar lists all 35). Content 9998 -> 10298 files
  (+300: 35 blockstates, 35 declarations, 35 loot tables, 35 item definitions, 35 item
  models, 96 block models and 64 block textures); 0 removed, and among the 9998 pre-slice
  files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice63-pre-hashes.txt` / `slice63-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z37 (all 35 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 71 (array -> braid, the six vanilla
  forms walked in order into array, the `zag` wrap to stone, quartz still converting), the
  `SELFTEST=stone` inversion of phase 71, the control leg refuses `chisel:array/stone`, the
  stone loot in the counterfactual branch, PASS lines, the creative-tab assertion list, and a
  vision frame (`ctl screenshot` of `chisel:pillar/stone` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the stone selftest leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.63, sixty-two families in the manifest text
  and descriptions.
- `README.md`, `CONTENT.md`: sixty-two families, 10298 content files.
- `RECEIPT.md`: the 0.2.63 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation, content or harness change):
run **50683922922** (`test/github-actions-chisel` @ `4eeef06`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `STONE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice63-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50683922922/`.

Two intermediate hosted failures on the way to green, recorded honestly:
**50685219677** failed three unit tests because the pre-existing "outside the family"
fixtures used `minecraft:stone` / `chisel:array/stone` / `minecraft:cracked_stone_bricks`,
which are members now (fixed by moving those fixtures to netherrack); **50686177608** failed
only `cargo fmt --check` on two lines of the new tests (fixed by applying rustfmt's exact
expected output by hand). No product behaviour was at fault in either.

### The ladder (hosted, this slice)

`gh-slice.sh route chisel --kind full` decided `ROUTE_BACKEND=github` (GitHub primary:
`GH_CORE_PCT=93`, GH active 13/20 hosted jobs, 23 queued runs). `gh-slice.sh dispatch`
carries no selftest input, so the documented manual template dispatch was used:
`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f selftest_name=stone
-f runner_label=ubuntu-24.04`. Final run **50688060956** (`test/github-actions-chisel` @
`67d595d`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.63` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 209 passed; 0 failed` / `EXIT:0` (baseline 206 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `1c5969c4...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-c78bef6b4558 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=stone | `FAIL: the chisel left chisel:braid/stone, expected chisel:array/stone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z37: the stone family's variants place and read back ==
  chisel:pillar/stone[axis=x] -> chisel:pillar/stone[axis=x]
  chisel:twist/stone[axis=z] -> chisel:twist/stone[axis=z]
  chisel:pillar/stone (no properties) -> chisel:pillar/stone[axis=y]
```

```
== phase 71: the stone group (six vanilla forms) and family isolation ==
  chisel:array/stone -> chisel:braid/stone (chisel block items 2 -> 2)
  minecraft:stone -> minecraft:smooth_stone
  minecraft:smooth_stone -> minecraft:stone_bricks
  minecraft:stone_bricks -> minecraft:chiseled_stone_bricks
  minecraft:chiseled_stone_bricks -> minecraft:cracked_stone_bricks
  minecraft:cracked_stone_bricks -> minecraft:mossy_stone_bricks
  minecraft:mossy_stone_bricks -> chisel:array/stone
  chisel:zag/stone -> minecraft:stone
  frame: .../e2e-shots/stone-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=stone`):

```
  chisel:array/stone -> chisel:braid/stone (chisel block items 0 -> 0)
FAIL: the chisel left chisel:braid/stone, expected chisel:array/stone
EXIT:1
```

**The 0.2.62 package would fail every phase-71 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/stone`, so phase 0z37's `setblock` is refused (the
control leg prints the message such a run gets) and phase 71 cannot convert. The
`SELFTEST=stone` leg is the proof the assertion is alive on the new package (it fails there
while every other phase stays green).

Vision: nineteen frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50688060956/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new `stone-pillar.png` for phase
0z37's `chisel:pillar/stone[axis=y]`. Verdict MATCH for all nineteen, recorded with the
sha256 hashes in `../_shared/evidence/chisel/slice63-visual-verdict-50688060956.txt`, the
PNGs deleted afterwards (`SHOT_GATE=PASS frames=19`).

### Package (0.2.63)

`chisel.hmod` - **3,415,229 B**, SHA-256
`1c5969c46d2cb9b4a1db12fc42c62ec9815db5d77c5d48c56438f16c23d99048`, version-inside 0.2.63 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50688060956` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=19`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-one earlier families | **tested** - unchanged phases |
| **`stone` family, 35 variants** | **tested** - phase 0z37 (place/read back of all 35, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 71 (array -> braid, the six vanilla forms in order into array, the `zag` wrap, quartz cross-check); counterfactual (array loot); control refusal; `SELFTEST=stone` flips phase 71 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **3 material families** | **not ported** - `sandstone`/`red_sandstone`/`deepslate` (35 styles each); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.63)

> **0.2.63 - the stone family.** Slice 63 adds the thirty-five-style `stone` family on the
> plain `minecraft:stone` base `EzReg` copies, after the six vanilla stone forms
> `VanillaChisel.java` registers first, so the group is 41 and the chisel walks stone ->
> smooth_stone -> stone_bricks -> chiseled_stone_bricks -> cracked_stone_bricks ->
> mossy_stone_bricks -> array -> ... -> zag -> stone. `pillar`/`twist` keep their `axis` and
> default to `axis=y`. Content: 10298 files (+300); the jar lists all thirty-five in
> `mineable/pickaxe` and every loot table is a plain self-drop. The earlier 9998 files are
> untouched except lang, creative tab and the pickaxe tag. Version 0.2.63 (registry main
> head 0.2.55, 0.2.62 carried by open PR #3312); pin unchanged at `7ec3f5b`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 19 frame(s), sha256 9cf71864359cb9c1d765035b4adbdaba83e9b8518762f8ca6718d1adf30dd8f2 aff3cd374a5cf1e8ab40b0b3136c57a7c5d749ef23bd1e9c2014777c3ba03b91 a362dd6b79bb8b4365a59b3261944827ef7c1d89559b3116fb3f5ca42a9cfaea 3ded9f4ec4a7bcf16ef88a94bdcb683c6ce270a34f42e8c495da3a150455b6e7 33a42d267827f053fb7be12747981f882f09781f87c36a095826bbeded130217 08008b5a4a65da4636eadc7def1268c198bf52c26a5ca07ad023a1d6cfaa0bd6 360b16504321907428cea0fb796225647debe1c33e7130c18a3741c29a727fbd 5c175197559abe26098eda0242ac1578b0185673426413328f68fbea7640c64c 4c8f8ca860bb71edce5fe1d51fea98a405397368d893786f1eac76a9cc559776 1d95420bd58a3cbe95fca772d0d4b0df2e11ac5acb02163a3cf659e826cd2a80 01740e28766672e2771931471ce300f98c69fcf294f6740ea234c43b894480c8 2aac15ba4a04743bc5078c1978971ebcff84d0922e60942c55fdf5aa9c09ba92 ccefaa4e29e8c41cc5b14d58ede06eb8c0377ebeb2be5e54c0cefdc175e91c1c e5b27f19889d21cfcf5cbbff46d33d515a3263eb4114fbf1a75ee96c9c11b190 672d889337beb9ebe4f8a03066f7371666feca2ad32bf2abb1e2d4ef2910ef3e 68d47f5a5ad5de09ff954738b5b5f13b76502494c3c5f90dd0c813d63e77e453 03f6b5b96c22bd28fb23c145a75d9ee37fc93a40a16e847af884104f6102d3db 88bf279b89c15ec59680353b13268753b51e0de07092cc411363b71c8c3bf11c 58bd20fbe63ec80e997db7023f528f76ba7f9f74a7e156534c53592424bb600d, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=50688060956; manual template dispatch after gh-slice's dispatch interface carried no selftest input); single backend: no other backend tried

## Next slice

- Family: `sandstone` (35 styles; the exact jar's remaining census after this slice is
  sandstone, red_sandstone and deepslate 35 each, so sandstone is the next one in
  registration order). It is not a plain carry: `VanillaChisel.java:10` registers four
  vanilla sandstone forms (`sandstone`, `chiseled_sandstone`, `cut_sandstone`,
  `smooth_sandstone`) into the group before the styles, so the group is 4 + 35 = 39.
  Tier fit: the same `data` carry + existing logic walk. Re-derive at the gate: the jar's
  35 sandstone blockstates, which styles are `PillarBlock`s, and every style's tag
  membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/sandstone`, digs it with
  the chisel and reads back `chisel:braid/sandstone` by id, walks `minecraft:sandstone` ->
  `minecraft:chiseled_sandstone` -> `minecraft:cut_sandstone` ->
  `minecraft:smooth_sandstone` -> `chisel:array/sandstone`, the last style wraps back to
  `minecraft:sandstone`, with the `SELFTEST=sandstone` leg flipping the array->braid
  expectation to `EXIT:1`.

## Slice 64 - the sandstone family (0.2.64)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 63, quoted verbatim at the top of the dispatched
  brief and in `../_shared/evidence/chisel/slice64-gate.log`: `sandstone` (35 styles; it is not a
  plain carry because `VanillaChisel.java:10` registers four vanilla sandstone forms first, so the
  group is 4 + 35 = 39).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.63 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,415,229 B sha `1c5969c4...` (= the 0.2.63 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.62`,
  branch `submit/chisel-0.2.56`, head `5008b313`) is **OPEN, not merged**
  (`gh pr view 3312 -R horizon-rust/horizon-mods --json state,mergedAt` -> `{"mergedAt":null,
  "state":"OPEN"}`); no other open chisel PR; the branch's newest record is 0.2.62, so
  **0.2.63 (delivered locally) and 0.2.64 are unused**; this slice is **0.2.64**.
- Jar census re-derived at the gate from the exact jar (`assets/chisel/blockstates/`): **35**
  sandstone styles; 35 item definitions, 35 item models, 64 block models named by the
  blockstates, 35 loot tables (plain self-drop); `pillar` and `twist` are the only `axis`
  styles; all 35 ids are in `mineable/pickaxe`, none in `mineable/axe`, `mineable/shovel`,
  `needs_stone_tool` or `needs_iron_tool`.
- Resume-check: standing hosted green run 50688060956 on the 0.2.63 bytes; no in-flight work
  and no other live session on the port. Baseline 209 tests (the 0.2.63 hosted unit log).
- Log: `../_shared/evidence/chisel/slice64-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:1151-1185` registers the thirty-five styles in file order: array,
bevel_creeper, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked,
cracked_bricks, cut, dent, encased_bricks, french, glyphs, jellybean, large_tile, layer, mosaic,
ornate, panel, pillar, prism, raw, road, slant, small, small_bricks, soft_bricks, solid_bricks,
tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java:10` registers
`sandstone`, `chiseled_sandstone`, `cut_sandstone`, `smooth_sandstone` first; `EzReg.java` adds
`minecraft:sandstone` again (dropped as a duplicate, `ChiselGroupLookup.java:141-166`) and
`:62-67` makes `pillar`/`twist` the `PillarBlock`s. The group is therefore
`[sandstone, chiseled_sandstone, cut_sandstone, smooth_sandstone, array, ..., zag]` (39).
Read at tag `1.21.1-2.0.1` (`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch
clone (`/tmp/opencode/chisel-sandstone/upstream`, deleted after the findings were recorded).

### What changed

- `src/runtime.rs`: `SANDSTONE_FAMILY` (39: the four vanilla forms + the 35 styles in
  registration order) + `FAMILIES` now 63; 2 new tests (the registration order; the four-member
  vanilla walk, the array->bevel_creeper->braid steps and the zag wrap, with a quartz
  cross-check and a `minecraft:red_sandstone` / `minecraft:netherrack` refusal). The module
  header names the family and the family-count assert says 63. Eighteen pre-existing tests used
  `minecraft:sandstone` as their "uncarried material" fixture; they now use
  `minecraft:netherrack` (a stale fixture, not a product change).
- `src/lib.rs`: 1 glue test (array->bevel_creeper->braid, vanilla sandstone->chiseled, the zag
  wrap, red sandstone refused); the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `sandstone` family on template `minecraft:sandstone` (the plain
  vanilla base `EzReg` copies), default pickaxe (the jar lists all 35). Content 10298 -> 10598
  files (+300: 35 blockstates, 35 declarations, 35 loot tables, 35 item definitions, 35 item
  models, 96 block models and 64 block textures); 0 removed, and among the 10298 pre-slice
  files only `lang/en_us.json`, the creative tab and `mineable/pickaxe` changed
  (`slice64-pre-hashes.txt` / `slice64-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z38 (all 35 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 72 (array -> bevel_creeper, the four
  vanilla forms walked in order into array, the `zag` wrap to sandstone, quartz still
  converting, `minecraft:red_sandstone` left alone), the `SELFTEST=sandstone` inversion of
  phase 72, the control leg refuses `chisel:array/sandstone`, the sandstone loot in the
  counterfactual branch, PASS lines, the creative-tab assertion list, and a vision frame
  (`ctl screenshot` of `chisel:pillar/sandstone` into `$SHOT_DIR`). `tools/e2e-all.sh` gains
  the sandstone selftest leg and its final count now says the measured sixty-four legs.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.64, sixty-three families in the manifest text
  and descriptions.
- `README.md`, `CONTENT.md`: sixty-three families, 10598 content files, the measured carried
  counts. `RECEIPT.md`: the 0.2.64 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation or content change):
run **50712614766** (`test/github-actions-chisel` @ `6b10242`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `SANDSTONE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice64-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50712614766/`.

One intermediate hosted failure on the way to green, recorded honestly: **50714138934** failed
two of the new tests (`210 passed; 2 failed`) because they expected `array -> braid` - the
brief's own example assertion - while the registration order puts `bevel_creeper` between them.
The artefact wins: the tests now expect `array -> bevel_creeper -> braid`. No product behaviour
was at fault.

### The ladder (hosted, this slice)

The manual template dispatch was used because `gh-slice.sh dispatch` carries no selftest input:
`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f selftest_name=sandstone
-f runner_label=ubuntu-24.04`. Final run **50714689815** (`test/github-actions-chisel` @
`7bfdd83`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.64` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 212 passed; 0 failed` / `EXIT:0` (baseline 209 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `0cecb9ef...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-d0d3fe6c8522 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=sandstone | `FAIL: the chisel left chisel:bevel_creeper/sandstone, expected chisel:array/sandstone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z38: the sandstone family's variants place and read back ==
  chisel:pillar/sandstone[axis=x] -> chisel:pillar/sandstone[axis=x]
  chisel:twist/sandstone[axis=z] -> chisel:twist/sandstone[axis=z]
  chisel:pillar/sandstone (no properties) -> chisel:pillar/sandstone[axis=y]
```

```
== phase 72: the sandstone group (four vanilla forms) and family isolation ==
  chisel:array/sandstone -> chisel:bevel_creeper/sandstone (chisel block items 0 -> 0)
  minecraft:sandstone -> minecraft:chiseled_sandstone
  minecraft:chiseled_sandstone -> minecraft:cut_sandstone
  minecraft:cut_sandstone -> minecraft:smooth_sandstone
  minecraft:smooth_sandstone -> chisel:array/sandstone
  chisel:zag/sandstone -> minecraft:sandstone
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  minecraft:red_sandstone -> minecraft:red_sandstone (another sandstone-coloured material, another family)
  frame: .../e2e-shots/sandstone-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=sandstone`):

```
(selftest: must fail) asserting the chisel leaves chisel:array/sandstone in place)
FAIL: the chisel left chisel:bevel_creeper/sandstone, expected chisel:array/sandstone
EXIT:1
```

**The 0.2.63 package would fail every phase-72 assertion, by construction** (not re-run against
it): it carries no `chisel:*_/sandstone`, so phase 0z38's `setblock` is refused (the control leg
prints the message such a run gets) and phase 72 cannot convert. The `SELFTEST=sandstone` leg is
the proof the assertion is alive on the new package (it fails there while every other phase stays
green).

Vision: twenty frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50714689815/`, every one read open against its phase's parsed
read-back - each shows its family's block with the carried pillar texture and the right hue, no
missing-texture placeholder - including the new `sandstone-pillar.png` for phase 0z38's
`chisel:pillar/sandstone[axis=y]`. Verdict MATCH for all twenty, recorded with the sha256 hashes
in `../_shared/evidence/chisel/slice64-visual-verdict-50714689815.txt`, the PNGs deleted
afterwards (`SHOT_GATE=PASS frames=20`).

### Package (0.2.64)

`chisel.hmod` - **3,511,495 B**, SHA-256
`0cecb9ef017090a0e87fb4b644ac988f3e4275dbcd84dd1803acc20dc0989cc4`, version-inside 0.2.64 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50714689815` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=20`; `package-deployed.txt`
records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-two earlier families | **tested** - unchanged phases |
| **`sandstone` family, 35 variants** | **tested** - phase 0z38 (place/read back of all 35, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 72 (array -> bevel_creeper, the four vanilla forms in order into array, the `zag` wrap, quartz cross-check, red_sandstone isolation); counterfactual (array loot); control refusal; `SELFTEST=sandstone` flips phase 72 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **2 material families** | **not ported** - `red_sandstone`/`deepslate` (35 styles each); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.64)

> **0.2.64 - the sandstone family.** Slice 64 adds the thirty-five-style `sandstone` family
> on the plain `minecraft:sandstone` base `EzReg` copies, after the four vanilla sandstone
> forms `VanillaChisel.java:10` registers first, so the group is 39 and the chisel walks
> sandstone -> chiseled_sandstone -> cut_sandstone -> smooth_sandstone -> array -> ... -> zag
> -> sandstone. `pillar`/`twist` keep their `axis` and default to `axis=y`. Content: 10598
> files (+300); the jar lists all thirty-five in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 10298 files are untouched except lang, creative tab and the
> pickaxe tag. Version 0.2.64 (registry main head 0.2.55, 0.2.62 carried by open PR #3312).
> Same gaps: 2 material families, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 20 frame(s), sha256 d28b7e90050a1d1e670823bcb8dad691dd3b9896e6dd77573d464affdf757fbf b771532d558d6d62564259b0ed7b9120a94a4d030a95aab36ba795ecd51bd0d3 01ee09c4b477523bbf40c4b252b1ab690d5b61575226da3b9d513f4a76a1e7d9 d654b94a0af25938d45524d5819afe5a14a2f354d12ea40b577c6b83d5ffdb9e 67ce3ad7b841d155626fc7ac1a437ae411a1884c30f50ed7437127d29d70cf0d 3e285d0ca09cd7c3a26eaaec4c62720087ec36e7389d6d8804e92ecd6cf445aa dd0fe578bb728a7454fa37cfab0d83d67bf5b4d2d50dc40c151c3d4174869b68 dab397595ff5464c8660a8d76afb26ace3e2715e0b7bb3d3d5da451dcd4e1dc0 837c43502d75baa58bdd2477c8837188fdfb7725d4c9b2ebf8695e65d77f7dd7 1da774f94cf2d0b297af19f8518a04725bfba41e00309361b1c11954dd9ae59e a41e3af8cc067bd6043a695f9cae63ece8e120586e646ebdfba327df2cc25dbf f9debab3f8d57d2d072ceb384a90420eedfb32bd97556f3699589bc90d109022 f1678a0c83af016b9b37801f074bc18321a5ff22b282978fb6579f1f32ba2033 ab6e8460d3459a7ce2e901933371e3ccc083e72c4c991786567fe5c420bac478 9ccf1a7d055ff5d8d3a2f4d78a23f4130a7bfb8b7a74718006ed049a888dd1e5 c1736db7f9944d200873aee7c1e7bd76b1768d78b9903d0f1786fb4eef10f287 60dbbc0a69272ceeba66bd4e729c2eed3bfb787120b5394e84c3b9f6974e0307 cfe3dd2ffbd71433c3edb36ee0b83d83e95fc59a77ec5d8df6fa6b55964394a0 86dc3e79d892ef838ee26dbdd588dce7ed3d5d72f71d5d65a71c3790ce59be8c ba9aeafc00d94584661e46013a1c6fa08a2b6cfcdf7967f9a32e69774a9ef595, verdict recorded, PNGs deleted

CI: backend=github (manual template dispatch on the author repo's GitHub Actions workflow, run=50714689815, runner_label=ubuntu-24.04; no ROUTE_DECISION probe was run for this slice because gh-slice.sh dispatch carries no selftest input and the workflow was dispatched directly); single backend: no other backend tried

## Next slice

- Family: `red_sandstone` (35 styles; after this slice the exact jar's remaining census is
  `red_sandstone` and `deepslate` at 35 each). It is not a plain carry:
  `VanillaChisel.java:13` registers four vanilla red-sandstone forms (`red_sandstone`,
  `chiseled_red_sandstone`, `cut_red_sandstone`, `smooth_red_sandstone`) into the group
  before the styles, so the group is 4 + 35 = 39, and its style list is its own (bevel_skeleton,
  not bevel_creeper). Tier fit: the same `data` carry + existing logic walk. Re-derive at the
  gate: the jar's 35 red_sandstone blockstates, which styles are `PillarBlock`s, and every
  style's tag membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/red_sandstone`, digs it
  with the chisel and reads back `chisel:bevel_skeleton/red_sandstone` by id (the registration
  order's second style), walks `minecraft:red_sandstone` -> `minecraft:chiseled_red_sandstone`
  -> `minecraft:cut_red_sandstone` -> `minecraft:smooth_red_sandstone` ->
  `chisel:array/red_sandstone`, the last style wraps back to `minecraft:red_sandstone`, with
  the `SELFTEST=redsandstone` leg flipping the array expectation to `EXIT:1`.

## Slice 65 - the red_sandstone family (0.2.65)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 64, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice65-gate.log`: `red_sandstone` (35 styles; after this slice
  the exact jar's remaining census is `red_sandstone` and `deepslate` at 35 each).
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.64 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,511,495 B sha `0cecb9ef...` (= the 0.2.64 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.63`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the
  branch's newest record is 0.2.63, so **0.2.64 (delivered locally) and 0.2.65 are unused**;
  this slice is **0.2.65**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar (`assets/chisel/blockstates/`): **35**
  red_sandstone styles; 35 item definitions, 35 item models, 96 block models named by the
  blockstates, 64 block textures named by those models, 35 loot tables (plain self-drop);
  `pillar` and `twist` are the only `axis` styles (3 variants each; checked all 35); all 35
  ids are in `mineable/pickaxe`, none in `mineable/axe`, `mineable/shovel`, `needs_stone_tool`,
  `needs_iron_tool` or `c:glass_blocks`.
- Resume-check: standing hosted green run 50714689815 on the 0.2.64 bytes; no in-flight work
  and no other live session on the port. Baseline 212 tests (the 0.2.64 hosted unit log).
- Log: `../_shared/evidence/chisel/slice65-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:1087-1121` registers the thirty-five styles in file order: array,
bevel_skeleton, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular, cracked,
cracked_bricks, cut, dent, encased_bricks, french, glyphs, jellybean, large_tile, layer,
mosaic, ornate, panel, pillar, prism, raw, road, slant, small, small_bricks, soft_bricks,
solid_bricks, tiles_medium, tiles_small, triple_bricks, twist, weaver, zag. `VanillaChisel.java`
registers `red_sandstone`, `chiseled_red_sandstone`, `cut_red_sandstone` and
`smooth_red_sandstone` first (the second row of its table, so line 13 is the first of the
four); `EzReg.java` adds `minecraft:red_sandstone` again (dropped as a duplicate,
`ChiselGroupLookup.java:141-166`) and makes `pillar`/`twist` the `PillarBlock`s. The group is
therefore `[red_sandstone, chiseled_red_sandstone, cut_red_sandstone, smooth_red_sandstone,
array, ..., zag]` (39). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-redsandstone/upstream`, deleted after the findings were recorded).

### What changed

- `src/runtime.rs`: `RED_SANDSTONE_FAMILY` (39: the four vanilla forms + the 35 styles in
  registration order) + `FAMILIES` now 64; 2 new tests (the registration order; the
  four-member vanilla walk, the array->bevel_skeleton->braid steps and the zag wrap, with a
  quartz and a sandstone cross-check and a `minecraft:netherrack` refusal). The module header
  names the family and the family-count assert says 64. One pre-existing test used
  `minecraft:red_sandstone` as its "uncarried material" fixture; it now uses
  `minecraft:obsidian` (a stale fixture, not a product change).
- `src/lib.rs`: 1 glue test (array->bevel_skeleton, vanilla red_sandstone->chiseled, the zag
  wrap); the sandstone glue test's refusal fixture moved from `minecraft:red_sandstone` to
  `minecraft:netherrack`; the header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `red_sandstone` family on template `minecraft:red_sandstone`
  (the plain vanilla base `EzReg` copies), default pickaxe (the jar lists all 35). Content
  10598 -> 10898 files (+300: 35 blockstates, 35 declarations, 35 loot tables, 35 item
  definitions, 35 item models, 96 block models and 64 block textures); 0 removed, and among
  the 10598 pre-slice files only `lang/en_us.json`, the creative tab and
  `mineable/pickaxe` changed (`slice65-pre-hashes.txt` / `slice65-post-hashes.txt` under
  `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z39 (all 35 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 73 (array -> bevel_skeleton, the four
  vanilla forms walked in order into array, the `zag` wrap to red_sandstone, quartz still
  converting, `minecraft:sandstone` staying in its own group), the `SELFTEST=redsandstone`
  inversion of phase 73, the control leg refuses `chisel:array/red_sandstone`, the
  red-sandstone loot in the counterfactual branch, PASS lines, the creative-tab assertion
  list, and a vision frame (`ctl screenshot` of `chisel:pillar/red_sandstone` into
  `$SHOT_DIR`). Phase 72's isolation line changed: `minecraft:red_sandstone` is carried now,
  so it asserts that material converts in its own group
  (`minecraft:red_sandstone -> minecraft:chiseled_red_sandstone`) instead of being left
  alone. `tools/e2e-all.sh` gains the red-sandstone selftest leg (sixty-five).
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.65, sixty-four families in the manifest text
  and descriptions.
- `README.md`, `CONTENT.md`: sixty-four families, 10898 content files, the measured carried
  counts. `RECEIPT.md`: the 0.2.65 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation or content change):
run **50722490562** (`test/github-actions-chisel` @ `03f06af`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `RED_SANDSTONE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so the
red is the new tests and nothing else. Log: `../_shared/evidence/chisel/slice65-test-red.log`;
mirrored under `../_shared/evidence/github-actions-probes/chisel/run-50722490562/`.

### The ladder (hosted, this slice)

The manual template dispatch was used because `gh-slice.sh dispatch` carries no selftest input:
`gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f selftest_name=redsandstone
-f runner_label=ubuntu-24.04`. Final run **50725472992** (`test/github-actions-chisel` @
`b104e84`), conclusion **success**.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.65` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 215 passed; 0 failed` / `EXIT:0` (baseline 212 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `cd082673...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-74a62a40f1bb built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=redsandstone | `FAIL: the chisel left chisel:bevel_skeleton/red_sandstone, expected chisel:array/red_sandstone` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z39: the red_sandstone family's variants place and read back ==
  chisel:pillar/red_sandstone[axis=x] -> chisel:pillar/red_sandstone[axis=x]
  chisel:twist/red_sandstone[axis=z] -> chisel:twist/red_sandstone[axis=z]
  chisel:pillar/red_sandstone (no properties) -> chisel:pillar/red_sandstone[axis=y]
```

```
== phase 73: the red_sandstone group (four vanilla forms) and family isolation ==
  chisel:array/red_sandstone -> chisel:bevel_skeleton/red_sandstone (chisel block items 2 -> 2)
  minecraft:red_sandstone -> minecraft:chiseled_red_sandstone
  minecraft:chiseled_red_sandstone -> minecraft:cut_red_sandstone
  minecraft:cut_red_sandstone -> minecraft:smooth_red_sandstone
  minecraft:smooth_red_sandstone -> chisel:array/red_sandstone
  chisel:zag/red_sandstone -> minecraft:red_sandstone
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  minecraft:sandstone -> minecraft:chiseled_sandstone (the neighbouring sandstone family stays in its own group)
  frame: .../e2e-shots/red-sandstone-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=redsandstone`):

```
  chisel:array/red_sandstone -> chisel:bevel_skeleton/red_sandstone (chisel block items 1 -> 1)
FAIL: the chisel left chisel:bevel_skeleton/red_sandstone, expected chisel:array/red_sandstone
EXIT:1
```

**The 0.2.64 package would fail every phase-73 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/red_sandstone`, so phase 0z39's `setblock` is refused
(the control leg prints the message such a run gets) and phase 73 cannot convert. The
`SELFTEST=redsandstone` leg is the proof the assertion is alive on the new package (it fails
there while every other phase stays green).

Vision: twenty-one frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50725472992/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new `red-sandstone-pillar.png` for
phase 0z39's `chisel:pillar/red_sandstone[axis=y]`. Verdict MATCH for all twenty-one,
recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice65-visual-verdict-50725472992.txt`, the PNGs deleted
afterwards (`SHOT_GATE=PASS frames=21`).

### Package (0.2.65)

`chisel.hmod` - **3,610,222 B**, SHA-256
`cd0826736e87699ad5d14343b68ba4bcc854d1aa38487fcbfc976ce1e1d2c109`, version-inside 0.2.65 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50725472992` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=21`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-three earlier families | **tested** - unchanged phases |
| **`red_sandstone` family, 35 variants** | **tested** - phase 0z39 (place/read back of all 35, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 73 (array -> bevel_skeleton, the four vanilla forms in order into array, the `zag` wrap, quartz cross-check, sandstone isolation); counterfactual (array loot); control refusal; `SELFTEST=redsandstone` flips phase 73 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the other **1 material family** | **not ported** - `deepslate` (35 styles); the exact jar has 65 materials |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI | unchanged verdicts from slice 3 (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.65)

> **0.2.65 - the red_sandstone family.** Slice 65 adds the thirty-five-style
> `red_sandstone` family on the plain `minecraft:red_sandstone` base `EzReg` copies, after
> the four vanilla red-sandstone forms `VanillaChisel` registers first, so the group is 39
> and the chisel walks red_sandstone -> chiseled -> cut -> smooth -> array -> ... -> zag ->
> red_sandstone. Its style list is its own (`bevel_skeleton`, not sandstone's
> `bevel_creeper`). `pillar`/`twist` keep their `axis` and default to `axis=y`. Content:
> 10898 files (+300); the jar lists all thirty-five in `mineable/pickaxe` and every loot
> table is a plain self-drop. The earlier 10598 files are untouched except lang, creative tab
> and the pickaxe tag. Version 0.2.65 (registry main head 0.2.55, 0.2.63 carried by open PR
> #3312). Same gaps: 1 material family, the sound, CTM.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 21 frame(s), sha256 5405583ad05b069eff2062fbf60529f829dd44e02e69f71e7b28443ba194ab0a c87ed64bcb57def7ddcf53d7f9ef3e04a5a3046e5cb5281bcadd608a7e32693e ef3bbd7935519dd5182bea73864d1e98343040ab6b6246cb7f121a9657335585 05ec215eb063851276db3530c0fab8f0816d23b9339bdb95a86e694e2aca4c89 4d4a8be631631a38404a59787d0fdf9f324ef0a59ef78d588a3cbf9c008c6508 005ff637360ff4271571c9f7c527fec9a696475acc4c8ca7ceea66718255fd7c 1786f83b2d92b9fcc384ad3481aafd2aab30b757d4bbc777d7dfc9882f7c4860 5acdafed8ece3cb1fdf5ffcc14857935242605202aa71c434a457180025fcac6 44fdf69fe3145a7de9c894e2d7b969602f05f1e6d0861780a1a5359d33236c29 7e1f4bac0d1707765fcd7d28bfa6d6035cfccd3134cf6b1a3e0b95ab225dc34c 376bfaa5ec3144dd388cab6341336585ccfb41eb9d177b81f5964490ac279633 0671fdee859c68679492339912bcf7dc61c2f900c74d0bcd47c24f58c8e0b5d9 e16ccbb8a8b08cfaf5b6ae6a461db62033ebf29934a981360bbbf212898e968b 41da9882654f98e8d039113533bb56d906713e5260d0db498e74da4749400f8d 108c63dba3b5d4a7d61b8e3762123739da1113dd10bc72da6d2d83b7ccc950cc 2f80360dec661d8b872a81b73ea88999c71ca479e2fd64e758456bf04236d1d0 7d7f0e959ce25b75c2582679da2fdacc940207f1ee5745a195c3cf8804a03965 56b522396eb682c5e9a0d644086b2542d5a3c932aba213a1a72b05c1e9c286a2 e8616273c7235857d22bbb029e55bf099ff0fc67a436f257745dca9877a082d9 e4e69dc332bf02dad771f74f3d44c1c6194bc91d857e5ff71437bf750f19a670 1706c494ac9818ab0c6022aecfc827affec8cee3abc230bf1cd4f8e8c3f0ee01, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50725472992; manual template dispatch on the author repo's GitHub Actions workflow, runner_label=ubuntu-24.04, after the push-triggered twin 50725444262 was cancelled by the workflow concurrency group; no route probe was run because gh-slice.sh dispatch carries no selftest input); single backend: no other backend tried

## Next slice

- Family: `deepslate` (35 styles; the exact jar's last material). It is not a plain carry:
  `VanillaChisel` registers seven vanilla deepslate forms (`deepslate`, `polished_deepslate`,
  `deepslate_bricks`, `cracked_deepslate_bricks`, `deepslate_tiles`, `cracked_deepslate_tiles`,
  `chiseled_deepslate`) into the group before the styles, so the group is 7 + 35 = 42, and its
  style list is its own. Tier fit: the same `data` carry + existing logic walk. Re-derive at
  the gate: the jar's 35 deepslate blockstates, which styles are `PillarBlock`s, and every
  style's tag membership.
- In-game assertion that would prove it: `ctl` places `chisel:array/deepslate`, digs it with
  the chisel and reads back the registration order's next style by id (re-derive it at the
  gate), walks `minecraft:deepslate` -> `minecraft:polished_deepslate` ->
  `minecraft:deepslate_bricks` -> `minecraft:cracked_deepslate_bricks` ->
  `minecraft:deepslate_tiles` -> `minecraft:cracked_deepslate_tiles` ->
  `minecraft:chiseled_deepslate` -> `chisel:array/deepslate`, the last style wraps back to
  `minecraft:deepslate`, with the `SELFTEST=deepslate` leg flipping the array->next
  expectation to `EXIT:1`.

## Slice 66 - the deepslate family (0.2.66)

### Gate (this slice)

- Scoped goal: the tail `## Next slice` of slice 65, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice66-gate.log`: `deepslate` (35 styles; the exact jar's last
  material). `VanillaChisel` registers seven vanilla deepslate forms first, so the group is
  7 + 35 = 42.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.65 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,610,222 B sha `cd082673...` (= the 0.2.65 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55**; PR **#3312** (`Update chisel 0.2.64`,
  branch `submit/chisel-0.2.56`) is **OPEN, not merged**; no other open chisel PR; the
  branch's newest record is 0.2.64, so **0.2.65 (delivered locally) and 0.2.66 are unused**;
  this slice is **0.2.66**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar (`assets/chisel/blockstates/`): **35**
  deepslate styles (array, braid, chaotic_bricks, chaotic_medium, chaotic_small, circular,
  cracked, cracked_bricks, cut, dent, encased_bricks, french, jellybean, large_tile,
  largeornate, layer, mosaic, ornate, panel, pillar, poison, prism, raw, road, slant,
  small_bricks, soft_bricks, solid_bricks, sunken, tiles_medium, tiles_small, triple_bricks,
  twist, weaver, zag); 35 item definitions, 35 item models, 35 loot tables (plain self-drop),
  35 block textures, 60 block models named by the blockstates, 63 textures named by them;
  `pillar` and `twist` are the only `axis` styles (3 variants each; checked all 35); all 35
  ids are in `mineable/pickaxe`, none in `mineable/axe`, `mineable/shovel`,
  `needs_stone_tool`, `needs_iron_tool` or `c:glass_blocks`.
- Resume-check: standing hosted green run 50725472992 on the 0.2.65 bytes; no in-flight work
  and no other live session on the port. Baseline 215 tests (the 0.2.65 hosted unit log).
- Log: `../_shared/evidence/chisel/slice66-gate.log`.

### The family (upstream cites)

`GeneratedRegister.java:332-366` registers the thirty-five styles in file order (the list
above). `VanillaChisel.java:25` registers `deepslate`, `polished_deepslate`,
`deepslate_bricks`, `cracked_deepslate_bricks`, `deepslate_tiles`, `cracked_deepslate_tiles`
and `chiseled_deepslate` first; `EzReg.java` adds `minecraft:deepslate` again (dropped as a
duplicate, `ChiselGroupLookup.java:141-166`) and makes `pillar`/`twist` the `PillarBlock`s.
The group is therefore `[deepslate, polished_deepslate, deepslate_bricks,
cracked_deepslate_bricks, deepslate_tiles, cracked_deepslate_tiles, chiseled_deepslate,
array, ..., zag]` (42). Read at tag `1.21.1-2.0.1`
(`b399d0f218acae743321d64604fb378c6c7b791c`) from a shallow scratch clone
(`/tmp/opencode/chisel-deepslate/upstream`, deleted after the findings were recorded).
`EzReg.Reg` copies `Blocks.DEEPSLATE` for every deepslate style; vanilla `minecraft:deepslate`
is a `RotatedPillarBlock` (axis, default y, hardness 3.0) while the plain forms are plain
`Block`s, which is why the plain styles are declared on a plain template with hardness 3.0.

### What changed

- `src/runtime.rs`: `DEEPSLATE_FAMILY` (42: the seven vanilla forms + the 35 styles in
  registration order) + `FAMILIES` now 65; 2 new tests (the registration order; the
  seven-member vanilla walk, the array->braid step and the zag wrap, with a quartz
  cross-check and a `minecraft:netherrack` refusal). The module header names the family and
  the family-count assert says 65.
- `src/lib.rs`: 1 glue test (array->braid, chiseled_deepslate->array, the zag wrap); the
  header names the family. `dig()` unchanged.
- `tools/gen_content.py`: the `deepslate` family on the plain `minecraft:cobbled_deepslate`
  template with `properties.hardness` 3.0 (the base `EzReg` copies is DEEPSLATE, 3.0;
  cobbled is 3.5) and `axis_template="minecraft:deepslate"` for `pillar`/`twist` (the
  template is itself a pillar, so those two keep its `axis` and default `y` and declare no
  second property). The `Family` record gained `axis_template`/`plain_properties`, and
  `block_declaration` writes them. Content 10898 -> 11196 files (+298: 35 blockstates,
  35 declarations, 35 loot tables, 35 item definitions, 35 item models, 60 block models and
  63 block textures); 0 removed, and among the 10898 pre-slice files only `lang/en_us.json`,
  the creative tab and `mineable/pickaxe` changed (`slice66-pre-hashes.txt` /
  `slice66-post-hashes.txt` under `../_shared/evidence/chisel/`).
- `tools/e2e.sh`: phase 0z40 (all 35 styles place/read back, the pillar's and twist's axis
  bindings and the pillar's default `axis=y`), phase 74 (array -> braid, the seven vanilla
  forms walked in order into array, the `zag` wrap to deepslate, quartz still converting,
  sandstone staying in its own group), the `SELFTEST=deepslate` inversion of phase 74, the
  control leg refuses `chisel:array/deepslate`, the deepslate loot in the counterfactual
  branch, PASS lines, the creative-tab assertion list, and a vision frame
  (`ctl screenshot` of `chisel:pillar/deepslate` into `$SHOT_DIR`).
  `tools/e2e-all.sh` gains the deepslate selftest leg.
- `horizon-mod.toml` / `Cargo.toml`: version 0.2.66, sixty-five families in the manifest text
  and descriptions (all 65 material families carried).
- `README.md`, `CONTENT.md`: sixty-five families, 11196 content files, the measured carried
  counts. `RECEIPT.md`: the 0.2.66 receipt.

### Red first (hosted)

Tests-only branch commit (the const missing; no implementation or content change):
run **50732440448** (`test/github-actions-chisel` @ `cead00c`, push-triggered), conclusion
**failure**; `fmt.log` is `EXIT:0` and `unit.log` reads

```
error[E0425]: cannot find value `DEEPSLATE_FAMILY` in this scope
EXIT:101
```

and the e2e job was skipped (the template gates it on the ladder with `needs: ladder`), so
the red is the new test and nothing else. Log:
`../_shared/evidence/chisel/slice66-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50732440448/`.

### The ladder (hosted, this slice)

The manual template dispatch was used because `gh-slice.sh dispatch` carries no selftest
input: `gh workflow run test-pipeline.yml --ref test/github-actions-chisel -f
selftest_name=deepslate -f runner_label=ubuntu-24.04`. Final run **50734476864**
(`test/github-actions-chisel` @ `c29ce63`), conclusion **success**. It was queued ~87 min
behind a saturated GitHub queue (45+ queued runs); the route probe answered
`ROUTE_BACKEND=github` (Cloudflare ineligible, Sengi credits-exhausted, Groundbox
quota-exhausted, CircleCI token suspended), so there was no alternative backend and the run
stayed queued.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Checking horizon-chisel v0.2.66` / `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 218 passed; 0 failed` / `EXIT:0` (baseline 215 + 2 runtime + 1 glue) |
| package build x2 | `EXIT:0`, `BUILD_CMP=identical` (both `33497c64...`) |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-0daad59f77c7 built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` (the control leg runs inside the same leg) |
| e2e inverted SELFTEST=deepslate | `FAIL: the chisel left chisel:braid/deepslate, expected chisel:array/deepslate` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 0z40: the deepslate family's variants place and read back ==
  chisel:pillar/deepslate[axis=x] -> chisel:pillar/deepslate[axis=x]
  chisel:twist/deepslate[axis=z] -> chisel:twist/deepslate[axis=z]
  chisel:pillar/deepslate (no properties) -> chisel:pillar/deepslate[axis=y]
```

```
== phase 74: the deepslate group (seven vanilla forms) and family isolation ==
  chisel:array/deepslate -> chisel:braid/deepslate (chisel block items 2 -> 2)
  minecraft:deepslate -> minecraft:polished_deepslate
  minecraft:polished_deepslate -> minecraft:deepslate_bricks
  minecraft:deepslate_bricks -> minecraft:cracked_deepslate_bricks
  minecraft:cracked_deepslate_bricks -> minecraft:deepslate_tiles
  minecraft:deepslate_tiles -> minecraft:cracked_deepslate_tiles
  minecraft:cracked_deepslate_tiles -> minecraft:chiseled_deepslate
  minecraft:chiseled_deepslate -> chisel:array/deepslate
  chisel:zag/deepslate -> minecraft:deepslate
  minecraft:quartz_block -> minecraft:chiseled_quartz_block (the other family still converts)
  minecraft:sandstone -> minecraft:chiseled_sandstone (the neighbouring sandstone family stays in its own group)
  frame: .../e2e-shots/deepslate-pillar.png ({"height":720,"ok":true,"width":1280})
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=deepslate`):

```
  chisel:array/deepslate -> chisel:braid/deepslate (chisel block items 1 -> 1)
FAIL: the chisel left chisel:braid/deepslate, expected chisel:array/deepslate
EXIT:1
```

**The 0.2.65 package would fail every phase-74 assertion, by construction** (not re-run
against it): it carries no `chisel:*_/deepslate`, so phase 0z40's `setblock` is refused
(the control leg prints the message such a run gets) and phase 74 cannot convert. The
`SELFTEST=deepslate` leg is the proof the assertion is alive on the new package (it fails
there while every other phase stays green).

Vision: twenty-two frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-50734476864/`, every one read open against its phase's
parsed read-back - each shows its family's block with the carried pillar texture and the
right hue, no missing-texture placeholder - including the new `deepslate-pillar.png` for
phase 0z40's `chisel:pillar/deepslate[axis=y]`. Verdict MATCH for all twenty-two, recorded
with the sha256 hashes in
`../_shared/evidence/chisel/slice66-visual-verdict-50734476864.txt`, the PNGs deleted
afterwards (`SHOT_GATE=PASS frames=22`).

### Package (0.2.66)

`chisel.hmod` - **3,699,552 B**, SHA-256
`33497c646e55b9a39cb6949476a046368fe53b22780ce79d482ab01ec6d970d5`, version-inside 0.2.66 at
pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from the
`hmod-package-50734476864` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both
builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `SHOT_GATE=PASS frames=22`;
`package-deployed.txt` records the same sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-four earlier families | **tested** - unchanged phases |
| **`deepslate` family, 35 variants** | **tested** - phase 0z40 (place/read back of all 35, the pillar's and twist's `axis` bindings, the default `axis=y`), phase 74 (array -> braid, the seven vanilla forms in order into array, the `zag` wrap, quartz cross-check, sandstone isolation); counterfactual (array loot); control refusal; `SELFTEST=deepslate` flips phase 74 |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| every material family (65) | **carried** - none left unported |
| the creative tab | **harness only** - asserted when the build writes `creative-inventory.json`; this build does not (recorded skip line), so no claim |
| sound / CTM / translations / custom GUI / tool tags | unchanged verdicts from earlier slices (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI, only `mineable/pickaxe` carried) |

### Changelog (0.2.66)

> **0.2.66 - the deepslate family.** Slice 66 adds the thirty-five-style `deepslate` family,
> after the seven vanilla deepslate forms `VanillaChisel` registers first, so the group is 42
> and the chisel walks deepslate -> polished -> bricks -> cracked bricks -> tiles -> cracked
> tiles -> chiseled -> array -> ... -> zag -> deepslate. `pillar`/`twist` are pillars (axis,
> default y); the plain styles keep DEEPSLATE's hardness 3.0 on a plain template. Content:
> 11196 files (+298); all 35 styles are in `mineable/pickaxe` and every loot table is a
> plain self-drop. The earlier 10898 files are untouched except lang, creative tab and the
> pickaxe tag. Version 0.2.66 (registry main head 0.2.55, 0.2.64 carried by open PR #3312).
> Every material family of the jar is now carried; the remaining gaps are the sound, CTM,
> translations, tools tags and the GUI, as recorded.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 22 frame(s), sha256 718a5450829ca67ebcb510fd6bb032a8a04f9d2719161edb79dd9f4f69f2f7ba 0f680518d092edea76e7b44c1cf0ebccd3c23be4508e013f608cb08b651d94ad 6c83a9c09000bfb870860bc9b879ae879e0e9c7050ba87e30407d20864af3c4c 5d106bcc98ffe5fe9009e03561afc1b5f80cd372e0f4c6581e6fe56c95d715d6 4138dedcae5fc59d786486da48280b50e54d8175a11ee8e3cfa83fbc74491524 462e47521b4deef93d0b50acf13d3f4515911610ac9b438dc92bd42cfdb08a69 207aef723311710b1170eaaead7d3c1189617f4995262477c53f2062a1e4dd60 32ba7a830eb5f474abcef418f03944efb5ea66d207bbdf9d66e7a12e187ea708 014771f4073e25aff5dd4773123f785e95e43adc2c0976a277bb91219ad75f40 5dcbd3aac4462c2776c7570aa1ceb6bfa868fcaeb0a175fe0f0bf8fa85ffb0d0 73c3ad8d5852d236851b27c8a3f19b0f68fc5b6d9c328a722959be833dc7f194 d3a32da644f2f0292d7837395481761c13b6922fbdfbb8950cf74327db0c91be 2885db933ea30dbf52303f0d80e11a32faa01ed326b42c8b7be0df48c70b1369 309b2a94a431b6748f9295002b0e4b0ab3c4f557b843f18c809235e5303071ec fe029ed254d4075f8f9ffb6e0b54e4e0414c3fb00cf581afdfea94f5799578ab 8cc5f500e933b3c17557f197a80ea61d9dcc9b2e15a89a100e30ae5bf88cd11b 81e81acaa0cc1fbbcf9ea6ec126d9a46dbc85e2d61b00625a3275f79adc19f95 1b410e905a42d37628237d97b08bc6375cb75727c273d8b25b6da4a26b9bc6f4 930aaefcc4f9d950630e045483c568eaa19bbcbbc0ee4f3a7f48acf73a0637b0 37c8e2cf431c015da0872269dbb90d081944307a69296e128af88b4d4be565b1 8197e257a82677fd13baa97679e077c167329c45c42d0fdd8a56728635eaf721 3196eefc8ebeb64fafad75def335dbe5ce53b1690b06c51059bd363bcb89619d, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=50734476864; manual template dispatch on the author repo's GitHub Actions workflow, runner_label=ubuntu-24.04, because gh-slice.sh dispatch carries no selftest input; the route probe answered ROUTE_BACKEND=github with Cloudflare ineligible, Sengi credits-exhausted, Groundbox quota-exhausted and CircleCI token suspended, so the run stayed in the GitHub queue); single backend: no other backend tried

## Next slice

- Family: the remaining tool-tag carry (all 65 material families are now carried): the jar's
  `mineable/axe` (97 chisel ids), `mineable/shovel` (12), `needs_stone_tool` (24),
  `needs_iron_tool` (40) and `c/tags/block/glass_blocks` (18) tags are still not carried - only
  `mineable/pickaxe` is. It is a data carry with one in-game assertion per tag.
- In-game assertion that would prove it: `ctl` places a dirt style listed in
  `mineable/shovel`, mines it with a wooden shovel and asserts it drops itself (today the
  shovel tag is absent, so the block is mined by the pickaxe rule only); places
  `chisel:brick/iron_block` (listed in `needs_stone_tool`), mines it with a wooden pickaxe
  and asserts it drops nothing, then with a stone pickaxe and asserts one drop; places a
  glass style listed in `c:glass_blocks` and asserts the tag is readable; with a
  `SELFTEST=tooltags` leg flipping one expectation to `EXIT:1`.


## Slice 75 - the jar's remaining tool tags (0.2.67)

### Gate (this slice)

- Scoped goal: slice 66's tail `## Next slice`, quoted verbatim at the top of
  `../_shared/evidence/chisel/slice75-gate.log`: the remaining tool-tag carry - the jar's
  `mineable/axe` (97 chisel ids), `mineable/shovel` (12), `needs_stone_tool` (24),
  `needs_iron_tool` (40) and `c/tags/block/glass_blocks` (18) tags, only `mineable/pickaxe`
  carried.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.66 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,699,552 B sha `33497c64...` (= the 0.2.66 record) -> **no recut** (already at pin).
- Merge state: registry `main` entry head **0.2.55** (read via
  `gh api .../mods/chisel.toml?ref=main`); PR **#3312** (`Update chisel 0.2.66`, branch
  `submit/chisel-0.2.56`) is **OPEN, not merged** (`gh pr view 3312 --json
  state,mergedAt` -> `mergedAt: null`); no other open chisel PR; the branch's newest
  record is 0.2.66, so **0.2.67 is unused**; author repo `AdLf0208/chisel_reborn` PUBLIC.
- Jar census re-derived at the gate from the exact jar (all five files, every id a carried
  block): axe **97**, shovel **12**, `needs_stone_tool` **24**, `needs_iron_tool` **40**,
  `c:glass_blocks` **18**; `mineable/pickaxe` was already carried (**1121**).
- Resume-check: standing hosted green run 50734476864 on the 0.2.66 bytes; no in-flight
  work and no other live session on the port. Baseline 218 tests (the 0.2.66 hosted unit log).
- Log: `../_shared/evidence/chisel/slice75-gate.log`.

### The tags (jar cites and what reads them)

- The five files are the jar's own (`data/minecraft/tags/block/mineable/{axe,shovel}.json`,
  `data/minecraft/tags/block/needs_{stone,iron}_tool.json`,
  `data/c/tags/block/glass_blocks.json`). Each is carried in the jar's order with
  `replace: false`, so it adds to the vanilla/convention tag; every one of the 191 entries is
  a block this port carries (the generator refuses any other).
- What reads them: `mineable/*` is the tool's speed and harvest set - the prepared root's
  `items.json` gives the wooden pickaxe the rules
  `[{"blocks":"#minecraft:incorrect_for_wooden_tool","correct_for_drops":false},
  {"blocks":"#minecraft:mineable/pickaxe","speed":2.0,"correct_for_drops":true}]`, and
  `incorrect_for_wooden_tool` is the vanilla nested tag
  `[#needs_diamond_tool, #needs_iron_tool, #needs_stone_tool]`. So carrying `needs_stone_tool`
  is what makes a wooden pickaxe refuse a drop on an iron-block style; `needs_iron_tool`
  does the same for a stone pickaxe on a diamond-block style.
- Per tag, the jar's set is exactly (cross-checked against the family tables):
  shovel = the 12 dirt styles; axe = the 7 planks families' 98 styles minus
  `braid/acacia_planks` (which the jar puts in `mineable/pickaxe` instead); `needs_stone_tool`
  = the 15 iron-block + 9 lapis-block styles; `needs_iron_tool` = the 12 diamond-block +
  14 emerald-block + 14 gold-block styles; `c:glass_blocks` = 18 of the 19 glass styles (the
  jar's tag omits `dungeon/glass`). No upstream defect: every listed id is registered.

### What changed

- `tools/gen_content.py`: a `TOOL_TAGS` table (the five paths) and `tool_tag(jar, name,
  carried)` - the jar's list in its order, refused if it names an uncarried id. `main()`
  also cross-checks the generated `mineable/pickaxe` against the jar's own list (the oracle
  for the family `pickaxe` flags). Regeneration: 11196 -> **11201** files (+5: the five tag
  files); `slice75-pre/post-hashes.txt` show **0** changed pre-slice files (the pickaxe tag is
  byte-identical).
- `src/runtime.rs`: the tag tests (6), written first and watched red - `tag_values` reads a
  carried tag file from `CARGO_MANIFEST_DIR`, and each test pins one tag to its family-derived
  set with the jar's exact count; `every_tag_entry_names_a_carried_block` closes the census.
  The family tables and the 218 earlier tests are untouched.
- `tools/e2e.sh`: phase 75 (tag predicates for shovel vs pickaxe on a dirt style), 75b (a
  wooden shovel mines the dirt style and it drops itself), 75c (iron-block style:
  `needs_stone_tool` yes / `needs_iron_tool` no; a wooden pickaxe leaves the block and drops
  nothing, a stone pickaxe drops one), 75d (diamond-block style: a stone pickaxe leaves it,
  an iron pickaxe drops one), 75e (`c:glass_blocks` readable for `thin/glass`, absent for
  `dungeon/glass`), `SELFTEST=tooltags` flips the shovel membership, one vision frame
  (`iron-block-brick.png`), the PASS clauses. `tools/e2e-all.sh` gains the tooltags leg.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.67**. `README.md` and `CONTENT.md`: the six
  carried tags and 11201 content files.

### Red first (hosted)

Run **50755234238** (`test/github-actions-chisel` @ `55426a1`, push-triggered), conclusion
**failure**: `fmt.log` `EXIT:0`, `unit.log` `test result: FAILED. 218 passed; 6 failed` with
every failure `the carried tag ... is missing: No such file or directory (os error 2)`,
`EXIT:101`, and the e2e job skipped by the `needs: ladder` gate. Log:
`../_shared/evidence/chisel/slice75-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50755234238/`.
Two earlier red pushes were defects of mine, fixed and re-run before this record: run
50749110954 (`E0277: &&[&str] is not an iterator` - the carried-id set's iterator) and run
50753675224 (`cargo fmt --check` diff in the new test).

### The ladder (hosted, this slice)

Green run **50782738295** (`test/github-actions-chisel`, workflow_dispatch with
`selftest_name=tooltags` and `runner_label=ubuntu-24.04`), conclusion **success**:
ladder **success**, e2e **success**. The route probe before dispatch answered
`ROUTE_BACKEND=github` (Cloudflare ineligible - platform boundary; Sengi credits-exhausted;
Groundbox quota-exhausted; CircleCI token suspended), so the run queued on GitHub.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 224 passed; 0 failed` / `EXIT:0` (baseline 218 + 6) |
| package build x2 | `BUILD_CMP=identical`, both `c909462d...` / `EXIT:0` |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-... built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=tooltags | `FAIL: a dirt style: expected #minecraft:mineable/shovel membership 0, got 1` + `EXIT:1` |

Two earlier green-candidate runs had a green ladder (the package was built and deployed) and
a red e2e at phase 75, both harness defects fixed here: run 50766661017 failed
`FAIL: 1: expected ... membership a dirt style, got 1` (the helper's label and expected
argument swapped), run 50774537961 failed `FAIL: cannot select the wooden shovel` (a `give`
needs a tick before `select`; the waits were added).

### Hosted proof

Exact lines from the default leg (`e2e-hosted-50782738295.log`):

```
== phase 75: the jar's tool tags are carried ==
  a dirt style: #minecraft:mineable/shovel at 0 100 -1 -> marker minecraft:redstone_block (member=1, expected 1; reply {"chat":["Changed the block at 5, 100, 5"],"ok":true})
  a dirt style: #minecraft:mineable/pickaxe at 0 100 -1 -> marker minecraft:air (member=0, expected 0; reply {"chat":[],"ok":true})
== phase 75b: a wooden shovel mines a dirt style and it drops itself ==
  chisel:bricks/dirt with the wooden shovel: minecraft:air (dropped 1)
== phase 75c: needs_stone_tool keeps a wooden pickaxe from dropping an iron-block style ==
  an iron-block style: #minecraft:needs_stone_tool at 0 100 -1 -> marker minecraft:redstone_block (member=1, expected 1; ...)
  an iron-block style: #minecraft:needs_iron_tool at 0 100 -1 -> marker minecraft:air (member=0, expected 0; ...)
  chisel:brick/iron_block with the wooden pickaxe: chisel:brick/iron_block (dropped 0)
  chisel:brick/iron_block with the stone pickaxe: minecraft:air (dropped 1)
== phase 75d: needs_iron_tool keeps a stone pickaxe from dropping a diamond-block style ==
  a diamond-block style: #minecraft:needs_iron_tool at 0 100 -1 -> marker minecraft:redstone_block (member=1, expected 1; ...)
  a diamond-block style: #minecraft:needs_stone_tool at 0 100 -1 -> marker minecraft:air (member=0, expected 0; ...)
  chisel:bismuth/diamond_block with the stone pickaxe: chisel:bismuth/diamond_block (dropped 0)
  chisel:bismuth/diamond_block with the iron pickaxe: minecraft:air (dropped 1)
== phase 75e: the c:glass_blocks tag is readable ==
  a glass style: #c:glass_blocks at 0 100 -1 -> marker minecraft:redstone_block (member=1, expected 1; ...)
  the one glass style the jar's tag omits: #c:glass_blocks at 0 100 -1 -> marker minecraft:air (member=0, expected 0; ...)
```

The tag predicate is made observable by `execute if block ... run setblock 5 100 5
minecraft:redstone_block` and read back - a non-member (or an unknown tag) writes no marker.
The inverted leg (`e2e-hosted-selftest-50782738295.log`):

```
(selftest: must fail) asserting a dirt style is not in mineable/shovel)
FAIL: a dirt style: expected #minecraft:mineable/shovel membership 0, got 1
EXIT:1
```

**The 0.2.66 package fails every phase-75 tag assertion, by construction** (not re-run
against it): its `mineable/shovel` names no chisel dirt and it carries no `needs_*` or
`c:glass_blocks` tag, so the positive predicates write no marker and the wooden pickaxe would
harvest the iron style. The `SELFTEST=tooltags` leg is the proof the flippped assertion is
alive on the new package.

### Vision

Twenty-three frames captured in the default leg (`SHOT_GATE=PASS run=50782738295 mod=chisel
frames=23`) and mirrored to `../_shared/evidence/chisel/shots-50782738295/`; every one
read open against its phase's parsed read-back - each shows its family's block with the
carried texture and the right hue, no missing-texture placeholder - including the new
`iron-block-brick.png` for phase 75c's `chisel:brick/iron_block`. Verdict MATCH for all
twenty-three, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice75-visual-verdict-50782738295.txt`, the PNGs deleted
afterwards.

### Package (0.2.67)

`chisel.hmod` - **3,703,404 B**, SHA-256
`c909462d5b235fb345673a316a782b15eae6aedeb7226238fc71ad3264f547de`, **11209 entries**,
version-inside 0.2.67 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror`
from the `hmod-package-50782738295` artifact (`package-manifest.txt`: `BUILD_CMP=identical`,
both builds that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same
sha/size).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| **`mineable/axe` (97), `mineable/shovel` (12), `needs_stone_tool` (24), `needs_iron_tool` (40), `c:glass_blocks` (18)** | **tested** - phase 75/75b/75c/75d/75e: the tag predicates on a member and a non-member each, the shovel drop, and the two pickaxe-tier drop differentials; `SELFTEST=tooltags` flips the shovel expectation |
| `mineable/pickaxe` (1121) | **tested** - the counterfactual leg mines with a pickaxe (unchanged) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the creative tab | **harness only** - the build writes no `creative-inventory.json` (recorded skip line) |
| sound / CTM / translations / custom GUI | unchanged verdicts (`blocked(native_play_sound...)`, no CTM loader, `en_us` only, GUI mapped to bundle UI) |

### Changelog (0.2.67)

> **0.2.67 - the jar's remaining tool tags.** Slice 75 carries the five block tags the port
> still lacked - `mineable/axe` (97 ids), `mineable/shovel` (12), `needs_stone_tool` (24),
> `needs_iron_tool` (40) and `c:glass_blocks` (18) - beside the already carried
> `mineable/pickaxe`, all `replace: false` and every id a carried block (11201 content files,
> +5; the pre-slice 11196 byte-identical). A dirt style is now in the shovel tag, iron-block
> styles need a stone pickaxe and diamond/emerald/gold styles an iron one to drop, and
> `c:glass_blocks` lists 18 of the 19 glass styles. Six tag-data tests were written first and
> watched fail (218 -> 224). Version 0.2.67 (registry main head 0.2.55, the 0.2.66 PR #3312
> still open); pin unchanged at `7ec3f5b`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 23 frame(s), sha256 c6a6172514d9429835ac02b39e0029ddd4b37b51f8542a10299e71f4784f5512 1963dd2d2bc2632dc94ac3171fb9f803fe4685e7e6e84fcbf1f175b9d9915724 a395a78bd23f5a420ffdd5a589b6ed5ead9f90c0b01403ae8b3df1a7c8e35bfc 54685033cf1cd032f9cf572e66fedf1e7e64753290d81692a9fb2885e1f2713a 3c0f100ea120291e7b0a300520e1d42b15abc4acf3e8546de119ae551566ba04 643bfad0cdce44293c29234a986dcc2a59e6c990799bf61caf7779c4ee6052a6 79503249e33842711ea40c64b5d04db6d3eb56136efb4474fd52fdd56a6ab04f 96b6c6809ca5caa98620ca2a2368657d69545043fa3ce4c088f7d5748addea7b ecac3d262aaba8bd6f502cc34b6c2d7704e51de4d3c4e97efce534d25571d30e bfd462d5e0283ef988dd2c5db33ad1afa8663ea8f4db087253c418f966ecce58 8b976a6a625c86eb5359e8227e132d0c4b49f3c56d627f5379dd88e1bb17b738 2869fcfef84501f183bd5762ae12a0dc2b32692d62a01c65550fdbfdf114e19a 92018da95103edfcbdc7045ae56f38b2b494d033e97844463c36a3e74696604c 61b5b197f432d73f6518d53c8444493e968a55d52abe97084d1e0028cf8f2ab4 0255835087f3e092617a00c8302307673a15389ebce515d10e7e68b2cfd47cb1 4b9d515e8d80a344f1f4af1824d73292eba01ffeb67b3d953e0280c3d67f2b8e 9b03b7ca205838968e8c1f9cc7269599b3070b828757ae589b96ee4dc21d9272 de49fe119daa9b06528a1c1202cc4b15a43dfe190478e70cdffd4786abf1e316 09dc02bddb080ce34648c65ad2fda671f8416df4cf73b19f465ad578ba00fb1f a6ca99bb711069d331b32cc5649c115ac6f8c23988ed11c1c11706586f1bccf9 ac9b089295b5467289a6d63e02b520a6922b257cf461ca8e80a3a38c200249cc 20371affdbdf32b410c606bc76501584ecb77ef148c1d19955f74dc561880cb4 eec8ffd634f39e7ed45efb6f350ea04c3115bf8a38549cba5a6f905661465ab4, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full; the route probe before dispatch answered ROUTE_BACKEND=github, and the run was a manual workflow_dispatch on AdLf0208/chisel_reborn test/github-actions-chisel with selftest_name=tooltags, run 50782738295); single backend: no other backend tried (Cloudflare ineligible, Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token suspended at the probe)

## Next slice

- Family: the remaining translations - the jar's `ru_ru` and `zh_cn` lang files are the only
  carried-able data the port still lacks (the sound is `blocked(native_play_sound...)`, CTM
  has no loader, the GUI is mapped to the bundle UI, and every tool tag is now carried).
- In-game assertion that would prove it: `ctl` opens the language options
  (`ctl options language`), clicks the Russian entry, then runs `give @s chisel:array/andesite`
  and asserts the chat reply carries the jar's `ru_ru` block name (and the English one before
  the switch), with a `SELFTEST=translations` leg flipping that expectation to `EXIT:1`.

## Slice 76 - the jar's translations (es_mx), 0.2.68

### Gate (this slice)

- Scoped goal: slice 75's tail `## Next slice`, quoted verbatim: "the remaining translations -
  the jar's `ru_ru` and `zh_cn` lang files are the only carried-able data the port still lacks".
  **The exact jar disagrees**: `assets/chisel/lang/` in `chisel-neoforge-2.0.1+mc1.21.1.jar`
  holds `en_us.json` (173,494 B, 2,774 keys) and `es_mx.json` (91,546 B, 1,390 keys) - there is
  no `ru_ru` and no `zh_cn` (FINDINGS.md §1's "3 | en_us (2,773 lines), ru_ru, zh_cn" was wrong
  against the artefact). The jar wins over the catalogue (AGENTS.md), so this slice carries the
  jar's one remaining translation, `es_mx`.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; continuation slice).
- Manifest at gate: 0.2.67 at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  3,703,404 B sha `c909462d...f547de` (= the 0.2.67 bytes queued on PR #3312). Registry `main`
  head **0.2.55**; PR **#3312** (`Update chisel 0.2.66`, branch `submit/chisel-0.2.56`) **OPEN,
  not merged**, carrying 0.2.66 and 0.2.67 -> bump **0.2.68 verified unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Resume-check: standing hosted green run 50782738295 on the 0.2.67 bytes; no in-flight work and
  no other live session on the port. Baseline 224 tests (the 0.2.67 hosted unit log).
- Log: `../_shared/evidence/chisel/slice76-gate.log`.

### The family (jar cites)

- The jar ships two lang files: `en_us.json` and `es_mx.json` (no `ru_ru`, no `zh_cn`, no other
  locale).
- `es_mx` declares block names under dotted keys - `block.chisel.<style>.<material>` - and every
  one of the port's 1,293 carried styles has one there (e.g. `block.chisel.array.andesite` =
  "Formación Andesita"). It has 1,390 keys: 1,384 block styles (91 of them styles this port does
  not carry, which are not carried here either) and the chisel's general keys
  (`item.chisel.chisel` = "Cincel", `gui.chisel.chisel`, `itemGroup.chisel.chisel`).
- A block's name key at this pin is derived from its id (`format!("block.{}", name.replace(':',
  "."))`, `game/commands.rs:1360`; the tooltip tries `item.<ns>.<path>` then `block.<ns>.<path>`),
  so the slash spelling is what the game asks for - D1 applies to `es_mx` too: its one declared
  spelling per style is carried as all four keys.

### What changed

- `tools/gen_content.py`: `lang(jar, code, source_key)` (was `lang(jar)`, en_us only) carries any
  of the jar's lang files through the D1 normalisation: a style's declared name becomes
  `item.chisel.<style>.<material>`, `item.chisel.<style>/<material>`,
  `block.chisel.<style>.<material>` and `block.chisel.<style>/<material>`, plus the chisel's three
  general keys; it fails loudly on a missing input. `en_us` keeps its source spelling `item`,
  `es_mx` uses `block`. The jar inventory list now requires `assets/chisel/lang/es_mx.json`.
- Regeneration: 11201 -> **11202** content files (+1: `assets/chisel/lang/es_mx.json`, 5,175
  keys, 357,959 B). `slice76-pre-hashes.txt` / `slice76-post-hashes.txt`: the only difference is
  the added file - `en_us.json` and every other carried file byte-identical.
- `src/runtime.rs`: `lang_values()` (a line parser, the `tag_values` shape) and 2 tests:
  `the_spanish_lang_declares_every_key_the_english_one_does` (equal key sets) and
  `the_spanish_lang_translates_a_carried_block_name` (pinned `block.chisel.array/andesite` and
  `item.chisel.array/andesite` = "Formación Andesita" against the English "Array Andesite", and
  `itemGroup.chisel.chisel` = "Cincel"). The 224 earlier tests are untouched.
- `tools/e2e.sh`: `SELFTEST=translations` flips `EXPECT_ES_NAME`; phase 76 gives
  `chisel:array/andesite` in en_us (the reply names "Array Andesite"), switches the language with
  `ctl options-set lang es_mx` (the game's own `load_language` path), asserts `options-get lang`
  reads `es_mx`, gives it again (the reply names "Formación Andesita"), takes one frame, and
  switches back to en_us. `tools/e2e-all.sh` gains the sixty-ninth leg.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.68**. `README.md` and `CONTENT.md`: the two
  lang files, 11202 content files. `RECEIPT.md`: the 0.2.68 receipt.

### The language switch: the GUI row is blocked

The brief asked for `ctl options language` and a click on a language row. That route is
`blocked(no-language-row-in-ctl-ui)` at this pin - measured in this campaign on
`repeatable_trial_vaults` (runs 50539047537/50541885079: the language page's rows are
`Kind::Row`, which `ctl screen` never lists, and the search filter keeps the row outside the
viewport). Phase 76 switches through `ctl options-set lang`, which applies exactly as the options
screen does (`options.rs` `"lang" => self.load_language(...)`), and the parsed read-back proves
the switch.

### Red first (hosted)

Run **50803887909** (`test/github-actions-chisel` @ `86d2c1e`, push-triggered), conclusion
**failure**: `fmt.log` `EXIT:0`, `unit.log` `test result: FAILED. 224 passed; 2 failed`, both new
tests panicking at `src/runtime.rs:6033` with `the carried lang assets/chisel/lang/es_mx.json is
missing: No such file or directory (os error 2)`, `EXIT:101`, and the e2e job skipped by the
`needs: ladder` gate. Log: `../_shared/evidence/chisel/slice76-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50803887909/`.

An earlier push (run **50801085651** @ `bddbb24`) failed `cargo fmt --check` on the new test's
array literal (rustfmt joins it to one line); root cause read from `fmt.log`'s exact diff, fixed
and re-run.

### The ladder (hosted, this slice)

Run **50816813967** (`test/github-actions-chisel` @ `e8ab27d`), conclusion **success**. The route
decision was GitHub queued (`ROUTE_RATIONALE=GH queued: ...`) and the dispatch admission gate
refused with circuit-open (queue-stalled run 50796703202, cooldown ~4 h; `GHSLICE_ADMISSION_BYPASS`
does not override a circuit), so the run was started with the documented manual template form
`gh workflow run test-pipeline.yml -f selftest_name=translations -f runner_label=ubuntu-24.04`.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 226 passed; 0 failed` / `EXIT:0` (baseline 224 + 2) |
| package build x2 | `BUILD_CMP=identical`, both `a567bba3...` / `EXIT:0` |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=translations | `FAIL: the es_mx give reply does not name Array Andesite: {"chat":["Gave 1 [Formación Andesita] to Player14746"],"ok":true}` + `EXIT:1` |

The dispatch pinned `selftest_name=translations`, so the inverted proof names this slice's
assertion. Shot gate: `SHOT_GATE=PASS run=50816813967 mod=chisel frames=24`.

An earlier full run (**50808921278** @ `f5a1ecd`) had a green ladder and the package deployed,
but its e2e failed at phase 76's language read-back: `ctl options-get lang` answers
`{"options":{"lang":{"type":"string","value":"es_mx"}}}`, so `.options.lang` is the descriptor
object and the assertion compared that object. The value is `.options.lang.value`; fixed in the
harness (the language had in fact switched), assertion unchanged.

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 76: the es_mx translation names a carried block ==
  language before: {"type":"string","value":"en_us"}
  en_us give reply: {"chat":["Gave 1 [Array Andesite] to Player16812"],"ok":true}
  language: es_mx
  es_mx give reply: {"chat":["Gave 1 [Formación Andesita] to Player16812"],"ok":true}
  frame: .../e2e-shots/translations-es_mx.png ({"height":720,"ok":true,"width":1280})
  language after: {"type":"string","value":"en_us"}
```

Inverted leg (`e2e-selftest.log`):

```
(selftest: must fail) asserting the es_mx give reply names the block in English)
FAIL: the es_mx give reply does not name Array Andesite: {"chat":["Gave 1 [Formación Andesita] to Player14746"],"ok":true}
EXIT:1
```

**The 0.2.67 package would fail phase 76's Spanish assertion, by construction** (not re-run
against it): it carries no `es_mx.json`, so the mod's keys fall back to en_us under the `es_mx`
language and the reply stays "Array Andesite". The `SELFTEST=translations` leg is the proof the
assertion is alive on the new package (it fails there while every other phase stays green).

### Vision

Visual: screenshots read-open 24 frame(s), sha256 64c12004f178a53dd6fd9f33f24d3842d4e5f614b41df66b04284ba972ee5cc1 f4bd963aa2661f74ef0c20677f7dfafe7214344e85071d805b63f18c2a48851d a47f8e78342efa09578dab9638815a66fe1354f2ee903458592d8ddde10d0b23 ade2b162b7dea35a17cce5c9f880d9ba6e0848c00f88ac105100715a9d2ee06f d3a6748fcab32fb6bac3f5cb9ec2cbf0a2331b9f0eda0cf1670d75f13d356184 bfcc4c970795c31de93a4ea6c37f0e9d2634453ce5354ee407c24ce2554828c5 4def6706c89267046fff79db25e1fadf10c8369a6c078dc54125d5bdfb340c3e 8a7a8d6228bc52d5daf40934c1a07f811bb99f49be32d29dc75c6ca2512a50af 13e53f89d57408c87221eadcdc0a7211b1049f829107465e0f4b729ac060c363 0f4851d171d4d285135d15699670219979c7aef2f8a57c70ae456adba00c0fd6 93a7595d621c3db3558dd8e720e2ac67679ab602382466cf7e7d053de428b3cd a96c212db6571feaba43619515e74062c02cb85b121d9a6414088ebd3a731e91 aa18ce8c8deb309fca2c9c4d71c3fcfd634d516d9ff4604105251b84bb2e4f72 caca863f9fadea115f847ea99f57992ef20ec20ddeaeb75736073a72aceca65f 92784157777b8b01611f4394c551333817b023006620331d9f8601de516300aa c0f8154d9b3161a0a6a4196d694e082638ba7be5268a9c8b79fe0b131df9b900 a18de4161eee18ed000d6adacf2cd5dfadd8455796844ecb287747c1b1e625f8 db75ec9cdc69a7a253b8636391013307da46f12139aba754406bb33046c34dbc 348e2764d5799fd9a698ff332c64ae8490c9d1f0cb41fb5ba0bd52d5d9979123 0e293f62c2379fce5c17d686d9ff8f32cdb2ad9b8128f8c1270bb253eec4af87 cf25a63495c9d97d811921ed180e8015d2762ba82ad7e17a29e09b51b75cd817 0d475ea75be0164a2b5f32b9eb769b1234f176e2a33234c9ed1ec9e2f285cfed 4d33291b7ce40b261e5b3b21bf61b865a88c0d04990449e652a6ce0de8130c8e 3f98a4ff44cc9f75ed38944f7d3ab82cf3a208d79ceea3684e5a073619e9d49e, verdict recorded, PNGs deleted

Every frame was read open: the 23 family frames each show their family's block in the crosshair
with the carried texture and the right hue (no missing-texture placeholder), and
`translations-es_mx.png` shows the chat HUD with "Gave 1 [Array Andesite]" and then "Gave 1
[Formación Andesita]" - the visual corroboration of phase 76's parsed reply. Verdicts and hashes:
`../_shared/evidence/chisel/slice76-visual-verdict-50816813967.txt`; the PNGs were deleted after
recording (`SHOT_GATE=PASS run=50816813967 mod=chisel frames=24`).

### Package (0.2.68)

`chisel.hmod` - **3,732,012 B**, SHA-256
`a567bba3c9d1870850072ede2ba3b84ed26d860231da47e6f575537cd9a549ae`, **11211 entries**,
version-inside 0.2.68 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from
the `hmod-package-50816813967` artifact (two builds byte-identical; `CHECK_EXIT=0`, `FITS_EXIT=0`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| **`es_mx` translation** (the jar's only one beside en_us) | **tested** - phase 76: en_us name, language switch, es_mx name; `SELFTEST=translations` flips it; unit tests pin the key set and one name |
| `ru_ru` / `zh_cn` | **not in the jar** - named by an old gap line and the brief, absent from Chisel Reborn 2.0.1+mc1.21.1 (`unzip -l`: no `assets/chisel/lang/ru_ru.json` or `zh_cn.json`) |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the creative tab | **harness only** - the build writes no `creative-inventory.json` (recorded skip line) |
| sound / CTM / custom GUI | unchanged verdicts (`blocked(native_play_sound...)`, no CTM loader, GUI mapped to bundle UI) |

### Changelog (0.2.68)

> **0.2.68 - the jar's remaining translation (es_mx).** Slice 76 carries the jar's one
> translation beside en_us - `es_mx` (1,390 keys) - through the same D1 key normalisation as
> en_us: every carried style's Spanish name under all four spellings the game may ask for, plus
> the chisel's general keys. Content: 11202 files (+1); the other 11201 byte-identical. Two
> runtime tests pin the key-set equality and one Spanish name; the in-game phase gives
> `chisel:array/andesite` in English, switches the language to es_mx, reads "Formación
> Andesita", and switches back, with a `SELFTEST=translations` leg flipping it. Version 0.2.68
> (registry main head 0.2.55, the 0.2.66/0.2.67 PR #3312 still open); pin unchanged at
> `7ec3f5b`. The `ru_ru`/`zh_cn` names in the old gap line are not in the jar.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 24 frame(s), sha256 64c12004f178a53dd6fd9f33f24d3842d4e5f614b41df66b04284ba972ee5cc1 f4bd963aa2661f74ef0c20677f7dfafe7214344e85071d805b63f18c2a48851d a47f8e78342efa09578dab9638815a66fe1354f2ee903458592d8ddde10d0b23 ade2b162b7dea35a17cce5c9f880d9ba6e0848c00f88ac105100715a9d2ee06f d3a6748fcab32fb6bac3f5cb9ec2cbf0a2331b9f0eda0cf1670d75f13d356184 bfcc4c970795c31de93a4ea6c37f0e9d2634453ce5354ee407c24ce2554828c5 4def6706c89267046fff79db25e1fadf10c8369a6c078dc54125d5bdfb340c3e 8a7a8d6228bc52d5daf40934c1a07f811bb99f49be32d29dc75c6ca2512a50af 13e53f89d57408c87221eadcdc0a7211b1049f829107465e0f4b729ac060c363 0f4851d171d4d285135d15699670219979c7aef2f8a57c70ae456adba00c0fd6 93a7595d621c3db3558dd8e720e2ac67679ab602382466cf7e7d053de428b3cd a96c212db6571feaba43619515e74062c02cb85b121d9a6414088ebd3a731e91 aa18ce8c8deb309fca2c9c4d71c3fcfd634d516d9ff4604105251b84bb2e4f72 caca863f9fadea115f847ea99f57992ef20ec20ddeaeb75736073a72aceca65f 92784157777b8b01611f4394c551333817b023006620331d9f8601de516300aa c0f8154d9b3161a0a6a4196d694e082638ba7be5268a9c8b79fe0b131df9b900 a18de4161eee18ed000d6adacf2cd5dfadd8455796844ecb287747c1b1e625f8 db75ec9cdc69a7a253b8636391013307da46f12139aba754406bb33046c34dbc 348e2764d5799fd9a698ff332c64ae8490c9d1f0cb41fb5ba0bd52d5d9979123 0e293f62c2379fce5c17d686d9ff8f32cdb2ad9b8128f8c1270bb253eec4af87 cf25a63495c9d97d811921ed180e8015d2762ba82ad7e17a29e09b51b75cd817 0d475ea75be0164a2b5f32b9eb769b1234f176e2a33234c9ed1ec9e2f285cfed 4d33291b7ce40b261e5b3b21bf61b865a88c0d04990449e652a6ce0de8130c8e 3f98a4ff44cc9f75ed38944f7d3ab82cf3a208d79ceea3684e5a073619e9d49e, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; dispatch admission refused circuit-open, run started with the manual template form gh workflow run, run 50816813967); single backend: no other backend tried (Cloudflare ineligible; Sengi credits-exhausted; Groundbox quota-exhausted; CircleCI token suspended)

## Next slice

- Family: **the creative tab asserted in game** - the one carried family the coverage table
  still lists as "harness only": the launcher build writes no `creative-inventory.json`, so
  the tab's content (`chisel:chisel` + every carried style) has never been read back from the
  running game. Tier fit: `data` carry already done; this is an assertion-only slice on the
  existing client surface.
- In-game assertion that would prove it: `ctl command "gamemode creative"`, open the inventory,
  `ctl ui` and assert the chisel tab is listed and its grid carries `chisel:chisel` and one
  carried style (e.g. `chisel:array/andesite`), with a `SELFTEST=creativetab` leg flipping one
  expectation to `EXIT:1`. If `ctl ui` exposes no tab or item rows, record
  `blocked(no-creative-tab-readback)` with the exact grep instead of inventing a workaround.
- Still blocked at this pin, named for a later re-check: the mod sound
  (`blocked(native_play_sound...)`), CTM (no loader), the 1.21.1 custom GUI (mapped to the
  bundle UI).

## Slice 77 - the creative tab asserted in game (top-up, 0.2.68 kept)

### Gate (this slice)

- Scoped goal: this file's tail `## Next slice`, quoted verbatim: "Family: **the creative tab
  asserted in game** - the one carried family the coverage table still lists as 'harness only'".
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; a continuation slice).
- Manifest at gate: **0.2.68** at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  **3,732,012 B** sha `a567bba3...a549ae` = main's 0.2.68 record. Registry `main` head
  **0.2.68**, **no open `submit/chisel-*` PR**, author repo `AdLf0208/chisel_reborn`;
  the standing green run 50816813967 was complete - no in-flight run to duplicate.
- The carried tab at gate: `data/chisel/horizon/creative_tab/chisel.json` = **1,294 items**
  (the chisel + all 1,293 carried styles), no duplicate, no uncarried id.

### The family (jar cites)

`ItemGroupRegistry.CLAY_GROUP` registers one tab, id `chisel:chisel`, title
`itemGroup.chisel.chisel`, icon the chisel item (`FINDINGS.md`). The port carries it as
`data/chisel/horizon/creative_tab/chisel.json`; the game merges it into its creative
inventory (`mod_content.rs::creative_tabs`).

### What changed

- `tools/e2e.sh`: the creative-tab data check's path was wrong - the game's mod-content root
  is `<cwd>/.horizon-cache/mod-content/<stamp>/` (`mod_content.rs` `ROOT_NAME`: one folder
  per mod set) and the run's cwd is `$SCRATCH`, while the old check read
  `$SCRATCH/game/.horizon-cache/mod-content/creative-inventory.json` (one directory too high,
  wrong root) and so skipped every run. It now globs the stamped path and asserts the merged
  chisel tab's item count equals the carried file's (1,294) and that it lists
  `chisel:chisel` and `chisel:array/andesite`.
- `tools/e2e.sh`: phase **77** - opens the creative screen, derives the panel origin from the
  `ui` reply's `gui_size`, clicks the `>` page button (mod tabs are paged after vanilla's),
  clicks the chisel tab (page 1, top row, column 0), and asserts `slot-900` =
  `chisel:chisel`, `slot-901` = `chisel:array/andesite`; takes a frame when `SHOT_DIR` is
  set. `SELFTEST=creativetab` swaps the two expectations. `tools/e2e-all.sh` gains the leg.
- **No packed file changed** (`src/`, `assets/`, `data/` untouched): the tab was already
  complete and the harness is not packed, so the delivered **0.2.68** stays (the 2026-11-21
  ruling: an evidence-only slice is not a version). The hosted run rebuilt the package
  byte-identically, which is the measured proof: `BUILD_CMP=identical`, both builds
  `a567bba3...`.

### Hosted proof

Run **50940633722** on `test/github-actions-chisel` @ `f5efeec`, `workflow_dispatch` with
`selftest_name=creativetab`, conclusion **success**. The route said GitHub queued and the
dispatch admission gate refused circuit-open (queue-stalled run 50933339469, another
port's), so the run was started with the documented manual template form
`gh workflow run test-pipeline.yml -f selftest_name=creativetab -f runner_label=ubuntu-24.04`;
the push-triggered twin 50940558469 was cancelled by the concurrency group (no duplicate
run). The run sat queued behind GitHub's backlog (~55 min) before a runner picked it up.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 226 passed; 0 failed` / `EXIT:0` (unchanged: no Rust changed) |
| package build x2 | `BUILD_CMP=identical`, both `a567bba3...` / `EXIT:0` |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=creativetab | `FAIL: the chisel tab's first slot is chisel:chisel, expected chisel:array/andesite` + `EXIT:1` |

Exact lines from the default leg (`e2e-human.log`):

```
  the merged creative inventory lists the chisel tab: 1294 items (carried 1294)
== phase 77: the creative tab is listed and its grid carries the chisel ==
  gui: 427x240, panel origin 116,52, screen creative
  the chisel tab's first grid slots: chisel:chisel, chisel:array/andesite
  frame: .../e2e-shots/creative-tab.png ({"height":720,"ok":true,"width":1280})
```

and from the inverted leg (`e2e-selftest.log`):

```
== phase 77: the creative tab is listed and its grid carries the chisel ==
  the chisel tab's first grid slots: chisel:chisel, chisel:array/andesite
FAIL: the chisel tab's first slot is chisel:chisel, expected chisel:array/andesite
EXIT:1
```

Shot gate: `SHOT_GATE=PASS run=50940633722 mod=chisel frames=25`.

### Vision

Visual: screenshots read-open 25 frame(s), sha256 a08882e52409eac88d854b9bd8a3ce2007da67029d68536afbab05dedfa6fdd3 2949945328ed2afd924928b42dde11586525f7a28c400991c318301d76d85a78 6ead75080113d99d7409538f7c8c4f44df7f9a360fd5c89193fa054ed30c8c38 3667055c621df84789c5f6c3f253566e8c0c7ebd409a000c7c5ddacba52ee59c bc8cd30568878784e17e79a99a518a59d9f9c7929ec95a9646432c2969e6d6b9 9b2439929dbb3c4cc1aee10c615fb8b96b455feb24e797419a2c473c15f59bce 177ec1b2d354391c0d523019bfed6ea18a74409f10afcbb7018d70e96234e10a ae75531d126f3ee0889e225f2f5043cd757d7af295d6fd8dd7cba8463116d38d f733e0d0af3b71ae47d22d25d1447ace77269e57f6b3ecedce4f433159a46a2a 847b0fc348ccd82a7baabef940e35a3e51aaebbf0bde471ffd41cdbda796d542 fb2e0257a322441f1937327e619e91d5328ba6551784db7c96474814d31d6dd7 b8063a131665012a43696219e9e833884f7f70ef853f470c531e9f37d1e6baad 27cf397fe3590fd85006b30b442ef7ebabaf6b58052817f567ec96637e9403fa 77d9f8aa133d88685babbe319e7c0d5dcbcdd6cbb30aca736cce1036c9b0cc4f 91fff0e5af05bc5be4ce919c56eb48e0b331426dc154afcd839420a76e27ca9c c7cdfe50f74324f300f39e80991e7cd41995b6b921e5fed084bcbc7257fe86ee cd1e6695cd4be834ed7336974b7a79b9bfda49b59c651ed26bf06603c61cbd51 0400546eaa48313dc50ed3d2fbfa24c7a9e943b573c4555d425c3f2de8c069d9 f38d2180c081cb1f291a3f28eb09b85302297c0cb8fdcda9bf845ed3b34dc350 6fe61935b903c59d365c6864c06a816151bb36fd8efbe66af5406e3bec2190e4 7208257a6f80cad44607001ed25b54105c947a50aa922cbaf0252887440d7bac 07d58f6915131e4228ddd1fdbfcf4324534527b1327842ff549eafc92c055c67 8dff5d60b59b3d6b5bcce30e9d78ea3fed360aba613ce4d4e9f898852aa32cb5 d513d776ce11226afdb5742299f87604bc6a9cfde910848692c11a28efcef8a4 630ba843977da7f4fdc98d5a335714c880579fd4a3e9a637c9eddde986a99165, verdict recorded, PNGs deleted

Every frame was read open against its phase's parsed read-back: the 23 family frames each show
their family's block under the crosshair with the carried texture and the right hue (no
missing-texture placeholder), `translations-es_mx.png` shows the chat HUD with
"Gave 1 [Array Andesite]" then "Gave 1 [Formación Andesita]", and `creative-tab.png` shows the
chisel tab **selected** (title and tooltip "Chisel"), the page readout `2 / 2`, and the grid's
first two slots as the chisel then the andesite array - the visual match of the parsed
`slot-900`/`slot-901`. Verdicts and hashes:
`../_shared/evidence/chisel/slice77-visual-verdict-50940633722.txt`; the PNGs were deleted
after recording.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| the `es_mx` translation | **tested** - unchanged phase 76 |
| **the creative tab (`chisel:chisel` + 1,293 styles)** | **tested** - phase 77: the merged inventory carries all 1,294 items, the tab is opened in game and its grid reads back `chisel:chisel`, `chisel:array/andesite`; `SELFTEST=creativetab` flips it; the frame read-open |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| sound / CTM / custom GUI | unchanged verdicts (`blocked(native_play_sound...)`, no CTM loader, GUI mapped to bundle UI) |

### Changelog (0.2.68, unchanged - evidence only)

> **The creative tab asserted in game.** No packed byte changed: the tab already carried
> the chisel and all 1,293 styles, so this slice adds the proof, not a version. The harness's
> creative-inventory check was reading a path one directory too high under the wrong root
> (the mod-content root is `<cwd>/.horizon-cache/mod-content/<stamp>/`) and skipped every
> run; fixed, it asserts the merged tab (1,294 items). Phase 77 opens the tab in game and
> reads its grid back, with a `SELFTEST=creativetab` inversion. The hosted run rebuilt the
> 0.2.68 package byte-identically (`a567bba3...`).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/none (no Rust change)

Visual: screenshots read-open 25 frame(s), sha256 a08882e52409eac88d854b9bd8a3ce2007da67029d68536afbab05dedfa6fdd3 2949945328ed2afd924928b42dde11586525f7a28c400991c318301d76d85a78 6ead75080113d99d7409538f7c8c4f44df7f9a360fd5c89193fa054ed30c8c38 3667055c621df84789c5f6c3f253566e8c0c7ebd409a000c7c5ddacba52ee59c bc8cd30568878784e17e79a99a518a59d9f9c7929ec95a9646432c2969e6d6b9 9b2439929dbb3c4cc1aee10c615fb8b96b455feb24e797419a2c473c15f59bce 177ec1b2d354391c0d523019bfed6ea18a74409f10afcbb7018d70e96234e10a ae75531d126f3ee0889e225f2f5043cd757d7af295d6fd8dd7cba8463116d38d f733e0d0af3b71ae47d22d25d1447ace77269e57f6b3ecedce4f433159a46a2a 847b0fc348ccd82a7baabef940e35a3e51aaebbf0bde471ffd41cdbda796d542 fb2e0257a322441f1937327e619e91d5328ba6551784db7c96474814d31d6dd7 b8063a131665012a43696219e9e833884f7f70ef853f470c531e9f37d1e6baad 27cf397fe3590fd85006b30b442ef7ebabaf6b58052817f567ec96637e9403fa 77d9f8aa133d88685babbe319e7c0d5dcbcdd6cbb30aca736cce1036c9b0cc4f 91fff0e5af05bc5be4ce919c56eb48e0b331426dc154afcd839420a76e27ca9c c7cdfe50f74324f300f39e80991e7cd41995b6b921e5fed084bcbc7257fe86ee cd1e6695cd4be834ed7336974b7a79b9bfda49b59c651ed26bf06603c61cbd51 0400546eaa48313dc50ed3d2fbfa24c7a9e943b573c4555d425c3f2de8c069d9 f38d2180c081cb1f291a3f28eb09b85302297c0cb8fdcda9bf845ed3b34dc350 6fe61935b903c59d365c6864c06a816151bb36fd8efbe66af5406e3bec2190e4 7208257a6f80cad44607001ed25b54105c947a50aa922cbaf0252887440d7bac 07d58f6915131e4228ddd1fdbfcf4324534527b1327842ff549eafc92c055c67 8dff5d60b59b3d6b5bcce30e9d78ea3fed360aba613ce4d4e9f898852aa32cb5 d513d776ce11226afdb5742299f87604bc6a9cfde910848692c11a28efcef8a4 630ba843977da7f4fdc98d5a335714c880579fd4a3e9a637c9eddde986a99165, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; dispatch admission refused circuit-open, run started with the manual template form gh workflow run, run 50940633722); single backend: no other backend tried (Cloudflare ineligible; Sengi credits-exhausted; Groundbox quota-exhausted; CircleCI token suspended)

## Next slice

- Family: **the mod sound**, from the unchanged gap line
  `blocked(native_play_sound plays registered vanilla events only)` (slice 1's gap 3, still
  the verdict at every pin since). Tier fit: `logic` - one play call on the existing
  conversion hook; the content would carry `sounds.json` + `chisel_sound.ogg`.
- In-game assertion that would prove it: first the gate greps the pin's SDK for a mod-sound
  route (`surface.json` for `play_sound`/`sound`, `api-source` for `SoundEvent` registration
  of a non-vanilla id); if none exists, record `blocked(<symbol>)` with that exact grep as
  this slice's deliverable. If one exists, after a conversion `ctl events --since <seq>`
  must list the played `chisel:chisel_sound` event, with a `SELFTEST=sound` leg flipping the
  expected event id to `EXIT:1`.

## Slice 78 - the mod sound (0.2.69)

### Gate (this slice)

- Scoped goal: this file's tail `## Next slice`, quoted verbatim: "Family: **the mod sound**, from the
  unchanged gap line `blocked(native_play_sound plays registered vanilla events only)` ... first the
  gate greps the pin's SDK for a mod-sound route (`surface.json` for `play_sound`/`sound`,
  `api-source` for `SoundEvent` registration of a non-vanilla id); if none exists, record
  `blocked(<symbol>)` with that exact grep as this slice's deliverable."
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable`.
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; a continuation slice).
- Manifest at gate: **0.2.68** at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  **3,732,012 B** sha `a567bba3...a549ae` = main's 0.2.68 record. Registry `main` head **0.2.68**,
  **no open `submit/chisel-*` PR** -> bump **0.2.69 verified unused**; author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Resume-check: standing hosted green run 50940633722 (slice 77) on the 0.2.68 bytes; no in-flight
  work and no other live session on the port. Baseline 226 tests (the 0.2.68 hosted unit log).

### The sound-route gate (the old blocked verdict is stale at this pin)

The gap line said `blocked(native_play_sound plays registered vanilla events only)`. At `7ec3f5b`:

- `surface.json` has `handle:LevelRef::play_sound` (plus `handle:PlayerRef::play_sound`,
  `handle:EntityRef::play_sound`) and the `hook:play_level_sound_at_position` /
  `hook:play_level_sound_at_entity` listeners.
- `api-source`'s `host/levels.rs` doc on `level_play_sound`: "A `minecraft:` event must be
  registered; a mod's goes by name and is heard where its resources define it."
- The pin's own test `sound_ids_are_identifiers` (`native_hooks/shared.rs`): "`native_play_sound`
  takes vanilla's and mods' sound ids, nothing else", with `mymod:machine/hum` a valid id.
- `sound_events.rs` reads every namespace's `assets/<ns>/sounds.json` from the resource root, so a
  content mod's own event is registered by its carried resources.
- The observation: `ctl status`'s `heard` map counts every positional sound played, with or
  without an audio device (`horizon-client-render/src/audio.rs`; `status["heard"]` in
  `game/runtime/control.rs:1958`), as `constructionstick` 0.2.26 proved for a place sound.

So the family is expressible: `LevelRef::play_sound` takes the mod's event by name. The brief's
`ctl events --since` is not the reply that carries sounds (`events` lists screens, chat, deaths,
items, damage, healing, food, dimensions, worlds); `ctl status` `.heard` is, so the e2e reads that.

### The family (jar cites)

`assets/chisel/sounds.json` declares one event, `chisel_sound`, subtitle
`subtitles.chisel.chisel_sound`, sounds `["chisel:chisel_sound"]`; the sample is
`assets/chisel/sounds/chisel_sound.ogg` (9,680 B). `ChiselItem.chiselSound` plays it server-side at
the converted block (`world.playSound(null, pos, CHISEL_SOUND_EVENT, SoundCategory.BLOCKS, 1f, 1f)`)
after each successful write - both the group branch and the bundle branch call it - and nowhere
else (an empty group or a non-matching lock plays nothing).

### What changed

- `tools/gen_content.py`: carries `assets/chisel/sounds.json` +
  `assets/chisel/sounds/chisel_sound.ogg` (both required from the jar), and adds the subtitle key to
  both lang files. Regeneration: 11202 -> **11204** content files (+2); among the pre-slice files
  only `lang/en_us.json` and `lang/es_mx.json` changed (`slice78-pre-hashes.txt` /
  `slice78-post-hashes.txt`).
- `src/runtime.rs`: `CHISEL_SOUND` and the data test `the_carried_sounds_json_declares_the_chisel_sound`
  (the event names `chisel:chisel_sound`, the ogg exists and is non-empty, the subtitle key is
  carried).
- `src/lib.rs`: after a successful `set_block`, `LevelRef::play_sound` at the block's centre,
  `SoundSource::Blocks`, 1.0/1.0.
- `tools/e2e.sh`: phase 78 (heard delta +1 for a conversion, +0 for a refused dig), `SELFTEST=sound`,
  the `heard` helper, the PASS clause; `tools/e2e-all.sh` gains the leg.
- `horizon-mod.toml` / `Cargo.toml`: **0.2.69**. README/CONTENT: the sound and 11204 files.

### Red first (hosted)

Run **50956483706** (`test/github-actions-chisel` @ `96a8652`, push-triggered), conclusion
**failure**: `fmt.log` `EXIT:0`, `unit.log` `test result: FAILED. 226 passed; 1 failed`, the new test
panicking at `src/runtime.rs` with `the carried sounds assets/chisel/sounds.json is missing: No such
file or directory (os error 2)`, `EXIT:101`, and the e2e job skipped by the `needs: ladder` gate.
Log: `../_shared/evidence/chisel/slice78-test-red.log`; mirrored under
`../_shared/evidence/github-actions-probes/chisel/run-50956483706/`.

### The ladder (hosted, this slice)

Green run **50962362569** (`test/github-actions-chisel` @ `19b2a359`, dispatched with
`selftest_name=sound` and `runner_label=sengi-basic-4-ubuntu-2404`), conclusion **success**:
ladder **success**, e2e **success**. `ROUTE_DECISION backend=sengi kind=full
runner_label=sengi-basic-4-ubuntu-2404` (the availability-aware route of 2026-12-22: GitHub was
circuit-open behind a stalled queued run, Cloudflare is ineligible for slice kinds, Groundbox
quota-exhausted, CircleCI token suspended).

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `EXIT:0`, 0 warnings |
| unit | `test result: ok. 227 passed; 0 failed` / `EXIT:0` (baseline 226 + 1) |
| package build x2 | `BUILD_CMP=identical`, both `bcb7b458...` / `EXIT:0` |
| check | `CHECK_EXIT=0` |
| fits | `7ec3f5b  made for` / `FITS_EXIT=0` |
| native build | `native-7ec3f5b-8876bac74dec built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=sound | `FAIL: the conversion heard 1 chisel sound(s), expected 0` + `EXIT:1` |

Two earlier green candidates had a green ladder but were red for defects fixed before this record:
run 50958603842 failed clippy (`collapsible_if` on the nested write guard - collapsed into a
`let Some(state) = ... else`), and run 50959316742 failed the e2e at `FAIL: cannot aim at 0 100 -2`
(phase 75e's glass style at `0 100 -1` hid the target - the harness now clears that cell first).

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 78: a conversion plays the mod's own sound event ==
  a conversion: chisel:braid/andesite, chisel:chisel_sound 287 -> 288
  a refused dig: minecraft:gravel, chisel:chisel_sound 288 -> 288
```

Inverted leg (`e2e-selftest.log` of the same run, dispatched with `selftest_name=sound`):

```
  a conversion: chisel:braid/andesite, chisel:chisel_sound 287 -> 288
FAIL: the conversion heard 1 chisel sound(s), expected 0
EXIT:1
```

The count before the first conversion is 287: every earlier conversion phase in the leg now plays
the sound too (a conversion has always been the one thing that plays it), and the refused dig
leaves the count unchanged - the differential is in the same leg, not only across legs. The
`SELFTEST=sound` leg is the proof the delta assertion is alive on the new package.

### Vision

Twenty-five frames captured in the default leg (`SHOT_GATE=PASS run=50962362569 mod=chisel
frames=25`) and mirrored to `../_shared/evidence/chisel/shots-50962362569/`; every one read open
against its phase's parsed read-back - the 23 family frames each show their family's block with the
carried texture and the right hue (no missing-texture placeholder), `translations-es_mx.png` shows
the chat HUD with "Gave 1 [Array Andesite]" then "Gave 1 [Formación Andesita]", and
`creative-tab.png` shows the chisel tab selected (title and tooltip "Chisel"), the page readout
`2 / 2`, and the grid's first two slots as the chisel then the andesite array. Verdict MATCH for
all twenty-five, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice78-visual-verdict-50962362569.txt`, the PNGs deleted afterwards.

One observation from `creative-tab.png`, recorded and not fixed here: two further grid cells draw
the missing-texture placeholder. A scan of the carried item models finds **117** whose parent
`chisel:block/...` model is not carried (the weighted-model styles' unnumbered base model, e.g.
`chaotic_bricks/andesite` and `cut/andesite`, which no blockstate names so the generator never
carried them - the jar has them). It is a pre-existing content gap outside this slice; proposed
below as the next slice.

### Package (0.2.69)

`chisel.hmod` - **3,742,096 B**, SHA-256
`bcb7b45811b4149c49cc6d67a0d5b191353d7c120fc08d367552396b913b1506`, **11212 entries**,
version-inside 0.2.69 at pin `7ec3f5b...`, deployed at the port root by `gh-slice.sh mirror` from
the `hmod-package-50962362569` artifact (`package-manifest.txt`: `BUILD_CMP=identical`, both builds
that sha, `CHECK_EXIT=0`, `FITS_EXIT=0`; `package-deployed.txt` records the same sha/size). The
package carries `assets/chisel/sounds.json` (126 B) and `assets/chisel/sounds/chisel_sound.ogg`
(9,680 B).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| the `es_mx` translation | **tested** - unchanged phase 76 |
| the creative tab | **tested** - unchanged phase 77 |
| **the mod sound `chisel:chisel_sound`** (`sounds.json` + `chisel_sound.ogg`) | **tested** - phase 78: a conversion raises `ctl status`'s `heard` for `chisel:chisel_sound` by one, a refused dig leaves it unchanged; `SELFTEST=sound` flips it; the unit test pins the carried `sounds.json` event and the ogg |
| the chisel item + recipe, bundle lock | **tested** - unchanged phases 6, 8 |
| the 117 item models whose parent block model is not carried | **not ported** - found in this run's creative-tab frame; a pre-existing content gap proposed as the next slice |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.69)

> **0.2.69 - the mod sound.** Slice 78 plays the jar's own `chisel:chisel_sound` on every
> conversion - `LevelRef::play_sound` at the converted block, BLOCKS, 1.0/1.0, after the write, in
> both the family walk and the bundle lock, as upstream's `ChiselItem.chiselSound` does. The event
> and its ogg are carried (`assets/chisel/sounds.json`, `assets/chisel/sounds/chisel_sound.ogg`),
> the subtitle key added to both lang files: 11204 content files (+2). The old gap line
> `blocked(native_play_sound plays registered vanilla events only)` is stale at this pin: the SDK
> sends a mod's event by name. Phase 78 asserts the `ctl status` `heard` delta (+1 conversion, +0
> refused dig), with a `SELFTEST=sound` inversion. Version 0.2.69 (registry main head 0.2.68);
> pin unchanged at `7ec3f5b`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 25 frame(s), sha256 9178c1b6b40e8b418e48f55d2fe859f0f12a93c1b56757a8b750388a29296af4 e30276162ca68a2221774cf4c712ad288ec4b3580792fae68af74037d5426e65 fceadd2fc0201192e5a20275137935a85d42b342afc8f836ad0de3222934a3e6 46d30cbc943cb291794d9f67aa306d386cc1db9a4de3845e908333fa170d4a92 84a5c87da8b382f5da12f3d2e6e19b643e19da59a32fef859711d16ca1193ab2 cd7d6bc968911b3ca8b8045ff4b21a3a02f2231b8d55abde172f4b183f4d82cf d2f972f917b4e7f1d5e945cf34f2f3e3a395dbb4e142f3f1e349e7ea3f0aaeb8 770091b8349d0fbc58f2a14fa7de7c97555407df2615b7c9399b16a870b07e37 c85f8fa169a341e9b057e94d234ca7e2abb59b98ab5c31164a462aee9cd67bf2 0aca5b961e0f967d6f42c8af2ee9a043b039b64fad87e43dbce63a889aa607f2 c9a1c35ba82dc5b29ab6a3b2a743dfadc5aa9156e2cfd8b81c4e6a889051052e 3a4f24697840b8382263d781cda337289117b87bee55c053ed13d763d0df0a1a 70168874a1391248f6bf8b80977ad53755067ec7f9fbbd3f3dd94fa59e6ede33 ac7796adb843c6be10173929e6cc54fd006e1d54c4084c63c34b27d36e68b6cc c041bfe46b6939ba810cebf9cccafeb2bf3b5fdd28df77afcc549bab58dbd0bb 8ac48ed546cde91b27c1acf5f65087cf28e30b58e848d72b3569fd979d7f32eb fcdd08d24700eed471f7da7d5bea4f649df193a8637280276761deb327eb3c94 05e49629d0fb3b7aa6cdb505da785896f0bc292681952d4db63fdaaaabfa5bfc 942a28a5bd40c2da83934184abaf6942023bd0cae083bbac7b0f12cdb79172c1 759f0906691e8c0c44f9e356b899e51e973dcc7e750ab2cd44d13c3605aacc1e 28f27e6f275d5bf1e4b7cc8f5be8f6dd40d82f9faeaa87079a23c1e94904bd95 a8fe7553aa05e356d2cb1dd9a1aa2d51eec0296b49e6e0ee98d79ceb44166f47 a7f5cfff25a7b9055898b7e152af287d19c690ad816ae399d8106f0a78eaca73 19d17dc3a07b59bf3388867cfe540f9aec514327fbe1aa2afa49f4cfe230c8b4 86b39a07bc9852ca3f99de874f3e844fea35f2202a64eaffed39247c48c5e254, verdict recorded, PNGs deleted

CI: backend=sengi (ROUTE_DECISION backend=sengi kind=full run=50962362569 runner_label=sengi-basic-4-ubuntu-2404; the availability-aware route of 2026-12-22); single backend: no other backend tried

## Slice 79 - the creative catalog read back at c666da0 (0.2.70)

### Gate (this slice)

- Scoped goal: the dispatch's re-gate of the creative-tab family through the pin's new catalog API
  (`var/migration/repin-execution-c666da0-unblocks.md`, the toolbelt/chisel/storagedelight/
  bellsandwhistles row: `blocked(no-creative-tab content readback)` -> **re-gate through a port
  command**). The previous tail `## Next slice` (the 117 item icons) is folded into this slice: the
  c666da0 package tool refuses a dangling model parent, so the re-cut cannot build without them.
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable` (rank 1).
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; a continuation slice).
- Registry `main` at gate (GitHub `horizon-rust/horizon-mods`, newest-first): head **0.2.69**
  (`Update chisel 0.2.69 (#3568)`), **no open `submit/chisel-*` PR** -> **0.2.70 verified unused**.
- Manifest at gate: **0.2.69** at pin `7ec3f5b...`/`e59da909...`; delivered `chisel.hmod`
  **3,742,096 B** sha `bcb7b458...b1506` = main's 0.2.69 record; author repo `AdLf0208/chisel_reborn`.
- Campaign pin change (owner ruling 2026-12-23): Horizon **c666da0** + mixins **4b21053b**, launcher
  **0.2.114**, game 26.3. `ports/tools/repin-port.sh chisel --apply` moved `[native]` and staged
  `.horizon/sdk/` from `ports/_shared/sdk/c666da0/`; the harness named no retired shared-binary
  path (`grep 7ec3f5b\|e59da9\|0.2.110 tools/ src/` is empty).

### The family (pin cites)

The creative catalog is readable from a mod at c666da0:

- `ItemsHost::creative_tabs` (`host/items.rs:126`) - the active catalog before code hooks;
- `ItemsHost::built_creative_tabs` (`:133`) - the last completed catalog with code-hook edits;
- `ItemsClientHost::creative_search_items` (`:278`) - the unfiltered Search tab stacks;
- `CreativeModeTabs` / `CreativeModeTabInfo` (`item/creative_tabs.rs:7,92`), with `tab(&Identifier)`
  and `tabs_showing(&ItemStack)` (tab order, by item + component patch);
- `hook:edit_creative_mode_tab_contents` (`hooks/edit_creative_mode_tab_contents.rs:10`) with
  `CreativeTabEdit::{Append, InsertBefore, InsertAfter, Remove}`.

The old verdict `blocked(no-creative-tab-readback)` is stale at this pin: the API exists, but
`horizon-ctl` still has no direct creative-catalog readout, so the readback is the port's own
`/chisel creativetabs` **client command** - the `command` hook receives `&mut dyn ClientHost`,
which is both `Host` (the two catalog reads) and `ItemsClientHost` (the Search list), and
`chat_line` prints the parsed facts to the HUD the harness reads with `ctl messages`.

The carried tab is `data/chisel/horizon/creative_tab/chisel.json` (the jar's
`ItemGroupRegistry.CLAY_GROUP`, tab id `chisel:chisel`): **1,294 items**, first `chisel:chisel`,
second `chisel:array/andesite`, last `chisel:zag/deepslate`, no duplicates.

### What changed

- `src/runtime.rs`: `catalog_request` (the command parser), `CatalogInputs`, `CatalogReadback`
  with `lines()`, `readback` and `id_list`; four tests (the summary, an absent catalog, the command
  parser, and every carried item model's parent).
- `src/lib.rs`: the `command` hook plus `CREATIVE_TAB`/`CONTROL_ITEM` and the `stack_ids`,
  `tab_items`, `showing` helpers.
- `tools/gen_content.py`: the model set now follows each carried item model's `chisel:` parent
  recursively, not only the models a blockstate names: **+117 block models** carried (11,204 ->
  **11,321** content files; 0 changed, 0 removed, pre/post hashes in
  `/tmp/opencode/chisel-catalog/`). The c666da0 `cargo-horizon-mod` refuses a dangling parent
  (`... at parent is not a file of this mod`), so the re-cut required them.
- `tools/e2e.sh`: phase 79 (the command's parsed lines against the carried tab file, with a
  `minecraft:flint` control); `SELFTEST=creativetab` now inverts phase 79, and phase 77's grid
  inversion was renamed `creativetabgrid` so each leg inverts exactly one phase; the PASS clause.
- `tools/e2e-all.sh`: the new leg (73 legs).
- `horizon-mod.toml` / `Cargo.toml`: **0.2.70**; README: pin c666da0, 11,321 files, the readback;
  CONTENT: the `command` hook.

### Red first (hosted)

Run **51353057542** (`test/github-actions-chisel` @ `3000e3e`): `fmt.log` `EXIT:0`; `unit.log`
`EXIT:101` with `E0422 cannot find struct CatalogInputs`, `E0425 cannot find function readback`,
`E0425 cannot find function catalog_request` - 11 errors, all the new names, and no other error:
the repin itself compiles the existing port against the c666da0 surface. The e2e job was skipped
by the `needs: ladder` gate.

Two intermediate reds before the green, both product-side:
- **51354876914**: `fmt.log` `EXIT:1` (one `format!` line in `runtime.rs`); e2e skipped.
- **51356586790**: ladder green (**230 tests**), package build `EXIT:1` with 117 lines
  `assets/chisel/models/item/...: the model chisel:block/... at parent is not a file of this mod`;
  e2e skipped. Fixed by the generator's parent walk (+117 models).
- 51362922372 was dispatched on Sengi, sat queued 929 s and was cancelled as queued-stalled - not a
  product failure (the run recorded here is a later dispatch on GitHub-hosted).

### The ladder (hosted, this slice)

Green run **51370964619** (`test/github-actions-chisel` @ `d841227`, `workflow_dispatch`
`selftest_name=creativetab`, `runner_label=ubuntu-24.04`), conclusion **success**, ladder
**success**, e2e **success**. `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`.

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 231 passed; 0 failed` / `EXIT:0` (baseline 227 + 4) |
| package build x2 | `BUILD_CMP=identical`, both `bc486bad...` / `EXIT:0` |
| check | `CHECK_EXIT=0` |
| fits | `c666da0  made for` / `FITS_EXIT=0` |
| native build | `native-c666da0-9a7571f6cb2e built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=creativetab | `FAIL: the chisel tab's first item is chisel:chisel, expected chisel:array/andesite` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`):

```
== phase 79: the creative catalog and the Search list read back by the mod's own command ==
  chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
  chisel:creative built 1294 first chisel:chisel
  showing chisel:chisel: minecraft:search,chisel:chisel (control flint: minecraft:search,minecraft:ingredients)
  chisel:creative search 3294 chisel 1 andesite 1
```

and from the inverted leg (`e2e-selftest.log` of the same run):

```
  chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
FAIL: the chisel tab's first item is chisel:chisel, expected chisel:array/andesite
EXIT:1
```

The differential is inside the same reply: `tabs_showing(chisel:chisel)` lists the chisel tab while
the `minecraft:flint` control does not, and the Search list carries both the chisel and the andesite
array. The `SELFTEST=creativetab` leg proves the first-item assertion is alive on the new package.

### Package (0.2.70)

`chisel.hmod` - **3,778,758 B**, SHA-256
`bc486bad35c56dcaece5f818f2511ac0f58196984d8953f784f691404e14fdab`, **11,329 entries**,
version-inside **0.2.70** at pin `c666da0...`/`4b21053b...`, deployed at the port root by
`gh-slice.sh mirror` from the `hmod-package-51370964619` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `SDK_PIN=c666da0...`, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`package-deployed.txt` records the same sha/size). 2,394 carried block models.

### Vision

Twenty-six frames captured in the default leg (`SHOT_GATE=PASS run=51370964619 mod=chisel
frames=26`) and mirrored to `../_shared/evidence/chisel/shots-51370964619/`; every one read open
against its phase's parsed read-back - the 23 family frames each show their family's block under
the crosshair with the carried texture and the right hue (no missing-texture placeholder),
`translations-es_mx.png` shows "Gave 1 [Array Andesite]" then "Gave 1 [Formación Andesita]",
`creative-tab.png` shows the chisel tab selected (title and tooltip "Chisel", page `2 / 2`, the
first two slots the chisel then the andesite array), and `creative-catalog.png` shows the chat HUD
with all six phase-79 lines verbatim (`tabs 19`, the 1,294-item tab, the built copy, the two
`showing` lists, `search 3294 chisel 1 andesite 1`). Verdict MATCH for all 26, recorded with the
sha256 hashes in `../_shared/evidence/chisel/slice79-visual-verdict-51370964619.txt`; the PNGs were
deleted afterwards.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| the mod sound, the `es_mx` translation, the tool tags, the bundle lock | **tested** - unchanged phases |
| the creative tab (`chisel:chisel` + 1,293 styles) | **tested** - phase 79 reads it back through `creative_tabs`/`built_creative_tabs`/`tabs_showing` and the Search list through `creative_search_items`: count and head/second/tail against the carried file, built copy identical, chisel listed by its tab and flint not; `SELFTEST=creativetab` flips the first item; the frame read open |
| the 117 item models whose parent block model was not carried | **tested** - carried (+117); the unit test walks every carried item model's parent, the c666da0 package build refuses a dangling one, and the creative-tab frame draws the icons instead of the placeholder |
| `edit_creative_mode_tab_contents` | **not used** - the readback reports the default and the built catalog; the port declares no edit because upstream has none (a control edit is the next slice) |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.70)

> **0.2.70 - the creative catalog read back, re-cut at c666da0.** The port is re-pinned to Horizon
> c666da0 + mixins 4b21053b (launcher 0.2.114, game 26.3) and answers `/chisel creativetabs` from
> the client `command` hook with the pin's creative-catalog API: the tab list, the chisel tab's
> count and head/second/tail, its built copy, `tabs_showing` for the chisel (listed) and flint
> (not), and the Search list's chisel membership. The old `blocked(no-creative-tab-readback)` is
> stale at this pin; `horizon-ctl` has no catalog readout, so the port command is the route.
> Phase 79 asserts the parsed lines against the carried tab file with a `SELFTEST=creativetab`
> inversion. The re-cut also carries the 117 block models 117 item models parent (the c666da0
> package tool refuses a dangling parent), 11,321 content files. 231 unit tests.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 26 frame(s), sha256 bc875621470ab8ca9d4d637ade68c1322cb152e9f2b766e4cf566486615fd2bb 53b4d5779555e33222978da3c14f2096d7db29b2ccf94272e4f13edbf7513e53 a3dcd87d7efd7f331b103babc7cf807a4fe91d3068a778ac1cf729aa58f05a12 4745b245fde552d60c5d96bcc93eeb2ee5f823498ce0d7fc6b257e7d9dc532e1 6ff74e913152fe89910dde1d8e7c7de71bbebf8563248a321a975ce59c484afd dbfca39e37bad8cdad3a2ee53fd492ce1233b01ed3bf25b41d5483903e156469 7367bcf964b0e7cb711fdf626669da2370e06c5a5b0467213d2405067596c0e5 a9c4b05b188780fc6cf82b260b142ca2a918786be52d948736ab55262107d0ce bf927545df9c06cd3fb4fc36d8ea293c45a82ff8c7b69499d2be3687860d7cd2 de523c54feef66582bf740fba9eed6c7d7fc0eb9431de11f947e2f765e32113f 418d89b397719d96ed4462ede839f9f4b516b1731ad9579e8a0ca3840d6f92a1 d9554310b704acef56352e078e1c48f326cd9577e6985e0c28b534b9357a9bf2 2f69451f4dc5576e7d0bf7aa6681aab8f972e44c1c2a91e63e38c602f7990238 2f6ab758f353ab0364d0475d3d96d05883a31016ff2497e2207387b5cd86ad64 c59780b656967781fb8e1ac65df008cbbfb9839ddd820b851566e57d7ed321ad e994ffe985badd209e8ae1cdb51cd81aa2f1c9299100e8cd4db09cb9c865557a 797727d38624c168a8d5f972a432271ad47367915f2dabcfd43dc39590f2f0c4 851696bce7d1a5287204b7377d2e024779958702925c744dd8bbe9e73b5b0a00 3f23fa0105651840bdb1bd27d1bb1d24682fe7ef9f7d9cb969feaf3bbe1daed6 5aea367a60ce8db2c9d20d2cc89eeb8fac742d1f89f6523e94d0cc158828af1e a357bdb27b16450ded401a1f095f5a4ff7f174541ef143d2b4c3e1642955a07a a082b7933dc19ca3a4d622cee93dc31f8cabcdc669e09cfc4f16831cafe9231b 12cc070073eeb2419f92ed54b5cd15643ca0674d926054d2d7bb756e0d56c6bb 814de9d96dd7f7727443ea4d173669cb5ed3855a6b94bad5fdd18bbfd30d02a9 ba71f4cd40c9bbfcd0726bf84341b45f8d44c125a69b3a9b8cb85e63ce5fd940 a126310541ab768b39ba5608795570d947d1207de6acd449d524c7d610f2f247, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 run=51370964619); single backend: no other backend tried (an earlier Sengi dispatch 51362922372 was queued-stalled and cancelled, not a product failure)

## Next slice

- Family: **the creative-tab edit lane** (`edit_creative_mode_tab_contents`), the one catalog
  surface this slice read but did not exercise: `CreativeTabEdit::{InsertBefore, InsertAfter,
  Remove}` on the port's own tab, behind a `/chisel creativetabedit` toggle so the default
  catalog is untouched, with phase 79's readback showing `built` differ from the default by
  exactly the edit and `tabs_showing` change with it. Tier fit: `logic` (one edit hook on the
  existing tab). The pin's API: `hooks/edit_creative_mode_tab_contents.rs:10`,
  `item/creative_tabs.rs:92`.
- In-game assertion that would prove it: `/chisel creativetabedit insert` then
  `/chisel creativetabs` prints `built 1295 first <the inserted id>` while `tab 1294 first
  chisel:chisel` stays; `/chisel creativetabedit remove` prints `built 1293` and `tabs_showing`
  no longer lists the removed item; `/chisel creativetabedit off` restores `built 1294`; a
  `SELFTEST=creativetabedit` leg flips one expected count to `EXIT:1`.


## Slice 80 - the creative-tab edit lane (0.2.72, re-cut at ee172b7)

### Gate (this slice)

- Scoped goal: this file's tail `## Next slice`, quoted verbatim: "Family: **the creative-tab edit
  lane** (`edit_creative_mode_tab_contents`), the one catalog surface this slice read but did not
  exercise: `CreativeTabEdit::{InsertBefore, InsertAfter, Remove}` on the port's own tab, behind a
  `/chisel creativetabedit` toggle so the default catalog is untouched, with phase 79's readback
  showing `built` differ from the default by exactly the edit and `tabs_showing` change with it."
- licence-gate: exit 0, `chisel: GPL-2.0-only  status=ported -> dispatchable` (rank 1).
- dispatch-gate: exit 0, `chisel: registry -> OURS on main (status=ported): publish an Update, never an Add`.
- precheck-mod: exit 3 (expected: already ported and in the registry; a continuation slice).
- Registry `main` at gate (GitHub `horizon-rust/horizon-mods`): head **0.2.70** (`kind = "native-mod"`,
  `file = "chisel.hmod"`, sha256 `bc486bad...`), **no open `submit/chisel-*` PR** -> **0.2.71/0.2.72
  verified unused**; the re-cut bump took the manifest to **0.2.72**. Author repo
  `AdLf0208/chisel_reborn` PUBLIC.
- Pin gate: `ports/_shared/sdk/ee172b7/sdk.json` present, `repin-port.sh`/`repin_plan.py` at
  `ee172b7`. `ports/tools/repin-port.sh chisel --bump patch --apply` moved `[native] game` 26.3 ->
  **26.4.1**, `horizon` `c666da0...` -> **`ee172b7b26ebc080a62d0914363e5e3c4de68c84`**, mixins
  `4b21053b...`, version 0.2.71 -> 0.2.72, and staged `.horizon/sdk/` from
  `ports/_shared/sdk/ee172b7/`.
- Resume-check: an earlier session's slice-80 work was already in the tree: `src/runtime.rs`
  (`EditRequest`/`EditMode`/`edit_reply`/`TabEdit`/`tab_edit` + the built-`showing`/built-`second`
  readback lines, 3 new tests), `src/lib.rs` (`command` branch `/chisel creativetabedit` and
  `Hooks::edit_creative_mode_tab_contents`), `tools/e2e.sh` phase 79b + `SELFTEST=creativetabedit`,
  and the 0.2.71 bump. Its hosted history (2026-12-23/24, c666da0): red runs 51404518146
  (`cargo test` `EXIT:101`; 25 compile errors on the new `edit_request`/`EditMode`/`edit_reply`/
  `TabEdit`/`tab_edit`/`CatalogInputs` fields; e2e skipped), 51407070277 (`fmt` `EXIT:1`),
  51450655285 (`fmt` `EXIT:1`), 51439218020 (red), 51433668455, 51418533078, 51413266488,
  51408597254, 51427359408 (product-side reds, e2e skipped); candidate 51452319203 (ladder green:
  fmt/clippy `EXIT:0`, 234 passed, package x2 identical `10190c8e...`, CHECK/FITS `EXIT:0`; e2e
  FAILED `EXIT:1`: `/reload` rebuilt only the integrated server's catalog — the client's
  `built_creative_tabs` stayed at 1294 with `editlane insert runs 5`). Not redone here; this slice
  verified the tree against ee172b7 and fixed the two e2e defects it carried.

### The family (pin cites at ee172b7)

- `hook:edit_creative_mode_tab_contents` (`ports/_shared/sdk/ee172b7/api-source/crates/horizon-mod-vocab/generated/mod_api_generated.rs:7975,20376`:
  `EditCreativeModeTabContentsEvent { tab: &Identifier, side: LogicalSide, has_permissions: bool,
  edits: &mut Vec<CreativeTabEdit> }`), dispatched once per tab while the catalog is built
  (`crates/horizon-client/src/game/interface/creative_screen.rs:159-208`,
  `collect_creative_edits`); `CreativeTabEdit::{Append, InsertBefore, InsertAfter, Remove}`
  (`item/creative_tabs.rs:92`), matching by item + components; `InsertBefore`/`InsertAfter` are
  ignored for a missing anchor or duplicate insertion, `Remove` drops every exact match.
- `Host::creative_tabs` / `Host::built_creative_tabs` / `ClientHost::creative_search_items` /
  `CreativeModeTabs::tabs_showing` (`host/items.rs:155,162,319`, `item/creative_tabs.rs:25`).
- **Why `/reload` failed and F3+T works**: `/reload` runs `load_datapacks` in the integrated
  server's `Game`; its `refresh_creative_catalog()` builds only that server's catalog. The client's
  catalog is rebuilt by `reloadResourcePacks` -> `spawn_pack_reload(Selection)` ->
  `apply_staged_pack` -> `creative_screen.replace_catalog(...)` -> `refresh_creative_catalog()`
  (`world/packs/mod.rs:499,718`), reached by the F3+T debug chord (`debug_keys.rs:60` mapping
  `key.debug.reloadResourcePacks` to `t`, `game/interface/debug_keys.rs:785`), and the reload's
  `ReloadOverlay` fades out 2 s after apply (`ReloadOverlay::complete`, `level_loading.rs:517`).
  `Remove` of `chisel:chisel` also drops it from Search once no category tab lists it
  (`creative.rs:1249-1291`), so `built showing chisel:chisel` becomes `-`.

### What changed (this session, on top of the resume tree)

- `horizon-mod.toml` / `Cargo.toml`: re-cut to **0.2.72**, game **26.4.1**, horizon **ee172b7...**,
  mixins `4b21053b...` (`Cargo.toml` version aligned from 0.2.71 to 0.2.72).
- `tools/e2e.sh`: phase 79b's `set_edit` now drives the CLIENT reload with the F3+T chord
  (`ctl key f3 down; ctl key t tap; ctl key f3 up`) instead of `ctl command "reload"`; the remove
  assertion requires `built showing chisel:chisel` to be `-` (the pin's Remove leaves no tab
  listing it); the edit-lane frame is captured during the active `insert` edit after
  `ctl wait 60` (the reload overlay faded out) as `creative-catalog-edit.png`, and a second
  `creative-catalog-edit-off.png` frame is captured after `off` restores the default; `RES`
  default moved to `/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1`.
- `README.md`: pin line `ee172b7...` / Minecraft 26.4.1.
- `notes.md` (this section), `var/migration/slice-chisel-topup.md` (report),
  `ports/_shared/evidence/chisel/slice80-visual-verdict-51629500839.txt`,
  `slice80-verdict-51629500839.txt`, `e2e-hosted-51629500839.log`,
  `e2e-hosted-selftest-51629500839.log`.
- No Rust change in this session; `src/runtime.rs` and `src/lib.rs` are the resume tree's (234
  tests: 231 baseline + 3 edit-lane tests).

### Red / candidates (hosted, this session)

- **51623305135** (`test/github-actions-chisel` @ `376d5944`, `workflow_dispatch`
  `selftest_name=creativetabedit`): ladder success (fmt `EXIT:0`, clippy `EXIT:0` 0 warnings, 234
  passed, package x2 identical `78d8d461...`, CHECK/FITS `EXIT:0`), e2e success (`PASS` +
  `EXIT:0`, SELFTEST `FAIL` + `EXIT:1`, SHOT_GATE=PASS 27 frames). Superseded: the read-open of
  `creative-catalog-edit.png` showed the reload overlay (progress bar) instead of the chat HUD,
  because the frame was taken right after the last reload.
- **51629500839** (same branch @ `a71fe0d0`, `workflow_dispatch selftest_name=creativetabedit
  runner_label=ubuntu-24.04`): conclusion **success**, ladder **success**, e2e **success**.
  `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` (availability-aware route:
  github 10/20 eligible, sengi circuit-open, groundbox quota-exhausted, circle token invalid,
  cloudflare ineligible). GitHub-hosted `ubuntu-24.04`; 26.4.1 prepared by the workflow
  (`nightly-2026-12-24-ee172b7`).

### The ladder (hosted, run 51629500839)

| step | result |
|---|---|
| fmt | `EXIT:0` |
| clippy | `Finished` / `EXIT:0`, 0 warnings |
| unit | `test result: ok. 234 passed; 0 failed` / `EXIT:0` |
| package build x2 | `BUILD_CMP=identical`, both `78d8d461...` / `EXIT:0` |
| check | `chisel 0.2.72 (native-mod, format native-1/ee172b7.../4b21053b..., for 26.4.1)` / `CHECK_EXIT=0` |
| fits | `ee172b7  made for` / `FITS_EXIT=0` |
| native build | `native-ee172b7-73e767582fee built and selected for its instance.` / `EXIT:0` |
| e2e default + control | `PASS:` + `EXIT:0` |
| e2e inverted SELFTEST=creativetabedit | `FAIL: the edited catalog has 1295 items, expected 1294` + `EXIT:1` |

### Hosted proof

Exact lines from the default leg (`e2e-human.log`, phase 79b):

```
  off: chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
  off: chisel:creative built 1294 first chisel:chisel second chisel:array/andesite
  client reload: F3+T (insert)
  insert wait 2: chisel:creative built 1295 first minecraft:flint second chisel:chisel
  insert: chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
  insert: chisel:creative built 1295 first minecraft:flint second chisel:chisel
  insert: built showing chisel:chisel minecraft:search,chisel:chisel flint minecraft:search,minecraft:ingredients,chisel:chisel (chisel:creative editlane insert runs 5)
  client reload: F3+T (after)
  after: chisel:creative built 1295 first chisel:chisel second minecraft:flint
  client reload: F3+T (remove)
  remove: chisel:creative built 1293 first chisel:array/andesite second chisel:braid/andesite
  remove: built showing chisel:chisel - flint minecraft:search,minecraft:ingredients (chisel:creative editlane remove runs 7)
  client reload: F3+T (off)
  off: chisel:creative built 1294 first chisel:chisel second chisel:array/andesite
```

and from the inverted leg (`e2e-selftest.log` of the same run):

```
  insert: chisel:creative built 1295 first minecraft:flint second chisel:chisel
FAIL: the edited catalog has 1295 items, expected 1294
EXIT:1
```

The differential is inside the same reply: the default `tab` line stays 1294/first `chisel:chisel`
through every lane, `built` changes by exactly the edit (1295/flint first, flint second, 1293 with
no tab listing the chisel, back to 1294), and `tabs_showing` changes with it. The
`SELFTEST=creativetabedit` leg proves the count assertion is alive.

### Package (0.2.72)

`chisel.hmod` - **3,781,965 B**, SHA-256
`78d8d461ac13f210292889430e7c2bf303930c45ff5500684216901b6e9b424f`, **11,329 entries**,
version-inside **0.2.72** at pin `ee172b7...`/`4b21053b...`, deployed at the port root by
`gh-slice.sh mirror` from the `hmod-package-51629500839` artifact (`package-manifest.txt`:
`BUILD_CMP=identical`, both builds that sha, `SDK_PIN=ee172b7...`, `CHECK_EXIT=0`, `FITS_EXIT=0`;
`package-deployed.txt` records the same sha/size).

### Vision

Twenty-eight frames captured in the default leg (`SHOT_GATE=PASS run=51629500839 mod=chisel
frames=28`) and mirrored to `../_shared/evidence/chisel/shots-51629500839/`; every one read open
against its phase's parsed read-back. `creative-catalog-edit.png` shows the chat HUD with the
insert readback lines (`built showing minecraft:flint ... chisel:chisel`, `editlane insert runs 5`,
`search 3329 chisel 1 andesite 1`); `creative-catalog-edit-off.png` shows the restored lines
(`built showing minecraft:flint minecraft:search,minecraft:ingredients`, `editlane off runs 8`);
`creative-catalog.png` shows the six phase-79 lines; `creative-tab.png` the chisel tab selected
(title/tooltip "Chisel", page `2 / 2`, first two slots the chisel then the andesite array);
`translations-es_mx.png` "Gave 1 [Array Andesite]" then "Gave 1 [Formación Andesita]"; the 23
family frames each show the family's block under the crosshair with the carried texture and the
right hue and the chisel in hand. Verdict MATCH for all 28, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice80-visual-verdict-51629500839.txt`; the PNGs were deleted
afterwards.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families | **tested** - unchanged phases |
| the mod sound, the `es_mx` translation, the tool tags, the bundle lock | **tested** - unchanged phases |
| the creative tab (`chisel:chisel` + 1,293 styles) | **tested** - unchanged phase 79 |
| `edit_creative_mode_tab_contents` (`InsertBefore`, `InsertAfter`, `Remove`, `off`) | **tested** - phase 79b: `/chisel creativetabedit insert` -> `built 1295 first minecraft:flint` (default `tab 1294 first chisel:chisel` unchanged), `tabs_showing(flint)` lists the chisel tab; `after` -> `built 1295 first chisel:chisel second minecraft:flint`; `remove` -> `built 1293` and `tabs_showing(chisel:chisel)` `-`; `off` -> `built 1294`; `SELFTEST=creativetabedit` flips the count (`EXIT:1`); frames read open |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.72)

> **0.2.72 - the creative-tab edit lane, re-cut at ee172b7 (26.4.1).** The port is re-pinned to
> Horizon ee172b7 + mixins 4b21053b (launcher 0.2.123, game 26.4.1) and now exercises the pin's
> `edit_creative_mode_tab_contents` hook behind `/chisel creativetabedit
> insert|after|remove|off`: `InsertBefore`/`InsertAfter`/`Remove` on the port's own tab only,
> `off` (default) pushes nothing so the declared catalog is untouched. Phase 79b asserts the
> readback through the client's own resource reload (F3+T): `built` differs from the default by
> exactly the edit (`1295 first minecraft:flint`, `1295 first chisel:chisel second
> minecraft:flint`, `1293` with `tabs_showing(chisel:chisel)` empty, `off` back to `1294`) while
> the default `tab 1294 first chisel:chisel` never changes; `SELFTEST=creativetabedit` flips the
> count (`EXIT:1`). 234 unit tests; hosted green run 51629500839, package `78d8d461...`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 28 frame(s), sha256 019a8760f7518cd5aaeb09ead668edfd479ffcf2aee1c13e5caa4aec67b95e2f 1f8961b866ab29cd0e6a4f975ef40dbfe8cf49fc204910abbd0e483613453015 b3225d83dade399736d4d338f38e75fcb8af52a87718071a3d7ef0c2d15bd1c1 e72d4a9ae7335b51d97af8016e5f3b8940c120d9f1fd02cfdd468d85b8618a7a 56f161e654b7de19a0a78057a8dd87cd1746b62d7278d77ffb545056fac4de42 c8a48a90aa822c14f2e224e1d42ec3ea3800e833c51de4e06678dc898ed87b4f 08961f0c42a974c62ae07861eda327d28cfb837769d95ff4b99be29607ad97a9 70fcb20f80f7882147f77c9414bba3f5574d074f17bdd42fac971d03dd858c21 9f356f3a217b0e22a62f3f4940bba6645987b2af0d3dd5dcca77c438f82952b2 bff7e72a3e615797a300ff09eefcc13a646703dc2419700c67d331d0e06769cd cd983a5529a8a3c471667b31690537578b98c313e01feb9c404e22930ecd8f6b 573d1e4e7b15bb5de12b801f02fdd6344e1f350363540cd2e55882ca53af1842 3fae27cbd87f47b934885186afede4601c9eb84878a6ceccdfeb010eb6e84251 06b996aacc080b786fcf57eb60c93133a62f1ca6eca80b32c0e637037b774d17 9d76cac4dd4ce5f45d5f09eda2900aa5a94a9359a419545f5353882234aad1a4 b79dbf419d1138a1ef76fc3452e8cf2059c2a3886ea2eb81bdb3246706c7b2b8 c94d8516f6ecbd371b274da5c570e874afb9baa84f36209ab24e539a090b6e3a deb435d59fad3eb117b868cc866eef6dad6b4eaf9abe1ade1dbc9cbc97de8079 be57fab679af8863206ed8181477fb347eb4e6eec93a6b4b8a9b351ea0228bcc 0169af1b25d915e4939c0ba4795aaaeb2fb4c7cb8826467b06ececb5b03ed368 77c2d63a6114316a8f8d3b04212b28d8807046df857cde476f64468ba663e175 2c2df9a492f006ca1914678736dbb353571adae2e42b2897c2fd1f072fe0998d 318b4c19ff137c584ba4c96c2b48548b269691299376f650e9714cb8333816ad b7daeaee6ef2d956190179ff12fbdf6ef1d00a06565357196f0cf79353141c82 77086a035e63e634f239116a672bc96b667a30b04a0116a21ec4e46517a80ff4 eedbd478cb4c51f74856dd6b7230e7ba52aa8b4c9ce4075412038748f9b2c39c 509c66f3be3393148e0503112b4e5ddef6bc379e716d3f42a4c976742d4745fb 4e356beed772afd4df0b979a351cb4bffa2f58e628109a8f4e329c6b876d91bc, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; run 51629500839 dispatched via the manual template form after admission refusal on a full queue); single backend: no other backend tried (Cloudflare ineligible; Sengi circuit-open; Groundbox quota-exhausted; CircleCI token suspended)

## Next slice

- Family: **the creative-tab Search edit lane** (`CreativeTabEdit::InsertAfter`/`Remove` on
  `minecraft:search`), the one edit surface phase 79b touched only through the category tab's
  side effect: `edit_creative_mode_tab_contents` is dispatched for the three special tabs too
  (`collect_creative_edits` skips `minecraft:op_blocks` without permissions only), and
  `creative.rs:1284-1291` runs Search edits after category edits. Tier fit: `logic` (one more
  mode in the existing edit lane). Pin cite:
  `generated/mod_api_generated.rs:20376`, `creative.rs:1249-1291`.
- In-game assertion that would prove it: `/chisel creativetabedit searchafter` (a new mode that
  pushes `InsertAfter` anchored on `chisel:chisel` for `minecraft:search` only) then F3+T, and
  `/chisel creativetabs` prints `search 3330` (was 3329) and `search` membership still
  `chisel 1 andesite 1`, while `built 1294` and the default `tab 1294` stay; `/chisel
  creativetabedit off` restores `search 3329`; a `SELFTEST=creativetabsearchedit` leg flips the
  expected Search count to `EXIT:1`.

## Slice 81 - the creative-tab Search edit lane (0.2.73)

### Gate and plan

- Scoped goal: this file's tail `## Next slice`, quoted verbatim: "Family: **the creative-tab Search
  edit lane** (`CreativeTabEdit::InsertAfter`/`Remove` on `minecraft:search`), the one edit surface
  phase 79b touched only through the category tab's side effect ... In-game assertion that would
  prove it: `/chisel creativetabedit searchafter` ... `/chisel creativetabs` prints `search 3330`
  (was 3329) and `search` membership still `chisel 1 andesite 1`, while `built 1294` and the
  default `tab 1294` stay; `/chisel creativetabedit off` restores `search 3329`; a
  `SELFTEST=creativetabsearchedit` leg flips the expected Search count to `EXIT:1`."
- `licence-gate.py chisel` exit 0 (GPL-2.0-only, rank 1); `dispatch-gate.py chisel` exit 0
  (OURS on main: publish an Update). Registry `main` head **0.2.72** sha256 `78d8d461...`, no open
  `submit/chisel-*` PR -> **0.2.73** unused; manifest already at `ee172b7`/`4b21053b`, game
  `26.4.1` (no re-cut needed, no double bump). Pre-edit harness check: `tools/e2e.sh` already
  captures frames in the default leg (`--offscreen`, `SHOT_DIR`, `ctl screenshot`).
- TDD red: **51667776042** (`fmt` `EXIT:1`, e2e skipped), **51668238934** (`fmt` `EXIT:0`,
  `cargo test` `EXIT:101`, 10 `E0599` on the new `EditMode`/`TabEdit` variants; e2e skipped).
- Pin cites: `ports/_shared/sdk/ee172b7/api-source/crates/horizon-mod-vocab/generated/
  mod_api_generated.rs:20376`, `ports/_shared/pins/horizon-ee172b7/crates/horizon-client/src/
  creative.rs:1249-1291`, `game/interface/creative_screen.rs:159-208`.

### What changed (0.2.73)

- `src/runtime.rs`: `EditMode::{SearchAfter,SearchRemove}` (`searchafter`, `searchremove`),
  `edit_request`/`edit_reply`, `TabEdit::{SearchInsertAfter,SearchRemove}`, `SEARCH_TAB`, and
  `tab_edit` dispatching category modes only on `own_tab` and Search modes only on
  `minecraft:search`; 1 new test + 2 new assertions (235 total).
- `src/lib.rs`: `SEARCH_EDIT_STACK` (a `minecraft:flint` with `minecraft:custom_name`, so Search
  never deduplicates it against the plain flint and `search chisel 1 andesite 1` stays);
  `Hooks::edit_creative_mode_tab_contents` pushes `InsertAfter` anchored on the pre-hook
  catalog's `chisel:chisel` stack for `minecraft:search` in `searchafter` and `Remove` of that
  named stack in `searchremove`. Category modes unchanged.
- `tools/e2e.sh`: `read_built` prints the `chisel:creative search …` line; `set_edit_search`
  waits for the real catalog under the F3+T client reload; phase 79c asserts `searchafter` ->
  `search 3330 chisel 1 andesite 1` with `built 1294`/`tab 1294`, captures
  `creative-catalog-searchedit.png`, `searchremove` -> `search 3329`, `searchafter` + `off`
  -> `search 3329`; `SELFTEST=creativetabsearchedit` waits for `3330` and flips only the
  asserted value to `3329`. Candidate **51669325158** failed the inverted gate because the wait
  loop's flipped expectation matched the one-reload-lag baseline; fixed before green.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.73**.

### Ladder and hosted proof (run 51673699326)

fmt `EXIT:0`; clippy `EXIT:0`, **0 warnings**; unit **235 passed, 0 failed** `EXIT:0`; package x2
`BUILD_CMP=identical`, both `b5149091aae83fd4b174fa5404ec7f8edcdd9a09579aea9806719138f1b18a2a`; check `chisel 0.2.73 (native-mod, format
native-1/ee172b7.../4b21053b..., for 26.4.1)` `CHECK_EXIT=0`; fits `ee172b7  made for`
`FITS_EXIT=0`; native build `EXIT:0`; default e2e `PASS:` `EXIT:0`; inverted
`SELFTEST=creativetabsearchedit` `FAIL: the Search catalog has 3330 items, expected 3329` + `EXIT:1`;
`SHOT_GATE=PASS run=51673699326 mod=chisel frames=29`.

```
  off: chisel:creative search 3329 chisel 1 andesite 1
  client reload: F3+T (searchafter)
  searchafter search wait 2: chisel:creative built 1294 first chisel:chisel second chisel:array/andesite
  searchafter search wait 2: chisel:creative editlane searchafter runs 9
  searchafter search wait 2: chisel:creative search 3330 chisel 1 andesite 1
  searchremove search wait 2: chisel:creative search 3329 chisel 1 andesite 1
  off: chisel:creative search 3329 chisel 1 andesite 1
```

**Package (0.2.73):** `chisel.hmod`, **3,782,868 B**, SHA-256 `b5149091aae83fd4b174fa5404ec7f8edcdd9a09579aea9806719138f1b18a2a`, deployed by
`gh-slice.sh mirror` from `hmod-package-51673699326`.

### Vision

Twenty-nine frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-51673699326/`; every one read open against its phase's parsed
readback. `creative-catalog-searchedit.png` shows the chat HUD with `chisel:creative editlane
searchafter runs 9` and `chisel:creative search 3330 chisel 1 andesite 1`; `creative-catalog-edit.png`,
`creative-catalog-edit-off.png`, `creative-catalog.png`, `creative-tab.png`,
`translations-es_mx.png` and the 23 family frames match their phases. Verdict MATCH for all 29,
recorded with the sha256 hashes in `../_shared/evidence/chisel/slice81-visual-verdict-51673699326.txt`;
PNGs deleted afterwards.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families, conversion rule, bundle lock, tool tags, `es_mx`, sound, creative catalog readback | **tested** - unchanged phases |
| `edit_creative_mode_tab_contents` category lane (`InsertBefore`/`InsertAfter`/`Remove`/`off`) | **tested** - unchanged phase 79b |
| `edit_creative_mode_tab_contents` Search lane (`InsertAfter`/`Remove`/`off` on `minecraft:search`) | **tested** - phase 79c: `search 3330 chisel 1 andesite 1`, `built 1294`, `tab 1294`, `searchremove`/`off` back to `3329`, `SELFTEST=creativetabsearchedit` `EXIT:1`, frame read open |
| `CreativeTabEdit::Append` | **not ported** - next edit-lane mode |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 29 frame(s), sha256 2945a380ba10446ab49f8de13646b0d9b1b2d0d2e78fd4d4e6f16df787c44f33 a1364b4a30058b16c5e4b57468eb408bb155382a872acc273ed04cac7921f756 50b1f962d840aad65d860138482f7b3c1d121098458acf72454f5e0aab3d76e8 006179d31565d03c059547ae7a719976aedefa697cb9ce33a470c5a83783812b 38c5900c14e3d1d3416ad31660350438693272397e4c2f0633bd6796345dbd4a a9f4d328c116805d7c60727862f0ec155c40affad05789aa25e229789aebed99 1ecf92e1d666abe5df3f269958341ab7abf1c21ff5a410403b9bbd709f527bc0 5e19759c25bbb0d66e909f0c98b33b04d2ec41e15db0373c546419f9239d2cd2 bc19cf6b8a6816a56edcc68f2907286f38238d1f99a0879b208919ffcb86858a 9ad3e8b3f1d1aed67f86b72e117f9f11836d40abf63e45d50745628c69ad5a0a f651ad750205cd4f48e58a19cebe6b0034f9f9c56a3b42d5bf4aaf55ed04acb1 92415079f4421825eaa70a64f29ba30f5a86ba3ae57773b0703af7861e593d60 a5fb41bf5273d3dd2bf429dc8411ee864894c6be71d4683c26469bead4257577 d5494e97b6b2b5372020539ff6d51a2f8bc43e61832d26d40bbfa39e019550a3 7f53b7627f08dfd6230cd12596d39738e2ba36e9c99149b9a16e53f8059753d8 c5a10441000de4e0acbd83ced8edb6a44f44395d641d72532249ab8dfb78584b 6a7f1f8ff23477c5ac0394a7e7b69a7e40b3dfbb9f291da3c37dcc7559dcb90c 0d07de7ead65ae19593e05ecfe1ab47b6734bb4fd173bb0ec27a40d209557bf2 84cba92ff29bd4dd9f572f23add7371de8587bd2a046defcc11c4cee704071f9 541035270ae657ea047f8ff348b3d97ab20cb8442d1cf98426ee26d730581f90 584986fe2198a420ee42f16901df228dfa2e53791d0a7b7d1f3a1d674de5e014 47dffe65d297b64c8838cd1e6a091c10894df9a3cc69c82f0de5eac8171ddd7e bfc750462552156da9d4fd95956ccd5938ffdd644f153e14b855f945ac343a3e 400095ad04a8a2430a7c62b4490caa0d19f1112b6693c2715025f28fb0cab9d8 8d2c4d33e086b7533491732f0f39dfab2d6e9751640af1355d181ef9938a46f3 4d8c30706366aa1441308aab15d0a9f77e48e2e4f45ec16ab03a84a63a849125 631bc4f2a75b18fdc7278f94f19c79927beb34af0ab82d764bd39afbe224986b d8f5684a865334b6a1a3efe38e8ac287f2ae972a5441ab59a7385f3ccd4fb0e4 a6708daf67cfa79ae7c55c75046bedf57bafad7f799e3b31aa594f08afee9bb1, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; run 51673699326 dispatched via the manual template form on test/github-actions-chisel; GH queued with no eligible alternate backend: sengi circuit-open, groundbox quota-exhausted, circle token invalid, cloudflare ineligible); single backend: no other backend tried

### Cloudflare release validation (0.2.73)

## Cloudflare release validation (0.2.73)

Published by `python3 var/autopilot/publish.py chisel 0.2.73` -> **PR #3971**
(https://github.com/horizon-rust/horizon-mods/pull/3971), version list
`['0.2.73', '0.2.72', '0.2.70', …]`, asset `chisel.hmod` 3,782,868 B sha256
`b5149091aae83fd4b174fa5404ec7f8edcdd9a09579aea9806719138f1b18a2a`.
`ports/tools/cf-slice.sh validate-release chisel 0.2.73`:

ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=chisel version=0.2.73 build=dfb0b053-00a4-4c55-a8a6-9b739dde47f0 trigger=push_event outcome=success version_id=0d052b20-5bcc-410e-9af2-4f50cc2535b7 sha256=b5149091aae83fd4b174fa5404ec7f8edcdd9a09579aea9806719138f1b18a2a size=3782868
BUILD_UUID=dfb0b053-00a4-4c55-a8a6-9b739dde47f0
VERSION_ID=0d052b20-5bcc-410e-9af2-4f50cc2535b7
LIVE_VALIDATION=PASS mod=chisel version=0.2.73 sha256=b5149091aae83fd4b174fa5404ec7f8edcdd9a09579aea9806719138f1b18a2a size_bytes=3782868
EXIT:0

## Next slice

- Family: **the remaining `CreativeTabEdit::Append` mode** on the port's own tab and
  `minecraft:search`, the one edit variant of `CreativeTabEdit` the lane has not exercised yet
  (`item/creative_tabs.rs:92`, `creative.rs:1249-1291`). Tier fit: `logic` (one more mode in the
  existing edit lane). Append pushes the control stack (`minecraft:flint`) at the end of the
  chisel tab and the distinct named stack at the end of Search.
- In-game assertion that would prove it: `/chisel creativetabedit append` then F3+T, and
  `/chisel creativetabs` prints `built 1295 first chisel:chisel second chisel:array/andesite`
  (the appended flint is last, not first) and `search 3330 chisel 1 andesite 1`, while
  `tab 1294` stays; `/chisel creativetabedit off` restores `built 1294` and `search 3329`;
  a `SELFTEST=creativetabappend` leg flips the expected `built` count to `1294` (`EXIT:1`).

## Slice 82 - the creative-tab Append edit lane (0.2.74)

### Gate and plan

- Scoped goal: this file's tail `## Next slice`, quoted verbatim: "Family: **the remaining
  `CreativeTabEdit::Append` mode** on the port's own tab and `minecraft:search`, the one edit
  variant of `CreativeTabEdit` the lane has not exercised yet (`item/creative_tabs.rs:92`,
  `creative.rs:1249-1291`). Tier fit: `logic` (one more mode in the existing edit lane). Append
  pushes the control stack (`minecraft:flint`) at the end of the chisel tab and the distinct
  named stack at the end of Search. In-game assertion: `/chisel creativetabedit append` then
  F3+T, and `/chisel creativetabs` prints `built 1295 first chisel:chisel second
  chisel:array/andesite` and `search 3330 chisel 1 andesite 1`, while `tab 1294` stays;
  `/chisel creativetabedit off` restores `built 1294` and `search 3329`; a
  `SELFTEST=creativetabappend` leg flips the expected `built` count to `1294` (`EXIT:1`)."
- `licence-gate.py chisel` exit 0 (GPL-2.0-only, rank 1); `dispatch-gate.py chisel` exit 0
  (OURS on main: publish an Update). Registry `main` head **0.2.73** sha256 `b5149091...`,
  no open `submit/chisel-*` PR -> **0.2.74 unused**; manifest already at `ee172b7` /
  `4b21053b`, game `26.4.1` (no recut needed, no double bump). Pre-edit harness check:
  `tools/e2e.sh` already captures frames in the default leg (`--offscreen`, `SHOT_DIR`,
  `ctl screenshot`).
- Pin cites: `ports/_shared/sdk/ee172b7/api-source/crates/horizon-mod-vocab/src/item/
  creative_tabs.rs:92-97` (`CreativeTabEdit::Append { stack }`), `ports/_shared/pins/
  horizon-ee172b7/crates/horizon-client/src/creative.rs:111-146,1249-1291`.
- TDD red: **51681418916** (`test/github-actions-chisel` @ `ae12b94`, push-triggered):
  `fmt` `EXIT:0`, `cargo test` `EXIT:101` (7 `E0599` on the missing `EditMode::Append` /
  `TabEdit::Append` / `SearchAppend` variants), e2e skipped (needs: ladder). Log:
  `../_shared/evidence/chisel/slice82-test-red.log`.
- Two intermediate ladder reds fixed at root cause before green: **51683095387** (unit assertion
  `tab_edit(EditMode::Append, "minecraft:search", own)` returned `None` because the Search arm
  omitted `EditMode::Append`; fixed in `runtime.rs` to map `Append` to `SearchAppend` on Search,
  per the proposal's `search 3330` assertion), and **51687297845** (`fmt` `EXIT:1`, one match
  arm formatted as rustfmt requires).

### What changed (0.2.74)

- `src/runtime.rs`: `EditMode::{Append,SearchAppend}` (`append`, `searchappend`), `TabEdit::{
  Append,SearchAppend}`, `edit_request`/`edit_reply`, and `tab_edit` dispatching `Append` to
  `TabEdit::Append` on the chisel tab and `TabEdit::SearchAppend` on `minecraft:search`,
  `SearchAppend` to `minecraft:search` only; 1 new test (236 total).
- `src/lib.rs`: `control_stack(host)` helper and `CreativeTabEdit::Append` pushes - a plain
  `minecraft:flint` for the chisel tab, and `SEARCH_EDIT_STACK` (the distinct named flint) for
  Search, so Search never deduplicates against vanilla flint and `chisel 1 andesite 1` stays.
- `tools/e2e.sh`: `EXPECT_APPEND_COUNT` (1295, flipped to 1294 by
  `SELFTEST=creativetabappend`), phase 79d asserting `/chisel creativetabedit append` after
  F3+T -> `built 1295 first chisel:chisel second chisel:array/andesite` (the appended flint is
  last, not first), `search 3330 chisel 1 andesite 1`, `tab 1294` unchanged,
  `tabs_showing(minecraft:flint)` listing the chisel tab, `off` restoring `built 1294` and
  `search 3329`, and `creative-catalog-append.png` captured in the same default leg.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.74**; `README.md`: edit-lane mode list.

### Ladder and hosted proof (run 51691645930)

`ROUTE_DECISION backend=github kind=full run=51691645930 runner_label=ubuntu-24.04` (GH queued
under the 40-agent load with no eligible alternate backend: Sengi circuit-open, Groundbox
quota-exhausted, CircleCI token suspended, Cloudflare ineligible; dispatched with
`GHSLICE_ADMISSION_BYPASS=1` against a local admission backlog of 21-26 queued records while
actual running jobs were 13-14/20). fmt `EXIT:0`; clippy `EXIT:0`, **0 warnings**; unit
`test result: ok. 236 passed; 0 failed` `EXIT:0`; package x2 `BUILD_CMP=identical`, both
`2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe`; check
`chisel 0.2.74 (native-mod, format native-1/ee172b7.../4b21053b..., for 26.4.1)`
`CHECK_EXIT=0`; fits `ee172b7  made for` `FITS_EXIT=0`; native build `EXIT:0`; default e2e
`PASS:` + `EXIT:0`; inverted `SELFTEST=creativetabappend`
`FAIL: the appended catalog has 1295 items, expected 1294` + `EXIT:1`;
`SHOT_GATE=PASS run=51691645930 mod=chisel frames=30`.

```
  append: chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
  append: chisel:creative built 1295 first chisel:chisel second chisel:array/andesite
  append: built showing chisel:chisel minecraft:search,chisel:chisel flint minecraft:search,minecraft:ingredients,chisel:chisel (chisel:creative editlane append runs 13)
  append: chisel:creative search 3330 chisel 1 andesite 1
  off: chisel:creative built 1294 first chisel:chisel second chisel:array/andesite
  off: chisel:creative search 3329 chisel 1 andesite 1
```

Inverted leg (`e2e-hosted-selftest-51691645930.log`): `(selftest: must fail) asserting the
appended catalog kept the default item count` / `FAIL: the appended catalog has 1295 items,
expected 1294` / `EXIT:1`.

**Package (0.2.74):** `chisel.hmod`, **3,783,292 B**, SHA-256
`2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe`, deployed by
`gh-slice.sh mirror` from `hmod-package-51691645930`; `verify-sdk-package.py chisel` 1/1.

### Vision

Thirty frames captured in the default leg and mirrored to
`../_shared/evidence/chisel/shots-51691645930/`; every one read open against its phase's parsed
readback. `creative-catalog-append.png` shows the chat HUD with `chisel:creative editlane
append runs 13`, `built showing minecraft:flint minecraft:search,minecraft:ingredients,
chisel:chisel` and `chisel:creative search 3330 chisel 1 andesite 1`;
`creative-catalog-searchedit.png` shows `searchafter runs 9` and `search 3330`;
`creative-catalog-edit.png`, `creative-catalog-edit-off.png`, `creative-catalog.png`,
`creative-tab.png`, `translations-es_mx.png` and the 22 family/tool-tag frames match their
phases. Verdict MATCH for all 30, with the sha256 hashes in
`../_shared/evidence/chisel/slice82-visual-verdict-51691645930.txt`; PNGs deleted afterwards.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families, conversion rule, bundle lock, tool tags, `es_mx`, sound, creative catalog readback | **tested** - unchanged phases |
| `edit_creative_mode_tab_contents` category lane (`InsertBefore`/`InsertAfter`/`Remove`/`off`) | **tested** - unchanged phase 79b |
| `edit_creative_mode_tab_contents` Search lane (`InsertAfter`/`Remove`/`off` on `minecraft:search`) | **tested** - unchanged phase 79c |
| **`edit_creative_mode_tab_contents` Append lane (`Append` on the chisel tab + `SearchAppend` on `minecraft:search`)** | **tested** - phase 79d: `built 1295 first chisel:chisel second chisel:array/andesite`, `search 3330 chisel 1 andesite 1`, `tab 1294` unchanged, `tabs_showing(flint)` lists the chisel tab, `off` restores `built 1294`/`search 3329`, `SELFTEST=creativetabappend` `EXIT:1`, frame read open |
| `SearchAppend` as a standalone Search-only mode (`searchappend`) | **coded, not asserted in game** - 1 runtime test; next lane |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.74)

> **0.2.74 - the creative-tab Append edit lane.** Slice 82 adds the remaining
> `CreativeTabEdit::Append` mode on the port's own tab and `minecraft:search`, behind
> `/chisel creativetabedit append` (plus a Search-only `searchappend` mode): a plain
> `minecraft:flint` control stack is appended at the end of the chisel tab and a distinct named
> flint stack at the end of Search, with `off` (default) leaving the declared catalog
> untouched. Hosted proof (run 51691645930, pin ee172b7 / game 26.4.1): fmt/clippy (0 warnings)
> /236 unit tests `EXIT:0`, package x2 byte-identical (3,783,292 B, sha256
> `2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe`), check/fits `EXIT:0`,
> default e2e `PASS` + `EXIT:0`, inverted `SELFTEST=creativetabappend` `FAIL` + `EXIT:1`,
> `SHOT_GATE=PASS` (30 frames read-open, verdict MATCH, PNGs deleted). Phase 79d reads
> `built 1295 first chisel:chisel second chisel:array/andesite` and `search 3330 chisel 1
> andesite 1` while `tab 1294` stays, and `off` restores `built 1294` / `search 3329`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 30 frame(s), sha256 97b64526f9b4a23e8d4590b5d29981d8843d7c26969a759afba414b9f1c0f9fe 66c97551376a8aeb9d316cd2a0c94c0ddc0421223897fc1cccdc660448eeb54e 325f6babd8b9ab5a4999a8fd26d0c3f6f86734a467850c6e87989a7665974aad 2bf8af5e3915497ba46f3452522a07f52280177c3ddad4b50d364d9cd18dc3b6 0333b9aaa522a974d0f9c8575da788befcc23ade8d28f50e517d6c97343648c2 4fd724854998dcb05b4ec6c1d0ff387a0b26f9d2ab22b4b757560ba0753aac36 ea914cf5ccd14f0b7e22a8e1064cfb8c4e71c80cdfcf852afdd745590e5b98bd 8973c29714a0d97fb357b67010510d5ee7c861eefa7a49d002fabb9083dc2f81 3c2be48d7b814d7e9c14f6a9e6301f43e162b0ce26caa19a02b20d3eda62132e ba9d7176ac40e0a4f84333c509c6a319f53e6863a44a2beff4e609c38c75ffa4 a1ec9b69c14c5fcd820426db351b3b73074517e1b7fb452b8b1cf43e5b611edd 44c5241ed49cc767b6605648bc0632293d94a301c0f9a1354dfc88edca8233cf 64605c5f074b23c98bb43f9cf3fab4ebc5cd3741eb88fdc1bcf764092a49f5c4 03cd14ee285c5b9d870c13c0bc33df78acfe60a42422e46c683e6987aefd8a9d 418d4265a2a5a7b11c600cbd3016522a0cba8d22fc2da00d184338df73359be3 7e3571709e5634e860ad7de472191e3835041a9acccd678cea51fc58de390fe1 d5e4f0df27474e990b1765fd44ea6132e1ad2e103fc5609aae2580450b83ab02 58322d23989c9464dd8d21eff55f47bc2aa6b6cddf6d0a4bd19149c7b73fcbde 6471a8ad9acd826a4282b9aa20cf8ccd67d65134cb92fb1c7c6fd89c3e5e5481 4f49e8c2970f63009e68f4793978c038483033ff1396b2c9f9c8c215f18e0017 b91384dec521abf6ab910bf62b1d99aa4839cb4c865a1542b81f1c70142444e3 27b8dc16533ac5b671787a071f7f2dbc45a446d0e750214dbbec6ec595ac9a88 a82c0b1b689207a2f979b4ddd7d87d08d23311ffdd830bbe1206126e2ba3f017 568b418c93fd98168fc27aec6780a6fa3e488b94bd66ee4e60aa0eb3e5c07fe0 7fffbfee9b9eb82f3993a227df5e3eb657221f7f75f2e9af71260555fdb47a9e 1d66ac6b673c699747111e5b164b34393051364c27c0bf8b574f395ed3856468 71fa0c4f9241eaa045267998ea6b0e858450a38e497638c3eeeb96ee72b4b321 2564222190975ce7d56dd72ade1d238f3ec7729bc1998bc6ed65872fe90f8abf 4a8d8344dc39d841670277d96be33543ee5870fbc2b1cb8dbd3781e6ae1bf978 e018d622ca2cc4544e82a0f99ddcfdf6dcda9353613730a7fd51da303ccc7fc9, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=51691645930 runner_label=ubuntu-24.04; GH queued under 40-agent load with GHSLICE_ADMISSION_BYPASS=1 against local admission backlog 21-26 while running jobs were 13-14/20; no other backend eligible: Sengi circuit-open, Groundbox quota-exhausted, CircleCI token suspended, Cloudflare ineligible); single backend: no other backend tried

### Cloudflare release validation (0.2.74)

Published by `python3 var/autopilot/publish.py chisel 0.2.74` -> **PR #4013**
(https://github.com/horizon-rust/horizon-mods/pull/4013), version list
`['0.2.74', '0.2.73', '0.2.72', ...]`, asset `chisel.hmod` 3,783,292 B sha256
`2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe`.
`ports/tools/cf-slice.sh validate-release chisel 0.2.74`:

ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=chisel version=0.2.74 build=63b1901e-d210-48a2-9006-f2c34cb7d044 trigger=push_event outcome=success version_id=4210fa7d-79a5-4c72-b8bb-ccbd9bd2cfa7 sha256=2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe size=3783292
BUILD_UUID=63b1901e-d210-48a2-9006-f2c34cb7d044
VERSION_ID=4210fa7d-79a5-4c72-b8bb-ccbd9bd2cfa7
LIVE_VALIDATION=PASS mod=chisel version=0.2.74 sha256=2e462f4c1d778fcbaa45b3b078da0f43dc0835a8c731ac16dcdafccdc12f49fe size_bytes=3783292
EXIT:0

## Next slice

- Family: **the standalone `SearchAppend` edit mode** (`/chisel creativetabedit searchappend`),
  the one edit mode this slice coded and unit-tested but did not assert in game: `Append` of
  the distinct named stack on `minecraft:search` only, with `SearchRemove` restoring the
  default Search list. Tier fit: `logic` (one more mode in the existing edit lane).
- In-game assertion that would prove it: `/chisel creativetabedit searchappend` then F3+T, and
  `/chisel creativetabs` prints `search 3330 chisel 1 andesite 1` while `built 1294` and
  `tab 1294` stay (no item appended to the chisel tab, unlike `append`); `/chisel creativetabedit
  searchremove` restores `search 3329`; a `SELFTEST=creativetabsearchappend` leg flips the
  expected Search count to `3329` (`EXIT:1`).

## Slice 83 - the standalone SearchAppend edit lane (0.2.75)

### Gate and plan

- Scoped goal: this file's tail `## Next slice` (0.2.74), quoted verbatim: "Family: **the
  standalone `SearchAppend` edit mode** (`/chisel creativetabedit searchappend`), the one edit
  mode this slice coded and unit-tested but did not assert in game: `Append` of the distinct
  named stack on `minecraft:search` only, with `SearchRemove` restoring the default Search
  list. Tier fit: `logic` (one more mode in the existing edit lane). In-game assertion: `/chisel
  creativetabedit searchappend` then F3+T, and `/chisel creativetabs` prints `search 3330 chisel
  1 andesite 1` while `built 1294` and `tab 1294` stay (no item appended to the chisel tab,
  unlike `append`); `/chisel creativetabedit searchremove` restores `search 3329`; a
  `SELFTEST=creativetabsearchappend` leg flips the expected Search count to `3329` (`EXIT:1`)."
- `licence-gate.py chisel` exit 0 (`chisel: GPL-2.0-only  status=ported -> dispatchable`);
  `dispatch-gate.py chisel` exit 0 (`OURS on main (status=ported): publish an Update, never an
  Add`); `precheck-mod.py chisel` exit 0 (already ported, continuation slice). Registry `main`
  head **0.2.74** sha256 `2e462f4c...`; no open `submit/chisel-*` PR -> **0.2.75 unused**.
  Manifest already at `ee172b7` / `4b21053b`, game `26.4.1`; the prior session bumped the
  version to **0.2.75** and built the package before the model usage limit cut it off.
- Pre-edit harness check: `tools/e2e.sh` already captures frames in the default leg
  (`--offscreen`, `SHOT_DIR`, `ctl screenshot`).

### What changed (0.2.75)

- `src/runtime.rs` / `src/lib.rs`: the standalone `SearchAppend` mode itself was already
  implemented and shipped in 0.2.74 (`runtime.rs:2105-2220`, unit test `runtime.rs:6702-6722`,
  `lib.rs:354`); this slice adds its **in-game assertion**. `src/lib.rs`'s doc comment now
  lists all edit modes (`insert|after|remove|append|searchafter|searchremove|searchappend|off`);
  `README.md`'s edit-lane paragraph documents `searchappend` (phases 79b-79e).
- `tools/e2e.sh`: phase **79e** asserts `/chisel creativetabedit searchappend` after F3+T ->
  `chisel:creative search 3330 chisel 1 andesite 1` with `search` membership `chisel 1
  andesite 1` and the chisel tab's `built 1294` / `tab 1294` unchanged; `searchremove` restores
  `search 3329`; `off` restores `search 3329`/`built 1294`; `SELFTEST=creativetabsearchappend`
  flips only the asserted Search count to 3329; `creative-catalog-searchappend.png` is captured
  in the same default leg.
- `tools/e2e.sh` capture race fixed: the F3+T reload overlay fades on wall-clock time while
  `ctl wait 60` is server ticks, so run **51760032076** captured `creative-catalog-searchappend.png`
  as the loading overlay (no HUD visible on read-open). Added `sleep 4` after the 60-tick settle
  in the five edit-lane frame blocks; the rerun **51888093141** shows the chat HUD.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.75**.

### Ladder and hosted proof

- **Run 51888093141** (`test/github-actions-chisel` @ `fd97426539c8d5f0c499916afcfe962c1e5746a0`,
  `ROUTE_DECISION backend=github kind=full run=51888093141 runner_label=ubuntu-24.04`,
  availability-aware routing: github 0/20 vs sengi 0/8 tie -> sha256(chisel:full)%2=0 -> github;
  groundbox quota-exhausted, circle token invalid/suspended, cloudflare ineligible):
  conclusion **success**, ladder + e2e both success. fmt `EXIT:0`; clippy `EXIT:0` (**0
  warnings**); unit `test result: ok. 236 passed; 0 failed` `EXIT:0`; package build x2
  `BUILD_CMP=identical`, both `848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29`;
  check `chisel 0.2.75 (native-mod, format native-1/ee172b7.../4b21053b..., for 26.4.1)`
  `CHECK_EXIT=0`; fits `ee172b7  made for` `FITS_EXIT=0`; native build `EXIT:0`; default e2e
  `PASS:` + `EXIT:0`; inverted generic `SELFTEST=1` `FAIL: the chisel left chisel:braid/andesite,
  expected chisel:array/andesite` + `EXIT:1`; `SHOT_GATE=PASS run=51888093141 mod=chisel frames=31`.
- **Run 51760032076** (same package sha `848ec963...`, prior session, targeted selftest):
  default e2e `PASS:` + `EXIT:0`; inverted `SELFTEST=creativetabsearchappend`
  `FAIL: the standalone Search append has 3330 items, expected 3329` + `EXIT:1`; its
  `creative-catalog-searchappend.png` was the reload overlay, which motivated the `sleep 4`
  capture fix and rerun 51888093141 (same package bytes).

Phase 79e parsed lines (`e2e-hosted-51888093141.log`):
```
  searchappend: chisel:creative tab 1294 first chisel:chisel second chisel:array/andesite last chisel:zag/deepslate
  searchappend: chisel:creative built 1294 first chisel:chisel second chisel:array/andesite
  searchappend: built showing chisel:chisel minecraft:search,chisel:chisel flint minecraft:search,minecraft:ingredients (chisel:creative editlane searchappend runs 15)
  searchappend: chisel:creative search 3330 chisel 1 andesite 1
  searchremove: chisel:creative search 3329 chisel 1 andesite 1
  off: chisel:creative search 3329 chisel 1 andesite 1
```
Inverted leg (`e2e-hosted-selftest-51760032076.log`): `(selftest: must fail) asserting the
standalone Search Append kept the default item count)` / `FAIL: the standalone Search append has
3330 items, expected 3329` / `EXIT:1`.

**Package (0.2.75):** `chisel.hmod`, **3,783,430 B**, SHA-256
`848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29`, deployed by
`gh-slice.sh mirror` from `hmod-package-51888093141`; `verify-sdk-package.py chisel` 1/1
(236 tests, 0 clippy warnings).

### Vision

Thirty-one frames captured in the default leg of run 51888093141 and mirrored to
`../_shared/evidence/chisel/shots-51888093141/`; every one read open against its phase's parsed
readback. `creative-catalog-searchappend.png` shows the chat HUD with `chisel:creative editlane
searchappend runs 15` and `chisel:creative search 3330 chisel 1 andesite 1` while the tab stays
1294; `creative-catalog-append.png`, `creative-catalog-searchedit.png`,
`creative-catalog-edit.png`, `creative-catalog-edit-off.png`, `creative-catalog.png`,
`creative-tab.png`, `translations-es_mx.png` and the 23 family/tool-tag frames match their
phases. Verdict MATCH for all 31, recorded with the sha256 hashes in
`../_shared/evidence/chisel/slice83-visual-verdict-51888093141.txt`; PNGs deleted afterwards.

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families, conversion rule, bundle lock, tool tags, `es_mx`, sound, creative catalog readback | **tested** - unchanged phases |
| `edit_creative_mode_tab_contents` category lane (`InsertBefore`/`InsertAfter`/`Remove`/`off`) | **tested** - unchanged phase 79b |
| `edit_creative_mode_tab_contents` Search lane (`InsertAfter`/`Remove`/`off` on `minecraft:search`) | **tested** - unchanged phase 79c |
| `edit_creative_mode_tab_contents` Append lane (`Append` on the chisel tab + `SearchAppend` on `minecraft:search`) | **tested** - unchanged phase 79d |
| **standalone `SearchAppend` mode (`/chisel creativetabedit searchappend`)** | **tested** - phase 79e: `search 3330 chisel 1 andesite 1`, `built 1294`, `tab 1294`, `searchremove`/`off` back to 3329, `SELFTEST=creativetabsearchappend` `EXIT:1`, frame read open |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.75)

> **0.2.75 - the standalone SearchAppend edit lane proven in game.** Slice 83 asserts the
> Search-only `searchappend` edit mode (`/chisel creativetabedit searchappend`): Search grows
> 3329 -> 3330 with `chisel 1 andesite 1` membership kept, while the chisel tab's built/default
> counts stay 1294; `searchremove`/`off` restore 3329. Hosted proof (run 51888093141, pin
> ee172b7 / game 26.4.1): fmt/clippy (0 warnings)/236 unit tests `EXIT:0`, package x2
> byte-identical (3,783,430 B, sha256
> `848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29`), check/fits `EXIT:0`,
> default e2e `PASS` + `EXIT:0`, inverted `SELFTEST=creativetabsearchappend` `FAIL` + `EXIT:1`
> (run 51760032076, same package sha), `SHOT_GATE=PASS` (31 frames read-open, verdict MATCH,
> PNGs deleted). The harness now waits 4 s wall-clock after the F3+T settle so the edit-lane
> frames show the chat HUD rather than the reload overlay.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 31 frame(s), sha256 ff72ef1eda2834912ced64ad8390e2d75c9ba0c854a4bf629db273c8a68a0680 a1f6d21b6899f2aff4c89a0ff149920ad249e206af50259fabc93a441e4d21ce b3eb5c126255f18b56167562822f611299517bd23969039bd453b7adbd82730b ab1d5a94f100424d2c06fccaaef699720cac47c39e94fd1b782a4486a6b28ff9 d8a9b3f06cf82016efc3c693f56b9c5013ea5e1b6cb27bb37f7fabf97ec313b0 f5793ec5ead0b018b329693059295ff99fa83c8bd8f3a81691362a1f03125e85 d2b07fa43605daf531b4d087c3aa5cee8359e9250b3a9cf7ee6fb1d19cedd7d6 995dfb3cfea0d76020c0b72e5ce128bd87590049f7317bb185a972942af3f7e0 a6737942ada216711a34e90e88af5a028789d6ce9abdf0d126e4eb45e098cabd 99f2ac91b8cb7c68ff50747c7fd5272e456197c21988728b6fcddb68c7454ac0 5df9f95aa281153809d0f7b09486b11ce3583aa0b765df59815547da16e21aa6 320d8260d930fac2686f5916a86b864bb48ae0fd3a0d0277e103a2146b2293e9 0c8a70b759686940f2a28e976b6a0552cfdb72438e35911567051dd4a09e0ef8 28e3ae6cafef0cfb2318bb8c9c963c665f2ea11e8f15a65c0ec689bf70829b3a 407205b0cafdb1d90a3ca0a22e3a9de8ea540894b0ea2248964d16a139b63f7d 707528cd5c3e54cd5498943ca2d021a8075cb7d126f80706a7a77dc61108f50d d54cbe955e3359bd0c575ecf452fff869c1cd389c9ef747d0fc499250477322b 7ec47d8f6c1802fc3714c5e4c7d1f95c2368f26ea0b6a80780c5263375b1f415 8f954ba25f97ea4df7389bca61cc7f19ffab37368f95738771cfaebd50d1a8a1 795561eb16c601a5add1dd567b11aee363ac848c6e5fd2977e91f58e926368b6 0facbb09fe53de9e2b85056d825405df673d7c2e41ab52f8e29d86c004760c96 a68ecc7217c6626fbab5eb03fbaaa7be0cea70f77ce4b3eff54b89eedabc408f 24b7eaac323f693a91c7b31c6b5e62ee7a6dc52eeccf46418d3c12148df1f6ed 98732a66e15a460f3a1cd2bc7d459afde89bd08fac2575777908f6f2cf5de0cf 03ad58bdc11dbc4a4518320dea764989d7a4370a1b0efe12dfd835da5d7021aa 929716f21019d656ce3a7d16df8d1dc7262d887fd94aa6343d874e17a0ec86c5 3ac3a03b2fd059d3035a4b6d4430e27e5c0da1f044e1f340df8e372af6765bce 3147331c24c672bddc2dee5fa4388300c068d47ee2cf262fe0ed84a01ef0876e dcb09dfc7435e1ac579239a78930ac4ce2af07cc5a4e0b61db829f3c47507ff9 be83d3abca91429aeb411e0a85dfb3004a2dcc3c3c2a9a939f5c0933d70591aa 505108be539fc509190da70a19c589ccca3d866c4ec1e30cc77aad0382d5a2b8, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=51888093141 runner_label=ubuntu-24.04; targeted SELFTEST=creativetabsearchappend proof from run 51760032076 on the same package sha 848ec963); single backend: no other backend tried

### Cloudflare release validation (0.2.75)

Published by `python3 var/autopilot/publish.py chisel 0.2.75` -> **PR #4136**
(https://github.com/horizon-rust/horizon-mods/pull/4136), version list
`['0.2.75', '0.2.74', '0.2.73', '0.2.72', '0.2.70', ...]`, asset `chisel.hmod` 3,783,430 B sha256
`848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29`.
`ports/tools/cf-slice.sh validate-release chisel 0.2.75`:

ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=chisel version=0.2.75 build=c1b98732-db1a-489c-a7d4-6a2080c40c8a trigger=push_event outcome=success version_id=f72b5f47-ca1b-42fd-b271-fdfe20990b66 sha256=848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29 size=3783430
BUILD_UUID=c1b98732-db1a-489c-a7d4-6a2080c40c8a
VERSION_ID=f72b5f47-ca1b-42fd-b271-fdfe20990b66
LIVE_VALIDATION=PASS mod=chisel version=0.2.75 sha256=848ec963514994729070afaabbca5e191709fa5eb3dc0145a64b4e0dcaca7f29 size_bytes=3783430
EXIT:0

CF: backend=cloudflare release validation PASS for the exact published sha256 (see lines above)

## Next slice

- Family: **the 1.21.1 custom chisel GUI** (the chisel screen + chiseled-template selection,
  the tier's machines half the port maps to the bundle UI today) - the last unported surface
  after the edit lane closed (phases 79b-79e all tested); CTM has no loader at this pin.
  Tier fit: `machines` (menu/screen + block conversion selection).
- In-game assertion that would prove it: first re-gate the pin's SDK for a custom menu/screen
  open hook and item-slot read/write; if present, use the chisel -> `ctl screen` reports menu
  id `chisel:chisel` with the carried family variants, `ctl click-slot` on a variant converts
  the targeted placed block to that style and the screen closes; `SELFTEST=chiselgui` flips the
  expected block id to `EXIT:1`. If no menu/screen hook exists, record `blocked(<symbol>)` with
  the exact SDK grep as the deliverable.

## Slice 84 - texture compliance: the four Minecraft-derived pillar faces replaced (0.2.76)

### Gate and plan

- Reviewer block on PR #4136 (`Update chisel 0.2.75`, NikitaMGrimm):
  `assets/chisel/textures/block/pillar/blackstone.png` was vanilla `block/quartz_pillar_side`
  and `blackstone_top.png` was `block/quartz_pillar_top` (all 256 pixels recoloured), asking
  for the port's own drawings and for the new version in place of 0.2.75 in that PR.
- Full scan of the carried tree (`tools/check_vanilla_textures.py`: exact RGBA/RGB, palette
  bijection/dihedral recolour, 16x16 recolour+cyclic shift, partial recolour/overlay, and every
  16x16 crop window of every vanilla texture) found the same derivation on two more pillar
  faces: `block/pillar/nether_brick.png` (vanilla `purpur_pillar_side`, overlay
  acc=0.953/adj=0.939) and `nether_brick_top.png` (`purpur_pillar_top`, acc=0.852/adj=0.792).
  The 0.2.75 negative control (`texture-compliance-old-0.2.75-negative.log`) flags all four
  (8 findings, exit 1); the final 0.2.76 scan
  (`texture-compliance-0.2.76-final-51973539989.log`) checks 2,447 chisel textures
  byte-identical to the package against 4,010 prepared 26.4.1 vanilla textures: 0 exact,
  0 palette-bijection/dihedral, 0 recolour+shift, 0 overlay, 0 crop matches, PASS.
- `licence-gate.py chisel` exit 0 (GPL-2.0-only); `dispatch-gate.py chisel` exit 0 (OURS on
  main, publish an Update); registry `main` head 0.2.74; PR #4136 OPEN on
  `submit/chisel-0.2.75`. Manifest already at `ee172b7`/`4b21053b`, game 26.4.1; version
  bumped 0.2.75 -> 0.2.76 (Rust source unchanged, 236 tests).
- Pre-edit harness check: `tools/e2e.sh` already captured frames in the default leg
  (`--offscreen`, `SHOT_DIR`, `ctl screenshot`); phases 0b/0c gained the two pillar frames
  (33 total).

### What changed (0.2.76)

- `assets/chisel/textures/block/pillar/{blackstone,blackstone_top,nether_brick,nether_brick_top}.png`
  replaced with the port's own drawings from `tools/gen_assets.py` (palette + deterministic
  pattern rules, no Minecraft texture read; `gen_assets.py --check` exit 0):
  - `blackstone.png`: 604 B `ffa3ba1ae8ff35f6e7cb12b994b0342278414317eb21bce154fb4b4e8743dfaa` -> 367 B `17eddfc11c9895b5f8251758b465244d4f10be18d53350e3f63b1eaa64f3d89e`
  - `blackstone_top.png`: 623 B `dc308660f3204110631dd5e167d7d1fe8571ab60a3c51ba63ddce20fb80e5313` -> 367 B `85463ab0ca74a2945b2af41031b7fd2753894557c477267a602092b7d64056d8`
  - `nether_brick.png`: 202 B `bc53dbfe26ccf7e09b655817b8c60dbfbe7f7fc46302cdc5c1fd1b2f8d97fc25` -> 373 B `fd2fa745277e2fc45b6b460bf96a39e2efb4fa5b6d33acd683e0ef3a8215280c`
  - `nether_brick_top.png`: 212 B `19356d13646c78fca29e4a65928fa792046a67fc9eb9620acc148d16beefa4ad` -> 373 B `63035a4d8a77ec033c3e7a9930643221ab33084b19fd06dfe4ad1f70d5b95a60`
- `tools/gen_assets.py`: deterministic generator for the four replacement textures (indexed
  PNG, stored deflate blocks, `--check`).
- `tools/check_vanilla_textures.py`: tree/package derivation scanner (exact, alpha shape,
  palette bijection/dihedral, recolour+shift, overlay, crop windows).
- `tools/e2e.sh`: phases 0b and 0c add `blackstone-pillar.png` / `nether-brick-pillar.png`
  vision frames after the place/readback assertions (`ctl look-at-block ... south 2`,
  `ctl screenshot`), clearing the frame block afterwards so later phases aim cleanly; 33
  frames total.
- `LICENSE-NOTICE.md`, `CONTENT.md`, `README.md`: record the four pillar faces as the port's
  own drawings replacing Minecraft-derived jar textures.
- `horizon-mod.toml` / `Cargo.toml`: version **0.2.76**.

### Hosted red, candidate and green runs

- **Stalled — run 51965011689** (sengi runner, queued 904 s, circuit opened, cancelled):
  never ran.
- **Red e2e — run 51967463146** (`test/github-actions-chisel` @
  `5084ac2f73a8389e8049ea359126a3dc2c722756`): ladder success, e2e failure
  `FAIL: cannot aim at 0 100 -2` (`chisel:pillar/nether_brick at [0,100,-1] is in the way`):
  the nether-brick frame block was left in front of the later phase; fixed by clearing the
  frame block with `setblock 0 100 -1 minecraft:air` after each frame.
- **Green — run 51969288850** (`a4ccbe6ff14ca33d5c1f7c61284981d16cfc7970`,
  `ROUTE_DECISION backend=github kind=full run=51969288850 runner_label=ubuntu-24.04`):
  ladder + e2e success, 33 frames read-open MATCH, package 3,782,607 B sha256
  `10683347d3d1daeeea9d06db7ad20f0d4c751bfa1acda8c1b49462acb728a618`; its packed
  `LICENSE-NOTICE.md` was still the old 2,629 B text, so the notice was committed to the
  branch (`5e6976db`) and the run repeated.
- **Green final — run 51973539989** (`test/github-actions-chisel` @
  `5e6976db3c6f57272d370a8ec780fa632ad47305`,
  `ROUTE_DECISION backend=github kind=full run=51973539989 runner_label=ubuntu-24.04`):
  conclusion **success**, ladder + e2e both success. fmt `EXIT:0`; clippy `EXIT:0`
  (**0 warnings**); unit `test result: ok. 236 passed; 0 failed` `EXIT:0`; package build x2
  `BUILD_CMP=identical`, both `3c60fba02f0accd1d85f6e9df4ef456f82665afd45f6c2965c5493d29498f872`;
  check `chisel 0.2.76 (native-mod, format native-1/ee172b7.../4b21053b..., for 26.4.1)`
  `CHECK_EXIT=0`; fits `ee172b7  made for` `FITS_EXIT=0`; native build `EXIT:0`; default e2e
  `PASS:` + `EXIT:0`; inverted generic `SELFTEST=1`
  `FAIL: the chisel left chisel:braid/andesite, expected chisel:array/andesite` + `EXIT:1`;
  `SHOT_GATE=PASS run=51973539989 mod=chisel frames=33`.

Phase 0b/0c parsed lines (`e2e-hosted-51973539989.log`):
```
  chisel:pillar/blackstone[axis=x] -> chisel:pillar/blackstone[axis=x]
  chisel:pillar/blackstone[axis=z] -> chisel:pillar/blackstone[axis=z]
  chisel:pillar/blackstone (no properties) -> chisel:pillar/blackstone[axis=y]
  chisel:pillar/nether_brick[axis=x] -> chisel:pillar/nether_brick[axis=x]
  chisel:pillar/nether_brick[axis=z] -> chisel:pillar/nether_brick[axis=z]
  chisel:pillar/nether_brick (no properties) -> chisel:pillar/nether_brick[axis=y]
```
Inverted leg (`e2e-hosted-selftest-51973539989.log`): `(selftest, must fail) asserting the
chisel leaves chisel:array/andesite in place)` / `FAIL: the chisel left
chisel:braid/andesite, expected chisel:array/andesite` / `EXIT:1`.

**Package (0.2.76):** `chisel.hmod`, **3,782,736 B**, SHA-256
`3c60fba02f0accd1d85f6e9df4ef456f82665afd45f6c2965c5493d29498f872`, deployed by
`gh-slice.sh mirror` from `hmod-package-51973539989`; every packed file matches the tree
(`verify-sdk-package.py chisel` 1/1, 236 tests, 0 clippy warnings).

### Vision

Thirty-three frames captured in the default leg of run 51973539989 and mirrored to
`../_shared/evidence/chisel/shots-51973539989/`; every one read open with the native read
tool against its phase's parsed readback. `blackstone-pillar.png` shows the new port-drawn
blackstone pillar (dark purple-black fluted panels, concentric bevel top) under the crosshair
after phase 0b read back `chisel:pillar/blackstone[axis=y]`; `nether-brick-pillar.png` shows
the new port-drawn nether_brick pillar (dark maroon staggered brick courses, square
brick-frame top) after phase 0c; `creative-catalog-searchappend.png` shows chat HUD
`chisel:creative editlane searchappend runs 16` and `chisel:creative search 3330 chisel 1
andesite 1`; `creative-catalog-append.png`, `creative-catalog-searchedit.png`,
`creative-catalog-edit.png`, `creative-catalog-edit-off.png`, `creative-catalog.png`,
`creative-tab.png`, `translations-es_mx.png` and the 22 family/tool-tag frames match their
phases (no missing-texture placeholder). Verdict MATCH for all 33, recorded with the sha256
hashes in `../_shared/evidence/chisel/slice84-visual-verdict-51973539989.txt`; PNGs deleted
afterwards (0 residual in `shots-51973539989/`).

### Coverage (this slice, against the jar)

| family (in the jar) | status |
|---|---|
| the sixty-five material families, conversion rule, bundle lock, tool tags, `es_mx`, sound, creative catalog readback | **tested** - unchanged phases |
| the carried texture tree (2,447 textures) vs prepared 26.4.1 vanilla | **tested** - `check_vanilla_textures.py --crops-all --package` 0 exact/recolour/shift/overlay/crop matches (PASS); old 0.2.75 control flags 4 textures / 8 findings |
| `block/pillar/blackstone{,_top}.png` (reviewer block) | **tested** - replaced with own drawings (`gen_assets.py --check` exit 0), rendered in world in phases 0b/0c frames, sha256 old->new recorded |
| `block/pillar/nether_brick{,_top}.png` (scan finding) | **tested** - replaced with own drawings, rendered in world in phase 0c frame, sha256 old->new recorded |
| edit lane phases 79b-79e, families, tools, loot | unchanged verdicts |
| CTM / the 1.21.1 custom GUI | unchanged verdicts (no CTM loader; GUI mapped to the bundle UI) |

### Changelog (0.2.76)

> **0.2.76 - texture compliance: the four Minecraft-derived pillar faces replaced.** Review
> of PR #4136 blocked 0.2.75 because `block/pillar/blackstone.png` and `blackstone_top.png`
> were Minecraft's quartz pillar recoloured; a full scan of the carried tree also found
> `nether_brick.png` / `nether_brick_top.png` derived from purpur pillar. All four are
> replaced with the port's own drawings from `tools/gen_assets.py`, the tree + package scan
> reports zero vanilla-derived textures (exact, recolour, shift, overlay, crop), and 0.2.75's
> record is removed from PR #4136. Hosted proof (run 51973539989 on test/github-actions-chisel,
> pin ee172b7 / game 26.4.1): fmt/clippy (0 warnings)/236 unit tests `EXIT:0`, package x2
> byte-identical (3,782,736 B, sha256
> `3c60fba02f0accd1d85f6e9df4ef456f82665afd45f6c2965c5493d29498f872`), check/fits `EXIT:0`,
> default e2e `PASS` + `EXIT:0`, inverted `SELFTEST=1` `FAIL` + `EXIT:1`, `SHOT_GATE=PASS`
> (33 frames read-open, verdict MATCH, PNGs deleted).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 33 frame(s), sha256 ca0ea3e130ef34fb3be4e2774486202f8fcf0608f414289ac20c5b8cc78e78ba 8592e8c34c15880000c9a2c656b03a9738fb84a239b0666e9ec9f146a63c8eeb 21d56fe8b32f402fadcfb897969b04902137063ab6ada62c4c5eb487fe0ff2f2 685418569267b1d05b3869e23c57dd7b5925e81af0f55749f5ec68dcf7f53444 444dccc1dfe1bb62eda5ead51475cfa869a6c1574a00598ffff8a29f1e9b7a04 7e3b54d0683e9bab593e8dead2c5cd503b4744aca0e7ecd53872fc8a494b197b 0e14316b5803f708a732eda4ee0f5d3b3fe3fd93b2bfe65e2d01ab4a22981dd6 09398ec5c5ab72edf17aa510d66c6fc640eb3744d23ab1ce8f1024fb26d7b491 3dcb4fbb9d93c28adc9a88345abc45fcf3f7908bb927eaf7a6b7caccc3521315 a6b257eeb3ed935048381b4fab42c256c799491f3cb11f5efa6f92f288622743 4f9899b5d2d4a4d5bd1c41034fec9a74bb9385fb10364ae895353a807b41c0ad 130fff963f27a6c594c2385365afa8b6e026bc45b5c6a88ab24645c833c4651a aec5315f50251828c953a51fa94cd29e983033b1a117df4e084cda809d177083 bb1da958f8df92aa4d62f50c95d9de9eee76237ea5d3dc839dd6271c1f88b140 f15f69e52f7b3e404e37af9257e4b10a6a1d65bdd21250cb5a516359388645af d942611f8c8d43a71f97a759b6c3984006dd77c74db73c242dcd8c8eaed627c2 451949056e02b76253c9410c3d4c87ef9c309c939eb9a7c803f81a20b9bd05b5 f081d7f41e32344b6f5f7dd6b554a192128615fce90800630dd071bff2bb6bd8 3f8f2f8814f2288fb0a7889e492da123e36ffe82a21b28732d41ccd10ab5777d 4c8d153a5046ca0249b42958b35677060f3b09fdbf7105fec9bf858abac76db1 f07fbba308c1214495a4afed664f32466e02cc092e6f3f991c15cc8d1a713346 db72e0e546a200efb95d132a173a8d92e5a7fdbd5b232974ce5ae1b3bc4d95d7 7b7a0f735f3c63ac816a95140afe1e621cf635562759f20a3f57a7eec416d50b 698d502ca077c28367f264c493e87d6e53d697fc9c36036945b891a29b7919bc 66cec39c373019865736a4acd1dda2bd5f1a82685b3134e72e4ce59a8fd78f2a a9aa6796993e89d531afcb49dd6e742e990a6667d6fe7c12b0d693ad0e6330ed 8c952e72814cde482d3decfa51b6b1cc7fd005ee19721f1a9ab372af9094ab61 8eb7764b876d0871468d5f69cc050eaf08cca7f70902f4c1af4139b554de8aa2 20a39949bfae4ab0c2fa9973eab47025d959e0a4b532f15f779ad6b86e7cde52 aabd99577cef69c6ee5aedb42673e723579f8057c760c4dc1223d9c86423480a e20456ba835803ca5bf00ef29b07276eb19fdc73072aaac137326ca6d52e3b3c e040cb5d46c13872bb9b5f781c98d3dfd797775be97cb73737603bcf52ee6d67 cfe724779feb67367d8e28c81de0c9d38ffb82bfda1686c3affc2ac4c0c28be5, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=51973539989 runner_label=ubuntu-24.04; push-triggered on test/github-actions-chisel @ 5e6976db, prior green run 51969288850 @ a4ccbe6f); single backend: no other backend tried

### Cloudflare release validation (0.2.76)

PENDING_CF

## Next slice

- Family: **the 1.21.1 custom chisel GUI** (the chisel screen + chiseled-template selection,
  the tier's machines half mapped to the bundle UI today) - the last unported surface after
  the edit lane closed; CTM has no loader at this pin. Tier fit: `machines` (menu/screen +
  block conversion selection).
- In-game assertion that would prove it: first re-gate the pin SDK for a custom menu/screen
  open hook and item-slot read/write; if present, use the chisel -> `ctl screen` reports menu
  id `chisel:chisel` with the carried family variants, `ctl click-slot` on a variant converts
  the targeted placed block to that style and the screen closes; `SELFTEST=chiselgui` flips
  the expected block id to `EXIT:1`. If no menu/screen hook exists, record `blocked(<symbol>)`
  with the exact SDK grep as the deliverable.
