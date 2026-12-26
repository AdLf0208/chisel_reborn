#!/usr/bin/env python3
"""Carry Chisel Reborn's block families into the package root (26.3 shapes).

Source of truth is the pack's own jar, never the mod's name: every file written here comes
from `assets/chisel/` or `data/chisel/` of `chisel-neoforge-2.0.1+mc1.21.1.jar`, and the
script fails loudly if one of them is missing. Only the four things 26.3 spells differently
are generated: the block declarations (`data/chisel/horizon/block/`), the loot tables'
condition, the recipe's ingredient form, and the item definitions/lang the jar already has
in 26.3 shape but with the names' dots/slashes fixed (`FINDINGS.md` D1).

    python3 tools/gen_content.py                 # rewrite assets/ + data/ at the package root
    python3 tools/gen_content.py --check         # verify the jar inputs and the replacement art

The manifest is not generated: `horizon-mod.toml` at the root is the package's identity and
pins, and it is written by hand. Only the two resource packs are regenerated.

Four pillar textures in the jar were Minecraft-derived (the review of #4136 found the two
blackstone pillar faces were recolours of the vanilla quartz pillar, and the scan found the
two nether-brick pillar faces were the same for the vanilla purpur pillar). They are replaced
by the port's own drawings from `tools/gen_assets.py`; this script writes those bytes instead
of the jar's.

Nothing is invented. Each family names the vanilla block `EzReg.Reg` copies
(`AbstractBlock.Settings.copy(Blocks.<base>)`, which is `template` here), and a style whose
name holds "pillar" or "twist" is a `PillarBlock` with an `axis` property defaulting to `y`.
When that base block is itself a pillar (`deepslate`), the axis styles keep its template and
the plain styles take a plain template carrying the base's numbers.
The families and their styles are the jar's own blockstates, in `GeneratedRegister` order.
"""
import argparse
import json
import shutil
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path

import gen_assets

ROOT = Path(__file__).resolve().parents[1]
JAR = ROOT.parent / "_shared/licence-cache/chisel-neoforge-2.0.1+mc1.21.1.jar"
# The flat SDK package (mod API 0.2) puts the carried content at the package root; the
# retired `content/` folder and its own manifest are gone.
ASSETS = ROOT / "assets"
DATA = ROOT / "data"
# The jar's tool tags beyond `mineable/pickaxe` (which is generated from the families
# above): carried verbatim from the jar, restricted to ids this port carries. Their
# membership is per style, not per family, so they are not derived from `FAMILIES`.
TOOL_TAGS = (
    "data/minecraft/tags/block/mineable/axe.json",
    "data/minecraft/tags/block/mineable/shovel.json",
    "data/minecraft/tags/block/needs_stone_tool.json",
    "data/minecraft/tags/block/needs_iron_tool.json",
    "data/c/tags/block/glass_blocks.json",
)


@dataclass(frozen=True)
class Family:
    """One material family: the vanilla base `EzReg.Reg` copies, and its styles in order."""

    material: str
    template: str
    styles: tuple[str, ...]
    # Upstream's `mineable/pickaxe` tag lists some families and not others (the wool
    # styles are in no mineable tag in the jar); only listed families join the tag.
    # `True` = every style, `False` = none, a tuple = exactly those styles (acacia
    # planks lists only `braid` there; its other thirteen are in `mineable/axe`).
    pickaxe: bool | tuple[str, ...] = True
    # The jar's loot table for this family is gated on silk touch (glass, whose
    # `match_tool` enchantment check 26.3 spells as `minecraft:tool/can_silk_touch`).
    silk_touch: bool = False
    # The jar's loot table drops vanilla dust without silk touch (glowstone: 2-4
    # `minecraft:glowstone_dust` with fortune). The port keeps the alternatives table in
    # 26.3's shape, modelled on vanilla's own 26.3 glowstone table.
    dust: bool = False
    # The template for the `axis` styles when the material's vanilla block is itself a
    # pillar (`deepslate`): `EzReg` still builds a `PillarBlock`, but the plain styles'
    # template must not carry `axis`, so the two kinds take different templates.
    axis_template: str | None = None
    # Property overrides for the plain (non-axis) styles, when the plain template's own
    # numbers differ from the base block `EzReg` copies (`deepslate`: DEEPSLATE is
    # hardness 3.0, the plain `cobbled_deepslate` template 3.5).
    plain_properties: dict | None = None

    def pickaxe_styles(self) -> tuple[str, ...]:
        """The styles this family puts in the carried `mineable/pickaxe` tag."""
        if isinstance(self.pickaxe, tuple):
            return self.pickaxe
        return self.styles if self.pickaxe else ()


