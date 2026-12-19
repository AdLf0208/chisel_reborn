#!/usr/bin/env python3
"""Carry Chisel Reborn's block families into the package root (26.3 shapes).

Source of truth is the pack's own jar, never the mod's name: every file written here comes
from `assets/chisel/` or `data/chisel/` of `chisel-neoforge-2.0.1+mc1.21.1.jar`, and the
script fails loudly if one of them is missing. Only the four things 26.3 spells differently
are generated: the block declarations (`data/chisel/horizon/block/`), the loot tables'
condition, the recipe's ingredient form, and the item definitions/lang the jar already has
in 26.3 shape but with the names' dots/slashes fixed (`FINDINGS.md` D1).

    python3 tools/gen_content.py                 # rewrite assets/ + data/ at the package root
    python3 tools/gen_content.py --check         # only verify the jar has every input

The manifest is not generated: `horizon-mod.toml` at the root is the package's identity and
pins, and it is written by hand. Only the two resource packs are regenerated.

Nothing is invented. Each family names the vanilla block `EzReg.Reg` copies
(`AbstractBlock.Settings.copy(Blocks.<base>)`, which is `template` here), and a style whose
name holds "pillar" or "twist" is a `PillarBlock` with an `axis` property defaulting to `y`.
The families and their styles are the jar's own blockstates, in `GeneratedRegister` order.
"""
import argparse
import json
import shutil
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
JAR = ROOT.parent / "_shared/licence-cache/chisel-neoforge-2.0.1+mc1.21.1.jar"
# The flat SDK package (mod API 0.2) puts the carried content at the package root; the
# retired `content/` folder and its own manifest are gone.
ASSETS = ROOT / "assets"
DATA = ROOT / "data"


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
    """The jar's self-drop table in 26.3's typed-condition shape.

    Glass is the one family whose jar table is gated: every glass style drops only under
    silk touch (1.21.1's `minecraft:match_tool` on the enchantment), which 26.3 spells as
    the `minecraft:tool/can_silk_touch` predicate vanilla's own glass table names. Every
    other family drops itself under `survives_explosion`.
    """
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
    declaration = {"template": family.template, "item": True}
    if style in AXIS_STYLES:
        # `PillarBlock`: `axis` with `x`/`y`/`z` and `y` by default.
        declaration["state_properties"] = {"axis": {"type": "enum", "values": ["x", "y", "z"]}}
        declaration["default_state"] = {"axis": "y"}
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


def lang(jar):
    """Upstream's en_us plus the id-derived names the game actually asks for (FINDINGS.md D1)."""
    source = json.loads(read(jar, "assets/chisel/lang/en_us.json"))
    carried = {}
    for family in FAMILIES:
        for style in family.styles:
            dotted = f"item.chisel.{style}.{family.material}"
            if dotted not in source:
                raise SystemExit(f"the jar has no lang key {dotted}")
            name = source[dotted]
            # Upstream's spelling, then the key `Util.createTranslationKey` derives from the id.
            carried[dotted] = name
            carried[f"block.chisel.{style}.{family.material}"] = name
            carried[f"block.chisel.{style}/{family.material}"] = name
            carried[f"item.chisel.{style}/{family.material}"] = name
    for key in ("item.chisel.chisel", "gui.chisel.chisel", "itemGroup.chisel.chisel"):
        if key not in source:
            raise SystemExit(f"the jar has no lang key {key}")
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
               "data/chisel/recipe/chisel.json"]
    missing = [name for name in wanted if name not in names]
    if missing:
        raise SystemExit("the jar is missing carried inputs:\n  " + "\n  ".join(missing))

    # Every model a blockstate names, and every texture a model names, must exist too.
    models, textures = set(), set()
    for family in FAMILIES:
        for style in family.styles:
            state = json.loads(
                read(jar, f"assets/chisel/blockstates/{style}/{family.material}.json"))
            for variant in state["variants"].values():
                for entry in variant if isinstance(variant, list) else [variant]:
                    models.add(entry["model"])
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
    write("assets/chisel/lang/en_us.json", lang(jar))
    write("data/chisel/horizon/item/chisel.json", chisel_item())
    write("data/chisel/horizon/creative_tab/chisel.json", tab())
    write("data/chisel/recipe/chisel.json", recipe())
    write("data/minecraft/tags/block/mineable/pickaxe.json", pickaxe_tag())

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
