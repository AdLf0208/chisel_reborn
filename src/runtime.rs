// The conversion rule of Chisel Reborn's chisel, pure and game-free.
//
// Upstream keeps one *group* per material (`ChiselGroupLookup`), and the chisel writes a
// member of the group over the block it is used on (`ChiselItem.canMine`). This module is
// those groups for the families this port carries - `andesite`, `blackstone`,
// `nether_brick`, `white_wool`, `black_wool`, `blue_wool`, `brown_wool`, `cyan_wool`,
// `green_wool`, `gray_wool`, `light_blue_wool`, `light_gray_wool`, `lime_wool`,
// `magenta_wool`, `orange_wool`, `pink_wool`, `purple_wool`, `red_wool`, `yellow_wool`,
// `lapis_block`, `diamond_block`, `dirt`, `acacia_planks`, `birch_planks`, `crimson_planks`,
// `dark_oak_planks`, `emerald_block`, `gold_block`, `jungle_planks`, `oak_planks`,
// `spruce_planks`, `iron_block`, `glass`, `redstone_block`, `black_concrete`,
// `blue_concrete`, `brown_concrete`, `bricks`, `cobblestone`, `cyan_concrete`, `diorite` and
// `end_stone` -
// in the order the mod registers them, and the member that follows a given one.

/// The `andesite` group, in the order `VanillaChisel.Register` then `GeneratedRegister`
/// register it (`block/BlockRegister.java:7-11`; duplicates dropped keeping the first).
///
/// The first two are vanilla blocks: they are group members, so the chisel turns vanilla
/// andesite into a chisel variant and a variant back into vanilla andesite.
pub const ANDESITE_FAMILY: [&str; 34] = [
    "minecraft:andesite",
    "minecraft:polished_andesite",
    "chisel:array/andesite",
    "chisel:braid/andesite",
    "chisel:chaotic_bricks/andesite",
    "chisel:chaotic_medium/andesite",
    "chisel:chaotic_small/andesite",
    "chisel:circular/andesite",
    "chisel:cracked/andesite",
    "chisel:cracked_bricks/andesite",
    "chisel:cut/andesite",
    "chisel:dent/andesite",
    "chisel:encased_bricks/andesite",
    "chisel:french/andesite",
    "chisel:jellybean/andesite",
    "chisel:large_tile/andesite",
    "chisel:layer/andesite",
    "chisel:mosaic/andesite",
    "chisel:ornate/andesite",
    "chisel:panel/andesite",
    "chisel:pillar/andesite",
    "chisel:prism/andesite",
    "chisel:raw/andesite",
    "chisel:road/andesite",
    "chisel:slant/andesite",
    "chisel:small_bricks/andesite",
    "chisel:soft_bricks/andesite",
    "chisel:solid_bricks/andesite",
    "chisel:tiles_medium/andesite",
    "chisel:tiles_small/andesite",
    "chisel:triple_bricks/andesite",
    "chisel:twist/andesite",
    "chisel:weaver/andesite",
    "chisel:zag/andesite",
];

/// The `blackstone` group, in the order `VanillaChisel.Register` then `GeneratedRegister`
/// register it: the five vanilla blackstone forms first, then the family's one carried
/// style (`GeneratedRegister.java:104`, `Reg("blackstone", "pillar/blackstone")`).
///
/// `EzReg.Reg` adds `minecraft:blackstone` (the material's base block) to the group again
/// before the style; that duplicate is dropped, exactly as it is for andesite.
pub const BLACKSTONE_FAMILY: [&str; 6] = [
    "minecraft:blackstone",
    "minecraft:polished_blackstone",
    "minecraft:chiseled_polished_blackstone",
    "minecraft:polished_blackstone_bricks",
    "minecraft:cracked_polished_blackstone_bricks",
    "chisel:pillar/blackstone",
];

/// The `nether_brick` group, in the order `VanillaChisel.Register` then `GeneratedRegister`
/// register it: the three vanilla `nether_bricks` forms first (the group key is the plural
/// `nether_bricks`, `EzReg.java`'s special case), then the family's three generated styles
/// (`mosaic`, `pillar`, `slant`).
pub const NETHER_BRICK_FAMILY: [&str; 6] = [
    "minecraft:nether_bricks",
    "minecraft:chiseled_nether_bricks",
    "minecraft:cracked_nether_bricks",
    "chisel:mosaic/nether_brick",
    "chisel:pillar/nether_brick",
    "chisel:slant/nether_brick",
];

/// The `white_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:1267-1268`).
pub const WHITE_WOOL_FAMILY: [&str; 3] = [
    "minecraft:white_wool",
    "chisel:legacy/white_wool",
    "chisel:llama/white_wool",
];

/// The `black_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:102-103`).
pub const BLACK_WOOL_FAMILY: [&str; 3] = [
    "minecraft:black_wool",
    "chisel:legacy/black_wool",
    "chisel:llama/black_wool",
];

/// The `blue_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:137-138`).
pub const BLUE_WOOL_FAMILY: [&str; 3] = [
    "minecraft:blue_wool",
    "chisel:legacy/blue_wool",
    "chisel:llama/blue_wool",
];

/// The `brown_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:203-204`).
pub const BROWN_WOOL_FAMILY: [&str; 3] = [
    "minecraft:brown_wool",
    "chisel:legacy/brown_wool",
    "chisel:llama/brown_wool",
];

/// The `cyan_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:316-317`).
pub const CYAN_WOOL_FAMILY: [&str; 3] = [
    "minecraft:cyan_wool",
    "chisel:legacy/cyan_wool",
    "chisel:llama/cyan_wool",
];

/// The `green_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:632-633`).
pub const GREEN_WOOL_FAMILY: [&str; 3] = [
    "minecraft:green_wool",
    "chisel:legacy/green_wool",
    "chisel:llama/green_wool",
];

/// The `gray_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:598-599`).
pub const GRAY_WOOL_FAMILY: [&str; 3] = [
    "minecraft:gray_wool",
    "chisel:legacy/gray_wool",
    "chisel:llama/gray_wool",
];

/// The `light_blue_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:736-737`).
pub const LIGHT_BLUE_WOOL_FAMILY: [&str; 3] = [
    "minecraft:light_blue_wool",
    "chisel:legacy/light_blue_wool",
    "chisel:llama/light_blue_wool",
];

/// The `light_gray_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:770-771`).
pub const LIGHT_GRAY_WOOL_FAMILY: [&str; 3] = [
    "minecraft:light_gray_wool",
    "chisel:legacy/light_gray_wool",
    "chisel:llama/light_gray_wool",
];

/// The `lime_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:804-805`).
pub const LIME_WOOL_FAMILY: [&str; 3] = [
    "minecraft:lime_wool",
    "chisel:legacy/lime_wool",
    "chisel:llama/lime_wool",
];

/// The `magenta_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:838-839`).
pub const MAGENTA_WOOL_FAMILY: [&str; 3] = [
    "minecraft:magenta_wool",
    "chisel:legacy/magenta_wool",
    "chisel:llama/magenta_wool",
];

/// The `orange_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:889-890`).
pub const ORANGE_WOOL_FAMILY: [&str; 3] = [
    "minecraft:orange_wool",
    "chisel:legacy/orange_wool",
    "chisel:llama/orange_wool",
];

/// The `pink_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:923-924`).
pub const PINK_WOOL_FAMILY: [&str; 3] = [
    "minecraft:pink_wool",
    "chisel:legacy/pink_wool",
    "chisel:llama/pink_wool",
];

/// The `purple_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:989-990`).
pub const PURPLE_WOOL_FAMILY: [&str; 3] = [
    "minecraft:purple_wool",
    "chisel:legacy/purple_wool",
    "chisel:llama/purple_wool",
];

/// The `red_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:1122-1123`).
pub const RED_WOOL_FAMILY: [&str; 3] = [
    "minecraft:red_wool",
    "chisel:legacy/red_wool",
    "chisel:llama/red_wool",
];

/// The `yellow_wool` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` copies), then the family's two generated
/// styles (`legacy`, `llama`; `GeneratedRegister.java:1301-1302`).
pub const YELLOW_WOOL_FAMILY: [&str; 3] = [
    "minecraft:yellow_wool",
    "chisel:legacy/yellow_wool",
    "chisel:llama/yellow_wool",
];

/// The `lapis_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group), then the family's nine
/// generated styles (`GeneratedRegister.java:695-703`).
pub const LAPIS_BLOCK_FAMILY: [&str; 10] = [
    "minecraft:lapis_block",
    "chisel:chunky/lapis_block",
    "chisel:large_tile/lapis_block",
    "chisel:masonry/lapis_block",
    "chisel:ornate/lapis_block",
    "chisel:ornatelayer/lapis_block",
    "chisel:panel/lapis_block",
    "chisel:panelclassic/lapis_block",
    "chisel:smooth/lapis_block",
    "chisel:zelda/lapis_block",
];

/// The `diamond_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group), then the family's twelve
/// generated styles (`GeneratedRegister.java:367-378`).
pub const DIAMOND_BLOCK_FAMILY: [&str; 13] = [
    "minecraft:diamond_block",
    "chisel:bismuth/diamond_block",
    "chisel:cells/diamond_block",
    "chisel:crushed/diamond_block",
    "chisel:embossed/diamond_block",
    "chisel:four/diamond_block",
    "chisel:fourornate/diamond_block",
    "chisel:gem/diamond_block",
    "chisel:ornatelayer/diamond_block",
    "chisel:simple/diamond_block",
    "chisel:space/diamond_block",
    "chisel:spaceblack/diamond_block",
    "chisel:zelda/diamond_block",
];

/// The `dirt` group, in the order `EzReg.Reg` then `GeneratedRegister` register it: the
/// vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no dirt
/// entry), then the family's twelve generated styles (`GeneratedRegister.java:411-422`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:dirt`'s settings.
pub const DIRT_FAMILY: [&str; 13] = [
    "minecraft:dirt",
    "chisel:bricks/dirt",
    "chisel:bricks2/dirt",
    "chisel:bricks3/dirt",
    "chisel:chunky/dirt",
    "chisel:cobble/dirt",
    "chisel:happy/dirt",
    "chisel:horizontal/dirt",
    "chisel:layer/dirt",
    "chisel:panel/dirt",
    "chisel:reinforced/dirt",
    "chisel:reinforcedcobble/dirt",
    "chisel:vertical/dirt",
];

/// The `acacia_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// acacia entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:10-23`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:acacia_planks`'s settings.
pub const ACACIA_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:acacia_planks",
    "chisel:braid/acacia_planks",
    "chisel:crude_horizontal/acacia_planks",
    "chisel:crude_paneling/acacia_planks",
    "chisel:crude_vertical/acacia_planks",
    "chisel:encased/acacia_planks",
    "chisel:encased_large/acacia_planks",
    "chisel:encased_smooth/acacia_planks",
    "chisel:large/acacia_planks",
    "chisel:log_bordered/acacia_planks",
    "chisel:paneling/acacia_planks",
    "chisel:shipping_crate/acacia_planks",
    "chisel:smooth/acacia_planks",
    "chisel:stacked/acacia_planks",
    "chisel:vertical/acacia_planks",
];

/// The `birch_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// birch entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:56-69`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:birch_planks`'s settings.
pub const BIRCH_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:birch_planks",
    "chisel:braid/birch_planks",
    "chisel:crude_horizontal/birch_planks",
    "chisel:crude_paneling/birch_planks",
    "chisel:crude_vertical/birch_planks",
    "chisel:encased/birch_planks",
    "chisel:encased_large/birch_planks",
    "chisel:encased_smooth/birch_planks",
    "chisel:large/birch_planks",
    "chisel:log_bordered/birch_planks",
    "chisel:paneling/birch_planks",
    "chisel:shipping_crate/birch_planks",
    "chisel:smooth/birch_planks",
    "chisel:stacked/birch_planks",
    "chisel:vertical/birch_planks",
];

/// The `crimson_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// crimson entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:270-283`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:crimson_planks`'s settings.
pub const CRIMSON_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:crimson_planks",
    "chisel:braid/crimson_planks",
    "chisel:crude_horizontal/crimson_planks",
    "chisel:crude_paneling/crimson_planks",
    "chisel:crude_vertical/crimson_planks",
    "chisel:encased/crimson_planks",
    "chisel:encased_large/crimson_planks",
    "chisel:encased_smooth/crimson_planks",
    "chisel:large/crimson_planks",
    "chisel:log_bordered/crimson_planks",
    "chisel:paneling/crimson_planks",
    "chisel:shipping_crate/crimson_planks",
    "chisel:smooth/crimson_planks",
    "chisel:stacked/crimson_planks",
    "chisel:vertical/crimson_planks",
];