# `GeneratedRegister.java`, in file order (alphabetical by material, then by style), for the
# families this port carries. Slice 1 is `andesite`; slice 2 adds `blackstone`, whose only
# registered style is the pillar (`GeneratedRegister.java:104`).
FAMILIES = (
    Family(
        material="andesite",
        template="minecraft:andesite",
        styles=(
            "array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular",
            "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean",
            "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road",
            "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small",
            "triple_bricks", "twist", "weaver", "zag",
        ),
    ),
    Family(
        material="blackstone",
        template="minecraft:blackstone",
        styles=("pillar",),
    ),
    # `EzReg.java` special-cases the material: the base block is `Blocks.NETHER_BRICKS`
    # (plural) while the styles keep the singular `nether_brick`, and the group key is
    # `nether_bricks`. The template below is that base block.
    Family(
        material="nether_brick",
        template="minecraft:nether_bricks",
        styles=("mosaic", "pillar", "slant"),
    ),
    # `GeneratedRegister.java:1267-1268`: `legacy` then `llama`, on the vanilla
    # `minecraft:white_wool` base `EzReg` copies. The jar's tags list no wool style in
    # any mineable tag, so this family stays out of the pickaxe tag.
    Family(
        material="white_wool",
        template="minecraft:white_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:102-103`: `legacy` then `llama`, on the vanilla
    # `minecraft:black_wool` base `EzReg` copies. Like white wool it is in no
    # mineable tag in the jar.
    Family(
        material="black_wool",
        template="minecraft:black_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:137-138`: `legacy` then `llama`, on the vanilla
    # `minecraft:blue_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="blue_wool",
        template="minecraft:blue_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:203-204`: `legacy` then `llama`, on the vanilla
    # `minecraft:brown_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="brown_wool",
        template="minecraft:brown_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:316-317`: `legacy` then `llama`, on the vanilla
    # `minecraft:cyan_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="cyan_wool",
        template="minecraft:cyan_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:632-633`: `legacy` then `llama`, on the vanilla
    # `minecraft:green_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="green_wool",
        template="minecraft:green_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:598-599`: `legacy` then `llama`, on the vanilla
    # `minecraft:gray_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="gray_wool",
        template="minecraft:gray_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:736-737`: `legacy` then `llama`, on the vanilla
    # `minecraft:light_blue_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="light_blue_wool",
        template="minecraft:light_blue_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:770-771`: `legacy` then `llama`, on the vanilla
    # `minecraft:light_gray_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="light_gray_wool",
        template="minecraft:light_gray_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:804-805`: `legacy` then `llama`, on the vanilla
    # `minecraft:lime_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="lime_wool",
        template="minecraft:lime_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:838-839`: `legacy` then `llama`, on the vanilla
    # `minecraft:magenta_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="magenta_wool",
        template="minecraft:magenta_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:889-890`: `legacy` then `llama`, on the vanilla
    # `minecraft:orange_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="orange_wool",
        template="minecraft:orange_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:923-924`: `legacy` then `llama`, on the vanilla
    # `minecraft:pink_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="pink_wool",
        template="minecraft:pink_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:989-990`: `legacy` then `llama`, on the vanilla
    # `minecraft:purple_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="purple_wool",
        template="minecraft:purple_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:1122-1123`: `legacy` then `llama`, on the vanilla
    # `minecraft:red_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="red_wool",
        template="minecraft:red_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:1301-1302`: `legacy` then `llama`, on the vanilla
    # `minecraft:yellow_wool` base `EzReg` copies. Like the other wools it is in no
    # mineable tag in the jar.
    Family(
        material="yellow_wool",
        template="minecraft:yellow_wool",
        styles=("legacy", "llama"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:695-703`: nine styles on the vanilla `minecraft:lapis_block`
    # base `EzReg` copies (the base block itself joins the group first). The jar lists all
    # nine in `mineable/pickaxe` (and in `needs_stone_tool`, a tag this port does not carry),
    # so the family keeps the default `pickaxe=True`.
    Family(
        material="lapis_block",
        template="minecraft:lapis_block",
        styles=("chunky", "large_tile", "masonry", "ornate", "ornatelayer", "panel", "panelclassic", "smooth", "zelda"),
    ),
    # `GeneratedRegister.java:367-378`: twelve styles on the vanilla `minecraft:diamond_block`
    # base `EzReg` copies (the base block itself joins the group first; `VanillaChisel` has
    # no diamond entry). The jar lists all twelve in `mineable/pickaxe` (and in
    # `needs_iron_tool`, a tag this port does not carry), so the family keeps the default
    # `pickaxe=True`.
    Family(
        material="diamond_block",
        template="minecraft:diamond_block",
        styles=("bismuth", "cells", "crushed", "embossed", "four", "fourornate", "gem", "ornatelayer", "simple", "space", "spaceblack", "zelda"),
    ),
    # `GeneratedRegister.java:411-422`: twelve styles on the vanilla `minecraft:dirt`
    # base `EzReg` copies (the base block itself joins the group first; `VanillaChisel`
    # has no dirt entry). The jar lists all twelve in `mineable/shovel`, not
    # `mineable/pickaxe` (and in no `needs_*_tool` tag), so this family sets
    # `pickaxe=False` and joins no carried tag.
    Family(
        material="dirt",
        template="minecraft:dirt",
        styles=("bricks", "bricks2", "bricks3", "chunky", "cobble", "happy", "horizontal", "layer", "panel", "reinforced", "reinforcedcobble", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:10-23`: the fourteen acacia-plank styles on the vanilla
    # `minecraft:acacia_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no acacia entry). The jar lists thirteen of them in
    # `mineable/axe` (not carried) and only `braid` in `mineable/pickaxe`, so the carried
    # tag takes exactly that one style.
    Family(
        material="acacia_planks",
        template="minecraft:acacia_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=("braid",),
    ),
    # `GeneratedRegister.java:56-69`: the fourteen birch-plank styles on the vanilla
    # `minecraft:birch_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no birch entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="birch_planks",
        template="minecraft:birch_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:270-283`: the fourteen crimson-plank styles on the vanilla
    # `minecraft:crimson_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no crimson entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="crimson_planks",
        template="minecraft:crimson_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:318-331`: the fourteen dark-oak-plank styles on the vanilla
    # `minecraft:dark_oak_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no dark-oak entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="dark_oak_planks",
        template="minecraft:dark_oak_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:423-436`: the fourteen emerald-block styles on the vanilla
    # `minecraft:emerald_block` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no emerald entry). The jar lists all fourteen in
    # `mineable/pickaxe` (and in `needs_iron_tool`, a tag this port does not carry), so the
    # family keeps the default `pickaxe=True`.
    Family(
        material="emerald_block",
        template="minecraft:emerald_block",
        styles=("bismuth", "cells", "chunky", "circular", "four", "fourornate", "goldborder", "masonry", "ornate", "panel", "panelclassic", "prism", "smooth", "zelda"),
    ),
    # `GeneratedRegister.java:520-533`: the fourteen gold-block styles on the vanilla
    # `minecraft:gold_block` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no gold entry). The jar lists all fourteen in
    # `mineable/pickaxe` (and in `needs_iron_tool`, a tag this port does not carry), so the
    # family keeps the default `pickaxe=True`.
    Family(
        material="gold_block",
        template="minecraft:gold_block",
        styles=("brick", "cart", "coin_heads", "coin_tails", "crate_dark", "crate_light", "largeingot", "plates", "rivets", "simple", "smallingot", "space", "spaceblack", "star"),
    ),
    # `GeneratedRegister.java:681-694`: the fourteen jungle-plank styles on the vanilla
    # `minecraft:jungle_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no jungle entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="jungle_planks",
        template="minecraft:jungle_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:843-856`: the fourteen oak-plank styles on the vanilla
    # `minecraft:oak_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no oak entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="oak_planks",
        template="minecraft:oak_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:1186-1199`: the fourteen spruce-plank styles on the vanilla
    # `minecraft:spruce_planks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no spruce entry). The jar lists all fourteen in `mineable/axe`
    # (not carried) and none in `mineable/pickaxe`, so the carried tag takes nothing.
    Family(
        material="spruce_planks",
        template="minecraft:spruce_planks",
        styles=("braid", "crude_horizontal", "crude_paneling", "crude_vertical", "encased", "encased_large", "encased_smooth", "large", "log_bordered", "paneling", "shipping_crate", "smooth", "stacked", "vertical"),
        pickaxe=False,
    ),
    # `GeneratedRegister.java:666-680`: the fifteen iron-block styles on the vanilla
    # `minecraft:iron_block` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no iron entry). The jar lists all fifteen in `mineable/pickaxe`
    # (and in `needs_stone_tool`, a tag this port does not carry), so the family keeps
    # the default `pickaxe=True`.
    Family(
        material="iron_block",
        template="minecraft:iron_block",
        styles=("brick", "coin_heads", "coin_tails", "crate_dark", "crate_light", "gears", "largeingot", "moon", "plates", "rivets", "simple", "smallingot", "space", "spaceblack", "vents"),
    ),
    # `GeneratedRegister.java:469-487`: the nineteen glass styles. `EzReg` special-cases
    # glass: the base is `Blocks.GLASS` and every style is a `TransparentBlock` copying its
    # settings (`EzReg.java:44-45,57,68-69`), so the template is the transparent
    # `minecraft:glass` rather than an opaque block. The jar lists all nineteen in
    # `mineable/pickaxe`, and every glass loot table is gated on silk touch.
    Family(
        material="glass",
        template="minecraft:glass",
        styles=("bubble", "chinese", "chinese2", "chrono", "dungeon", "ironfencemodern", "japanese", "japanese2", "light", "noborder", "ornatesteel", "ornatesteel_old", "screen", "shale", "steelframe", "stone", "streak", "thick", "thin"),
        silk_touch=True,
    ),
    # `GeneratedRegister.java:1124-1150`: the twenty-seven redstone-block styles, on the
    # vanilla `minecraft:redstone_block` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no redstone entry). `EzReg.java:29-30,62-65` makes every one
    # of them a `RedstoneBlock` (and `pillar`/`twist` the mod's `RedstonePillarBlock`), so the
    # template carries the power-15 emission; the jar lists all twenty-seven in
    # `mineable/pickaxe`.
    Family(
        material="redstone_block",
        template="minecraft:redstone_block",
        styles=("array", "braid", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist"),
    ),
    # `GeneratedRegister.java:70-101`: the thirty-two black_concrete styles, on the
    # `minecraft:black_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="black_concrete",
        template="minecraft:black_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:70-101`'s blue block: the same thirty-two styles on the
    # `minecraft:blue_concrete` base `EzReg` copies (no concrete special case; the base block
    # joins the group first). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="blue_concrete",
        template="minecraft:blue_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # The same concrete block for brown: thirty-two styles on the
    # `minecraft:brown_concrete` base `EzReg` copies (no concrete special case; the base block
    # joins the group first). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="brown_concrete",
        template="minecraft:brown_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:139-170`: the thirty-two bricks styles, on the
    # `minecraft:bricks` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no plain-bricks entry, and `EzReg` has no special case for bricks -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="bricks",
        template="minecraft:bricks",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:238-269`: the thirty-two cobblestone styles, on the
    # `minecraft:cobblestone` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no cobblestone entry, and `EzReg` has no special case for it -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="cobblestone",
        template="minecraft:cobblestone",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:284-315`: the thirty-two cyan_concrete styles, on the
    # `minecraft:cyan_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="cyan_concrete",
        template="minecraft:cyan_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:379-410`: the thirty-two diorite styles, on the
    # `minecraft:diorite` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel.java:43` registers `diorite` then `polished_diorite`, and `EzReg` has
    # no special case for diorite - `Registries.BLOCK.get(Identifier.of("minecraft",
    # individual[1]))` is the base). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="diorite",
        template="minecraft:diorite",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:437-468`: the thirty-two end_stone styles, on the
    # `minecraft:end_stone` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel.java:31` registers `end_stone` then `end_stone_bricks`, and `EzReg`
    # has no special case for end_stone - `Registries.BLOCK.get(Identifier.of("minecraft",
    # individual[1]))` is the base). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="end_stone",
        template="minecraft:end_stone",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:488-519`: the thirty-two glowstone styles, on the
    # `minecraft:glowstone` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no glowstone pair, and `EzReg` special-cases only glass and ice).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`).
    # The jar's `mineable/pickaxe` lists exactly one glowstone id,
    # `chisel:neon_panel/glowstone`, so only that style joins the carried tag. The jar's
    # loot table is vanilla's: silk touch drops the block, otherwise 2-4 glowstone dust.
    Family(
        material="glowstone",
        template="minecraft:glowstone",
        styles=("array", "bismuth", "braid", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "dent", "encased_bricks", "french", "jellybean", "large_tile", "large_tile_bismuth", "layer", "mosaic", "neon", "neon_panel", "ornate", "panel", "pillar", "prism", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_medium_bismuth", "tiles_small", "triple_bricks", "twist"),
        pickaxe=("neon_panel",),
        dust=True,
    ),
    # `GeneratedRegister.java:534-565`: the thirty-two granite styles, on the
    # `minecraft:granite` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel.java:37` registers `granite` then `polished_granite`, and `EzReg` has
    # no special case for granite - `Registries.BLOCK.get(Identifier.of("minecraft",
    # individual[1]))` is the base). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="granite",
        template="minecraft:granite",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:566-597`: the thirty-two gray_concrete styles, on the
    # `minecraft:gray_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="gray_concrete",
        template="minecraft:gray_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:600-631`: the thirty-two green_concrete styles, on the
    # `minecraft:green_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="green_concrete",
        template="minecraft:green_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:634-665`: the thirty-two ice styles. `EzReg.java:50-51`
    # special-cases this material for the **client render layer only**: every ice style goes
    # into `Chisel.translucentBlocks`, which NeoForge turns into
    # `RenderLayer.getTranslucent()` (`ChiselNeoforge.java:48-49`). The block class is the
    # plain `Block` copying `minecraft:ice` (the base block joins the group first), with
    # `pillar`/`twist` the `PillarBlock`s. The `minecraft:ice` template carries both halves
    # at this pin: ice's settings *and* the ice render path (the mesher reads the block's
    # `IceBlock` class). The jar's thirty-two ice loot tables are all gated on silk touch
    # (like glass), and all thirty-two ids are in `mineable/pickaxe`.
    Family(
        material="ice",
        template="minecraft:ice",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
        silk_touch=True,
    ),
    # `GeneratedRegister.java:704-735`: the thirty-two light_blue_concrete styles, on the
    # `minecraft:light_blue_concrete` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no concrete entry, and `EzReg` has no special case for
    # concrete - `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the
    # base). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="light_blue_concrete",
        template="minecraft:light_blue_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:738-769`: the thirty-two light_gray_concrete styles, on the
    # `minecraft:light_gray_concrete` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no concrete entry, and `EzReg` has no special case for
    # concrete - `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the
    # base). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="light_gray_concrete",
        template="minecraft:light_gray_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:772-803`: the thirty-two lime_concrete styles, on the
    # `minecraft:lime_concrete` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no concrete entry, and `EzReg` has no special case for
    # concrete - `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the
    # base). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="lime_concrete",
        template="minecraft:lime_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:806-837`: the thirty-two magenta_concrete styles, on the
    # `minecraft:magenta_concrete` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no concrete entry, and `EzReg` has no special case for
    # concrete - `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the
    # base). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="magenta_concrete",
        template="minecraft:magenta_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:857-888`: the thirty-two orange_concrete styles, on the
    # `minecraft:orange_concrete` base `EzReg` copies (the base block joins the group
    # first; `VanillaChisel` has no concrete entry, and `EzReg` has no special case for
    # concrete - `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the
    # base). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="orange_concrete",
        template="minecraft:orange_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:891-922`: the thirty-two pink_concrete styles, on the
    # `minecraft:pink_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="pink_concrete",
        template="minecraft:pink_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:925-956`: the thirty-two prismarine styles, on the
    # `minecraft:prismarine` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no prismarine entry, and `EzReg`'s special cases are glass, ice,
    # nether_brick, purpur and quartz only - `Registries.BLOCK.get(Identifier.of("minecraft",
    # individual[1]))` is the base). `pillar`/`twist` are the `PillarBlock`s, as the jar's
    # blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in no
    # other carried tag.
    Family(
        material="prismarine",
        template="minecraft:prismarine",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:957-988`: the thirty-two purple_concrete styles, on the
    # `minecraft:purple_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="purple_concrete",
        template="minecraft:purple_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:991-1022`: the thirty-two purpur styles, on the
    # `minecraft:purpur_block` base `EzReg` special-cases (`EzReg.java:55-57`, purpur like
    # glass/ice/nether_brick/quartz). `VanillaChisel.java:34` registers the pair
    # `purpur_block`, `purpur_pillar` into the same group before the styles.
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="purpur",
        template="minecraft:purpur_block",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1023-1054`: the thirty-two quartz styles, on the
    # `minecraft:quartz_block` base `EzReg` special-cases (`EzReg.java:41-42,55-57`, quartz like
    # glass/ice/nether_brick/purpur). `VanillaChisel.java:28` registers the five forms
    # `quartz_block`, `chiseled_quartz_block`, `quartz_bricks`, `quartz_pillar`, `smooth_quartz`
    # into the same group before the styles. `pillar`/`twist` are the `PillarBlock`s, as the
    # jar's blockstates show (`axis`); all thirty-two are listed in `mineable/pickaxe` and in
    # no other carried tag.
    Family(
        material="quartz",
        template="minecraft:quartz_block",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1055-1086`: the thirty-two red_concrete styles, on the
    # `minecraft:red_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="red_concrete",
        template="minecraft:red_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1235-1266`: the thirty-two white_concrete styles, on the
    # `minecraft:white_concrete` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no concrete entry, and `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="white_concrete",
        template="minecraft:white_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # The thirty-two yellow_concrete styles, on the `minecraft:yellow_concrete` base `EzReg`
    # copies (the base block joins the group first; `VanillaChisel` has no concrete entry, and
    # `EzReg` has no special case for concrete -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-two are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="yellow_concrete",
        template="minecraft:yellow_concrete",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:205-237`: the thirty-three coal-block styles, on the
    # `minecraft:coal_block` base `EzReg` copies (the base block joins the group first;
    # `VanillaChisel` has no coal entry, and `EzReg` has no special case for coal -
    # `Registries.BLOCK.get(Identifier.of("minecraft", individual[1]))` is the base).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-three are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="coal_block",
        template="minecraft:coal_block",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_bricks", "large_tile", "masonry", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1200-1234`: the thirty-five stone styles in file order
    # (`large_tile` before `largeornate`, exactly as the source lists them), on the
    # `minecraft:stone` base `EzReg` copies (`VanillaChisel` registers six vanilla stone
    # forms first; the base block joins the group again and is dropped as a duplicate).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-five are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="stone",
        template="minecraft:stone",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "largeornate", "layer", "mosaic", "ornate", "panel", "pillar", "poison", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "sunken", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1151-1185`: the thirty-five sandstone styles in file order, on
    # the `minecraft:sandstone` base `EzReg` copies (`VanillaChisel.java:10` registers four
    # vanilla sandstone forms first; the base block joins the group again and is dropped as a
    # duplicate). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show
    # (`axis`); all thirty-five are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="sandstone",
        template="minecraft:sandstone",
        styles=("array", "bevel_creeper", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "glyphs", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:1087-1121`: the thirty-five red_sandstone styles in file order, on
    # the `minecraft:red_sandstone` base `EzReg` copies (`VanillaChisel.java:13` registers four
    # vanilla red-sandstone forms first; the base block joins the group again and is dropped as a
    # duplicate). The style list is its own (`bevel_skeleton`, not sandstone's `bevel_creeper`).
    # `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`); all
    # thirty-five are listed in `mineable/pickaxe` and in no other carried tag.
    Family(
        material="red_sandstone",
        template="minecraft:red_sandstone",
        styles=("array", "bevel_skeleton", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "glyphs", "jellybean", "large_tile", "layer", "mosaic", "ornate", "panel", "pillar", "prism", "raw", "road", "slant", "small", "small_bricks", "soft_bricks", "solid_bricks", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
    ),
    # `GeneratedRegister.java:332-366`: the thirty-five deepslate styles in file order, on the
    # `minecraft:deepslate` base `EzReg` copies (`VanillaChisel.java:25` registers seven vanilla
    # deepslate forms first; the base block joins the group again and is dropped as a
    # duplicate). The style list is its own (`largeornate`, `poison` and `sunken` are stone's
    # too). `pillar`/`twist` are the `PillarBlock`s, as the jar's blockstates show (`axis`);
    # all thirty-five are listed in `mineable/pickaxe` and in no other carried tag. Vanilla
    # `minecraft:deepslate` is itself a pillar, so the plain styles (plain `Block`s upstream)
    # take the plain `minecraft:cobbled_deepslate` template with DEEPSLATE's hardness 3.0
    # (cobbled is 3.5), while `pillar`/`twist` take `minecraft:deepslate` itself (axis, y
    # default).
    Family(
        material="deepslate",
        template="minecraft:cobbled_deepslate",
        styles=("array", "braid", "chaotic_bricks", "chaotic_medium", "chaotic_small", "circular", "cracked", "cracked_bricks", "cut", "dent", "encased_bricks", "french", "jellybean", "large_tile", "largeornate", "layer", "mosaic", "ornate", "panel", "pillar", "poison", "prism", "raw", "road", "slant", "small_bricks", "soft_bricks", "solid_bricks", "sunken", "tiles_medium", "tiles_small", "triple_bricks", "twist", "weaver", "zag"),
        axis_template="minecraft:deepslate",
        plain_properties={"hardness": 3.0},
    ),
)

# `EzReg.Reg`: a `PillarBlock` (an `axis` property) for a name holding "pillar" or "twist".
AXIS_STYLES = frozenset({"pillar", "twist"})
# Blockstate keys that belong to Athena/OptiFine CTM, which the pin does not load.
CTM_KEYS = ("athena:loader", "ctm_textures", "height", "width")


def block_id(family, style):
    return f"chisel:{style}/{family.material}"


def read(jar, name):
    try:
        return jar.read(name)
    except KeyError:
        raise SystemExit(f"the jar has no {name}: the brief and the artefact disagree") from None


def json_bytes(value):
    return (json.dumps(value, indent=2, ensure_ascii=False) + "\n").encode()


def blockstate(jar, family, style):
    """The jar's blockstate without the CTM keys the pin cannot read (FINDINGS.md §8)."""
    name = f"assets/chisel/blockstates/{style}/{family.material}.json"
    document = json.loads(read(jar, name))
    for key in CTM_KEYS:
        document.pop(key, None)
    if "variants" not in document and "multipart" not in document:
        raise SystemExit(f"{style}/{family.material}: neither variants nor multipart")
    return json_bytes(document)


def loot_table(family, style):
    """The jar's drop table in 26.3's typed-condition shape.

    Glass and glowstone are the families whose jar table is not a plain self-drop.
    Glass drops only under silk touch (1.21.1's `minecraft:match_tool` on the
    enchantment), which 26.3 spells as the `minecraft:tool/can_silk_touch` predicate
    vanilla's own glass table names. Glowstone has vanilla's alternatives table: silk
    touch drops the block, otherwise 2-4 `minecraft:glowstone_dust` with fortune (the
    shape of the pin's `data/minecraft/loot_table/blocks/glowstone.json`, with the
    mod's block id in the silk branch). Every other family drops itself under
    `survives_explosion`.
    """
    if family.dust:
        return json_bytes({
            "type": "minecraft:block",
            "pools": [{
                "rolls": 1,
                "entries": [{
                    "type": "minecraft:alternatives",
                    "children": [
                        {
                            "type": "minecraft:item",
                            "condition": "minecraft:tool/can_silk_touch",
                            "name": block_id(family, style),
                        },
                        {
                            "type": "minecraft:item",
                            "modifier": [
                                {
                                    "type": "minecraft:set_count",
                                    "count": {
                                        "type": "minecraft:uniform",
                                        "max": 4,
                                        "min": 2,
                                    },
                                },
                                {
                                    "type": "minecraft:apply_bonus",
                                    "enchantment": "minecraft:fortune",
                                    "formula": "minecraft:uniform_bonus_count",
                                    "parameters": {"bonusMultiplier": 1},
                                },
                                {
                                    "type": "minecraft:limit_count",
                                    "limit": {"max": 4, "min": 1},
                                },
                                {"type": "minecraft:explosion_decay"},
                            ],
                            "name": "minecraft:glowstone_dust",
                        },
                    ],
                }],
            }],
        })
    condition = (
        "minecraft:tool/can_silk_touch"
        if family.silk_touch
        else {"type": "minecraft:survives_explosion"}
    )
    return json_bytes({
        "type": "minecraft:block",
        "pools": [{
            "rolls": 1,
            "entries": [{
                "type": "minecraft:item",
                "name": block_id(family, style),
                "condition": condition,
            }],
        }],
    })


def block_declaration(family, style):
    """`family.template` is the base block: `EzReg.Reg` copies its settings exactly."""
    axis = style in AXIS_STYLES
    declaration = {
        "template": family.axis_template if axis and family.axis_template else family.template,
        "item": True,
    }
    if axis and family.axis_template is None:
        # `PillarBlock`: `axis` with `x`/`y`/`z` and `y` by default.
        declaration["state_properties"] = {"axis": {"type": "enum", "values": ["x", "y", "z"]}}
        declaration["default_state"] = {"axis": "y"}
    if family.plain_properties and not axis:
        declaration["properties"] = dict(family.plain_properties)
    return json_bytes(declaration)


def chisel_item():
    """`ChiselItem extends BundleItem`, `maxCount(1)`, no bar, `getMiningSpeed` 500.

    The bundle half *is* carried from 0.2.3 on: `minecraft:bundle_contents` (empty) is what
    makes the item a bundle at this pin (`horizon-items/src/items.rs:809`,
    `bundle: c.get("minecraft:bundle_contents").is_some()`), so the game's own inventory puts a
    block clicked onto the chisel into it, and `canMine`'s second branch can write that block.
    The mining speed is carried because the conversion happens on a mining attempt and
    upstream's 500 makes it instant. The rules list keeps the tool non-empty, which is what
    makes `default_mining_speed` apply to a block no rule matches
    (`horizon-items/src/items.rs:1135-1153`).
    """
    return json_bytes({
        "template": "minecraft:iron_ingot",
        "max_stack_size": 1,
        "components": {
            "minecraft:bundle_contents": [],
            "minecraft:tool": {
                "default_mining_speed": 500.0,
                "damage_per_block": 0,
                "rules": [{"blocks": "#minecraft:mineable/pickaxe", "speed": 500.0}],
            },
        },
    })


def recipe():
    """`data/chisel/recipe/chisel.json`, 1.21.1's `{"item": …}` ingredients as 26.3 strings."""
    return json_bytes({
        "type": "minecraft:crafting_shaped",
        "category": "equipment",
        "key": {"I": "minecraft:iron_ingot", "S": "minecraft:stick"},
        "pattern": [" I", "S "],
        "result": {"id": "chisel:chisel", "count": 1},
    })


def lang(jar, code, source_key):
    """The jar's `code` lang file, on the keys the game actually asks for (FINDINGS.md D1).

    Upstream spells a name once, with dots where the id has a slash; the game derives
    both `block.`/`item.` and dotted/slash keys from an id, so every spelling is
    declared. `source_key` is the prefix the jar's own file uses for a style's name
    (`item` in en_us, `block` in es_mx).
    """
    source = json.loads(read(jar, f"assets/chisel/lang/{code}.json"))
    carried = {}
    for family in FAMILIES:
        for style in family.styles:
            dotted = f"{source_key}.chisel.{style}.{family.material}"
            if dotted not in source:
                raise SystemExit(f"the jar has no {code} lang key {dotted}")
            name = source[dotted]
            # Upstream's spelling, then the key `Util.createTranslationKey` derives from the id.
            carried[dotted] = name
            carried[f"block.chisel.{style}.{family.material}"] = name
            carried[f"block.chisel.{style}/{family.material}"] = name
            carried[f"item.chisel.{style}.{family.material}"] = name
            carried[f"item.chisel.{style}/{family.material}"] = name
    for key in ("item.chisel.chisel", "gui.chisel.chisel", "itemGroup.chisel.chisel",
                "subtitles.chisel.chisel_sound"):
        if key not in source:
            raise SystemExit(f"the jar has no {code} lang key {key}")
        carried[key] = source[key]
    return json_bytes(dict(sorted(carried.items())))


def tab():
    items = ["chisel:chisel"]
    for family in FAMILIES:
        items += [block_id(family, style) for style in family.styles]
    return json_bytes({
        "title": "itemGroup.chisel.chisel",
        "icon": "chisel:chisel",
        "items": items,
    })


def pickaxe_tag():
    values = [
        block_id(family, style)
        for family in FAMILIES
        for style in family.pickaxe_styles()
    ]
    return json_bytes({"replace": False, "values": values})


def tool_tag(jar, name, carried):
    """The jar's own tag, kept in its order and restricted to the carried block ids.

    Every entry the jar lists must be a block this port carries: an id for a block that
    does not exist would be dropped by the game with a warning, so the generator refuses
    it instead (the families are the census, the jar is the tag).
    """
    document = json.loads(read(jar, name))
    values = []
    for entry in document["values"]:
        id = entry if isinstance(entry, str) else entry["id"]
        if id not in carried:
            raise SystemExit(f"{name} lists {id}, which the port does not carry")
        values.append(id)
    return json_bytes({"replace": False, "values": values})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jar", type=Path, default=JAR)
    parser.add_argument("--check", action="store_true", help="verify the jar only, write nothing")
    args = parser.parse_args()
    if not args.jar.is_file():
        raise SystemExit(f"missing jar: {args.jar}")
    jar = zipfile.ZipFile(args.jar)
    names = set(jar.namelist())

    # Every input this port carries, named once so a missing one fails here, not in game.
    wanted = []
    for family in FAMILIES:
        for style in family.styles:
            wanted += [
                f"assets/chisel/blockstates/{style}/{family.material}.json",
                f"assets/chisel/items/{style}/{family.material}.json",
                f"assets/chisel/models/item/{style}/{family.material}.json",
                f"data/chisel/loot_table/blocks/{style}/{family.material}.json",
                f"assets/chisel/textures/block/{style}/{family.material}.png",
            ]
            if style in AXIS_STYLES:
                wanted += [
                    f"assets/chisel/models/block/{style}/{family.material}_horizontal.json",
                    f"assets/chisel/textures/block/{style}/{family.material}_top.png",
                ]
    wanted += ["assets/chisel/items/chisel.json", "assets/chisel/models/item/chisel.json",
               "assets/chisel/textures/item/chisel.png", "assets/chisel/lang/en_us.json",
               "assets/chisel/lang/es_mx.json",
               "assets/chisel/sounds.json", "assets/chisel/sounds/chisel_sound.ogg",
               "data/chisel/recipe/chisel.json"]
    wanted += list(TOOL_TAGS)
    missing = [name for name in wanted if name not in names]
    if missing:
        raise SystemExit("the jar is missing carried inputs:\n  " + "\n  ".join(missing))

    carried = {block_id(family, style) for family in FAMILIES for style in family.styles}
    # `mineable/pickaxe` is generated from the families; the jar's own list is the oracle,
    # so a family's pickaxe flag cannot silently drift from the artefact.
    jar_pickaxe = {
        entry if isinstance(entry, str) else entry["id"]
        for entry in json.loads(
            read(jar, "data/minecraft/tags/block/mineable/pickaxe.json"))["values"]
    }
    family_pickaxe = {block_id(family, style)
                      for family in FAMILIES for style in family.pickaxe_styles()}
    if jar_pickaxe != family_pickaxe:
        raise SystemExit(
            f"mineable/pickaxe: the jar lists {len(jar_pickaxe)} ids, the families "
            f"{len(family_pickaxe)}")

    # Every model a blockstate names, every model those (or a carried item model) parent,
    # and every texture a model names, must exist too. The weighted-model styles' unnumbered
    # base model is parented by their item model but named by no blockstate, so the parent
    # walk is what carries it (cargo-horizon-mod refuses a dangling parent at c666da0).
    models, textures = set(), set()
    for family in FAMILIES:
        for style in family.styles:
            state = json.loads(
                read(jar, f"assets/chisel/blockstates/{style}/{family.material}.json"))
            for variant in state["variants"].values():
                for entry in variant if isinstance(variant, list) else [variant]:
                    models.add(entry["model"])
    item_models = [f"assets/chisel/models/item/{style}/{family.material}.json"
                   for family in FAMILIES for style in family.styles]
    item_models.append("assets/chisel/models/item/chisel.json")
    pending = []
    for path in item_models:
        parent = json.loads(read(jar, path)).get("parent")
        if isinstance(parent, str) and parent.startswith("chisel:"):
            pending.append(parent)
    while pending:
        model = pending.pop()
        if model in models:
            continue
        models.add(model)
        path = "assets/chisel/models/" + model.split(":", 1)[1] + ".json"
        if path not in names:
            raise SystemExit(f"missing model {path}")
        parent = json.loads(jar.read(path)).get("parent")
        if isinstance(parent, str) and parent.startswith("chisel:"):
            pending.append(parent)
    for model in sorted(models):
        path = "assets/chisel/models/" + model.split(":", 1)[1] + ".json"
        if path not in names:
            raise SystemExit(f"missing model {path}")
        document = json.loads(jar.read(path))
        for value in document.get("textures", {}).values():
            if isinstance(value, str) and ":" in value and not value.startswith("#"):
                textures.add(value)
    for texture in sorted(textures):
        path = "assets/chisel/textures/" + texture.split(":", 1)[1] + ".png"
        if path not in names:
            raise SystemExit(f"missing texture {path}")
    styles = sum(len(family.styles) for family in FAMILIES)
    print(f"jar inventory: {len(FAMILIES)} families, {styles} variants, "
          f"{len(models)} block models, {len(textures)} textures named by them")

    if args.check:
        problems = []
        for name, data in gen_assets.build_files().items():
            relative = f"assets/chisel/textures/block/pillar/{name}"
            path = ROOT / relative
            if not path.is_file() or path.read_bytes() != data:
                problems.append(relative)
        if problems:
            raise SystemExit(
                "replacement pillar textures differ from tools/gen_assets.py: "
                + ", ".join(problems))
        return 0

    for pack in (ASSETS, DATA):
        if pack.exists():
            shutil.rmtree(pack)

    def write(relative, data):
        path = ROOT / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)

    for family in FAMILIES:
        for style in family.styles:
            write(f"assets/chisel/blockstates/{style}/{family.material}.json",
                  blockstate(jar, family, style))
            write(f"data/chisel/horizon/block/{style}/{family.material}.json",
                  block_declaration(family, style))
            write(f"data/chisel/loot_table/blocks/{style}/{family.material}.json",
                  loot_table(family, style))
            for source in (f"assets/chisel/items/{style}/{family.material}.json",
                           f"assets/chisel/models/item/{style}/{family.material}.json",
                           f"assets/chisel/textures/block/{style}/{family.material}.png"):
                write(source, jar.read(source))
            if style in AXIS_STYLES:
                write(f"assets/chisel/textures/block/{style}/{family.material}_top.png",
                      jar.read(f"assets/chisel/textures/block/{style}/{family.material}_top.png"))
    for model in sorted(models):
        write("assets/chisel/models/" + model.split(":", 1)[1] + ".json", jar.read(
            "assets/chisel/models/" + model.split(":", 1)[1] + ".json"))
    for texture in sorted(textures):
        relative = "assets/chisel/textures/" + texture.split(":", 1)[1] + ".png"
        write(relative, jar.read(relative))
    for source in ("assets/chisel/items/chisel.json", "assets/chisel/models/item/chisel.json",
                   "assets/chisel/textures/item/chisel.png"):
        write(source, jar.read(source))
    # The mod's sound: the event table and the one sample it names (the conversion plays
    # `chisel:chisel_sound`; a client plays nothing for an event it has no resources for).
    for source in ("assets/chisel/sounds.json", "assets/chisel/sounds/chisel_sound.ogg"):
        write(source, jar.read(source))
    write("assets/chisel/lang/en_us.json", lang(jar, "en_us", "item"))
    write("assets/chisel/lang/es_mx.json", lang(jar, "es_mx", "block"))
    write("data/chisel/horizon/item/chisel.json", chisel_item())
    write("data/chisel/horizon/creative_tab/chisel.json", tab())
    write("data/chisel/recipe/chisel.json", recipe())
    write("data/minecraft/tags/block/mineable/pickaxe.json", pickaxe_tag())
    for name in TOOL_TAGS:
        write(name, tool_tag(jar, name, carried))
    # The four Minecraft-derived pillar textures in the jar are replaced by the port's own
    # drawings (tools/gen_assets.py), never the jar's bytes.
    for name, data in gen_assets.build_files().items():
        write(f"assets/chisel/textures/block/pillar/{name}", data)

    files = sorted(
        p.relative_to(ROOT).as_posix()
        for pack in (ASSETS, DATA)
        for p in pack.rglob("*")
        if p.is_file()
    )
    print(f"wrote {len(files)} files under {ASSETS} and {DATA}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
