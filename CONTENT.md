# Chisel Reborn — carried content

Chisel Reborn is a **content + code** mod: the jar ships block models, blockstates, textures,
item definitions, loot tables and a lang file for 1,409 blocks, and the behaviour (the chisel
converting a block) is code. This port carries all 65 material families and the chisel.
Since the SDK format the package root is the mod root:

| Path | What |
|---|---|
| `horizon-mod.toml` | the manifest and identity: id, version, api, side, capabilities, licence, `[native]` pin |
| `Cargo.toml` | one crate; its only dependency is `horizon-mod-api` from the fetched SDK |
| `src/lib.rs` | the one `impl Hooks`: `left_click_block` (a dig with a chisel in hand converts or refuses, never mines; a conversion plays `chisel:chisel_sound`), `command` (`/chisel creativetabs` reads the creative catalog and the Search list back and prints them to chat, the harness's readback; `/chisel creativetabedit insert|after|remove|off` toggles the edit lane) and `edit_creative_mode_tab_contents` (pushes the selected `CreativeTabEdit` for the port's own tab) |
| `src/runtime.rs` | the pure family tables (registration order per material), the next-member walk and the bundle-lock rule, with tests |
| `assets/chisel/` | carried blockstates (CTM keys stripped), block/item models, textures, item definitions, the two lang files (`en_us.json` and the jar's `es_mx.json`, each with both the jar's declared keys and the slash keys the game derives), and the mod's sound (`sounds.json` declaring `chisel_sound` + `sounds/chisel_sound.ogg`; a conversion plays `chisel:chisel_sound`). The four pillar faces `block/pillar/{blackstone,blackstone_top,nether_brick,nether_brick_top}.png` are the port's own original drawings from `tools/gen_assets.py` (the jar's copies were Minecraft-derived); `tools/check_vanilla_textures.py` verifies the tree has zero vanilla-derived textures |
| `data/chisel/horizon/block/` | one block declaration per carried style (template = the vanilla block `EzReg.Reg` copies; `axis` for `pillar`/`twist` only — on `deepslate` the axis styles use the vanilla `minecraft:deepslate` template itself, whose default is `axis=y`, and the plain styles use a plain template with the base's hardness 3.0) |
| `data/chisel/horizon/item/chisel.json` | the chisel item: `max_stack_size` 1, the `minecraft:bundle_contents` component (the lock), the tool component (mining speed 500) |
| `data/chisel/horizon/creative_tab/chisel.json` | the creative tab (the chisel + every carried style) |
| `data/chisel/loot_table/blocks/` | one drop table per carried style, in 26.3's typed-condition shape (the glass and ice styles keep the jar's silk-touch gate as `minecraft:tool/can_silk_touch`; the glowstone styles have vanilla's alternatives table — the block under silk touch, otherwise 2-4 `minecraft:glowstone_dust` with fortune; every other family drops itself under `survives_explosion`) |
| `data/chisel/recipe/chisel.json` | the chisel's shaped recipe (iron ingot + stick) |
| `data/minecraft/tags/block/`, `data/c/tags/block/` | the jar's six block tags carried verbatim, restricted to ids this port carries and with `replace: false` so each adds to the vanilla/convention tag: `mineable/pickaxe` (1121 ids), `mineable/axe` (97), `mineable/shovel` (12), `needs_stone_tool` (24), `needs_iron_tool` (40) and `c:glass_blocks` (18) |
| `LICENSE`, `LICENSE-NOTICE.md` | the GPL-2.0-only licence and where it was read |
| `uses.json` | generated: the SDK surface the sources name |

The families carried so far: `andesite` (32 styles), `blackstone` (1), `nether_brick` (3), the
wools `white_wool`, `black_wool`, `blue_wool`, `brown_wool`, `cyan_wool`, `green_wool`, `gray_wool`,
`light_blue_wool`, `light_gray_wool`, `lime_wool`, `magenta_wool`, `orange_wool`, `pink_wool`, `purple_wool`, `red_wool` and `yellow_wool` (legacy and llama each), `lapis_block` (9 styles), `diamond_block` (12 styles), `dirt` (12 styles), `acacia_planks` (14 styles), `birch_planks` (14 styles), `crimson_planks` (14 styles), `dark_oak_planks` (14 styles), `emerald_block` (14 styles), `gold_block` (14 styles), `jungle_planks` (14 styles), `oak_planks` (14 styles), `spruce_planks` (14 styles), `iron_block` (15 styles), `glass` (19 styles), `redstone_block` (27 styles), `black_concrete` (32 styles), `blue_concrete` (32 styles), `brown_concrete` (32 styles), `bricks` (32 styles), `cobblestone` (32 styles), `cyan_concrete` (32 styles), `diorite` (32 styles), `end_stone` (32 styles), `glowstone` (32 styles), `granite` (32 styles), `gray_concrete` (32 styles), `green_concrete` (32 styles), `ice` (32 styles), `light_blue_concrete` (32 styles), `light_gray_concrete` (32 styles), `lime_concrete` (32 styles), `magenta_concrete` (32 styles), `orange_concrete` (32 styles), `pink_concrete` (32 styles) `prismarine` (32 styles), `purpur` (32 styles), `quartz` (32 styles), `red_concrete` (32 styles), `white_concrete` (32 styles), `yellow_concrete` (32 styles), `coal_block` (33 styles), `stone` (35 styles), `sandstone` (35 styles), `red_sandstone` (35 styles) and `deepslate` (35 styles). `tools/gen_content.py` regenerates
the two resource trees from the jar and fails
loudly on a missing input; `--check` proves every input exists.