/// The `dark_oak_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// dark-oak entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:318-331`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:dark_oak_planks`'s settings.
pub const DARK_OAK_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:dark_oak_planks",
    "chisel:braid/dark_oak_planks",
    "chisel:crude_horizontal/dark_oak_planks",
    "chisel:crude_paneling/dark_oak_planks",
    "chisel:crude_vertical/dark_oak_planks",
    "chisel:encased/dark_oak_planks",
    "chisel:encased_large/dark_oak_planks",
    "chisel:encased_smooth/dark_oak_planks",
    "chisel:large/dark_oak_planks",
    "chisel:log_bordered/dark_oak_planks",
    "chisel:paneling/dark_oak_planks",
    "chisel:shipping_crate/dark_oak_planks",
    "chisel:smooth/dark_oak_planks",
    "chisel:stacked/dark_oak_planks",
    "chisel:vertical/dark_oak_planks",
];

/// The `emerald_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// emerald entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:423-436`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:emerald_block`'s settings.
pub const EMERALD_BLOCK_FAMILY: [&str; 15] = [
    "minecraft:emerald_block",
    "chisel:bismuth/emerald_block",
    "chisel:cells/emerald_block",
    "chisel:chunky/emerald_block",
    "chisel:circular/emerald_block",
    "chisel:four/emerald_block",
    "chisel:fourornate/emerald_block",
    "chisel:goldborder/emerald_block",
    "chisel:masonry/emerald_block",
    "chisel:ornate/emerald_block",
    "chisel:panel/emerald_block",
    "chisel:panelclassic/emerald_block",
    "chisel:prism/emerald_block",
    "chisel:smooth/emerald_block",
    "chisel:zelda/emerald_block",
];

/// The `gold_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no gold
/// entry), then the family's fourteen generated styles (`GeneratedRegister.java:520-533`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:gold_block`'s settings.
pub const GOLD_BLOCK_FAMILY: [&str; 15] = [
    "minecraft:gold_block",
    "chisel:brick/gold_block",
    "chisel:cart/gold_block",
    "chisel:coin_heads/gold_block",
    "chisel:coin_tails/gold_block",
    "chisel:crate_dark/gold_block",
    "chisel:crate_light/gold_block",
    "chisel:largeingot/gold_block",
    "chisel:plates/gold_block",
    "chisel:rivets/gold_block",
    "chisel:simple/gold_block",
    "chisel:smallingot/gold_block",
    "chisel:space/gold_block",
    "chisel:spaceblack/gold_block",
    "chisel:star/gold_block",
];

/// The `jungle_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// jungle entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:681-694`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:jungle_planks`'s settings.
pub const JUNGLE_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:jungle_planks",
    "chisel:braid/jungle_planks",
    "chisel:crude_horizontal/jungle_planks",
    "chisel:crude_paneling/jungle_planks",
    "chisel:crude_vertical/jungle_planks",
    "chisel:encased/jungle_planks",
    "chisel:encased_large/jungle_planks",
    "chisel:encased_smooth/jungle_planks",
    "chisel:large/jungle_planks",
    "chisel:log_bordered/jungle_planks",
    "chisel:paneling/jungle_planks",
    "chisel:shipping_crate/jungle_planks",
    "chisel:smooth/jungle_planks",
    "chisel:stacked/jungle_planks",
    "chisel:vertical/jungle_planks",
];

/// The `oak_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no oak
/// entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:843-856`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:oak_planks`'s settings.
pub const OAK_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:oak_planks",
    "chisel:braid/oak_planks",
    "chisel:crude_horizontal/oak_planks",
    "chisel:crude_paneling/oak_planks",
    "chisel:crude_vertical/oak_planks",
    "chisel:encased/oak_planks",
    "chisel:encased_large/oak_planks",
    "chisel:encased_smooth/oak_planks",
    "chisel:large/oak_planks",
    "chisel:log_bordered/oak_planks",
    "chisel:paneling/oak_planks",
    "chisel:shipping_crate/oak_planks",
    "chisel:smooth/oak_planks",
    "chisel:stacked/oak_planks",
    "chisel:vertical/oak_planks",
];

/// The `spruce_planks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// spruce entry), then the family's fourteen generated styles
/// (`GeneratedRegister.java:1186-1199`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:spruce_planks`'s settings.
pub const SPRUCE_PLANKS_FAMILY: [&str; 15] = [
    "minecraft:spruce_planks",
    "chisel:braid/spruce_planks",
    "chisel:crude_horizontal/spruce_planks",
    "chisel:crude_paneling/spruce_planks",
    "chisel:crude_vertical/spruce_planks",
    "chisel:encased/spruce_planks",
    "chisel:encased_large/spruce_planks",
    "chisel:encased_smooth/spruce_planks",
    "chisel:large/spruce_planks",
    "chisel:log_bordered/spruce_planks",
    "chisel:paneling/spruce_planks",
    "chisel:shipping_crate/spruce_planks",
    "chisel:smooth/spruce_planks",
    "chisel:stacked/spruce_planks",
    "chisel:vertical/spruce_planks",
];

/// The `iron_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register it:
/// the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// iron entry), then the family's fifteen generated styles
/// (`GeneratedRegister.java:666-680`).
///
/// Every style is a plain block (no `pillar`/`twist` name), copied from
/// `minecraft:iron_block`'s settings.
pub const IRON_BLOCK_FAMILY: [&str; 16] = [
    "minecraft:iron_block",
    "chisel:brick/iron_block",
    "chisel:coin_heads/iron_block",
    "chisel:coin_tails/iron_block",
    "chisel:crate_dark/iron_block",
    "chisel:crate_light/iron_block",
    "chisel:gears/iron_block",
    "chisel:largeingot/iron_block",
    "chisel:moon/iron_block",
    "chisel:plates/iron_block",
    "chisel:rivets/iron_block",
    "chisel:simple/iron_block",
    "chisel:smallingot/iron_block",
    "chisel:space/iron_block",
    "chisel:spaceblack/iron_block",
    "chisel:vents/iron_block",
];

/// The `glass` group, in the order `EzReg.Reg` then `GeneratedRegister` register it: the
/// vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no glass
/// entry), then the family's nineteen generated styles
/// (`GeneratedRegister.java:469-487`).
///
/// `EzReg` special-cases glass: the base is `Blocks.GLASS`, and every style is a
/// `TransparentBlock` copying glass's settings (`EzReg.java:44-45,57,68-69`), so the port
/// declares them on the `minecraft:glass` template - the one family whose template is a
/// transparent block rather than an opaque one. Every style is a plain block by name (no
/// `pillar`/`twist`), and the jar's blockstates give all nineteen a single empty variant.
pub const GLASS_FAMILY: [&str; 20] = [
    "minecraft:glass",
    "chisel:bubble/glass",
    "chisel:chinese/glass",
    "chisel:chinese2/glass",
    "chisel:chrono/glass",
    "chisel:dungeon/glass",
    "chisel:ironfencemodern/glass",
    "chisel:japanese/glass",
    "chisel:japanese2/glass",
    "chisel:light/glass",
    "chisel:noborder/glass",
    "chisel:ornatesteel/glass",
    "chisel:ornatesteel_old/glass",
    "chisel:screen/glass",
    "chisel:shale/glass",
    "chisel:steelframe/glass",
    "chisel:stone/glass",
    "chisel:streak/glass",
    "chisel:thick/glass",
    "chisel:thin/glass",
];

/// The `redstone_block` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` adds to the group; `VanillaChisel` has no
/// redstone entry), then the family's twenty-seven generated styles
/// (`GeneratedRegister.java:1124-1150`).
///
/// `EzReg.java:29-30,62-65` is this family's measured special case: a style whose name holds
/// `redstone` is a `RedstoneBlock` (or, with `pillar`/`twist`, the mod's own
/// `RedstonePillarBlock`), so every carried block emits redstone power 15 as the vanilla
/// block does. The port declares them on the `minecraft:redstone_block` template, which
/// carries that behaviour. The jar's blockstates give `pillar` and `twist` the `axis`
/// property; every other style has one empty variant.
pub const REDSTONE_BLOCK_FAMILY: [&str; 28] = [
    "minecraft:redstone_block",
    "chisel:array/redstone_block",
    "chisel:braid/redstone_block",
    "chisel:chaotic_medium/redstone_block",
    "chisel:chaotic_small/redstone_block",
    "chisel:circular/redstone_block",
    "chisel:cracked/redstone_block",
    "chisel:cracked_bricks/redstone_block",
    "chisel:dent/redstone_block",
    "chisel:encased_bricks/redstone_block",
    "chisel:french/redstone_block",
    "chisel:jellybean/redstone_block",
    "chisel:large_tile/redstone_block",
    "chisel:layer/redstone_block",
    "chisel:mosaic/redstone_block",
    "chisel:ornate/redstone_block",
    "chisel:panel/redstone_block",
    "chisel:pillar/redstone_block",
    "chisel:prism/redstone_block",
    "chisel:road/redstone_block",
    "chisel:slant/redstone_block",
    "chisel:small_bricks/redstone_block",
    "chisel:soft_bricks/redstone_block",
    "chisel:solid_bricks/redstone_block",
    "chisel:tiles_medium/redstone_block",
    "chisel:tiles_small/redstone_block",
    "chisel:triple_bricks/redstone_block",
    "chisel:twist/redstone_block",
];

/// The `black_concrete` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` copies), then the family's thirty-two
/// generated styles (`GeneratedRegister.java:70-101`).
///
/// `EzReg.java` has no special case for concrete: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:black_concrete`,
/// and the two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const BLACK_CONCRETE_FAMILY: [&str; 33] = [
    "minecraft:black_concrete",
    "chisel:array/black_concrete",
    "chisel:braid/black_concrete",
    "chisel:chaotic_bricks/black_concrete",
    "chisel:chaotic_medium/black_concrete",
    "chisel:chaotic_small/black_concrete",
    "chisel:circular/black_concrete",
    "chisel:cracked/black_concrete",
    "chisel:cracked_bricks/black_concrete",
    "chisel:cut/black_concrete",
    "chisel:dent/black_concrete",
    "chisel:encased_bricks/black_concrete",
    "chisel:french/black_concrete",
    "chisel:jellybean/black_concrete",
    "chisel:large_tile/black_concrete",
    "chisel:layer/black_concrete",
    "chisel:mosaic/black_concrete",
    "chisel:ornate/black_concrete",
    "chisel:panel/black_concrete",
    "chisel:pillar/black_concrete",
    "chisel:prism/black_concrete",
    "chisel:raw/black_concrete",
    "chisel:road/black_concrete",
    "chisel:slant/black_concrete",
    "chisel:small_bricks/black_concrete",
    "chisel:soft_bricks/black_concrete",
    "chisel:solid_bricks/black_concrete",
    "chisel:tiles_medium/black_concrete",
    "chisel:tiles_small/black_concrete",
    "chisel:triple_bricks/black_concrete",
    "chisel:twist/black_concrete",
    "chisel:weaver/black_concrete",
    "chisel:zag/black_concrete",
];

/// The `blue_concrete` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` copies), then the family's thirty-two
/// generated styles (`GeneratedRegister.java:70-101` is the black_concrete block of the same
/// shape; the blue one is the same style list in alphabetical order).
///
/// `EzReg.java` has no special case for concrete: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:blue_concrete`,
/// and the two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const BLUE_CONCRETE_FAMILY: [&str; 33] = [
    "minecraft:blue_concrete",
    "chisel:array/blue_concrete",
    "chisel:braid/blue_concrete",
    "chisel:chaotic_bricks/blue_concrete",
    "chisel:chaotic_medium/blue_concrete",
    "chisel:chaotic_small/blue_concrete",
    "chisel:circular/blue_concrete",
    "chisel:cracked/blue_concrete",
    "chisel:cracked_bricks/blue_concrete",
    "chisel:cut/blue_concrete",
    "chisel:dent/blue_concrete",
    "chisel:encased_bricks/blue_concrete",
    "chisel:french/blue_concrete",
    "chisel:jellybean/blue_concrete",
    "chisel:large_tile/blue_concrete",
    "chisel:layer/blue_concrete",
    "chisel:mosaic/blue_concrete",
    "chisel:ornate/blue_concrete",
    "chisel:panel/blue_concrete",
    "chisel:pillar/blue_concrete",
    "chisel:prism/blue_concrete",
    "chisel:raw/blue_concrete",
    "chisel:road/blue_concrete",
    "chisel:slant/blue_concrete",
    "chisel:small_bricks/blue_concrete",
    "chisel:soft_bricks/blue_concrete",
    "chisel:solid_bricks/blue_concrete",
    "chisel:tiles_medium/blue_concrete",
    "chisel:tiles_small/blue_concrete",
    "chisel:triple_bricks/blue_concrete",
    "chisel:twist/blue_concrete",
    "chisel:weaver/blue_concrete",
    "chisel:zag/blue_concrete",
];

/// The `brown_concrete` group, in the order `EzReg.Reg` then `GeneratedRegister` register
/// it: the vanilla block first (the base `EzReg` copies), then the family's thirty-two
/// generated styles (`GeneratedRegister.java:70-101` is the concrete registration block;
/// the brown one is the same style list in alphabetical order).
///
/// `EzReg.java` has no special case for concrete: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:brown_concrete`,
/// and the two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const BROWN_CONCRETE_FAMILY: [&str; 33] = [
    "minecraft:brown_concrete",
    "chisel:array/brown_concrete",
    "chisel:braid/brown_concrete",
    "chisel:chaotic_bricks/brown_concrete",
    "chisel:chaotic_medium/brown_concrete",
    "chisel:chaotic_small/brown_concrete",
    "chisel:circular/brown_concrete",
    "chisel:cracked/brown_concrete",
    "chisel:cracked_bricks/brown_concrete",
    "chisel:cut/brown_concrete",
    "chisel:dent/brown_concrete",
    "chisel:encased_bricks/brown_concrete",
    "chisel:french/brown_concrete",
    "chisel:jellybean/brown_concrete",
    "chisel:large_tile/brown_concrete",
    "chisel:layer/brown_concrete",
    "chisel:mosaic/brown_concrete",
    "chisel:ornate/brown_concrete",
    "chisel:panel/brown_concrete",
    "chisel:pillar/brown_concrete",
    "chisel:prism/brown_concrete",
    "chisel:raw/brown_concrete",
    "chisel:road/brown_concrete",
    "chisel:slant/brown_concrete",
    "chisel:small_bricks/brown_concrete",
    "chisel:soft_bricks/brown_concrete",
    "chisel:solid_bricks/brown_concrete",
    "chisel:tiles_medium/brown_concrete",
    "chisel:tiles_small/brown_concrete",
    "chisel:triple_bricks/brown_concrete",
    "chisel:twist/brown_concrete",
    "chisel:weaver/brown_concrete",
    "chisel:zag/brown_concrete",
];

/// The `bricks` group, in the order `EzReg.Reg` then `GeneratedRegister` register it: the
/// vanilla block first (the base `EzReg` copies), then the family's thirty-two generated
/// styles (`GeneratedRegister.java:139-170`).
///
/// `EzReg.java` has no special case for bricks: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", "bricks"))` = `minecraft:bricks`, and the
/// two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const BRICKS_FAMILY: [&str; 33] = [
    "minecraft:bricks",
    "chisel:array/bricks",
    "chisel:braid/bricks",
    "chisel:chaotic_bricks/bricks",
    "chisel:chaotic_medium/bricks",
    "chisel:chaotic_small/bricks",
    "chisel:circular/bricks",
    "chisel:cracked/bricks",
    "chisel:cracked_bricks/bricks",
    "chisel:cut/bricks",
    "chisel:dent/bricks",
    "chisel:encased_bricks/bricks",
    "chisel:french/bricks",
    "chisel:jellybean/bricks",
    "chisel:large_tile/bricks",
    "chisel:layer/bricks",
    "chisel:mosaic/bricks",
    "chisel:ornate/bricks",
    "chisel:panel/bricks",
    "chisel:pillar/bricks",
    "chisel:prism/bricks",
    "chisel:raw/bricks",
    "chisel:road/bricks",
    "chisel:slant/bricks",
    "chisel:small_bricks/bricks",
    "chisel:soft_bricks/bricks",
    "chisel:solid_bricks/bricks",
    "chisel:tiles_medium/bricks",
    "chisel:tiles_small/bricks",
    "chisel:triple_bricks/bricks",
    "chisel:twist/bricks",
    "chisel:weaver/bricks",
    "chisel:zag/bricks",
];

/// The `cobblestone` group, in the order `EzReg.Reg` then `GeneratedRegister` register it: the
/// vanilla block first (the base `EzReg` copies), then the family's thirty-two generated
/// styles (`GeneratedRegister.java:238-269`).
///
/// `EzReg.java` has no special case for cobblestone: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", "cobblestone"))` =
/// `minecraft:cobblestone`, and the two styles whose name holds `pillar`/`twist` are
/// `PillarBlock`s - the jar's own blockstates give exactly those two the `axis` property.
pub const COBBLESTONE_FAMILY: [&str; 33] = [
    "minecraft:cobblestone",
    "chisel:array/cobblestone",
    "chisel:braid/cobblestone",
    "chisel:chaotic_bricks/cobblestone",
    "chisel:chaotic_medium/cobblestone",
    "chisel:chaotic_small/cobblestone",
    "chisel:circular/cobblestone",
    "chisel:cracked/cobblestone",
    "chisel:cracked_bricks/cobblestone",
    "chisel:cut/cobblestone",
    "chisel:dent/cobblestone",
    "chisel:encased_bricks/cobblestone",
    "chisel:french/cobblestone",
    "chisel:jellybean/cobblestone",
    "chisel:large_tile/cobblestone",
    "chisel:layer/cobblestone",
    "chisel:mosaic/cobblestone",
    "chisel:ornate/cobblestone",
    "chisel:panel/cobblestone",
    "chisel:pillar/cobblestone",
    "chisel:prism/cobblestone",
    "chisel:raw/cobblestone",
    "chisel:road/cobblestone",
    "chisel:slant/cobblestone",
    "chisel:small_bricks/cobblestone",
    "chisel:soft_bricks/cobblestone",
    "chisel:solid_bricks/cobblestone",
    "chisel:tiles_medium/cobblestone",
    "chisel:tiles_small/cobblestone",
    "chisel:triple_bricks/cobblestone",
    "chisel:twist/cobblestone",
    "chisel:weaver/cobblestone",
    "chisel:zag/cobblestone",
];

/// The `cyan_concrete` group, in the order `EzReg.Reg` then `GeneratedRegister` register it: the
/// vanilla block first (the base `EzReg` copies), then the family's thirty-two generated styles
/// (`GeneratedRegister.java:284-315`).
///
/// `EzReg.java` has no special case for concrete: the base is
/// `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` = `minecraft:cyan_concrete`,
/// and the two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const CYAN_CONCRETE_FAMILY: [&str; 33] = [
    "minecraft:cyan_concrete",
    "chisel:array/cyan_concrete",
    "chisel:braid/cyan_concrete",
    "chisel:chaotic_bricks/cyan_concrete",
    "chisel:chaotic_medium/cyan_concrete",
    "chisel:chaotic_small/cyan_concrete",
    "chisel:circular/cyan_concrete",
    "chisel:cracked/cyan_concrete",
    "chisel:cracked_bricks/cyan_concrete",
    "chisel:cut/cyan_concrete",
    "chisel:dent/cyan_concrete",
    "chisel:encased_bricks/cyan_concrete",
    "chisel:french/cyan_concrete",
    "chisel:jellybean/cyan_concrete",
    "chisel:large_tile/cyan_concrete",
    "chisel:layer/cyan_concrete",
    "chisel:mosaic/cyan_concrete",
    "chisel:ornate/cyan_concrete",
    "chisel:panel/cyan_concrete",
    "chisel:pillar/cyan_concrete",
    "chisel:prism/cyan_concrete",
    "chisel:raw/cyan_concrete",
    "chisel:road/cyan_concrete",
    "chisel:slant/cyan_concrete",
    "chisel:small_bricks/cyan_concrete",
    "chisel:soft_bricks/cyan_concrete",
    "chisel:solid_bricks/cyan_concrete",
    "chisel:tiles_medium/cyan_concrete",
    "chisel:tiles_small/cyan_concrete",
    "chisel:triple_bricks/cyan_concrete",
    "chisel:twist/cyan_concrete",
    "chisel:weaver/cyan_concrete",
    "chisel:zag/cyan_concrete",
];

/// The `diorite` group, in the order `VanillaChisel.Register` then `GeneratedRegister`
/// register it (`block/BlockRegister.java:7-11`; duplicates dropped keeping the first).
///
/// The first two are vanilla blocks - `VanillaChisel.java:43` registers `diorite` then
/// `polished_diorite` - so the chisel turns vanilla diorite into its polished form, the
/// polished form into a chisel variant, and a variant back into vanilla diorite.
/// `EzReg.java` has no special case for diorite: the base is `minecraft:diorite`, and the
/// two styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const DIORITE_FAMILY: [&str; 34] = [
    "minecraft:diorite",
    "minecraft:polished_diorite",
    "chisel:array/diorite",
    "chisel:braid/diorite",
    "chisel:chaotic_bricks/diorite",
    "chisel:chaotic_medium/diorite",
    "chisel:chaotic_small/diorite",
    "chisel:circular/diorite",
    "chisel:cracked/diorite",
    "chisel:cracked_bricks/diorite",
    "chisel:cut/diorite",
    "chisel:dent/diorite",
    "chisel:encased_bricks/diorite",
    "chisel:french/diorite",
    "chisel:jellybean/diorite",
    "chisel:large_tile/diorite",
    "chisel:layer/diorite",
    "chisel:mosaic/diorite",
    "chisel:ornate/diorite",
    "chisel:panel/diorite",
    "chisel:pillar/diorite",
    "chisel:prism/diorite",
    "chisel:raw/diorite",
    "chisel:road/diorite",
    "chisel:slant/diorite",
    "chisel:small_bricks/diorite",
    "chisel:soft_bricks/diorite",
    "chisel:solid_bricks/diorite",
    "chisel:tiles_medium/diorite",
    "chisel:tiles_small/diorite",
    "chisel:triple_bricks/diorite",
    "chisel:twist/diorite",
    "chisel:weaver/diorite",
    "chisel:zag/diorite",
];

/// The `end_stone` group: `VanillaChisel.java:31` registers `minecraft:end_stone` then
/// `minecraft:end_stone_bricks`, and `GeneratedRegister.java:437-468` adds the thirty-two
/// `chisel:<style>/end_stone` styles in file order (duplicates dropped keeping the first).
/// `EzReg.java` has no special case for end_stone: the base block is `minecraft:end_stone`,
/// and the styles whose name holds `pillar`/`twist` are `PillarBlock`s - the jar's own
/// blockstates give exactly those two the `axis` property.
pub const END_STONE_FAMILY: [&str; 34] = [
    "minecraft:end_stone",
    "minecraft:end_stone_bricks",
    "chisel:array/end_stone",
    "chisel:braid/end_stone",
    "chisel:chaotic_bricks/end_stone",
    "chisel:chaotic_medium/end_stone",
    "chisel:chaotic_small/end_stone",
    "chisel:circular/end_stone",
    "chisel:cracked/end_stone",
    "chisel:cracked_bricks/end_stone",
    "chisel:cut/end_stone",
    "chisel:dent/end_stone",
    "chisel:encased_bricks/end_stone",
    "chisel:french/end_stone",
    "chisel:jellybean/end_stone",
    "chisel:large_tile/end_stone",
    "chisel:layer/end_stone",
    "chisel:mosaic/end_stone",
    "chisel:ornate/end_stone",
    "chisel:panel/end_stone",
    "chisel:pillar/end_stone",
    "chisel:prism/end_stone",
    "chisel:raw/end_stone",
    "chisel:road/end_stone",
    "chisel:slant/end_stone",
    "chisel:small_bricks/end_stone",
    "chisel:soft_bricks/end_stone",
    "chisel:solid_bricks/end_stone",
    "chisel:tiles_medium/end_stone",
    "chisel:tiles_small/end_stone",
    "chisel:triple_bricks/end_stone",
    "chisel:twist/end_stone",
    "chisel:weaver/end_stone",
    "chisel:zag/end_stone",
];

/// Every group this slice carries. A conversion is looked up per family, so a member of one
/// material can never step into another's styles.
pub const FAMILIES: [&[&str]; 42] = [
    &ANDESITE_FAMILY,
    &BLACKSTONE_FAMILY,
    &NETHER_BRICK_FAMILY,
    &WHITE_WOOL_FAMILY,
    &BLACK_WOOL_FAMILY,
    &BLUE_WOOL_FAMILY,
    &BROWN_WOOL_FAMILY,
    &CYAN_WOOL_FAMILY,
    &GREEN_WOOL_FAMILY,
    &GRAY_WOOL_FAMILY,
    &LIGHT_BLUE_WOOL_FAMILY,
    &LIGHT_GRAY_WOOL_FAMILY,
    &LIME_WOOL_FAMILY,
    &MAGENTA_WOOL_FAMILY,
    &ORANGE_WOOL_FAMILY,
    &PINK_WOOL_FAMILY,
    &PURPLE_WOOL_FAMILY,
    &RED_WOOL_FAMILY,
    &YELLOW_WOOL_FAMILY,
    &LAPIS_BLOCK_FAMILY,
    &DIAMOND_BLOCK_FAMILY,
    &DIRT_FAMILY,
    &ACACIA_PLANKS_FAMILY,
    &BIRCH_PLANKS_FAMILY,
    &CRIMSON_PLANKS_FAMILY,
    &DARK_OAK_PLANKS_FAMILY,
    &EMERALD_BLOCK_FAMILY,
    &GOLD_BLOCK_FAMILY,
    &JUNGLE_PLANKS_FAMILY,
    &OAK_PLANKS_FAMILY,
    &SPRUCE_PLANKS_FAMILY,
    &IRON_BLOCK_FAMILY,
    &GLASS_FAMILY,
    &REDSTONE_BLOCK_FAMILY,
    &BLACK_CONCRETE_FAMILY,
    &BLUE_CONCRETE_FAMILY,
    &BROWN_CONCRETE_FAMILY,
    &BRICKS_FAMILY,
    &COBBLESTONE_FAMILY,
    &CYAN_CONCRETE_FAMILY,
    &DIORITE_FAMILY,
    &END_STONE_FAMILY,
];

/// The member after `current` in its own family, wrapping from the last to the first.
///
/// `None` when `current` is in no carried group: upstream leaves such a block alone (the
/// group lookup is empty, so `canMine` does nothing but still refuses the break).
#[must_use]
pub fn next_variant(current: &str) -> Option<&'static str> {
    FAMILIES.iter().find_map(|family| next_in(family, current))
}

/// Whether a chisel carrying `chosen` writes it over `target`.
///
/// This is upstream's second branch (`ChiselItem.canMine`): with a block in its bundle the
/// chisel does not walk the group at all, it writes that block. The two ids are compared on
/// their **last path segment** (`chisel:panel/andesite` answers `andesite`), and either one
/// containing the other is a match, so `minecraft:polished_andesite` and
/// `minecraft:andesite_slab` both take an `andesite` lock. A target whose segment names a
/// stair never matches: upstream refuses stairs outright.
#[must_use]
pub fn lock_matches(target: &str, chosen: &str) -> bool {
    let (target, chosen) = (segment(target), segment(chosen));
    if target.is_empty() || chosen.is_empty() {
        return false;
    }
    if target.contains("stairs") {
        return false;
    }
    target.contains(chosen) || chosen.contains(target)
}

/// The last `/`-separated segment of an id's path (`chisel:panel/andesite` answers `andesite`).
fn segment(id: &str) -> &str {
    let path = id.split_once(':').map_or(id, |(_, path)| path);
    path.rsplit('/').next().unwrap_or(path)
}

/// The member after `current` within `family`, or `None` when `current` is not in it.
fn next_in(family: &[&'static str], current: &str) -> Option<&'static str> {
    let index = family.iter().position(|member| *member == current)?;
    let next = (index + 1) % family.len();
    family.get(next).copied()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The 32 styles of the `andesite` family, in `GeneratedRegister` order: the group
    /// without its two vanilla members.
    const CARRIED: [&str; 32] = [
        "chisel:array/andesite",
        "chisel:braid/andesite",
        "chisel:chaotic_bricks/andesite",
        "chisel:chaotic_medium/andesite",
        "chisel:chaotic_small/andesite",
        "chisel:circular/andesite",
        "chisel:cracked/andesite",
        "chisel:cracked_bricks/andesite",
        "chisel:cut/andesite",
        "chisel:dent/andesite",
        "chisel:encased_bricks/andesite",
        "chisel:french/andesite",
        "chisel:jellybean/andesite",
        "chisel:large_tile/andesite",
        "chisel:layer/andesite",
        "chisel:mosaic/andesite",
        "chisel:ornate/andesite",
        "chisel:panel/andesite",
        "chisel:pillar/andesite",
        "chisel:prism/andesite",
        "chisel:raw/andesite",
        "chisel:road/andesite",
        "chisel:slant/andesite",
        "chisel:small_bricks/andesite",
        "chisel:soft_bricks/andesite",
        "chisel:solid_bricks/andesite",
        "chisel:tiles_medium/andesite",
        "chisel:tiles_small/andesite",
        "chisel:triple_bricks/andesite",
        "chisel:twist/andesite",
        "chisel:weaver/andesite",
        "chisel:zag/andesite",
    ];

    #[test]
    fn vanilla_andesite_converts_to_its_polished_form() {
        assert_eq!(
            next_variant("minecraft:andesite"),
            Some("minecraft:polished_andesite")
        );
    }

    #[test]
    fn the_first_chisel_style_follows_the_vanilla_pair() {
        assert_eq!(
            next_variant("minecraft:polished_andesite"),
            Some("chisel:array/andesite")
        );
        assert_eq!(
            next_variant("chisel:array/andesite"),
            Some("chisel:braid/andesite")
        );
    }

    #[test]
    fn the_last_member_wraps_to_the_first() {
        assert_eq!(
            next_variant("chisel:zag/andesite"),
            Some("minecraft:andesite")
        );
    }

    #[test]
    fn a_block_outside_the_family_is_refused() {
        for block in [
            "minecraft:gravel",
            "minecraft:air",
            "minecraft:stone",
            "chisel:array/stone", // the same style, a family this slice does not carry
            "chisel:array/andesite_", // a near miss, not the id
            // Upstream's lang names "Blackstone Zag" but the jar registers no such block.
            "chisel:zag/blackstone",
            "",
        ] {
            assert_eq!(
                next_variant(block),
                None,
                "{block} is not in the andesite group"
            );
        }
    }

    #[test]
    fn the_group_is_the_upstream_registration_order() {
        assert_eq!(
            ANDESITE_FAMILY.len(),
            34,
            "two vanilla members plus 32 styles"
        );
        assert_eq!(
            &ANDESITE_FAMILY[..2],
            &["minecraft:andesite", "minecraft:polished_andesite"]
        );
        assert_eq!(&ANDESITE_FAMILY[2..], &CARRIED);
    }

    #[test]
    fn every_member_appears_once() {
        let unique: std::collections::BTreeSet<&str> = ANDESITE_FAMILY.iter().copied().collect();
        assert_eq!(
            unique.len(),
            ANDESITE_FAMILY.len(),
            "the group has no duplicate"
        );
    }

    #[test]
    fn walking_the_group_visits_every_member_and_returns() {
        let mut seen = Vec::new();
        let mut current = ANDESITE_FAMILY[0];
        for _ in 0..ANDESITE_FAMILY.len() {
            seen.push(current);
            current = next_variant(current).expect("every member has a successor");
        }
        assert_eq!(current, ANDESITE_FAMILY[0], "the walk wraps after 34 steps");
        assert_eq!(
            seen, ANDESITE_FAMILY,
            "the walk visits each member once, in order"
        );
    }

    /// The five vanilla blackstone forms `VanillaChisel` puts in the group, in its order,
    /// then the one style `GeneratedRegister` adds.
    const BLACKSTONE_VANILLA: [&str; 5] = [
        "minecraft:blackstone",
        "minecraft:polished_blackstone",
        "minecraft:chiseled_polished_blackstone",
        "minecraft:polished_blackstone_bricks",
        "minecraft:cracked_polished_blackstone_bricks",
    ];

    #[test]
    fn the_blackstone_group_is_the_upstream_registration_order() {
        assert_eq!(
            BLACKSTONE_FAMILY.len(),
            6,
            "five vanilla members plus the one carried style"
        );
        assert_eq!(&BLACKSTONE_FAMILY[..5], &BLACKSTONE_VANILLA);
        assert_eq!(BLACKSTONE_FAMILY[5], "chisel:pillar/blackstone");
    }

    #[test]
    fn vanilla_blackstone_walks_its_vanilla_forms() {
        for pair in BLACKSTONE_VANILLA.windows(2) {
            assert_eq!(
                next_variant(pair[0]),
                Some(pair[1]),
                "{} should become {}",
                pair[0],
                pair[1]
            );
        }
        assert_eq!(
            next_variant("minecraft:cracked_polished_blackstone_bricks"),
            Some("chisel:pillar/blackstone"),
            "the vanilla forms lead into the one carried style"
        );
    }

    #[test]
    fn the_blackstone_style_wraps_to_vanilla() {
        assert_eq!(
            next_variant("chisel:pillar/blackstone"),
            Some("minecraft:blackstone")
        );
    }

    #[test]
    fn a_conversion_never_leaves_its_own_family() {
        for family in FAMILIES {
            for member in family {
                let next = next_variant(member).expect("every member has a successor");
                assert!(
                    family.contains(&next),
                    "{member} converted to {next}, which is in another family"
                );
            }
        }
        // The two directions that a single shared table would get wrong.
        assert_eq!(
            next_variant("chisel:pillar/blackstone"),
            Some("minecraft:blackstone"),
            "a blackstone style must not step into the andesite group"
        );
        assert_eq!(
            next_variant("chisel:zag/andesite"),
            Some("minecraft:andesite"),
            "an andesite style must not step into the blackstone group"
        );
    }

    #[test]
    fn no_block_belongs_to_two_families() {
        let total: usize = FAMILIES.iter().map(|family| family.len()).sum();
        let unique: std::collections::BTreeSet<&str> = FAMILIES
            .iter()
            .flat_map(|family| family.iter().copied())
            .collect();
        assert_eq!(
            unique.len(),
            total,
            "a block appears in more than one family"
        );
        assert_eq!(
            FAMILIES.len(),
            42,
            "andesite, blackstone, nether_brick, white_wool, black_wool, blue_wool, brown_wool, cyan_wool, green_wool, gray_wool, light_blue_wool, light_gray_wool, lime_wool, magenta_wool, orange_wool, pink_wool, purple_wool, red_wool, yellow_wool, lapis_block, diamond_block, dirt, acacia_planks, birch_planks, crimson_planks, dark_oak_planks, emerald_block, gold_block, jungle_planks, oak_planks, spruce_planks, iron_block, glass, redstone_block, black_concrete, blue_concrete, brown_concrete, bricks, cobblestone, cyan_concrete, diorite and end_stone"
        );
    }

    #[test]
    fn a_held_block_locks_the_conversion_to_its_material() {
        // `ChiselItem.canMine`'s second branch: the bundle's front block replaces the walk.
        for (target, chosen) in [
            ("chisel:array/andesite", "chisel:panel/andesite"),
            ("minecraft:andesite", "chisel:pillar/andesite"),
            ("minecraft:polished_andesite", "chisel:panel/andesite"),
            ("chisel:zag/andesite", "minecraft:polished_andesite"),
        ] {
            assert!(
                lock_matches(target, chosen),
                "{target} should take a lock on {chosen}"
            );
        }
    }

    #[test]
    fn a_lock_matches_by_containment_either_way() {
        // The comparison is `contains`, not equality, on the last path segment.
        assert!(
            lock_matches("minecraft:andesite_slab", "chisel:panel/andesite"),
            "a slab's segment contains the lock's"
        );
        assert!(
            lock_matches("minecraft:polished_andesite", "minecraft:andesite"),
            "a polished variant's segment contains the lock's"
        );
        assert!(
            lock_matches("chisel:array/andesite", "minecraft:andesite"),
            "the lock's segment is contained by the target's"
        );
    }

    #[test]
    fn a_lock_of_another_material_matches_nothing() {
        for (target, chosen) in [
            ("minecraft:blackstone", "chisel:panel/andesite"),
            ("chisel:pillar/andesite", "minecraft:blackstone"),
            ("minecraft:dirt", "minecraft:andesite"),
            ("minecraft:andesite", "minecraft:blackstone"),
            ("", "chisel:panel/andesite"),
            ("minecraft:andesite", ""),
            ("", ""),
        ] {
            assert!(
                !lock_matches(target, chosen),
                "{target} must not take a lock on {chosen}"
            );
        }
    }

    /// The `nether_bricks` vanilla group (`VanillaChisel`), in its order.
    const NETHER_BRICK_VANILLA: [&str; 3] = [
        "minecraft:nether_bricks",
        "minecraft:chiseled_nether_bricks",
        "minecraft:cracked_nether_bricks",
    ];

    #[test]
    fn the_nether_brick_group_is_the_upstream_registration_order() {
        assert_eq!(
            NETHER_BRICK_FAMILY.len(),
            6,
            "three vanilla members plus three styles"
        );
        assert_eq!(&NETHER_BRICK_FAMILY[..3], &NETHER_BRICK_VANILLA);
        assert_eq!(
            &NETHER_BRICK_FAMILY[3..],
            &[
                "chisel:mosaic/nether_brick",
                "chisel:pillar/nether_brick",
                "chisel:slant/nether_brick",
            ]
        );
    }

    #[test]
    fn vanilla_nether_bricks_walk_their_vanilla_forms() {
        for pair in NETHER_BRICK_VANILLA.windows(2) {
            assert_eq!(
                next_variant(pair[0]),
                Some(pair[1]),
                "{} should become {}",
                pair[0],
                pair[1]
            );
        }
        assert_eq!(
            next_variant("minecraft:cracked_nether_bricks"),
            Some("chisel:mosaic/nether_brick"),
            "the vanilla forms lead into the first carried style"
        );
    }

    #[test]
    fn the_last_nether_brick_style_wraps_to_vanilla() {
        assert_eq!(
            next_variant("chisel:slant/nether_brick"),
            Some("minecraft:nether_bricks")
        );
        assert_eq!(
            next_variant("chisel:pillar/nether_brick"),
            Some("chisel:slant/nether_brick")
        );
    }

    #[test]
    fn a_nether_brick_lock_matches_by_singular_plural_containment() {
        // The carried styles are `.../nether_brick` (singular) and the vanilla blocks are
        // `nether_bricks` (plural): containment either way is what lets a lock cross.
        assert!(lock_matches(
            "minecraft:nether_bricks",
            "chisel:pillar/nether_brick"
        ));
        assert!(lock_matches(
            "chisel:mosaic/nether_brick",
            "minecraft:nether_bricks"
        ));
        assert!(!lock_matches(
            "minecraft:nether_bricks",
            "chisel:panel/andesite"
        ));
    }

    #[test]
    fn the_white_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            WHITE_WOOL_FAMILY.len(),
            3,
            "the vanilla block plus its two styles"
        );
        assert_eq!(
            WHITE_WOOL_FAMILY,
            [
                "minecraft:white_wool",
                "chisel:legacy/white_wool",
                "chisel:llama/white_wool",
            ]
        );
    }

    #[test]
    fn vanilla_white_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:white_wool"),
            Some("chisel:legacy/white_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/white_wool"),
            Some("chisel:llama/white_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/white_wool"),
            Some("minecraft:white_wool"),
            "the last white-wool style wraps to vanilla white wool"
        );
        // Every wool is carried now; a block outside every family is left alone.
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_black_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            BLACK_WOOL_FAMILY,
            [
                "minecraft:black_wool",
                "chisel:legacy/black_wool",
                "chisel:llama/black_wool",
            ]
        );
    }

    #[test]
    fn vanilla_black_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:black_wool"),
            Some("chisel:legacy/black_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/black_wool"),
            Some("chisel:llama/black_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/black_wool"),
            Some("minecraft:black_wool"),
            "the last black-wool style wraps to vanilla black wool"
        );
        // White wool is its own family: the walk must never cross colours.
        assert_eq!(
            next_variant("minecraft:white_wool"),
            Some("chisel:legacy/white_wool")
        );
    }

    #[test]
    fn the_blue_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            BLUE_WOOL_FAMILY,
            [
                "minecraft:blue_wool",
                "chisel:legacy/blue_wool",
                "chisel:llama/blue_wool",
            ]
        );
    }

    #[test]
    fn vanilla_blue_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:blue_wool"),
            Some("chisel:legacy/blue_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/blue_wool"),
            Some("chisel:llama/blue_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/blue_wool"),
            Some("minecraft:blue_wool"),
            "the last blue-wool style wraps to vanilla blue wool"
        );
        // Black wool is its own family: the walk must never cross colours.
        assert_eq!(
            next_variant("minecraft:black_wool"),
            Some("chisel:legacy/black_wool")
        );
        // A block outside every family is left alone.
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_brown_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            BROWN_WOOL_FAMILY,
            [
                "minecraft:brown_wool",
                "chisel:legacy/brown_wool",
                "chisel:llama/brown_wool",
            ]
        );
    }

    #[test]
    fn vanilla_brown_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:brown_wool"),
            Some("chisel:legacy/brown_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/brown_wool"),
            Some("chisel:llama/brown_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/brown_wool"),
            Some("minecraft:brown_wool"),
            "the last brown-wool style wraps to vanilla brown wool"
        );
        // Blue wool is its own family: the walk must never cross colours.
        assert_eq!(
            next_variant("minecraft:blue_wool"),
            Some("chisel:legacy/blue_wool")
        );
    }

    #[test]
    fn the_cyan_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            CYAN_WOOL_FAMILY,
            [
                "minecraft:cyan_wool",
                "chisel:legacy/cyan_wool",
                "chisel:llama/cyan_wool",
            ]
        );
    }

    #[test]
    fn vanilla_cyan_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:cyan_wool"),
            Some("chisel:legacy/cyan_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/cyan_wool"),
            Some("chisel:llama/cyan_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/cyan_wool"),
            Some("minecraft:cyan_wool"),
            "the last cyan-wool style wraps to vanilla cyan wool"
        );
        // Brown wool is its own family: the walk never crosses colours.
        assert_eq!(
            next_variant("minecraft:brown_wool"),
            Some("chisel:legacy/brown_wool")
        );
        // A block outside every family is left alone.
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_green_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            GREEN_WOOL_FAMILY,
            [
                "minecraft:green_wool",
                "chisel:legacy/green_wool",
                "chisel:llama/green_wool",
            ]
        );
    }

    #[test]
    fn vanilla_green_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:green_wool"),
            Some("chisel:legacy/green_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/green_wool"),
            Some("chisel:llama/green_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/green_wool"),
            Some("minecraft:green_wool"),
            "the last green-wool style wraps to vanilla green wool"
        );
        // Cyan wool is its own family: the walk never crosses colours.
        assert_eq!(
            next_variant("minecraft:cyan_wool"),
            Some("chisel:legacy/cyan_wool")
        );
    }

    #[test]
    fn the_gray_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            GRAY_WOOL_FAMILY,
            [
                "minecraft:gray_wool",
                "chisel:legacy/gray_wool",
                "chisel:llama/gray_wool",
            ]
        );
    }

    #[test]
    fn vanilla_gray_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:gray_wool"),
            Some("chisel:legacy/gray_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/gray_wool"),
            Some("chisel:llama/gray_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/gray_wool"),
            Some("minecraft:gray_wool"),
            "the last gray-wool style wraps to vanilla gray wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:green_wool"),
            Some("chisel:legacy/green_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_light_blue_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            LIGHT_BLUE_WOOL_FAMILY,
            [
                "minecraft:light_blue_wool",
                "chisel:legacy/light_blue_wool",
                "chisel:llama/light_blue_wool",
            ]
        );
    }

    #[test]
    fn vanilla_light_blue_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:light_blue_wool"),
            Some("chisel:legacy/light_blue_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/light_blue_wool"),
            Some("chisel:llama/light_blue_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/light_blue_wool"),
            Some("minecraft:light_blue_wool"),
            "the last light_blue-wool style wraps to vanilla light_blue wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:gray_wool"),
            Some("chisel:legacy/gray_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_light_gray_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            LIGHT_GRAY_WOOL_FAMILY,
            [
                "minecraft:light_gray_wool",
                "chisel:legacy/light_gray_wool",
                "chisel:llama/light_gray_wool",
            ]
        );
    }

    #[test]
    fn vanilla_light_gray_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:light_gray_wool"),
            Some("chisel:legacy/light_gray_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/light_gray_wool"),
            Some("chisel:llama/light_gray_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/light_gray_wool"),
            Some("minecraft:light_gray_wool"),
            "the last light_gray-wool style wraps to vanilla light_gray wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:light_blue_wool"),
            Some("chisel:legacy/light_blue_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn a_stair_is_never_locked() {
        // Upstream refuses `compare[1].contains("stairs")` before it compares anything; a
        // slab of the same material is not refused, so this is the stair rule alone.
        assert!(!lock_matches(
            "minecraft:andesite_stairs",
            "chisel:panel/andesite"
        ));
        assert!(lock_matches(
            "minecraft:andesite_slab",
            "chisel:panel/andesite"
        ));
    }

    #[test]
    fn the_lime_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            LIME_WOOL_FAMILY,
            [
                "minecraft:lime_wool",
                "chisel:legacy/lime_wool",
                "chisel:llama/lime_wool",
            ]
        );
    }

    #[test]
    fn vanilla_lime_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:lime_wool"),
            Some("chisel:legacy/lime_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/lime_wool"),
            Some("chisel:llama/lime_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/lime_wool"),
            Some("minecraft:lime_wool"),
            "the last lime-wool style wraps to vanilla lime wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:light_gray_wool"),
            Some("chisel:legacy/light_gray_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_magenta_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            MAGENTA_WOOL_FAMILY,
            [
                "minecraft:magenta_wool",
                "chisel:legacy/magenta_wool",
                "chisel:llama/magenta_wool",
            ]
        );
    }

    #[test]
    fn vanilla_magenta_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:magenta_wool"),
            Some("chisel:legacy/magenta_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/magenta_wool"),
            Some("chisel:llama/magenta_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/magenta_wool"),
            Some("minecraft:magenta_wool"),
            "the last magenta-wool style wraps to vanilla magenta wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:lime_wool"),
            Some("chisel:legacy/lime_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_orange_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            ORANGE_WOOL_FAMILY,
            [
                "minecraft:orange_wool",
                "chisel:legacy/orange_wool",
                "chisel:llama/orange_wool",
            ]
        );
    }

    #[test]
    fn vanilla_orange_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:orange_wool"),
            Some("chisel:legacy/orange_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/orange_wool"),
            Some("chisel:llama/orange_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/orange_wool"),
            Some("minecraft:orange_wool"),
            "the last orange-wool style wraps to vanilla orange wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:magenta_wool"),
            Some("chisel:legacy/magenta_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_pink_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            PINK_WOOL_FAMILY,
            [
                "minecraft:pink_wool",
                "chisel:legacy/pink_wool",
                "chisel:llama/pink_wool",
            ]
        );
    }

    #[test]
    fn vanilla_pink_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:pink_wool"),
            Some("chisel:legacy/pink_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/pink_wool"),
            Some("chisel:llama/pink_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/pink_wool"),
            Some("minecraft:pink_wool"),
            "the last pink-wool style wraps to vanilla pink wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:orange_wool"),
            Some("chisel:legacy/orange_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_purple_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            PURPLE_WOOL_FAMILY,
            [
                "minecraft:purple_wool",
                "chisel:legacy/purple_wool",
                "chisel:llama/purple_wool",
            ]
        );
    }

    #[test]
    fn vanilla_purple_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:purple_wool"),
            Some("chisel:legacy/purple_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/purple_wool"),
            Some("chisel:llama/purple_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/purple_wool"),
            Some("minecraft:purple_wool"),
            "the last purple-wool style wraps to vanilla purple wool"
        );
        // Another carried wool is its own family, and an uncarried one is no family at all.
        assert_eq!(
            next_variant("minecraft:pink_wool"),
            Some("chisel:legacy/pink_wool")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_red_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            RED_WOOL_FAMILY,
            [
                "minecraft:red_wool",
                "chisel:legacy/red_wool",
                "chisel:llama/red_wool",
            ]
        );
    }

    #[test]
    fn vanilla_red_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:red_wool"),
            Some("chisel:legacy/red_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/red_wool"),
            Some("chisel:llama/red_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/red_wool"),
            Some("minecraft:red_wool"),
            "the last red-wool style wraps to vanilla red wool"
        );
        // Another carried wool is its own family: the walk never crosses colours.
        assert_eq!(
            next_variant("minecraft:purple_wool"),
            Some("chisel:legacy/purple_wool")
        );
    }

    #[test]
    fn the_yellow_wool_group_is_the_upstream_registration_order() {
        assert_eq!(
            YELLOW_WOOL_FAMILY,
            [
                "minecraft:yellow_wool",
                "chisel:legacy/yellow_wool",
                "chisel:llama/yellow_wool",
            ]
        );
    }

    #[test]
    fn vanilla_yellow_wool_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:yellow_wool"),
            Some("chisel:legacy/yellow_wool")
        );
        assert_eq!(
            next_variant("chisel:legacy/yellow_wool"),
            Some("chisel:llama/yellow_wool")
        );
        assert_eq!(
            next_variant("chisel:llama/yellow_wool"),
            Some("minecraft:yellow_wool"),
            "the last yellow-wool style wraps to vanilla yellow wool"
        );
        // Another carried wool is its own family: the walk never crosses colours.
        assert_eq!(
            next_variant("minecraft:red_wool"),
            Some("chisel:legacy/red_wool")
        );
    }

    #[test]
    fn the_lapis_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            LAPIS_BLOCK_FAMILY,
            [
                "minecraft:lapis_block",
                "chisel:chunky/lapis_block",
                "chisel:large_tile/lapis_block",
                "chisel:masonry/lapis_block",
                "chisel:ornate/lapis_block",
                "chisel:ornatelayer/lapis_block",
                "chisel:panel/lapis_block",
                "chisel:panelclassic/lapis_block",
                "chisel:smooth/lapis_block",
                "chisel:zelda/lapis_block",
            ]
        );
    }

    #[test]
    fn vanilla_lapis_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:lapis_block"),
            Some("chisel:chunky/lapis_block")
        );
        assert_eq!(
            next_variant("chisel:ornate/lapis_block"),
            Some("chisel:ornatelayer/lapis_block")
        );
        assert_eq!(
            next_variant("chisel:zelda/lapis_block"),
            Some("minecraft:lapis_block"),
            "the last lapis style wraps to vanilla lapis"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:nether_bricks"),
            Some("minecraft:chiseled_nether_bricks")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_diamond_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            DIAMOND_BLOCK_FAMILY,
            [
                "minecraft:diamond_block",
                "chisel:bismuth/diamond_block",
                "chisel:cells/diamond_block",
                "chisel:crushed/diamond_block",
                "chisel:embossed/diamond_block",
                "chisel:four/diamond_block",
                "chisel:fourornate/diamond_block",
                "chisel:gem/diamond_block",
                "chisel:ornatelayer/diamond_block",
                "chisel:simple/diamond_block",
                "chisel:space/diamond_block",
                "chisel:spaceblack/diamond_block",
                "chisel:zelda/diamond_block",
            ]
        );
    }

    #[test]
    fn vanilla_diamond_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:diamond_block"),
            Some("chisel:bismuth/diamond_block")
        );
        assert_eq!(
            next_variant("chisel:fourornate/diamond_block"),
            Some("chisel:gem/diamond_block")
        );
        assert_eq!(
            next_variant("chisel:zelda/diamond_block"),
            Some("minecraft:diamond_block"),
            "the last diamond style wraps to vanilla diamond"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:lapis_block"),
            Some("chisel:chunky/lapis_block")
        );
        assert_eq!(next_variant("minecraft:gravel"), None);
    }

    #[test]
    fn the_dirt_group_is_the_upstream_registration_order() {
        assert_eq!(
            DIRT_FAMILY,
            [
                "minecraft:dirt",
                "chisel:bricks/dirt",
                "chisel:bricks2/dirt",
                "chisel:bricks3/dirt",
                "chisel:chunky/dirt",
                "chisel:cobble/dirt",
                "chisel:happy/dirt",
                "chisel:horizontal/dirt",
                "chisel:layer/dirt",
                "chisel:panel/dirt",
                "chisel:reinforced/dirt",
                "chisel:reinforcedcobble/dirt",
                "chisel:vertical/dirt",
            ]
        );
    }

    #[test]
    fn vanilla_dirt_walks_its_styles_and_wraps() {
        assert_eq!(next_variant("minecraft:dirt"), Some("chisel:bricks/dirt"));
        assert_eq!(
            next_variant("chisel:bricks/dirt"),
            Some("chisel:bricks2/dirt")
        );
        assert_eq!(
            next_variant("chisel:vertical/dirt"),
            Some("minecraft:dirt"),
            "the last dirt style wraps to vanilla dirt"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:diamond_block"),
            Some("chisel:bismuth/diamond_block")
        );
    }

    #[test]
    fn the_acacia_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            ACACIA_PLANKS_FAMILY,
            [
                "minecraft:acacia_planks",
                "chisel:braid/acacia_planks",
                "chisel:crude_horizontal/acacia_planks",
                "chisel:crude_paneling/acacia_planks",
                "chisel:crude_vertical/acacia_planks",
                "chisel:encased/acacia_planks",
                "chisel:encased_large/acacia_planks",
                "chisel:encased_smooth/acacia_planks",
                "chisel:large/acacia_planks",
                "chisel:log_bordered/acacia_planks",
                "chisel:paneling/acacia_planks",
                "chisel:shipping_crate/acacia_planks",
                "chisel:smooth/acacia_planks",
                "chisel:stacked/acacia_planks",
                "chisel:vertical/acacia_planks",
            ]
        );
    }

    #[test]
    fn vanilla_acacia_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:acacia_planks"),
            Some("chisel:braid/acacia_planks")
        );
        assert_eq!(
            next_variant("chisel:encased/acacia_planks"),
            Some("chisel:encased_large/acacia_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/acacia_planks"),
            Some("minecraft:acacia_planks"),
            "the last acacia-planks style wraps to vanilla acacia planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(next_variant("minecraft:dirt"), Some("chisel:bricks/dirt"));
    }

    #[test]
    fn the_birch_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            BIRCH_PLANKS_FAMILY,
            [
                "minecraft:birch_planks",
                "chisel:braid/birch_planks",
                "chisel:crude_horizontal/birch_planks",
                "chisel:crude_paneling/birch_planks",
                "chisel:crude_vertical/birch_planks",
                "chisel:encased/birch_planks",
                "chisel:encased_large/birch_planks",
                "chisel:encased_smooth/birch_planks",
                "chisel:large/birch_planks",
                "chisel:log_bordered/birch_planks",
                "chisel:paneling/birch_planks",
                "chisel:shipping_crate/birch_planks",
                "chisel:smooth/birch_planks",
                "chisel:stacked/birch_planks",
                "chisel:vertical/birch_planks",
            ]
        );
    }

    #[test]
    fn vanilla_birch_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:birch_planks"),
            Some("chisel:braid/birch_planks")
        );
        assert_eq!(
            next_variant("chisel:crude_horizontal/birch_planks"),
            Some("chisel:crude_paneling/birch_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/birch_planks"),
            Some("minecraft:birch_planks"),
            "the last birch-planks style wraps to vanilla birch planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:acacia_planks"),
            Some("chisel:braid/acacia_planks")
        );
    }

    #[test]
    fn the_crimson_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            CRIMSON_PLANKS_FAMILY,
            [
                "minecraft:crimson_planks",
                "chisel:braid/crimson_planks",
                "chisel:crude_horizontal/crimson_planks",
                "chisel:crude_paneling/crimson_planks",
                "chisel:crude_vertical/crimson_planks",
                "chisel:encased/crimson_planks",
                "chisel:encased_large/crimson_planks",
                "chisel:encased_smooth/crimson_planks",
                "chisel:large/crimson_planks",
                "chisel:log_bordered/crimson_planks",
                "chisel:paneling/crimson_planks",
                "chisel:shipping_crate/crimson_planks",
                "chisel:smooth/crimson_planks",
                "chisel:stacked/crimson_planks",
                "chisel:vertical/crimson_planks",
            ]
        );
    }

    #[test]
    fn vanilla_crimson_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:crimson_planks"),
            Some("chisel:braid/crimson_planks")
        );
        assert_eq!(
            next_variant("chisel:crude_horizontal/crimson_planks"),
            Some("chisel:crude_paneling/crimson_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/crimson_planks"),
            Some("minecraft:crimson_planks"),
            "the last crimson-planks style wraps to vanilla crimson planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:birch_planks"),
            Some("chisel:braid/birch_planks")
        );
    }

    #[test]
    fn the_dark_oak_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            DARK_OAK_PLANKS_FAMILY,
            [
                "minecraft:dark_oak_planks",
                "chisel:braid/dark_oak_planks",
                "chisel:crude_horizontal/dark_oak_planks",
                "chisel:crude_paneling/dark_oak_planks",
                "chisel:crude_vertical/dark_oak_planks",
                "chisel:encased/dark_oak_planks",
                "chisel:encased_large/dark_oak_planks",
                "chisel:encased_smooth/dark_oak_planks",
                "chisel:large/dark_oak_planks",
                "chisel:log_bordered/dark_oak_planks",
                "chisel:paneling/dark_oak_planks",
                "chisel:shipping_crate/dark_oak_planks",
                "chisel:smooth/dark_oak_planks",
                "chisel:stacked/dark_oak_planks",
                "chisel:vertical/dark_oak_planks",
            ]
        );
    }

    #[test]
    fn vanilla_dark_oak_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:dark_oak_planks"),
            Some("chisel:braid/dark_oak_planks")
        );
        assert_eq!(
            next_variant("chisel:crude_horizontal/dark_oak_planks"),
            Some("chisel:crude_paneling/dark_oak_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/dark_oak_planks"),
            Some("minecraft:dark_oak_planks"),
            "the last dark-oak-planks style wraps to vanilla dark oak planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:crimson_planks"),
            Some("chisel:braid/crimson_planks")
        );
    }

    #[test]
    fn the_emerald_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            EMERALD_BLOCK_FAMILY,
            [
                "minecraft:emerald_block",
                "chisel:bismuth/emerald_block",
                "chisel:cells/emerald_block",
                "chisel:chunky/emerald_block",
                "chisel:circular/emerald_block",
                "chisel:four/emerald_block",
                "chisel:fourornate/emerald_block",
                "chisel:goldborder/emerald_block",
                "chisel:masonry/emerald_block",
                "chisel:ornate/emerald_block",
                "chisel:panel/emerald_block",
                "chisel:panelclassic/emerald_block",
                "chisel:prism/emerald_block",
                "chisel:smooth/emerald_block",
                "chisel:zelda/emerald_block",
            ]
        );
    }

    #[test]
    fn vanilla_emerald_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:emerald_block"),
            Some("chisel:bismuth/emerald_block")
        );
        assert_eq!(
            next_variant("chisel:fourornate/emerald_block"),
            Some("chisel:goldborder/emerald_block")
        );
        assert_eq!(
            next_variant("chisel:zelda/emerald_block"),
            Some("minecraft:emerald_block"),
            "the last emerald style wraps to vanilla emerald"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:dark_oak_planks"),
            Some("chisel:braid/dark_oak_planks")
        );
    }

    #[test]
    fn the_gold_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            GOLD_BLOCK_FAMILY,
            [
                "minecraft:gold_block",
                "chisel:brick/gold_block",
                "chisel:cart/gold_block",
                "chisel:coin_heads/gold_block",
                "chisel:coin_tails/gold_block",
                "chisel:crate_dark/gold_block",
                "chisel:crate_light/gold_block",
                "chisel:largeingot/gold_block",
                "chisel:plates/gold_block",
                "chisel:rivets/gold_block",
                "chisel:simple/gold_block",
                "chisel:smallingot/gold_block",
                "chisel:space/gold_block",
                "chisel:spaceblack/gold_block",
                "chisel:star/gold_block",
            ]
        );
    }

    #[test]
    fn vanilla_gold_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:gold_block"),
            Some("chisel:brick/gold_block")
        );
        assert_eq!(
            next_variant("chisel:brick/gold_block"),
            Some("chisel:cart/gold_block")
        );
        assert_eq!(
            next_variant("chisel:star/gold_block"),
            Some("minecraft:gold_block"),
            "the last gold style wraps to vanilla gold"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:emerald_block"),
            Some("chisel:bismuth/emerald_block")
        );
    }

    #[test]
    fn the_jungle_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            JUNGLE_PLANKS_FAMILY,
            [
                "minecraft:jungle_planks",
                "chisel:braid/jungle_planks",
                "chisel:crude_horizontal/jungle_planks",
                "chisel:crude_paneling/jungle_planks",
                "chisel:crude_vertical/jungle_planks",
                "chisel:encased/jungle_planks",
                "chisel:encased_large/jungle_planks",
                "chisel:encased_smooth/jungle_planks",
                "chisel:large/jungle_planks",
                "chisel:log_bordered/jungle_planks",
                "chisel:paneling/jungle_planks",
                "chisel:shipping_crate/jungle_planks",
                "chisel:smooth/jungle_planks",
                "chisel:stacked/jungle_planks",
                "chisel:vertical/jungle_planks",
            ]
        );
    }

    #[test]
    fn vanilla_jungle_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:jungle_planks"),
            Some("chisel:braid/jungle_planks")
        );
        assert_eq!(
            next_variant("chisel:crude_horizontal/jungle_planks"),
            Some("chisel:crude_paneling/jungle_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/jungle_planks"),
            Some("minecraft:jungle_planks"),
            "the last jungle-planks style wraps to vanilla jungle planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:dark_oak_planks"),
            Some("chisel:braid/dark_oak_planks")
        );
    }

    #[test]
    fn the_oak_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            OAK_PLANKS_FAMILY,
            [
                "minecraft:oak_planks",
                "chisel:braid/oak_planks",
                "chisel:crude_horizontal/oak_planks",
                "chisel:crude_paneling/oak_planks",
                "chisel:crude_vertical/oak_planks",
                "chisel:encased/oak_planks",
                "chisel:encased_large/oak_planks",
                "chisel:encased_smooth/oak_planks",
                "chisel:large/oak_planks",
                "chisel:log_bordered/oak_planks",
                "chisel:paneling/oak_planks",
                "chisel:shipping_crate/oak_planks",
                "chisel:smooth/oak_planks",
                "chisel:stacked/oak_planks",
                "chisel:vertical/oak_planks",
            ]
        );
    }

    #[test]
    fn vanilla_oak_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:oak_planks"),
            Some("chisel:braid/oak_planks")
        );
        assert_eq!(
            next_variant("chisel:crude_horizontal/oak_planks"),
            Some("chisel:crude_paneling/oak_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/oak_planks"),
            Some("minecraft:oak_planks"),
            "the last oak-planks style wraps to vanilla oak planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:jungle_planks"),
            Some("chisel:braid/jungle_planks")
        );
    }

    #[test]
    fn the_spruce_planks_group_is_the_upstream_registration_order() {
        assert_eq!(
            SPRUCE_PLANKS_FAMILY,
            [
                "minecraft:spruce_planks",
                "chisel:braid/spruce_planks",
                "chisel:crude_horizontal/spruce_planks",
                "chisel:crude_paneling/spruce_planks",
                "chisel:crude_vertical/spruce_planks",
                "chisel:encased/spruce_planks",
                "chisel:encased_large/spruce_planks",
                "chisel:encased_smooth/spruce_planks",
                "chisel:large/spruce_planks",
                "chisel:log_bordered/spruce_planks",
                "chisel:paneling/spruce_planks",
                "chisel:shipping_crate/spruce_planks",
                "chisel:smooth/spruce_planks",
                "chisel:stacked/spruce_planks",
                "chisel:vertical/spruce_planks",
            ]
        );
    }

    #[test]
    fn vanilla_spruce_planks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:spruce_planks"),
            Some("chisel:braid/spruce_planks")
        );
        assert_eq!(
            next_variant("chisel:stacked/spruce_planks"),
            Some("chisel:vertical/spruce_planks")
        );
        assert_eq!(
            next_variant("chisel:vertical/spruce_planks"),
            Some("minecraft:spruce_planks"),
            "the last spruce-planks style wraps to vanilla spruce planks"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:oak_planks"),
            Some("chisel:braid/oak_planks")
        );
    }

    #[test]
    fn the_iron_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            IRON_BLOCK_FAMILY,
            [
                "minecraft:iron_block",
                "chisel:brick/iron_block",
                "chisel:coin_heads/iron_block",
                "chisel:coin_tails/iron_block",
                "chisel:crate_dark/iron_block",
                "chisel:crate_light/iron_block",
                "chisel:gears/iron_block",
                "chisel:largeingot/iron_block",
                "chisel:moon/iron_block",
                "chisel:plates/iron_block",
                "chisel:rivets/iron_block",
                "chisel:simple/iron_block",
                "chisel:smallingot/iron_block",
                "chisel:space/iron_block",
                "chisel:spaceblack/iron_block",
                "chisel:vents/iron_block",
            ]
        );
    }

    #[test]
    fn vanilla_iron_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:iron_block"),
            Some("chisel:brick/iron_block")
        );
        assert_eq!(
            next_variant("chisel:coin_heads/iron_block"),
            Some("chisel:coin_tails/iron_block")
        );
        assert_eq!(
            next_variant("chisel:vents/iron_block"),
            Some("minecraft:iron_block"),
            "the last iron-block style wraps to vanilla iron block"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:spruce_planks"),
            Some("chisel:braid/spruce_planks")
        );
    }

    #[test]
    fn the_glass_group_is_the_upstream_registration_order() {
        assert_eq!(
            GLASS_FAMILY,
            [
                "minecraft:glass",
                "chisel:bubble/glass",
                "chisel:chinese/glass",
                "chisel:chinese2/glass",
                "chisel:chrono/glass",
                "chisel:dungeon/glass",
                "chisel:ironfencemodern/glass",
                "chisel:japanese/glass",
                "chisel:japanese2/glass",
                "chisel:light/glass",
                "chisel:noborder/glass",
                "chisel:ornatesteel/glass",
                "chisel:ornatesteel_old/glass",
                "chisel:screen/glass",
                "chisel:shale/glass",
                "chisel:steelframe/glass",
                "chisel:stone/glass",
                "chisel:streak/glass",
                "chisel:thick/glass",
                "chisel:thin/glass",
            ]
        );
    }

    #[test]
    fn vanilla_glass_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:glass"),
            Some("chisel:bubble/glass"),
            "vanilla glass steps to the first glass style"
        );
        assert_eq!(
            next_variant("chisel:bubble/glass"),
            Some("chisel:chinese/glass")
        );
        assert_eq!(
            next_variant("chisel:thin/glass"),
            Some("minecraft:glass"),
            "the last glass style wraps to vanilla glass"
        );
        // Another carried family still walks its own members.
        assert_eq!(
            next_variant("minecraft:iron_block"),
            Some("chisel:brick/iron_block")
        );
    }

    #[test]
    fn the_redstone_block_group_is_the_upstream_registration_order() {
        assert_eq!(
            REDSTONE_BLOCK_FAMILY,
            [
                "minecraft:redstone_block",
                "chisel:array/redstone_block",
                "chisel:braid/redstone_block",
                "chisel:chaotic_medium/redstone_block",
                "chisel:chaotic_small/redstone_block",
                "chisel:circular/redstone_block",
                "chisel:cracked/redstone_block",
                "chisel:cracked_bricks/redstone_block",
                "chisel:dent/redstone_block",
                "chisel:encased_bricks/redstone_block",
                "chisel:french/redstone_block",
                "chisel:jellybean/redstone_block",
                "chisel:large_tile/redstone_block",
                "chisel:layer/redstone_block",
                "chisel:mosaic/redstone_block",
                "chisel:ornate/redstone_block",
                "chisel:panel/redstone_block",
                "chisel:pillar/redstone_block",
                "chisel:prism/redstone_block",
                "chisel:road/redstone_block",
                "chisel:slant/redstone_block",
                "chisel:small_bricks/redstone_block",
                "chisel:soft_bricks/redstone_block",
                "chisel:solid_bricks/redstone_block",
                "chisel:tiles_medium/redstone_block",
                "chisel:tiles_small/redstone_block",
                "chisel:triple_bricks/redstone_block",
                "chisel:twist/redstone_block",
            ]
        );
    }

    #[test]
    fn vanilla_redstone_block_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:redstone_block"),
            Some("chisel:array/redstone_block")
        );
        assert_eq!(
            next_variant("chisel:panel/redstone_block"),
            Some("chisel:pillar/redstone_block")
        );
        assert_eq!(
            next_variant("chisel:twist/redstone_block"),
            Some("minecraft:redstone_block"),
            "the last redstone style wraps to vanilla redstone"
        );
        // Another carried family still walks its own members.
        assert_eq!(next_variant("minecraft:glass"), Some("chisel:bubble/glass"));
    }

    #[test]
    fn the_black_concrete_group_is_the_upstream_registration_order() {
        assert_eq!(
            BLACK_CONCRETE_FAMILY,
            [
                "minecraft:black_concrete",
                "chisel:array/black_concrete",
                "chisel:braid/black_concrete",
                "chisel:chaotic_bricks/black_concrete",
                "chisel:chaotic_medium/black_concrete",
                "chisel:chaotic_small/black_concrete",
                "chisel:circular/black_concrete",
                "chisel:cracked/black_concrete",
                "chisel:cracked_bricks/black_concrete",
                "chisel:cut/black_concrete",
                "chisel:dent/black_concrete",
                "chisel:encased_bricks/black_concrete",
                "chisel:french/black_concrete",
                "chisel:jellybean/black_concrete",
                "chisel:large_tile/black_concrete",
                "chisel:layer/black_concrete",
                "chisel:mosaic/black_concrete",
                "chisel:ornate/black_concrete",
                "chisel:panel/black_concrete",
                "chisel:pillar/black_concrete",
                "chisel:prism/black_concrete",
                "chisel:raw/black_concrete",
                "chisel:road/black_concrete",
                "chisel:slant/black_concrete",
                "chisel:small_bricks/black_concrete",
                "chisel:soft_bricks/black_concrete",
                "chisel:solid_bricks/black_concrete",
                "chisel:tiles_medium/black_concrete",
                "chisel:tiles_small/black_concrete",
                "chisel:triple_bricks/black_concrete",
                "chisel:twist/black_concrete",
                "chisel:weaver/black_concrete",
                "chisel:zag/black_concrete",
            ]
        );
    }

    #[test]
    fn vanilla_black_concrete_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:black_concrete"),
            Some("chisel:array/black_concrete")
        );
        assert_eq!(
            next_variant("chisel:array/black_concrete"),
            Some("chisel:braid/black_concrete")
        );
        assert_eq!(
            next_variant("chisel:zag/black_concrete"),
            Some("minecraft:black_concrete"),
            "the last black-concrete style wraps to vanilla black concrete"
        );
        // Another carried family still walks its own members, and an uncarried
        // concrete is no family at all.
        assert_eq!(
            next_variant("minecraft:redstone_block"),
            Some("chisel:array/redstone_block")
        );
        assert_eq!(next_variant("minecraft:white_concrete"), None);
    }

    #[test]
    fn the_blue_concrete_group_is_the_upstream_registration_order() {
        assert_eq!(
            BLUE_CONCRETE_FAMILY,
            [
                "minecraft:blue_concrete",
                "chisel:array/blue_concrete",
                "chisel:braid/blue_concrete",
                "chisel:chaotic_bricks/blue_concrete",
                "chisel:chaotic_medium/blue_concrete",
                "chisel:chaotic_small/blue_concrete",
                "chisel:circular/blue_concrete",
                "chisel:cracked/blue_concrete",
                "chisel:cracked_bricks/blue_concrete",
                "chisel:cut/blue_concrete",
                "chisel:dent/blue_concrete",
                "chisel:encased_bricks/blue_concrete",
                "chisel:french/blue_concrete",
                "chisel:jellybean/blue_concrete",
                "chisel:large_tile/blue_concrete",
                "chisel:layer/blue_concrete",
                "chisel:mosaic/blue_concrete",
                "chisel:ornate/blue_concrete",
                "chisel:panel/blue_concrete",
                "chisel:pillar/blue_concrete",
                "chisel:prism/blue_concrete",
                "chisel:raw/blue_concrete",
                "chisel:road/blue_concrete",
                "chisel:slant/blue_concrete",
                "chisel:small_bricks/blue_concrete",
                "chisel:soft_bricks/blue_concrete",
                "chisel:solid_bricks/blue_concrete",
                "chisel:tiles_medium/blue_concrete",
                "chisel:tiles_small/blue_concrete",
                "chisel:triple_bricks/blue_concrete",
                "chisel:twist/blue_concrete",
                "chisel:weaver/blue_concrete",
                "chisel:zag/blue_concrete",
            ]
        );
    }

    #[test]
    fn vanilla_blue_concrete_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:blue_concrete"),
            Some("chisel:array/blue_concrete")
        );
        assert_eq!(
            next_variant("chisel:array/blue_concrete"),
            Some("chisel:braid/blue_concrete")
        );
        assert_eq!(
            next_variant("chisel:zag/blue_concrete"),
            Some("minecraft:blue_concrete"),
            "the last blue-concrete style wraps to vanilla blue concrete"
        );
        // Another carried family still walks its own members, and an uncarried
        // concrete is no family at all.
        assert_eq!(
            next_variant("minecraft:black_concrete"),
            Some("chisel:array/black_concrete")
        );
        assert_eq!(next_variant("minecraft:white_concrete"), None);
    }

    #[test]
    fn the_brown_concrete_group_is_the_upstream_registration_order() {
        assert_eq!(
            BROWN_CONCRETE_FAMILY,
            [
                "minecraft:brown_concrete",
                "chisel:array/brown_concrete",
                "chisel:braid/brown_concrete",
                "chisel:chaotic_bricks/brown_concrete",
                "chisel:chaotic_medium/brown_concrete",
                "chisel:chaotic_small/brown_concrete",
                "chisel:circular/brown_concrete",
                "chisel:cracked/brown_concrete",
                "chisel:cracked_bricks/brown_concrete",
                "chisel:cut/brown_concrete",
                "chisel:dent/brown_concrete",
                "chisel:encased_bricks/brown_concrete",
                "chisel:french/brown_concrete",
                "chisel:jellybean/brown_concrete",
                "chisel:large_tile/brown_concrete",
                "chisel:layer/brown_concrete",
                "chisel:mosaic/brown_concrete",
                "chisel:ornate/brown_concrete",
                "chisel:panel/brown_concrete",
                "chisel:pillar/brown_concrete",
                "chisel:prism/brown_concrete",
                "chisel:raw/brown_concrete",
                "chisel:road/brown_concrete",
                "chisel:slant/brown_concrete",
                "chisel:small_bricks/brown_concrete",
                "chisel:soft_bricks/brown_concrete",
                "chisel:solid_bricks/brown_concrete",
                "chisel:tiles_medium/brown_concrete",
                "chisel:tiles_small/brown_concrete",
                "chisel:triple_bricks/brown_concrete",
                "chisel:twist/brown_concrete",
                "chisel:weaver/brown_concrete",
                "chisel:zag/brown_concrete",
            ]
        );
    }

    #[test]
    fn vanilla_brown_concrete_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:brown_concrete"),
            Some("chisel:array/brown_concrete")
        );
        assert_eq!(
            next_variant("chisel:array/brown_concrete"),
            Some("chisel:braid/brown_concrete")
        );
        assert_eq!(
            next_variant("chisel:zag/brown_concrete"),
            Some("minecraft:brown_concrete"),
            "the last brown-concrete style wraps to vanilla brown concrete"
        );
        // Another carried family still walks its own members, and an uncarried
        // concrete is no family at all.
        assert_eq!(
            next_variant("minecraft:blue_concrete"),
            Some("chisel:array/blue_concrete")
        );
        assert_eq!(next_variant("minecraft:white_concrete"), None);
    }

    #[test]
    fn the_bricks_group_is_the_upstream_registration_order() {
        assert_eq!(
            BRICKS_FAMILY,
            [
                "minecraft:bricks",
                "chisel:array/bricks",
                "chisel:braid/bricks",
                "chisel:chaotic_bricks/bricks",
                "chisel:chaotic_medium/bricks",
                "chisel:chaotic_small/bricks",
                "chisel:circular/bricks",
                "chisel:cracked/bricks",
                "chisel:cracked_bricks/bricks",
                "chisel:cut/bricks",
                "chisel:dent/bricks",
                "chisel:encased_bricks/bricks",
                "chisel:french/bricks",
                "chisel:jellybean/bricks",
                "chisel:large_tile/bricks",
                "chisel:layer/bricks",
                "chisel:mosaic/bricks",
                "chisel:ornate/bricks",
                "chisel:panel/bricks",
                "chisel:pillar/bricks",
                "chisel:prism/bricks",
                "chisel:raw/bricks",
                "chisel:road/bricks",
                "chisel:slant/bricks",
                "chisel:small_bricks/bricks",
                "chisel:soft_bricks/bricks",
                "chisel:solid_bricks/bricks",
                "chisel:tiles_medium/bricks",
                "chisel:tiles_small/bricks",
                "chisel:triple_bricks/bricks",
                "chisel:twist/bricks",
                "chisel:weaver/bricks",
                "chisel:zag/bricks",
            ]
        );
    }

    #[test]
    fn vanilla_bricks_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:bricks"),
            Some("chisel:array/bricks"),
            "the vanilla block leads into the family's first style"
        );
        assert_eq!(
            next_variant("chisel:array/bricks"),
            Some("chisel:braid/bricks")
        );
        assert_eq!(
            next_variant("chisel:zag/bricks"),
            Some("minecraft:bricks"),
            "the last bricks style wraps to vanilla bricks"
        );
        // Another carried family still walks its own members, and a block in no
        // carried family is no family at all.
        assert_eq!(
            next_variant("minecraft:brown_concrete"),
            Some("chisel:array/brown_concrete")
        );
        assert_eq!(next_variant("minecraft:cracked_stone_bricks"), None);
    }

    #[test]
    fn the_cobblestone_group_is_the_upstream_registration_order() {
        assert_eq!(
            COBBLESTONE_FAMILY,
            [
                "minecraft:cobblestone",
                "chisel:array/cobblestone",
                "chisel:braid/cobblestone",
                "chisel:chaotic_bricks/cobblestone",
                "chisel:chaotic_medium/cobblestone",
                "chisel:chaotic_small/cobblestone",
                "chisel:circular/cobblestone",
                "chisel:cracked/cobblestone",
                "chisel:cracked_bricks/cobblestone",
                "chisel:cut/cobblestone",
                "chisel:dent/cobblestone",
                "chisel:encased_bricks/cobblestone",
                "chisel:french/cobblestone",
                "chisel:jellybean/cobblestone",
                "chisel:large_tile/cobblestone",
                "chisel:layer/cobblestone",
                "chisel:mosaic/cobblestone",
                "chisel:ornate/cobblestone",
                "chisel:panel/cobblestone",
                "chisel:pillar/cobblestone",
                "chisel:prism/cobblestone",
                "chisel:raw/cobblestone",
                "chisel:road/cobblestone",
                "chisel:slant/cobblestone",
                "chisel:small_bricks/cobblestone",
                "chisel:soft_bricks/cobblestone",
                "chisel:solid_bricks/cobblestone",
                "chisel:tiles_medium/cobblestone",
                "chisel:tiles_small/cobblestone",
                "chisel:triple_bricks/cobblestone",
                "chisel:twist/cobblestone",
                "chisel:weaver/cobblestone",
                "chisel:zag/cobblestone",
            ]
        );
    }

    #[test]
    fn vanilla_cobblestone_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:cobblestone"),
            Some("chisel:array/cobblestone"),
            "the vanilla block leads into the family's first style"
        );
        assert_eq!(
            next_variant("chisel:array/cobblestone"),
            Some("chisel:braid/cobblestone")
        );
        assert_eq!(
            next_variant("chisel:zag/cobblestone"),
            Some("minecraft:cobblestone"),
            "the last cobblestone style wraps to vanilla cobblestone"
        );
        // Another carried family still walks its own members, and a block in no
        // carried family is no family at all.
        assert_eq!(
            next_variant("minecraft:bricks"),
            Some("chisel:array/bricks")
        );
        assert_eq!(next_variant("minecraft:mossy_cobblestone"), None);
    }

    #[test]
    fn the_cyan_concrete_group_is_the_upstream_registration_order() {
        assert_eq!(
            CYAN_CONCRETE_FAMILY,
            [
                "minecraft:cyan_concrete",
                "chisel:array/cyan_concrete",
                "chisel:braid/cyan_concrete",
                "chisel:chaotic_bricks/cyan_concrete",
                "chisel:chaotic_medium/cyan_concrete",
                "chisel:chaotic_small/cyan_concrete",
                "chisel:circular/cyan_concrete",
                "chisel:cracked/cyan_concrete",
                "chisel:cracked_bricks/cyan_concrete",
                "chisel:cut/cyan_concrete",
                "chisel:dent/cyan_concrete",
                "chisel:encased_bricks/cyan_concrete",
                "chisel:french/cyan_concrete",
                "chisel:jellybean/cyan_concrete",
                "chisel:large_tile/cyan_concrete",
                "chisel:layer/cyan_concrete",
                "chisel:mosaic/cyan_concrete",
                "chisel:ornate/cyan_concrete",
                "chisel:panel/cyan_concrete",
                "chisel:pillar/cyan_concrete",
                "chisel:prism/cyan_concrete",
                "chisel:raw/cyan_concrete",
                "chisel:road/cyan_concrete",
                "chisel:slant/cyan_concrete",
                "chisel:small_bricks/cyan_concrete",
                "chisel:soft_bricks/cyan_concrete",
                "chisel:solid_bricks/cyan_concrete",
                "chisel:tiles_medium/cyan_concrete",
                "chisel:tiles_small/cyan_concrete",
                "chisel:triple_bricks/cyan_concrete",
                "chisel:twist/cyan_concrete",
                "chisel:weaver/cyan_concrete",
                "chisel:zag/cyan_concrete",
            ]
        );
    }

    #[test]
    fn vanilla_cyan_concrete_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:cyan_concrete"),
            Some("chisel:array/cyan_concrete"),
            "the vanilla block leads into the family's first style"
        );
        assert_eq!(
            next_variant("chisel:array/cyan_concrete"),
            Some("chisel:braid/cyan_concrete")
        );
        assert_eq!(
            next_variant("chisel:zag/cyan_concrete"),
            Some("minecraft:cyan_concrete"),
            "the last cyan_concrete style wraps to vanilla cyan_concrete"
        );
        // Another carried family still walks its own members, and a block in no
        // carried family is no family at all.
        assert_eq!(
            next_variant("minecraft:cobblestone"),
            Some("chisel:array/cobblestone")
        );
        assert_eq!(next_variant("minecraft:cyan_terracotta"), None);
    }

    #[test]
    fn the_diorite_group_is_the_upstream_registration_order() {
        assert_eq!(
            DIORITE_FAMILY,
            [
                "minecraft:diorite",
                "minecraft:polished_diorite",
                "chisel:array/diorite",
                "chisel:braid/diorite",
                "chisel:chaotic_bricks/diorite",
                "chisel:chaotic_medium/diorite",
                "chisel:chaotic_small/diorite",
                "chisel:circular/diorite",
                "chisel:cracked/diorite",
                "chisel:cracked_bricks/diorite",
                "chisel:cut/diorite",
                "chisel:dent/diorite",
                "chisel:encased_bricks/diorite",
                "chisel:french/diorite",
                "chisel:jellybean/diorite",
                "chisel:large_tile/diorite",
                "chisel:layer/diorite",
                "chisel:mosaic/diorite",
                "chisel:ornate/diorite",
                "chisel:panel/diorite",
                "chisel:pillar/diorite",
                "chisel:prism/diorite",
                "chisel:raw/diorite",
                "chisel:road/diorite",
                "chisel:slant/diorite",
                "chisel:small_bricks/diorite",
                "chisel:soft_bricks/diorite",
                "chisel:solid_bricks/diorite",
                "chisel:tiles_medium/diorite",
                "chisel:tiles_small/diorite",
                "chisel:triple_bricks/diorite",
                "chisel:twist/diorite",
                "chisel:weaver/diorite",
                "chisel:zag/diorite",
            ]
        );
    }

    #[test]
    fn vanilla_diorite_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:diorite"),
            Some("minecraft:polished_diorite"),
            "upstream's VanillaChisel registers diorite then polished diorite"
        );
        assert_eq!(
            next_variant("minecraft:polished_diorite"),
            Some("chisel:array/diorite"),
            "the polished block leads into the family's first style"
        );
        assert_eq!(
            next_variant("chisel:array/diorite"),
            Some("chisel:braid/diorite")
        );
        assert_eq!(
            next_variant("chisel:zag/diorite"),
            Some("minecraft:diorite"),
            "the last diorite style wraps to the group's first vanilla member"
        );
        // Another carried family still walks its own members, and a block in no
        // carried family is no family at all.
        assert_eq!(
            next_variant("minecraft:cyan_concrete"),
            Some("chisel:array/cyan_concrete")
        );
        assert_eq!(next_variant("minecraft:granite"), None);
    }

    #[test]
    fn the_end_stone_group_is_the_upstream_registration_order() {
        assert_eq!(
            END_STONE_FAMILY,
            [
                "minecraft:end_stone",
                "minecraft:end_stone_bricks",
                "chisel:array/end_stone",
                "chisel:braid/end_stone",
                "chisel:chaotic_bricks/end_stone",
                "chisel:chaotic_medium/end_stone",
                "chisel:chaotic_small/end_stone",
                "chisel:circular/end_stone",
                "chisel:cracked/end_stone",
                "chisel:cracked_bricks/end_stone",
                "chisel:cut/end_stone",
                "chisel:dent/end_stone",
                "chisel:encased_bricks/end_stone",
                "chisel:french/end_stone",
                "chisel:jellybean/end_stone",
                "chisel:large_tile/end_stone",
                "chisel:layer/end_stone",
                "chisel:mosaic/end_stone",
                "chisel:ornate/end_stone",
                "chisel:panel/end_stone",
                "chisel:pillar/end_stone",
                "chisel:prism/end_stone",
                "chisel:raw/end_stone",
                "chisel:road/end_stone",
                "chisel:slant/end_stone",
                "chisel:small_bricks/end_stone",
                "chisel:soft_bricks/end_stone",
                "chisel:solid_bricks/end_stone",
                "chisel:tiles_medium/end_stone",
                "chisel:tiles_small/end_stone",
                "chisel:triple_bricks/end_stone",
                "chisel:twist/end_stone",
                "chisel:weaver/end_stone",
                "chisel:zag/end_stone",
            ]
        );
    }

    #[test]
    fn vanilla_end_stone_walks_its_styles_and_wraps() {
        assert_eq!(
            next_variant("minecraft:end_stone"),
            Some("minecraft:end_stone_bricks"),
            "upstream's VanillaChisel registers end_stone then end_stone_bricks"
        );
        assert_eq!(
            next_variant("minecraft:end_stone_bricks"),
            Some("chisel:array/end_stone"),
            "the bricks lead into the family's first style"
        );
        assert_eq!(
            next_variant("chisel:array/end_stone"),
            Some("chisel:braid/end_stone")
        );
        assert_eq!(
            next_variant("chisel:zag/end_stone"),
            Some("minecraft:end_stone"),
            "the last end_stone style wraps to the group's first vanilla member"
        );
        // Another carried family still walks its own members, and a block in no
        // carried family is no family at all.
        assert_eq!(
            next_variant("minecraft:diorite"),
            Some("minecraft:polished_diorite")
        );
        assert_eq!(next_variant("minecraft:granite"), None);
    }
}
