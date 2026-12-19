#!/usr/bin/env bash
# In-game check for Chisel slice 1: the andesite family and the chisel.
#
# STATUS (2026-11-18): this scenario needs a game built by the launcher with this flat SDK
# package (`horizon-launcher native-build ports/chisel --instance <i> --trust-native-code`),
# because a native mod is compiled into `horizon-client`, plus the prepared 26.3 resources
# and `jq`. The migration to mod API 0.2 did NOT re-run it: the launcher is not installed in
# this environment, so there is no game build at `0b14f8a` (recorded as a gap in `notes.md`).
# The 0.1.0 runs remain the behaviour's evidence — the rule (`src/runtime.rs`) is
# byte-identical and every call moved to its documented SDK route; see
# `VALIDATION.md` §4 and `evidence/chisel/e2e*.log` (historical, retired format).
# The retired `.hnmod`'s embedded-content legs (`EMBEDDED`, the `.horizon-cache` checks and
# the "no embedded file" control) are gone: the flat package carries `assets/` and `data/`
# inside itself, so the ids exist exactly when the mod is installed.
#
# Upstream converts on a **mining attempt** (`ChiselItem.canMine`): with a chisel in hand
# the block is never mined, a member of its chisel group is written over it instead, and a
# block outside every group is left alone. The port hears that at `left_click_block`
# (cancel + a default-state write), so the scenario is a real mining attempt in survival,
# not a right click.
#
# Phases (all in The End, on a floor built here, so item drops are countable):
#
#   0. every carried variant places and reads back: 32 `setblock` + `block` round trips,
#      plus the two `axis` variants binding `axis=x`/`axis=z` and defaulting to `axis=y`.
#   0b. the blackstone family's one variant: the same round trip, its two axis bindings and
#      its `axis=y` default (a different base template, `minecraft:blackstone`).
#   0c. the nether_brick family's three variants: the same round trip plus the pillar's
#      axis bindings (the template is `minecraft:nether_bricks`, plural, while the styles
#      keep the singular `nether_brick` — `EzReg`'s special case).
#   0e. the black_wool family's variants: the same round trip.
#   0f. the blue_wool family's variants: the same round trip.
#   0g. the brown_wool family's variants: the same round trip.
#   0h. the cyan_wool family's variants: the same round trip.
#   0i. the green_wool family's variants: the same round trip.
#   0j. the gray_wool family's variants: the same round trip.
#   0k. the light_blue_wool family's variants: the same round trip.
#   0l. the light_gray_wool family's variants: the same round trip.
#   0m. the lime_wool family's variants: the same round trip.
#   0n. the magenta_wool family's variants: the same round trip.
#   0o. the orange_wool family's variants: the same round trip.
#   0p. the pink_wool family's variants: the same round trip.
#   0q. the purple_wool family's variants: the same round trip.
#   0r. the red_wool family's variants: the same round trip.
#   0s. the yellow_wool family's variants: the same round trip.
#   0t. the lapis_block family's nine variants: the same round trip (the jar's CTM keys
#      stripped from the blockstates the pin cannot load).
#   0u. the diamond_block family's twelve variants: the same round trip.
#   0v. the dirt family's twelve variants: the same round trip.
#   0w. the acacia_planks family's fourteen styles: the same round trip.
#   0x. the birch_planks family's fourteen styles: the same round trip.
#   0y. the crimson_planks family's fourteen styles: the same round trip.
#   0z. the dark_oak_planks family's fourteen styles: the same round trip.
#   0z2. the emerald_block family's fourteen styles: the same round trip.
#   0z3. the gold_block family's fourteen styles: the same round trip.
#   0z4. the jungle_planks family's fourteen styles: the same round trip.
#   0z5. the oak_planks family's fourteen styles: the same round trip.
#   0z6. the spruce_planks family's fourteen styles: the same round trip.
#   0z7. the iron_block family's fifteen styles: the same round trip.
#   0z8. the glass family's nineteen styles: the same round trip (the jar's CTM keys
#      stripped from the blockstates the pin cannot load; the template is
#      `minecraft:glass`, a transparent block).
#   0z9. the redstone_block family's twenty-seven styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:redstone_block`, whose RedstoneBlock emits power).
#   0z10. the black_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:black_concrete`).
#   0z11. the blue_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:blue_concrete`).
#   0z12. the brown_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:brown_concrete`).
#   0z13. the bricks family's thirty-two styles: the same round trip, plus the pillar's
#      and twist's axis bindings and default (the template is `minecraft:bricks`).
#   0z14. the cobblestone family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:cobblestone`).
#   0z15. the cyan_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:cyan_concrete`).
#   0z16. the diorite family's thirty-two styles: the same round trip, plus the pillar's
#      and twist's axis bindings and default (the template is `minecraft:diorite`).
#   0z17. the end_stone family's thirty-two styles: the same round trip, plus the pillar's
#      and twist's axis bindings and default (the template is `minecraft:end_stone`).
#   1. `chisel:array/andesite` + chisel: becomes `chisel:braid/andesite` (the next member),
#      the block is NOT mined, and nothing drops.
#   2. the group's edges: `chisel:zag/andesite` (last) -> `minecraft:andesite`,
#      `minecraft:andesite` -> `minecraft:polished_andesite` (the vanilla pair the mod's
#      `VanillaChisel` puts first), `minecraft:polished_andesite` -> `chisel:array/andesite`.
#   3. a block outside the family is refused: `minecraft:gravel` stays gravel, nothing drops.
#   4. the target is written as its DEFAULT state: `chisel:panel/andesite` -> next is the
#      `pillar`, which lands with `axis=y` (a property-preserving write would leave `axis`
#      unset only if the source had it; upstream writes `getDefaultState()`).
#   5. the blackstone group, which is mostly vanilla: `minecraft:blackstone` ->
#      `minecraft:polished_blackstone`, `minecraft:cracked_polished_blackstone_bricks` ->
#      `chisel:pillar/blackstone`, `chisel:pillar/blackstone` -> `minecraft:blackstone`
#      (the wrap), then an andesite member again: a conversion never leaves its family.
#   6. the chisel's own shaped recipe is CRAFTED (parity rule): iron ingot + stick in the
#      2x2 grid -> `chisel:chisel` x1, and both ingredients are consumed.
#   7. an id the jar never registers (`chisel:zag/blackstone`, which upstream's lang names)
#      is refused by `give` and by `setblock`.
#   8. the chisel's BUNDLE CONTENTS (`ChiselItem.canMine`'s second branch): a block put into
#      the chisel in the game's own inventory (the chisel is a bundle) stops the walk —
#      `minecraft:andesite` becomes the carried `chisel:panel/andesite`, a blackstone block
#      is left alone (a lock never leaves its material), a second andesite dig writes the
#      same block again (upstream never consumes it), and a block put in after it becomes the
#      front one and takes the lock over.
#   9. the nether_brick group: `minecraft:nether_bricks` -> `chiseled_nether_bricks`,
#      `cracked_nether_bricks` -> `chisel:mosaic/nether_brick`, `pillar` -> `slant`,
#      `slant` -> `minecraft:nether_bricks` (the wrap); a conversion never leaves its family.
#   10. the white_wool group: `minecraft:white_wool` -> `chisel:legacy/white_wool` ->
#      `chisel:llama/white_wool` -> `minecraft:white_wool` (the wrap); a block outside
#      every family (gravel) is left alone.
#   11. the black_wool group: the same walk on black wool, with white wool still
#      converting inside its own family.
#   12. the blue_wool group: the same walk on blue wool, with black wool still
#      converting inside its own family.
#   13. the brown_wool group: the same walk on brown wool, with blue wool still
#      converting inside its own family.
#   14. the cyan_wool group: the same walk on cyan wool, with brown wool still
#      converting inside its own family.
#   15. the green_wool group: the same walk on green wool, with cyan wool still
#      converting inside its own family.
#   16. the gray_wool group: the same walk on gray wool, with green wool still
#      converting inside its own family.
#   17. the light_blue_wool group: the same walk on light-blue wool, with gray wool still
#      converting inside its own family.
#   18. the light_gray_wool group: the same walk on light-gray wool, with light-blue wool
#      still converting inside its own family.
#   19. the lime_wool group: the same walk on lime wool, with light-gray wool still
#      converting inside its own family.
#   20. the magenta_wool group: the same walk on magenta wool, with lime wool still
#      converting inside its own family.
#   21. the orange_wool group: the same walk on orange wool, with magenta wool still
#      converting inside its own family.
#   22. the pink_wool group: the same walk on pink wool, with orange wool still
#      converting inside its own family.
#   23. the purple_wool group: the same walk on purple wool, with pink wool still
#      converting inside its own family.
#   24. the red_wool group: the same walk on red wool, with purple wool still
#      converting inside its own family.
#   25. the yellow_wool group: the same walk on yellow wool, with red wool still
#      converting inside its own family.
#   26. the lapis_block group: vanilla lapis walks its nine styles and wraps back to
#      vanilla, with another family still converting inside its own family.
#   27. the diamond_block group: vanilla diamond walks its twelve styles and wraps back
#      to vanilla, with another family still converting inside its own family.
#   28. the dirt group: vanilla dirt walks its twelve styles and wraps back to vanilla,
#      with another family still converting inside its own family.
#   29. the acacia_planks group: vanilla acacia planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   30. the birch_planks group: vanilla birch planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   31. the crimson_planks group: vanilla crimson planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   32. the dark_oak_planks group: vanilla dark oak planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   33. the emerald_block group: vanilla emerald walks its fourteen styles and wraps back
#      to vanilla, with another family still converting inside its own family.
#   34. the gold_block group: vanilla gold walks its fourteen styles and wraps back
#      to vanilla, with another family still converting inside its own family.
#   35. the jungle_planks group: vanilla jungle planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   36. the oak_planks group: vanilla oak planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   37. the spruce_planks group: vanilla spruce planks walk their fourteen styles and
#      wrap back to vanilla, with another family still converting inside its own family.
#   38. the iron_block group: vanilla iron block walks its fifteen styles and wraps
#      back to vanilla, with another family still converting inside its own family.
#   39. the glass group: vanilla glass walks its nineteen styles and wraps back to
#      vanilla, with another family still converting inside its own family.
#   40. the glass loot table: in survival with a plain pickaxe a glass style drops
#      nothing; with silk touch it drops itself.
#   41. the redstone_block group: vanilla redstone walks its twenty-seven styles and
#      wraps back to vanilla, with another family still converting inside its own family.
#   42. the black_concrete group: the array style converts to braid, vanilla concrete
#      walks into array, the last style (zag) wraps back to vanilla, with another family
#      still converting inside its own family.
#   43. the blue_concrete group: the array style converts to braid, vanilla concrete
#      walks into array, the last style (zag) wraps back to vanilla, with another family
#      still converting inside its own family.
#   44. the brown_concrete group: the array style converts to braid, vanilla concrete
#      walks into array, the last style (zag) wraps back to vanilla, with another family
#      still converting inside its own family.
#   45. the bricks group: the array style converts to braid, vanilla bricks walk into
#      array, the last style (zag) wraps back to vanilla, with another family still
#      converting inside its own family.
#   46. the cobblestone group: the array style converts to braid, vanilla cobblestone
#      walk into array, the last style (zag) wraps back to vanilla, with another family
#      still converting inside its own family.
#   47. the cyan_concrete group: the array style converts to braid, vanilla cyan_concrete
#      walks into array, the last style (zag) wraps back to vanilla, with another family
#      still converting inside its own family.
#   48. the diorite group: the array style converts to braid, vanilla diorite walks to
#      polished diorite and then into array, the last style (zag) wraps back to vanilla
#      diorite, with another family still converting inside its own family.
#   49. the end_stone group: the array style converts to braid, vanilla end_stone walks
#      to end_stone_bricks and then into array, the last style (zag) wraps back to vanilla
#      end_stone, with another family still converting inside its own family.
#
#   tools/e2e.sh                     # the chisel: conversions, no mining, no drops
#                                    # (then the glass loot table, which needs a pickaxe)
#   COUNTERFACTUAL=1 tools/e2e.sh    # the same break with minecraft:stone_pickaxe:
#                                    # the block IS mined and drops one of itself, and the
#                                    # blackstone pillar drops its own loot table entry
#
# GAME must be a launcher-built game carrying this package (the run refuses a missing one):
#   GAME=<launcher build>/horizon-client CTL=<a horizon-ctl of the same build> tools/e2e.sh
# CONTROL_GAME=<a game WITHOUT the mod> adds the differential leg: the same `give` finds no
# `chisel:array/andesite` and no `chisel:pillar/blackstone`, so the ids are known only
# because the package is installed.
#
# SELFTEST=1 flips the andesite expectation (phase 1); SELFTEST=blackstone flips only the
# blackstone one (phase 5); SELFTEST=bundle flips the bundle-lock expectation (phase 8a);
# SELFTEST=netherbrick flips only the nether-brick one (phase 9);
# SELFTEST=whitewool flips only the white-wool one (phase 10);
# SELFTEST=blackwool flips only the black-wool one (phase 11);
# SELFTEST=bluewool flips only the blue-wool one (phase 12);
# SELFTEST=brownwool flips only the brown-wool one (phase 13);
# SELFTEST=cyanwool flips only the cyan-wool one (phase 14);
# SELFTEST=greenwool flips only the green-wool one (phase 15);
# SELFTEST=graywool flips only the gray-wool one (phase 16);
# SELFTEST=lightbluewool flips only the light-blue-wool one (phase 17);
# SELFTEST=lightgraywool flips only the light-gray-wool one (phase 18);
# SELFTEST=limewool flips only the lime-wool one (phase 19);
# SELFTEST=magentawool flips only the magenta-wool one (phase 20);
# SELFTEST=orangewool flips only the orange-wool one (phase 21);
# SELFTEST=pinkwool flips only the pink-wool one (phase 22);
# SELFTEST=purplewool flips only the purple-wool one (phase 23);
# SELFTEST=redwool flips only the red-wool one (phase 24);
# SELFTEST=yellowwool flips only the yellow-wool one (phase 25);
# SELFTEST=lapis flips only the lapis_block one (phase 26);
# SELFTEST=diamond flips only the diamond_block one (phase 27);
# SELFTEST=dirt flips only the dirt one (phase 28);
# SELFTEST=acaciaplanks flips only the acacia_planks one (phase 29);
# SELFTEST=birchplanks flips only the birch_planks one (phase 30);
# SELFTEST=crimsonplanks flips only the crimson_planks one (phase 31);
# SELFTEST=darkoakplanks flips only the dark_oak_planks one (phase 32);
# SELFTEST=emerald flips only the emerald_block one (phase 33).
# SELFTEST=gold flips only the gold_block one (phase 34).
# SELFTEST=jungleplanks flips only the jungle_planks one (phase 35).
# SELFTEST=oakplanks flips only the oak_planks one (phase 36).
# SELFTEST=spruceplanks flips only the spruce_planks one (phase 37).
# SELFTEST=iron flips only the iron_block one (phase 38).
# SELFTEST=glass flips only the glass one (phase 39).
# SELFTEST=redstone flips only the redstone_block one (phase 41).
# SELFTEST=concrete flips only the black_concrete one (phase 42).
# SELFTEST=blueconcrete flips only the blue_concrete one (phase 43).
# SELFTEST=brownconcrete flips only the brown_concrete one (phase 44).
# SELFTEST=bricks flips only the bricks one (phase 45).
# SELFTEST=cobblestone flips only the cobblestone one (phase 46);
# SELFTEST=cyanconcrete flips only the cyan_concrete one (phase 47);
# SELFTEST=diorite flips only the diorite one (phase 48).
# SELFTEST=endstone flips only the end_stone one (phase 49).
# Any of them must FAIL: the proof the scenario can fail.

set -euo pipefail

CLONE=${CLONE:-$PWD}
PORT=${PORT:-$CLONE}
# A launcher-built game carries the mod; `horizon-ctl` must come from the same build (the
# shared binary is published per pin, and none exists at 0b14f8a yet). The port's own fast
# build is the default because `tools/horizon.py` is retired: nothing here builds a game.
CTL=${CTL:-$PORT/target/horizon-cargo/fast/horizon-ctl}
GAME=${GAME:-$PORT/target/horizon-cargo/fast/horizon-client}
# An optional game built WITHOUT this package: the differential leg below proves the ids
# come from the package rather than from the engine.
CONTROL_GAME=${CONTROL_GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
SOCK=${SOCK:-/tmp/opencode/chisel-e2e-run.sock}
COUNTERFACTUAL=${COUNTERFACTUAL:-0}
SELFTEST=${SELFTEST:-0}

[ -x "$CTL" ] || { echo "missing horizon-ctl: $CTL (build it against the same SDK pin as GAME)" >&2; exit 1; }
[ -x "$GAME" ] || { echo "missing horizon-client (a launcher build with this mod): $GAME" >&2; exit 1; }
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }
[ -f "$PORT/chisel.hmod" ] || { echo "missing package: $PORT/chisel.hmod" >&2; exit 1; }

if [ "$COUNTERFACTUAL" = 1 ]; then
    TOOL=minecraft:stone_pickaxe
    # The pickaxe mines the block: air, and one dropped item.
    EXPECT_MINE=1
else
    TOOL=chisel:chisel
    EXPECT_MINE=0
fi
# Phase 1's expected result, flipped by the selftest.
EXPECT_FIRST=chisel:braid/andesite
if [ "$SELFTEST" = 1 ]; then
    echo "(selftest, must fail) asserting the chisel leaves chisel:array/andesite in place)"
    EXPECT_FIRST=chisel:array/andesite
fi
# Phase 5's expected result, flipped by the blackstone selftest only.
EXPECT_BLACKSTONE=minecraft:polished_blackstone
if [ "$SELFTEST" = blackstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:blackstone in place)"
    EXPECT_BLACKSTONE=minecraft:blackstone
fi
# Phase 8's expected result, flipped by the bundle selftest only: the block a locked chisel
# writes is the one put inside it, not the walk's next member (`minecraft:polished_andesite`).
EXPECT_LOCKED=chisel:panel/andesite
if [ "$SELFTEST" = bundle ]; then
    echo "(selftest: must fail) asserting the locked chisel walks to minecraft:polished_andesite)"
    EXPECT_LOCKED=minecraft:polished_andesite
fi
# Phase 9's expected result, flipped by the netherbrick selftest only.
EXPECT_NETHERBRICK=minecraft:chiseled_nether_bricks
if [ "$SELFTEST" = netherbrick ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:nether_bricks in place)"
    EXPECT_NETHERBRICK=minecraft:nether_bricks
fi
# Phase 10's expected result, flipped by the whitewool selftest only.
EXPECT_WHITEWOOL=chisel:legacy/white_wool
if [ "$SELFTEST" = whitewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:white_wool in place)"
    EXPECT_WHITEWOOL=minecraft:white_wool
fi
# Phase 11's expected result, flipped by the blackwool selftest only.
EXPECT_BLACKWOOL=chisel:legacy/black_wool
if [ "$SELFTEST" = blackwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:black_wool in place)"
    EXPECT_BLACKWOOL=minecraft:black_wool
fi
# Phase 12's expected result, flipped by the bluewool selftest only.
EXPECT_BLUEWOOL=chisel:legacy/blue_wool
if [ "$SELFTEST" = bluewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:blue_wool in place)"
    EXPECT_BLUEWOOL=minecraft:blue_wool
fi
# Phase 13's expected result, flipped by the brownwool selftest only.
EXPECT_BROWN_WOOL=chisel:legacy/brown_wool
if [ "$SELFTEST" = brownwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:brown_wool in place)"
    EXPECT_BROWN_WOOL=minecraft:brown_wool
fi
# Phase 14's expected result, flipped by the cyanwool selftest only.
EXPECT_CYAN_WOOL=chisel:legacy/cyan_wool
if [ "$SELFTEST" = cyanwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:cyan_wool in place)"
    EXPECT_CYAN_WOOL=minecraft:cyan_wool
fi
# Phase 15's expected result, flipped by the greenwool selftest only.
EXPECT_GREEN_WOOL=chisel:legacy/green_wool
if [ "$SELFTEST" = greenwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:green_wool in place)"
    EXPECT_GREEN_WOOL=minecraft:green_wool
fi
# Phase 16's expected result, flipped by the graywool selftest only.
EXPECT_GRAY_WOOL=chisel:legacy/gray_wool
if [ "$SELFTEST" = graywool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:gray_wool in place)"
    EXPECT_GRAY_WOOL=minecraft:gray_wool
fi
# Phase 17's expected result, flipped by the lightbluewool selftest only.
EXPECT_LIGHT_BLUE_WOOL=chisel:legacy/light_blue_wool
if [ "$SELFTEST" = lightbluewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:light_blue_wool in place)"
    EXPECT_LIGHT_BLUE_WOOL=minecraft:light_blue_wool
fi
# Phase 18's expected result, flipped by the lightgraywool selftest only.
EXPECT_LIGHT_GRAY_WOOL=chisel:legacy/light_gray_wool
if [ "$SELFTEST" = lightgraywool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:light_gray_wool in place)"
    EXPECT_LIGHT_GRAY_WOOL=minecraft:light_gray_wool
fi
# Phase 19's expected result, flipped by the limewool selftest only.
EXPECT_LIME_WOOL=chisel:legacy/lime_wool
if [ "$SELFTEST" = limewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:lime_wool in place)"
    EXPECT_LIME_WOOL=minecraft:lime_wool
fi
# Phase 20's expected result, flipped by the magentawool selftest only.
EXPECT_MAGENTA_WOOL=chisel:legacy/magenta_wool
if [ "$SELFTEST" = magentawool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:magenta_wool in place)"
    EXPECT_MAGENTA_WOOL=minecraft:magenta_wool
fi
# Phase 21's expected result, flipped by the orangewool selftest only.
EXPECT_ORANGE_WOOL=chisel:legacy/orange_wool
if [ "$SELFTEST" = orangewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:orange_wool in place)"
    EXPECT_ORANGE_WOOL=minecraft:orange_wool
fi
# Phase 22's expected result, flipped by the pinkwool selftest only.
EXPECT_PINK_WOOL=chisel:legacy/pink_wool
if [ "$SELFTEST" = pinkwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:pink_wool in place)"
    EXPECT_PINK_WOOL=minecraft:pink_wool
fi
# Phase 23's expected result, flipped by the purplewool selftest only.
EXPECT_PURPLE_WOOL=chisel:legacy/purple_wool
if [ "$SELFTEST" = purplewool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:purple_wool in place)"
    EXPECT_PURPLE_WOOL=minecraft:purple_wool
fi
# Phase 24's expected result, flipped by the redwool selftest only.
EXPECT_RED_WOOL=chisel:legacy/red_wool
if [ "$SELFTEST" = redwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:red_wool in place)"
    EXPECT_RED_WOOL=minecraft:red_wool
fi
# Phase 25's expected result, flipped by the yellowwool selftest only.
EXPECT_YELLOW_WOOL=chisel:legacy/yellow_wool
if [ "$SELFTEST" = yellowwool ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:yellow_wool in place)"
    EXPECT_YELLOW_WOOL=minecraft:yellow_wool
fi
# Phase 26's expected result, flipped by the lapis selftest only.
EXPECT_LAPIS_BLOCK=chisel:chunky/lapis_block
if [ "$SELFTEST" = lapis ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:lapis_block in place)"
    EXPECT_LAPIS_BLOCK=minecraft:lapis_block
fi
# Phase 27's expected result, flipped by the diamond selftest only.
EXPECT_DIAMOND_BLOCK=chisel:bismuth/diamond_block
if [ "$SELFTEST" = diamond ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:diamond_block in place)"
    EXPECT_DIAMOND_BLOCK=minecraft:diamond_block
fi
# Phase 28's expected result, flipped by the dirt selftest only.
EXPECT_DIRT=chisel:bricks/dirt
if [ "$SELFTEST" = dirt ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:dirt in place)"
    EXPECT_DIRT=minecraft:dirt
fi
# Phase 29's expected result, flipped by the acaciaplanks selftest only.
EXPECT_ACACIA_PLANKS=chisel:braid/acacia_planks
if [ "$SELFTEST" = acaciaplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:acacia_planks in place)"
    EXPECT_ACACIA_PLANKS=minecraft:acacia_planks
fi
# Phase 30's expected result, flipped by the birchplanks selftest only.
EXPECT_BIRCH_PLANKS=chisel:braid/birch_planks
if [ "$SELFTEST" = birchplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:birch_planks in place)"
    EXPECT_BIRCH_PLANKS=minecraft:birch_planks
fi

# Phase 31's expected result, flipped by the crimsonplanks selftest only.
EXPECT_CRIMSON_PLANKS=chisel:braid/crimson_planks
if [ "$SELFTEST" = crimsonplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:crimson_planks in place)"
    EXPECT_CRIMSON_PLANKS=minecraft:crimson_planks
fi
# Phase 32's expected result, flipped by the darkoakplanks selftest only.
EXPECT_DARK_OAK_PLANKS=chisel:braid/dark_oak_planks
if [ "$SELFTEST" = darkoakplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:dark_oak_planks in place)"
    EXPECT_DARK_OAK_PLANKS=minecraft:dark_oak_planks
fi
# Phase 33's expected result, flipped by the emerald selftest only.
EXPECT_EMERALD_BLOCK=chisel:bismuth/emerald_block
if [ "$SELFTEST" = emerald ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:emerald_block in place)"
    EXPECT_EMERALD_BLOCK=minecraft:emerald_block
fi
# Phase 34's expected result, flipped by the gold selftest only.
EXPECT_GOLD_BLOCK=chisel:brick/gold_block
if [ "$SELFTEST" = gold ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:gold_block in place)"
    EXPECT_GOLD_BLOCK=minecraft:gold_block
fi
# Phase 35's expected result, flipped by the jungleplanks selftest only.
EXPECT_JUNGLE_PLANKS=chisel:braid/jungle_planks
if [ "$SELFTEST" = jungleplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:jungle_planks in place)"
    EXPECT_JUNGLE_PLANKS=minecraft:jungle_planks
fi
# Phase 36's expected result, flipped by the oakplanks selftest only.
EXPECT_OAK_PLANKS=chisel:braid/oak_planks
if [ "$SELFTEST" = oakplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:oak_planks in place)"
    EXPECT_OAK_PLANKS=minecraft:oak_planks
fi
# Phase 37's expected result, flipped by the spruceplanks selftest only.
EXPECT_SPRUCE_PLANKS=chisel:braid/spruce_planks
if [ "$SELFTEST" = spruceplanks ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:spruce_planks in place)"
    EXPECT_SPRUCE_PLANKS=minecraft:spruce_planks
fi
# Phase 38's expected result, flipped by the iron selftest only.
EXPECT_IRON_BLOCK=chisel:brick/iron_block
if [ "$SELFTEST" = iron ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:iron_block in place)"
    EXPECT_IRON_BLOCK=minecraft:iron_block
fi
# Phase 39's expected result, flipped by the glass selftest only.
EXPECT_GLASS=chisel:bubble/glass
if [ "$SELFTEST" = glass ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:glass in place)"
    EXPECT_GLASS=minecraft:glass
fi
# Phase 41's expected result, flipped by the redstone selftest only.
EXPECT_REDSTONE=chisel:array/redstone_block
if [ "$SELFTEST" = redstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves minecraft:redstone_block in place)"
    EXPECT_REDSTONE=minecraft:redstone_block
fi
# Phase 42's expected result, flipped by the concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_CONCRETE=chisel:braid/black_concrete
if [ "$SELFTEST" = concrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/black_concrete in place)"
    EXPECT_CONCRETE=chisel:array/black_concrete
fi
# Phase 43's expected result, flipped by the blueconcrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_BLUE_CONCRETE=chisel:braid/blue_concrete
if [ "$SELFTEST" = blueconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/blue_concrete in place)"
    EXPECT_BLUE_CONCRETE=chisel:array/blue_concrete
fi
# Phase 44's expected result, flipped by the brownconcrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_BROWN_CONCRETE=chisel:braid/brown_concrete
if [ "$SELFTEST" = brownconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/brown_concrete in place)"
    EXPECT_BROWN_CONCRETE=chisel:array/brown_concrete
fi
# Phase 45's expected result, flipped by the bricks selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_BRICKS=chisel:braid/bricks
if [ "$SELFTEST" = bricks ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/bricks in place)"
    EXPECT_BRICKS=chisel:array/bricks
fi
# Phase 46's expected result, flipped by the cobblestone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_COBBLESTONE=chisel:braid/cobblestone
if [ "$SELFTEST" = cobblestone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/cobblestone in place)"
    EXPECT_COBBLESTONE=chisel:array/cobblestone
fi
# Phase 47's expected result, flipped by the cyanconcrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_CYAN_CONCRETE=chisel:braid/cyan_concrete
if [ "$SELFTEST" = cyanconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/cyan_concrete in place)"
    EXPECT_CYAN_CONCRETE=chisel:array/cyan_concrete
fi
# Phase 48's expected result, flipped by the diorite selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_DIORITE=chisel:braid/diorite
if [ "$SELFTEST" = diorite ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/diorite in place)"
    EXPECT_DIORITE=chisel:array/diorite
fi
# Phase 49's expected result, flipped by the endstone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_END_STONE=chisel:braid/end_stone
if [ "$SELFTEST" = endstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/end_stone in place)"
    EXPECT_END_STONE=chisel:array/end_stone
fi

SCRATCH=$(mktemp -d /tmp/opencode/chisel-home.XXXXXX)
export HORIZON_HOME=$SCRATCH/game
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$(dirname "$SOCK")"
rm -f "$SOCK"
# The game's game folder defaults to the working directory: run from scratch so
# saves/options/caches never land in the port tree.
cd "$SCRATCH"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
block_id() { ctl block "$1" "$2" "$3" | jq -r '.block // "unknown"'; }
block_state() { ctl block "$1" "$2" "$3" | jq -r '.state // "unknown"'; }
# Every chisel block item the player holds or that lies on the ground: a broken block's
# drop can be picked up (measured: the player 2 blocks away picked one up), so counting only
# item entities reports a lost drop.
chisel_items() {
    local ground held
    ground=$(ctl entities 8 minecraft:item \
        | jq '[.entities[] | .item | select(.item | startswith("chisel:")) | select(.item != "chisel:chisel") | .count] | add // 0')
    held=$(ctl inventory \
        | jq '[.counts | to_entries[] | select(.key | startswith("chisel:")) | select(.key != "chisel:chisel") | .value] | add // 0')
    echo $((ground + held))
}
setblock() {
    local reply
    # `ctl` exits non-zero for an unknown block; without the `||` the assignment's status
    # would end the script under `set -e` before the message below (the control leg).
    reply=$(ctl setblock "$1" "$2" "$3" "$4" 2>&1) \
        || fail "setblock $4 at $1 $2 $3 was refused: $reply"
    case "$reply" in
        *'"ok":true'*) ;;
        *) fail "setblock $4 at $1 $2 $3 was refused: $reply" ;;
    esac
    # A control write lands on the next tick (`ctl give` does too), so a read straight
    # after it sees the previous state.
    ctl wait 1 >/dev/null
}
# One item id, wherever it is: on the ground or in the player's inventory (a mined block's
# drop can be picked up, measured).
count_item() {
    local ground held
    ground=$(ctl entities 8 minecraft:item \
        | jq --arg id "$1" '[.entities[] | .item | select(.item == $id) | .count] | add // 0')
    held=$(ctl inventory | jq --arg id "$1" '.counts[$id] // 0')
    echo $((ground + held))
}

cleanup() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" || true
    # Last line of every run: `check-e2e-logs.py` reads it as the verdict.
    echo "EXIT:$status"
}
trap cleanup EXIT

launch() { # launch WORLD [GAME]
    local game=${2:-$GAME}
    rm -f "$SOCK"
    # `--offscreen`, not `--headless`: the recipe phase (6) opens the inventory and clicks
    # grid slots, and a slot click needs the screen's rendered layout (`horizon-ctl
    # click-slot` answers "no renderer yet" under `--headless`). Nothing else in the
    # scenario depends on the renderer.
    "$CTL" --socket "$SOCK" launch \
        --game "$game" --world "$1" --seed 20261112 --offscreen --wait \
        --game-dir "$SCRATCH/game" --resources "$RES" >/dev/null
    ctl wait-ready 120
}

# The differential leg: a game built WITHOUT this package knows neither the blocks nor the
# chisel, so the same `give` the scenario relies on finds nothing. If the id resolved
# there, the run below would prove nothing about the package.
control_leg() {
    echo "== control: a game built without the package =="
    launch ChiselControl "$CONTROL_GAME"
    ctl command "clear @s" >/dev/null
    ctl give chisel:array/andesite 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/andesite")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/andesite, so the ids did not come from the package"
    ctl give chisel:pillar/blackstone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:pillar/blackstone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:pillar/blackstone, so the ids did not come from the package"
    ctl give chisel:mosaic/nether_brick 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:mosaic/nether_brick")] | length == 0' >/dev/null \
        || fail "the control game has chisel:mosaic/nether_brick, so the ids did not come from the package"
    ctl give chisel:legacy/white_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/white_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/white_wool, so the ids did not come from the package"
    ctl give chisel:legacy/black_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/black_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/black_wool, so the ids did not come from the package"
    ctl give chisel:legacy/blue_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/blue_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/blue_wool, so the ids did not come from the package"
    ctl give chisel:legacy/brown_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/brown_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/brown_wool, so the ids did not come from the package"
    ctl give chisel:legacy/cyan_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/cyan_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/cyan_wool, so the ids did not come from the package"
    ctl give chisel:legacy/green_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/green_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/green_wool, so the ids did not come from the package"
    ctl give chisel:legacy/gray_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/gray_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/gray_wool, so the ids did not come from the package"
    ctl give chisel:legacy/light_blue_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/light_blue_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/light_blue_wool, so the ids did not come from the package"
    ctl give chisel:legacy/light_gray_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/light_gray_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/light_gray_wool, so the ids did not come from the package"
    ctl give chisel:legacy/lime_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/lime_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/lime_wool, so the ids did not come from the package"
    ctl give chisel:legacy/magenta_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/magenta_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/magenta_wool, so the ids did not come from the package"
    ctl give chisel:legacy/orange_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/orange_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/orange_wool, so the ids did not come from the package"
    ctl give chisel:legacy/pink_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/pink_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/pink_wool, so the ids did not come from the package"
    ctl give chisel:legacy/purple_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/purple_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/purple_wool, so the ids did not come from the package"
    ctl give chisel:legacy/red_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/red_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/red_wool, so the ids did not come from the package"
    ctl give chisel:legacy/yellow_wool 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:legacy/yellow_wool")] | length == 0' >/dev/null \
        || fail "the control game has chisel:legacy/yellow_wool, so the ids did not come from the package"
    ctl give chisel:zelda/lapis_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:zelda/lapis_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:zelda/lapis_block, so the ids did not come from the package"
    ctl give chisel:zelda/diamond_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:zelda/diamond_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:zelda/diamond_block, so the ids did not come from the package"
    ctl give chisel:vertical/dirt 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/dirt")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/dirt, so the ids did not come from the package"
    ctl give chisel:vertical/acacia_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/acacia_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/acacia_planks, so the ids did not come from the package"
    ctl give chisel:vertical/birch_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/birch_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/birch_planks, so the ids did not come from the package"
    ctl give chisel:vertical/crimson_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/crimson_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/crimson_planks, so the ids did not come from the package"
    ctl give chisel:vertical/dark_oak_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/dark_oak_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/dark_oak_planks, so the ids did not come from the package"
    ctl give chisel:zelda/emerald_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:zelda/emerald_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:zelda/emerald_block, so the ids did not come from the package"
    ctl give chisel:star/gold_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:star/gold_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:star/gold_block, so the ids did not come from the package"
    ctl give chisel:vertical/jungle_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/jungle_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/jungle_planks, so the ids did not come from the package"
    ctl give chisel:vertical/oak_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/oak_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/oak_planks, so the ids did not come from the package"
    ctl give chisel:vertical/spruce_planks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vertical/spruce_planks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vertical/spruce_planks, so the ids did not come from the package"
    ctl give chisel:vents/iron_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:vents/iron_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:vents/iron_block, so the ids did not come from the package"
    ctl give chisel:thin/glass 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:thin/glass")] | length == 0' >/dev/null \
        || fail "the control game has chisel:thin/glass, so the ids did not come from the package"
    ctl give chisel:array/redstone_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/redstone_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/redstone_block, so the ids did not come from the package"
    ctl give chisel:array/black_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/black_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/black_concrete, so the ids did not come from the package"
    ctl give chisel:array/blue_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/blue_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/blue_concrete, so the ids did not come from the package"
    ctl give chisel:array/brown_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/brown_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/brown_concrete, so the ids did not come from the package"
    ctl give chisel:array/bricks 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/bricks")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/bricks, so the ids did not come from the package"
    ctl give chisel:array/cobblestone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/cobblestone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/cobblestone, so the ids did not come from the package"
    ctl give chisel:array/cyan_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/cyan_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/cyan_concrete, so the ids did not come from the package"
    ctl give chisel:array/diorite 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/diorite")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/diorite, so the ids did not come from the package"
    ctl give chisel:array/end_stone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/end_stone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/end_stone, so the ids did not come from the package"
    echo "  without the package: neither chisel:array/andesite nor chisel:pillar/blackstone could be given"
    ctl quit >/dev/null 2>&1 || true
    rm -f "$SOCK"
}

# Aim at the block's south face and hold the attack button: one dig, which the hook
# converts (or refuses, or a real tool completes). The press, the wait and the release run
# as a ctl *script* inside the game, so no socket round trip falls between them: the client
# restarts a dig whenever the target block changes, and each restart is one more
# conversion, which is what a player holding the button gets too.
mine() { # mine X Y Z [TICKS|none]
    ctl look-at-block "$1" "$2" "$3" south || fail "cannot aim at $1 $2 $3"
    ctl wait 2
    # "none" is one press and release in the same frame: exactly one dig, measured (a
    # one-tick hold already gives three, because the client restarts a dig whenever the
    # block changes). A real tool needs the hold to finish the break.
    if [ "${4:-none}" = none ]; then
        printf 'mouse left down\nmouse left up\n' > "$SCRATCH/dig.txt"
    else
        printf 'mouse left down\nwait %s\nmouse left up\n' "$4" > "$SCRATCH/dig.txt"
    fi
    ctl script "$SCRATCH/dig.txt" >/dev/null || fail "the dig script failed"
    ctl wait 6
}

# The player must be where the assertions think it is: `ctl tp` sets the client position
# and the server corrects it ("moved wrongly"), so the server-side teleport is used.
place_player() {
    ctl command "tp @s 0 100 0" >/dev/null
    ctl wait 2
    local pos
    pos=$(ctl state | jq -r '.player.position | @csv')
    echo "player: $pos"
    case "$pos" in
        0,100* | 0.5,100*) ;;
        *) fail "the player is at $pos, not on the platform" ;;
    esac
}

if [ -n "$CONTROL_GAME" ]; then control_leg; fi

echo "== launch (survival world ChiselE2E, the package built into the game) =="
launch ChiselE2E

echo "== what the game says about content mods =="
ctl logs --lines 400 | grep -iE 'chisel|content mod|refus' | head -20 || true

echo "== a stone platform in The End (y=99), the player on it =="
ctl command "time set noon"
ctl command "difficulty peaceful"
ctl command "kill @e[type=!minecraft:player]" >/dev/null
ctl fill -6 99 -6 6 99 6 minecraft:stone >/dev/null
ctl wait 2
place_player
ctl command "clear @s" >/dev/null

echo "== phase 0: every carried variant places and reads back =="
CELL="0 100 -2"
variants="array braid chaotic_bricks chaotic_medium chaotic_small circular cracked
cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate
panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium
tiles_small triple_bricks twist weaver zag"
placed=0
for style in $variants; do
    id="chisel:$style/andesite"
    setblock 0 100 -2 "$id"
    got=$(block_id 0 100 -2)
    [ "$got" = "$id" ] || fail "setblock $id read back as $got"
    placed=$((placed + 1))
done
echo "  $placed variants placed and read back"
[ "$placed" -eq 32 ] || fail "$placed variants, expected 32"
setblock 0 100 -2 'chisel:pillar/andesite[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/andesite[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/andesite[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/andesite[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/andesite'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/andesite (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the pillar's default axis is not y: $state" ;; esac

echo "== phase 0b: the blackstone family's variant places and reads back =="
setblock 0 100 -2 chisel:pillar/blackstone
got=$(block_id 0 100 -2)
[ "$got" = "chisel:pillar/blackstone" ] || fail "setblock chisel:pillar/blackstone read back as $got"
setblock 0 100 -2 'chisel:pillar/blackstone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/blackstone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the blackstone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/blackstone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/blackstone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the blackstone pillar did not keep axis=z: $state" ;; esac
setblock 0 100 -2 chisel:pillar/blackstone
state=$(block_state 0 100 -2)
echo "  chisel:pillar/blackstone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the blackstone pillar's default axis is not y: $state" ;; esac

echo "== phase 0c: the nether_brick family's variants place and read back =="
for style in mosaic pillar slant; do
    setblock 0 100 -2 "chisel:$style/nether_brick"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/nether_brick" ] || fail "setblock chisel:$style/nether_brick read back as $got"
done
setblock 0 100 -2 'chisel:pillar/nether_brick[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/nether_brick[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the nether-brick pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/nether_brick[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/nether_brick[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the nether-brick pillar did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/nether_brick'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/nether_brick (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the nether-brick pillar's default axis is not y: $state" ;; esac

echo "== phase 0d: the white_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/white_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/white_wool" ] || fail "setblock chisel:$style/white_wool read back as $got"
done

echo "== phase 0e: the black_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/black_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/black_wool" ] || fail "setblock chisel:$style/black_wool read back as $got"
done

echo "== phase 0f: the blue_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/blue_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/blue_wool" ] || fail "setblock chisel:$style/blue_wool read back as $got"
done

echo "== phase 0g: the brown_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/brown_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/brown_wool" ] || fail "setblock chisel:$style/brown_wool read back as $got"
done

echo "== phase 0h: the cyan_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/cyan_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/cyan_wool" ] || fail "setblock chisel:$style/cyan_wool read back as $got"
done

echo "== phase 0i: the green_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/green_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/green_wool" ] || fail "setblock chisel:$style/green_wool read back as $got"
done

echo "== phase 0j: the gray_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/gray_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/gray_wool" ] || fail "setblock chisel:$style/gray_wool read back as $got"
done

echo "== phase 0k: the light_blue_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/light_blue_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/light_blue_wool" ] || fail "setblock chisel:$style/light_blue_wool read back as $got"
done

echo "== phase 0l: the light_gray_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/light_gray_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/light_gray_wool" ] || fail "setblock chisel:$style/light_gray_wool read back as $got"
done

echo "== phase 0m: the lime_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/lime_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/lime_wool" ] || fail "setblock chisel:$style/lime_wool read back as $got"
done

echo "== phase 0n: the magenta_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/magenta_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/magenta_wool" ] || fail "setblock chisel:$style/magenta_wool read back as $got"
done

echo "== phase 0o: the orange_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/orange_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/orange_wool" ] || fail "setblock chisel:$style/orange_wool read back as $got"
done

echo "== phase 0p: the pink_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/pink_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/pink_wool" ] || fail "setblock chisel:$style/pink_wool read back as $got"
done

echo "== phase 0q: the purple_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/purple_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/purple_wool" ] || fail "setblock chisel:$style/purple_wool read back as $got"
done

echo "== phase 0r: the red_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/red_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/red_wool" ] || fail "setblock chisel:$style/red_wool read back as $got"
done

echo "== phase 0s: the yellow_wool family's variants place and read back =="
for style in legacy llama; do
    setblock 0 100 -2 "chisel:$style/yellow_wool"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/yellow_wool" ] || fail "setblock chisel:$style/yellow_wool read back as $got"
done

echo "== phase 0t: the lapis_block family's variants place and read back =="
for style in chunky large_tile masonry ornate ornatelayer panel panelclassic smooth zelda; do
    setblock 0 100 -2 "chisel:$style/lapis_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/lapis_block" ] || fail "setblock chisel:$style/lapis_block read back as $got"
done

echo "== phase 0u: the diamond_block family's variants place and read back =="
for style in bismuth cells crushed embossed four fourornate gem ornatelayer simple space spaceblack zelda; do
    setblock 0 100 -2 "chisel:$style/diamond_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/diamond_block" ] || fail "setblock chisel:$style/diamond_block read back as $got"
done

echo "== phase 0v: the dirt family's variants place and read back =="
for style in bricks bricks2 bricks3 chunky cobble happy horizontal layer panel reinforced reinforcedcobble vertical; do
    setblock 0 100 -2 "chisel:$style/dirt"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/dirt" ] || fail "setblock chisel:$style/dirt read back as $got"
done

echo "== phase 0w: the acacia_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/acacia_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/acacia_planks" ] || fail "setblock chisel:$style/acacia_planks read back as $got"
done

echo "== phase 0x: the birch_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/birch_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/birch_planks" ] || fail "setblock chisel:$style/birch_planks read back as $got"
done

echo "== phase 0y: the crimson_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/crimson_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/crimson_planks" ] || fail "setblock chisel:$style/crimson_planks read back as $got"
done

echo "== phase 0z: the dark_oak_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/dark_oak_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/dark_oak_planks" ] || fail "setblock chisel:$style/dark_oak_planks read back as $got"
done

echo "== phase 0z2: the emerald_block family's variants place and read back =="
for style in bismuth cells chunky circular four fourornate goldborder masonry ornate panel panelclassic prism smooth zelda; do
    setblock 0 100 -2 "chisel:$style/emerald_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/emerald_block" ] || fail "setblock chisel:$style/emerald_block read back as $got"
done

echo "== phase 0z3: the gold_block family's variants place and read back =="
for style in brick cart coin_heads coin_tails crate_dark crate_light largeingot plates rivets simple smallingot space spaceblack star; do
    setblock 0 100 -2 "chisel:$style/gold_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/gold_block" ] || fail "setblock chisel:$style/gold_block read back as $got"
done

echo "== phase 0z4: the jungle_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/jungle_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/jungle_planks" ] || fail "setblock chisel:$style/jungle_planks read back as $got"
done

echo "== phase 0z5: the oak_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/oak_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/oak_planks" ] || fail "setblock chisel:$style/oak_planks read back as $got"
done

echo "== phase 0z6: the spruce_planks family's variants place and read back =="
for style in braid crude_horizontal crude_paneling crude_vertical encased encased_large encased_smooth large log_bordered paneling shipping_crate smooth stacked vertical; do
    setblock 0 100 -2 "chisel:$style/spruce_planks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/spruce_planks" ] || fail "setblock chisel:$style/spruce_planks read back as $got"
done

echo "== phase 0z7: the iron_block family's variants place and read back =="
for style in brick coin_heads coin_tails crate_dark crate_light gears largeingot moon plates rivets simple smallingot space spaceblack vents; do
    setblock 0 100 -2 "chisel:$style/iron_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/iron_block" ] || fail "setblock chisel:$style/iron_block read back as $got"
done

echo "== phase 0z8: the glass family's variants place and read back =="
for style in bubble chinese chinese2 chrono dungeon ironfencemodern japanese japanese2 light noborder ornatesteel ornatesteel_old screen shale steelframe stone streak thick thin; do
    setblock 0 100 -2 "chisel:$style/glass"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/glass" ] || fail "setblock chisel:$style/glass read back as $got"
done

echo "== phase 0z9: the redstone_block family's variants place and read back =="
for style in array braid chaotic_medium chaotic_small circular cracked cracked_bricks dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist; do
    setblock 0 100 -2 "chisel:$style/redstone_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/redstone_block" ] || fail "setblock chisel:$style/redstone_block read back as $got"
done
setblock 0 100 -2 'chisel:pillar/redstone_block[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/redstone_block[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the redstone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/redstone_block[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/redstone_block[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the redstone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/redstone_block'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/redstone_block (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the redstone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z10: the black_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/black_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/black_concrete" ] || fail "setblock chisel:$style/black_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/black_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/black_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the black-concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/black_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/black_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the black-concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/black_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/black_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the black-concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z11: the blue_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/blue_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/blue_concrete" ] || fail "setblock chisel:$style/blue_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/blue_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/blue_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the blue-concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/blue_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/blue_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the blue-concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/blue_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/blue_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the blue-concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z12: the brown_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/brown_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/brown_concrete" ] || fail "setblock chisel:$style/brown_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/brown_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/brown_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the brown-concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/brown_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/brown_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the brown-concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/brown_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/brown_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the brown-concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z13: the bricks family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/bricks"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/bricks" ] || fail "setblock chisel:$style/bricks read back as $got"
done
setblock 0 100 -2 'chisel:pillar/bricks[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/bricks[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the bricks pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/bricks[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/bricks[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the bricks twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/bricks'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/bricks (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the bricks pillar's default axis is not y: $state" ;; esac

echo "== phase 0z14: the cobblestone family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/cobblestone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/cobblestone" ] || fail "setblock chisel:$style/cobblestone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/cobblestone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/cobblestone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the cobblestone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/cobblestone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/cobblestone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the cobblestone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/cobblestone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/cobblestone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the cobblestone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z15: the cyan_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/cyan_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/cyan_concrete" ] || fail "setblock chisel:$style/cyan_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/cyan_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/cyan_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the cyan_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/cyan_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/cyan_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the cyan_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/cyan_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/cyan_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the cyan_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z16: the diorite family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/diorite"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/diorite" ] || fail "setblock chisel:$style/diorite read back as $got"
done
setblock 0 100 -2 'chisel:pillar/diorite[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/diorite[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the diorite pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/diorite[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/diorite[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the diorite twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/diorite'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/diorite (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the diorite pillar's default axis is not y: $state" ;; esac

echo "== phase 0z17: the end_stone family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/end_stone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/end_stone" ] || fail "setblock chisel:$style/end_stone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/end_stone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/end_stone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the end_stone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/end_stone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/end_stone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the end_stone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/end_stone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/end_stone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the end_stone pillar's default axis is not y: $state" ;; esac

# The creative tab is data, and the game writes the list it built. Assert it when the build
# exposes it; a build that does not is said so in the log rather than passed silently.
CREATIVE=$SCRATCH/game/.horizon-cache/mod-content/creative-inventory.json
if [ -f "$CREATIVE" ]; then
    for id in chisel:chisel chisel:array/andesite chisel:zag/andesite chisel:pillar/blackstone chisel:mosaic/nether_brick chisel:slant/nether_brick chisel:legacy/white_wool chisel:llama/white_wool chisel:legacy/black_wool chisel:llama/black_wool chisel:legacy/blue_wool chisel:llama/blue_wool chisel:legacy/brown_wool chisel:llama/brown_wool chisel:legacy/cyan_wool chisel:llama/cyan_wool chisel:legacy/green_wool chisel:llama/green_wool chisel:legacy/gray_wool chisel:llama/gray_wool chisel:legacy/light_blue_wool chisel:llama/light_blue_wool chisel:legacy/light_gray_wool chisel:llama/light_gray_wool chisel:legacy/lime_wool chisel:llama/lime_wool chisel:legacy/magenta_wool chisel:llama/magenta_wool chisel:legacy/orange_wool chisel:llama/orange_wool chisel:legacy/pink_wool chisel:llama/pink_wool chisel:legacy/purple_wool chisel:llama/purple_wool chisel:legacy/red_wool chisel:llama/red_wool chisel:legacy/yellow_wool chisel:llama/yellow_wool chisel:chunky/lapis_block chisel:large_tile/lapis_block chisel:masonry/lapis_block chisel:ornate/lapis_block chisel:ornatelayer/lapis_block chisel:panel/lapis_block chisel:panelclassic/lapis_block chisel:smooth/lapis_block chisel:zelda/lapis_block chisel:bismuth/diamond_block chisel:cells/diamond_block chisel:crushed/diamond_block chisel:embossed/diamond_block chisel:four/diamond_block chisel:fourornate/diamond_block chisel:gem/diamond_block chisel:ornatelayer/diamond_block chisel:simple/diamond_block chisel:space/diamond_block chisel:spaceblack/diamond_block chisel:zelda/diamond_block chisel:bricks/dirt chisel:bricks2/dirt chisel:bricks3/dirt chisel:chunky/dirt chisel:cobble/dirt chisel:happy/dirt chisel:horizontal/dirt chisel:layer/dirt chisel:panel/dirt chisel:reinforced/dirt chisel:reinforcedcobble/dirt chisel:vertical/dirt chisel:braid/acacia_planks chisel:crude_horizontal/acacia_planks chisel:crude_paneling/acacia_planks chisel:crude_vertical/acacia_planks chisel:encased/acacia_planks chisel:encased_large/acacia_planks chisel:encased_smooth/acacia_planks chisel:large/acacia_planks chisel:log_bordered/acacia_planks chisel:paneling/acacia_planks chisel:shipping_crate/acacia_planks chisel:smooth/acacia_planks chisel:stacked/acacia_planks chisel:vertical/acacia_planks chisel:braid/birch_planks chisel:crude_horizontal/birch_planks chisel:crude_paneling/birch_planks chisel:crude_vertical/birch_planks chisel:encased/birch_planks chisel:encased_large/birch_planks chisel:encased_smooth/birch_planks chisel:large/birch_planks chisel:log_bordered/birch_planks chisel:paneling/birch_planks chisel:shipping_crate/birch_planks chisel:smooth/birch_planks chisel:stacked/birch_planks chisel:vertical/birch_planks chisel:braid/crimson_planks chisel:crude_horizontal/crimson_planks chisel:crude_paneling/crimson_planks chisel:crude_vertical/crimson_planks chisel:encased/crimson_planks chisel:encased_large/crimson_planks chisel:encased_smooth/crimson_planks chisel:large/crimson_planks chisel:log_bordered/crimson_planks chisel:paneling/crimson_planks chisel:shipping_crate/crimson_planks chisel:smooth/crimson_planks chisel:stacked/crimson_planks chisel:vertical/crimson_planks chisel:braid/dark_oak_planks chisel:crude_horizontal/dark_oak_planks chisel:crude_paneling/dark_oak_planks chisel:crude_vertical/dark_oak_planks chisel:encased/dark_oak_planks chisel:encased_large/dark_oak_planks chisel:encased_smooth/dark_oak_planks chisel:large/dark_oak_planks chisel:log_bordered/dark_oak_planks chisel:paneling/dark_oak_planks chisel:shipping_crate/dark_oak_planks chisel:smooth/dark_oak_planks chisel:stacked/dark_oak_planks chisel:vertical/dark_oak_planks chisel:bismuth/emerald_block chisel:cells/emerald_block chisel:chunky/emerald_block chisel:circular/emerald_block chisel:four/emerald_block chisel:fourornate/emerald_block chisel:goldborder/emerald_block chisel:masonry/emerald_block chisel:ornate/emerald_block chisel:panel/emerald_block chisel:panelclassic/emerald_block chisel:prism/emerald_block chisel:smooth/emerald_block chisel:zelda/emerald_block chisel:brick/gold_block chisel:cart/gold_block chisel:coin_heads/gold_block chisel:coin_tails/gold_block chisel:crate_dark/gold_block chisel:crate_light/gold_block chisel:largeingot/gold_block chisel:plates/gold_block chisel:rivets/gold_block chisel:simple/gold_block chisel:smallingot/gold_block chisel:space/gold_block chisel:spaceblack/gold_block chisel:star/gold_block chisel:braid/jungle_planks chisel:crude_horizontal/jungle_planks chisel:crude_paneling/jungle_planks chisel:crude_vertical/jungle_planks chisel:encased/jungle_planks chisel:encased_large/jungle_planks chisel:encased_smooth/jungle_planks chisel:large/jungle_planks chisel:log_bordered/jungle_planks chisel:paneling/jungle_planks chisel:shipping_crate/jungle_planks chisel:smooth/jungle_planks chisel:stacked/jungle_planks chisel:vertical/jungle_planks chisel:braid/oak_planks chisel:crude_horizontal/oak_planks chisel:crude_paneling/oak_planks chisel:crude_vertical/oak_planks chisel:encased/oak_planks chisel:encased_large/oak_planks chisel:encased_smooth/oak_planks chisel:large/oak_planks chisel:log_bordered/oak_planks chisel:paneling/oak_planks chisel:shipping_crate/oak_planks chisel:smooth/oak_planks chisel:stacked/oak_planks chisel:vertical/oak_planks chisel:braid/spruce_planks chisel:crude_horizontal/spruce_planks chisel:crude_paneling/spruce_planks chisel:crude_vertical/spruce_planks chisel:encased/spruce_planks chisel:encased_large/spruce_planks chisel:encased_smooth/spruce_planks chisel:large/spruce_planks chisel:log_bordered/spruce_planks chisel:paneling/spruce_planks chisel:shipping_crate/spruce_planks chisel:smooth/spruce_planks chisel:stacked/spruce_planks chisel:vertical/spruce_planks chisel:brick/iron_block chisel:coin_heads/iron_block chisel:coin_tails/iron_block chisel:crate_dark/iron_block chisel:crate_light/iron_block chisel:gears/iron_block chisel:largeingot/iron_block chisel:moon/iron_block chisel:plates/iron_block chisel:rivets/iron_block chisel:simple/iron_block chisel:smallingot/iron_block chisel:space/iron_block chisel:spaceblack/iron_block chisel:vents/iron_block chisel:bubble/glass chisel:chinese/glass chisel:chinese2/glass chisel:chrono/glass chisel:dungeon/glass chisel:ironfencemodern/glass chisel:japanese/glass chisel:japanese2/glass chisel:light/glass chisel:noborder/glass chisel:ornatesteel/glass chisel:ornatesteel_old/glass chisel:screen/glass chisel:shale/glass chisel:steelframe/glass chisel:stone/glass chisel:streak/glass chisel:thick/glass chisel:thin/glass chisel:array/redstone_block chisel:braid/redstone_block chisel:chaotic_medium/redstone_block chisel:chaotic_small/redstone_block chisel:circular/redstone_block chisel:cracked/redstone_block chisel:cracked_bricks/redstone_block chisel:dent/redstone_block chisel:encased_bricks/redstone_block chisel:french/redstone_block chisel:jellybean/redstone_block chisel:large_tile/redstone_block chisel:layer/redstone_block chisel:mosaic/redstone_block chisel:ornate/redstone_block chisel:panel/redstone_block chisel:pillar/redstone_block chisel:prism/redstone_block chisel:road/redstone_block chisel:slant/redstone_block chisel:small_bricks/redstone_block chisel:soft_bricks/redstone_block chisel:solid_bricks/redstone_block chisel:tiles_medium/redstone_block chisel:tiles_small/redstone_block chisel:triple_bricks/redstone_block chisel:twist/redstone_block chisel:array/black_concrete chisel:braid/black_concrete chisel:chaotic_bricks/black_concrete chisel:chaotic_medium/black_concrete chisel:chaotic_small/black_concrete chisel:circular/black_concrete chisel:cracked/black_concrete chisel:cracked_bricks/black_concrete chisel:cut/black_concrete chisel:dent/black_concrete chisel:encased_bricks/black_concrete chisel:french/black_concrete chisel:jellybean/black_concrete chisel:large_tile/black_concrete chisel:layer/black_concrete chisel:mosaic/black_concrete chisel:ornate/black_concrete chisel:panel/black_concrete chisel:pillar/black_concrete chisel:prism/black_concrete chisel:raw/black_concrete chisel:road/black_concrete chisel:slant/black_concrete chisel:small_bricks/black_concrete chisel:soft_bricks/black_concrete chisel:solid_bricks/black_concrete chisel:tiles_medium/black_concrete chisel:tiles_small/black_concrete chisel:triple_bricks/black_concrete chisel:twist/black_concrete chisel:weaver/black_concrete chisel:zag/black_concrete chisel:array/blue_concrete chisel:braid/blue_concrete chisel:chaotic_bricks/blue_concrete chisel:chaotic_medium/blue_concrete chisel:chaotic_small/blue_concrete chisel:circular/blue_concrete chisel:cracked/blue_concrete chisel:cracked_bricks/blue_concrete chisel:cut/blue_concrete chisel:dent/blue_concrete chisel:encased_bricks/blue_concrete chisel:french/blue_concrete chisel:jellybean/blue_concrete chisel:large_tile/blue_concrete chisel:layer/blue_concrete chisel:mosaic/blue_concrete chisel:ornate/blue_concrete chisel:panel/blue_concrete chisel:pillar/blue_concrete chisel:prism/blue_concrete chisel:raw/blue_concrete chisel:road/blue_concrete chisel:slant/blue_concrete chisel:small_bricks/blue_concrete chisel:soft_bricks/blue_concrete chisel:solid_bricks/blue_concrete chisel:tiles_medium/blue_concrete chisel:tiles_small/blue_concrete chisel:triple_bricks/blue_concrete chisel:twist/blue_concrete chisel:weaver/blue_concrete chisel:zag/blue_concrete chisel:array/brown_concrete chisel:braid/brown_concrete chisel:chaotic_bricks/brown_concrete chisel:chaotic_medium/brown_concrete chisel:chaotic_small/brown_concrete chisel:circular/brown_concrete chisel:cracked/brown_concrete chisel:cracked_bricks/brown_concrete chisel:cut/brown_concrete chisel:dent/brown_concrete chisel:encased_bricks/brown_concrete chisel:french/brown_concrete chisel:jellybean/brown_concrete chisel:large_tile/brown_concrete chisel:layer/brown_concrete chisel:mosaic/brown_concrete chisel:ornate/brown_concrete chisel:panel/brown_concrete chisel:pillar/brown_concrete chisel:prism/brown_concrete chisel:raw/brown_concrete chisel:road/brown_concrete chisel:slant/brown_concrete chisel:small_bricks/brown_concrete chisel:soft_bricks/brown_concrete chisel:solid_bricks/brown_concrete chisel:tiles_medium/brown_concrete chisel:tiles_small/brown_concrete chisel:triple_bricks/brown_concrete chisel:twist/brown_concrete chisel:weaver/brown_concrete chisel:zag/brown_concrete chisel:array/bricks chisel:braid/bricks chisel:chaotic_bricks/bricks chisel:chaotic_medium/bricks chisel:chaotic_small/bricks chisel:circular/bricks chisel:cracked/bricks chisel:cracked_bricks/bricks chisel:cut/bricks chisel:dent/bricks chisel:encased_bricks/bricks chisel:french/bricks chisel:jellybean/bricks chisel:large_tile/bricks chisel:layer/bricks chisel:mosaic/bricks chisel:ornate/bricks chisel:panel/bricks chisel:pillar/bricks chisel:prism/bricks chisel:raw/bricks chisel:road/bricks chisel:slant/bricks chisel:small_bricks/bricks chisel:soft_bricks/bricks chisel:solid_bricks/bricks chisel:tiles_medium/bricks chisel:tiles_small/bricks chisel:triple_bricks/bricks chisel:twist/bricks chisel:weaver/bricks chisel:zag/bricks chisel:array/cobblestone chisel:braid/cobblestone chisel:chaotic_bricks/cobblestone chisel:chaotic_medium/cobblestone chisel:chaotic_small/cobblestone chisel:circular/cobblestone chisel:cracked/cobblestone chisel:cracked_bricks/cobblestone chisel:cut/cobblestone chisel:dent/cobblestone chisel:encased_bricks/cobblestone chisel:french/cobblestone chisel:jellybean/cobblestone chisel:large_tile/cobblestone chisel:layer/cobblestone chisel:mosaic/cobblestone chisel:ornate/cobblestone chisel:panel/cobblestone chisel:pillar/cobblestone chisel:prism/cobblestone chisel:raw/cobblestone chisel:road/cobblestone chisel:slant/cobblestone chisel:small_bricks/cobblestone chisel:soft_bricks/cobblestone chisel:solid_bricks/cobblestone chisel:tiles_medium/cobblestone chisel:tiles_small/cobblestone chisel:triple_bricks/cobblestone chisel:twist/cobblestone chisel:weaver/cobblestone chisel:zag/cobblestone chisel:array/cyan_concrete chisel:braid/cyan_concrete chisel:chaotic_bricks/cyan_concrete chisel:chaotic_medium/cyan_concrete chisel:chaotic_small/cyan_concrete chisel:circular/cyan_concrete chisel:cracked/cyan_concrete chisel:cracked_bricks/cyan_concrete chisel:cut/cyan_concrete chisel:dent/cyan_concrete chisel:encased_bricks/cyan_concrete chisel:french/cyan_concrete chisel:jellybean/cyan_concrete chisel:large_tile/cyan_concrete chisel:layer/cyan_concrete chisel:mosaic/cyan_concrete chisel:ornate/cyan_concrete chisel:panel/cyan_concrete chisel:pillar/cyan_concrete chisel:prism/cyan_concrete chisel:raw/cyan_concrete chisel:road/cyan_concrete chisel:slant/cyan_concrete chisel:small_bricks/cyan_concrete chisel:soft_bricks/cyan_concrete chisel:solid_bricks/cyan_concrete chisel:tiles_medium/cyan_concrete chisel:tiles_small/cyan_concrete chisel:triple_bricks/cyan_concrete chisel:twist/cyan_concrete chisel:weaver/cyan_concrete chisel:zag/cyan_concrete chisel:array/diorite chisel:braid/diorite chisel:chaotic_bricks/diorite chisel:chaotic_medium/diorite chisel:chaotic_small/diorite chisel:circular/diorite chisel:cracked/diorite chisel:cracked_bricks/diorite chisel:cut/diorite chisel:dent/diorite chisel:encased_bricks/diorite chisel:french/diorite chisel:jellybean/diorite chisel:large_tile/diorite chisel:layer/diorite chisel:mosaic/diorite chisel:ornate/diorite chisel:panel/diorite chisel:pillar/diorite chisel:prism/diorite chisel:raw/diorite chisel:road/diorite chisel:slant/diorite chisel:small_bricks/diorite chisel:soft_bricks/diorite chisel:solid_bricks/diorite chisel:tiles_medium/diorite chisel:tiles_small/diorite chisel:triple_bricks/diorite chisel:twist/diorite chisel:weaver/diorite chisel:zag/diorite chisel:array/end_stone chisel:braid/end_stone chisel:chaotic_bricks/end_stone chisel:chaotic_medium/end_stone chisel:chaotic_small/end_stone chisel:circular/end_stone chisel:cracked/end_stone chisel:cracked_bricks/end_stone chisel:cut/end_stone chisel:dent/end_stone chisel:encased_bricks/end_stone chisel:french/end_stone chisel:jellybean/end_stone chisel:large_tile/end_stone chisel:layer/end_stone chisel:mosaic/end_stone chisel:ornate/end_stone chisel:panel/end_stone chisel:pillar/end_stone chisel:prism/end_stone chisel:raw/end_stone chisel:road/end_stone chisel:slant/end_stone chisel:small_bricks/end_stone chisel:soft_bricks/end_stone chisel:solid_bricks/end_stone chisel:tiles_medium/end_stone chisel:tiles_small/end_stone chisel:triple_bricks/end_stone chisel:twist/end_stone chisel:weaver/end_stone chisel:zag/end_stone; do
        grep -q "$id" "$CREATIVE" || fail "the creative tab misses $id"
    done
    echo "  the creative tab lists the chisel, the andesite family, the blackstone pillar, the nether-brick styles, the lapis styles, the diamond styles, the dirt styles, the acacia-planks styles, the birch-planks styles, the crimson-planks styles, the dark-oak-planks styles, the emerald-block styles, the gold-block styles, the jungle-planks styles, the oak-planks styles, the spruce-planks styles and the iron-block styles and the glass styles and the redstone-block styles and the black-concrete styles and the blue-concrete styles and the brown-concrete styles and the bricks styles and the cobblestone styles and the cyan-concrete styles and the diorite styles and the end-stone styles"
else
    echo "  (no creative-inventory.json in this build: the tab list is not written to a file)"
fi

echo "== the tool: $TOOL =="
ctl give "$TOOL" 1 >/dev/null || fail "the content mod did not provide $TOOL"
ctl wait 2
ctl select "$TOOL" >/dev/null || fail "cannot select $TOOL"
ctl wait 2
held=$(ctl inventory | jq -r '.held.item // "none"')
echo "  held: $held"
[ "$held" = "$TOOL" ] || fail "the held item is $held, expected $TOOL"

if [ "$COUNTERFACTUAL" = 0 ]; then
    echo "== phase 1: the chisel converts chisel:array/andesite to the next member =="
    setblock 0 100 -2 chisel:array/andesite
    before=$(chisel_items)
    mine 0 100 -2
    after=$(chisel_items)
    got=$(block_id 0 100 -2)
    echo "  after the mining attempt: $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_FIRST" ] \
        || fail "the chisel left $got, expected $EXPECT_FIRST"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    echo "== phase 1b: an adventure player (no build permission) converts nothing =="
    ctl command "gamemode adventure @s" >/dev/null
    ctl wait 2
    setblock 4 100 -2 chisel:array/andesite
    before=$(chisel_items)
    mine 4 100 -2
    after=$(chisel_items)
    got=$(block_id 4 100 -2)
    echo "  adventure + chisel on chisel:array/andesite: $got (chisel block items $before -> $after)"
    [ "$got" = "chisel:array/andesite" ] || fail "a restricted player converted the block to $got"
    [ "$after" -eq "$before" ] || fail "a restricted dig dropped $((after - before)) items"
    ctl command "gamemode creative @s" >/dev/null
    ctl wait 2

    echo "== phase 2: the group's edges (last wraps, the vanilla pair is in the group) =="
    setblock 1 100 -2 chisel:zag/andesite
    mine 1 100 -2
    got=$(block_id 1 100 -2)
    echo "  chisel:zag/andesite -> $got"
    [ "$got" = "minecraft:andesite" ] || fail "the last member wrapped to $got, expected minecraft:andesite"

    setblock 2 100 -2 minecraft:andesite
    mine 2 100 -2
    got=$(block_id 2 100 -2)
    echo "  minecraft:andesite -> $got"
    [ "$got" = "minecraft:polished_andesite" ] \
        || fail "vanilla andesite became $got, expected minecraft:polished_andesite"

    setblock 2 100 -2 minecraft:polished_andesite
    mine 2 100 -2
    got=$(block_id 2 100 -2)
    echo "  minecraft:polished_andesite -> $got"
    [ "$got" = "chisel:array/andesite" ] \
        || fail "polished andesite became $got, expected chisel:array/andesite"

    echo "== phase 3: a block outside the family is refused =="
    setblock 3 100 -2 minecraft:gravel
    before=$(chisel_items)
    mine 3 100 -2
    after=$(chisel_items)
    got=$(block_id 3 100 -2)
    echo "  minecraft:gravel with the chisel: $got (chisel block items $before -> $after)"
    [ "$got" = "minecraft:gravel" ] || fail "the chisel turned gravel into $got"
    [ "$after" -eq "$before" ] || fail "the refused block dropped $((after - before)) items"

    echo "== phase 4: the target is written as its default state (axis=y) =="
    setblock -1 100 -2 chisel:panel/andesite
    mine -1 100 -2
    got=$(block_id -1 100 -2)
    state=$(block_state -1 100 -2)
    echo "  chisel:panel/andesite -> $got $state"
    [ "$got" = "chisel:pillar/andesite" ] || fail "panel became $got, expected chisel:pillar/andesite"
    case "$state" in *"axis=y"*) ;; *) fail "the pillar landed as $state, not its default axis=y" ;; esac

    echo "== phase 5: the blackstone group (mostly vanilla) and family isolation =="
    setblock 0 100 -1 minecraft:blackstone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:blackstone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BLACKSTONE" ] \
        || fail "vanilla blackstone became $got, expected $EXPECT_BLACKSTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:cracked_polished_blackstone_bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cracked_polished_blackstone_bricks -> $got"
    [ "$got" = "chisel:pillar/blackstone" ] \
        || fail "the group's last vanilla member became $got, expected chisel:pillar/blackstone"

    setblock 0 100 -1 chisel:pillar/blackstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:pillar/blackstone -> $got"
    [ "$got" = "minecraft:blackstone" ] \
        || fail "the blackstone style wrapped to $got, expected minecraft:blackstone"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 6: the chisel's own recipe is crafted (iron ingot + stick) =="
    # Survival: the creative inventory screen has no 2x2 crafting grid, only the item list.
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give minecraft:iron_ingot 1 >/dev/null || fail "cannot give the iron ingot"
    ctl give minecraft:stick 1 >/dev/null || fail "cannot give the stick"
    ctl wait 3
    echo "  inventory: $(ctl inventory | jq -c '.counts')"
    ctl open-inventory >/dev/null || fail "cannot open the inventory"
    ctl wait 3
    # The 2x2 grid is slots 100-103 and the result 200. The recipe is " I" / "S ", so the
    # iron ingot goes top-right (101) and the stick bottom-left (102). One tick between the
    # clicks: a click is processed on the next tick, so a click that follows one immediately
    # can still see the previous cursor state.
    grid() { ctl ui | jq -c '[.widgets[] | select(.id|test("slot-10[0-3]")) | {id, item: .stack.item}]'; }
    ctl click-slot 0 >/dev/null || fail "click-slot 0 failed"
    ctl wait 1
    ctl click-slot 101 >/dev/null || fail "click-slot 101 failed"
    ctl wait 1
    ctl click-slot 1 >/dev/null || fail "click-slot 1 failed"
    ctl wait 1
    ctl click-slot 102 >/dev/null || fail "click-slot 102 failed"
    ctl wait 3
    echo "  grid: $(grid)"
    [ "$(ctl ui | jq -r '[.widgets[] | select(.id=="slot-101") | .stack.item][0] // "empty"')" = "minecraft:iron_ingot" ] \
        || fail "the iron ingot is not in grid slot 101: $(grid)"
    [ "$(ctl ui | jq -r '[.widgets[] | select(.id=="slot-102") | .stack.item][0] // "empty"')" = "minecraft:stick" ] \
        || fail "the stick is not in grid slot 102: $(grid)"
    result_item=$(ctl ui | jq -r '[.widgets[] | select(.id=="slot-200") | .stack.item][0] // "empty"')
    result_count=$(ctl ui | jq -r '[.widgets[] | select(.id=="slot-200") | .stack.count][0] // 0')
    echo "  craft result: $result_item x$result_count"
    [ "$result_item" = "chisel:chisel" ] || fail "the recipe result is $result_item, expected chisel:chisel"
    [ "$result_count" = 1 ] || fail "the recipe result count is $result_count, expected 1"
    # Take the result into the empty third hotbar slot, then close.
    ctl click-slot 200 >/dev/null || fail "taking the craft result failed"
    ctl wait 1
    ctl click-slot 2 >/dev/null || fail "placing the crafted chisel failed"
    ctl wait 3
    ctl close >/dev/null
    ctl wait 2
    counts=$(ctl inventory | jq -c '.counts')
    echo "  inventory after crafting: $counts"
    [ "$(echo "$counts" | jq -r '.["chisel:chisel"] // 0')" = 1 ] \
        || fail "the crafted chisel is not in the inventory: $counts"
    [ "$(echo "$counts" | jq -r '.["minecraft:iron_ingot"] // 0')" = 0 ] \
        || fail "the iron ingot was not consumed: $counts"
    [ "$(echo "$counts" | jq -r '.["minecraft:stick"] // 0')" = 0 ] \
        || fail "the stick was not consumed: $counts"
    ctl command "gamemode creative @s" >/dev/null
    ctl wait 2

    echo "== phase 7: an id the jar never registers is refused =="
    ctl command "clear @s" >/dev/null
    ctl wait 2
    # Upstream's lang names a "Blackstone Zag" but the jar registers no such block.
    reply=$(ctl give chisel:zag/blackstone 1 2>&1) || true
    ctl wait 2
    held=$(ctl inventory | jq -r '[.counts["chisel:zag/blackstone"] // 0] | add')
    echo "  give chisel:zag/blackstone -> $reply (in the inventory: $held)"
    [ "$held" = 0 ] || fail "give accepted chisel:zag/blackstone, which the jar never registers"
    ctl setblock 6 100 -2 minecraft:air >/dev/null
    ctl wait 1
    reply=$(ctl setblock 6 100 -2 chisel:zag/blackstone 2>&1) || true
    ctl wait 2
    got=$(block_id 6 100 -2)
    echo "  setblock chisel:zag/blackstone -> $got"
    [ "$got" = "minecraft:air" ] || fail "setblock accepted chisel:zag/blackstone (block is $got)"

    echo "== phase 8: a block put in the chisel locks the conversion to that block =="
    # The chisel is a bundle (`ChiselItem extends BundleItem`), so a block clicked onto it in
    # the game's own inventory goes into its `minecraft:bundle_contents`. Survival, because the
    # creative screen is the item list (phase 6's measurement) and the slots must be real.
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give the chisel"
    ctl give chisel:panel/andesite 1 >/dev/null || fail "cannot give the block to lock"
    ctl wait 3
    ctl open-inventory >/dev/null || fail "cannot open the inventory"
    ctl wait 3
    slot_of() { # slot_of ITEM -> its menu slot id (without the `slot-` prefix), or "none"
        ctl ui | jq -r --arg id "$1" \
            '[.widgets[] | select((.id // "") | startswith("slot-")) | select(.stack.item == $id) | .id][0] // "none"' \
            | sed 's/^slot-//'
    }
    chisel_slot=$(slot_of chisel:chisel)
    lock_slot=$(slot_of chisel:panel/andesite)
    echo "  inventory slots: chisel=$chisel_slot panel=$lock_slot"
    case "$chisel_slot:$lock_slot" in
        none:* | *:none) fail "the chisel or the block is not in an inventory slot" ;;
    esac
    # Pick the block up, then click it onto the chisel: the bundle takes the stack.
    ctl click-slot "$lock_slot" >/dev/null || fail "cannot pick the block up"
    ctl wait 1
    ctl click-slot "$chisel_slot" >/dev/null || fail "cannot click the block onto the chisel"
    ctl wait 2
    ctl menu 2>/dev/null | head -c 600 || true
    ctl close >/dev/null
    ctl wait 2
    counts=$(ctl inventory | jq -c '.counts')
    echo "  inventory after locking: $counts"
    [ "$(echo "$counts" | jq -r '.["chisel:chisel"] // 0')" = 1 ] \
        || fail "the chisel is not in the inventory after locking: $counts"
    [ "$(echo "$counts" | jq -r '.["chisel:panel/andesite"] // 0')" = 0 ] \
        || fail "the block did not go into the chisel (still a free stack): $counts"
    ctl command "gamemode creative @s" >/dev/null
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the chisel"
    ctl wait 2

    setblock 2 100 -2 minecraft:andesite
    before=$(chisel_items)
    mine 2 100 -2
    after=$(chisel_items)
    got=$(block_id 2 100 -2)
    echo "  a locked chisel on minecraft:andesite -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LOCKED" ] \
        || fail "the locked chisel wrote $got, expected $EXPECT_LOCKED"
    [ "$after" -eq "$before" ] || fail "the locked conversion mined $((after - before)) items"

    echo "== phase 8b: the lock never leaves its material =="
    setblock 2 100 -2 minecraft:blackstone
    mine 2 100 -2
    got=$(block_id 2 100 -2)
    echo "  the same chisel on minecraft:blackstone -> $got"
    [ "$got" = "minecraft:blackstone" ] \
        || fail "an andesite lock crossed into $got instead of leaving the block alone"

    echo "== phase 8c: the carried block is not consumed =="
    setblock 2 100 -2 chisel:array/andesite
    mine 2 100 -2
    got=$(block_id 2 100 -2)
    echo "  the same chisel on chisel:array/andesite -> $got"
    [ "$got" = "$EXPECT_LOCKED" ] \
        || fail "the lock did not persist (wrote $got, expected $EXPECT_LOCKED)"

    echo "== phase 8d: putting another block in front changes the lock =="
    # A bundle's insert puts the new stack at the front, and the conversion reads the front
    # (upstream's `bcc.get(0)`), so the newest block is the one that wins.
    # (`ctl click-slot` can put a block into a bundle, but not take one out: a right click on a
    # vanilla `minecraft:bundle` in the host's own inventory picks the bundle up here too, so
    # the take-out direction is the pin's, not this mod's — measured 2026-11-21.)
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give the chisel"
    ctl give chisel:panel/andesite 1 >/dev/null || fail "cannot give the first block"
    ctl wait 3
    ctl open-inventory >/dev/null || fail "cannot open the inventory"
    ctl wait 3
    chisel_slot=$(slot_of chisel:chisel)
    lock_slot=$(slot_of chisel:panel/andesite)
    case "$chisel_slot:$lock_slot" in
        none:* | *:none) fail "the chisel or the first block is not in an inventory slot" ;;
    esac
    ctl click-slot "$lock_slot" >/dev/null || fail "cannot pick the first block up"
    ctl wait 1
    ctl click-slot "$chisel_slot" >/dev/null || fail "cannot put the first block in the chisel"
    ctl wait 2
    ctl close >/dev/null
    ctl wait 2
    ctl give chisel:array/andesite 1 >/dev/null || fail "cannot give the second block"
    ctl wait 3
    ctl open-inventory >/dev/null || fail "cannot open the inventory"
    ctl wait 3
    chisel_slot=$(slot_of chisel:chisel)
    second_slot=$(slot_of chisel:array/andesite)
    case "$chisel_slot:$second_slot" in
        none:* | *:none) fail "the chisel or the second block is not in an inventory slot" ;;
    esac
    ctl click-slot "$second_slot" >/dev/null || fail "cannot pick the second block up"
    ctl wait 1
    ctl click-slot "$chisel_slot" >/dev/null || fail "cannot put the second block in the chisel"
    ctl wait 2
    ctl close >/dev/null
    ctl wait 2
    counts=$(ctl inventory | jq -c '.counts')
    echo "  inventory after the second lock: $counts"
    [ "$(echo "$counts" | jq -r '.["chisel:array/andesite"] // 0')" = 0 ] \
        || fail "the second block did not go into the chisel: $counts"
    ctl command "gamemode creative @s" >/dev/null
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the chisel"
    ctl wait 2
    setblock 2 100 -2 minecraft:andesite
    mine 2 100 -2
    got=$(block_id 2 100 -2)
    echo "  a chisel carrying panel then array on minecraft:andesite -> $got"
    [ "$got" = "chisel:array/andesite" ] \
        || fail "the front block did not win (wrote $got, expected chisel:array/andesite)"

    echo "== phase 9: the nether_brick group (plural vanilla, singular styles) and family isolation =="
    # A fresh chisel: phase 8d left one carrying an andesite lock, and a locked chisel
    # never walks (measured in hosted run 49664925927: nether_bricks stayed put).
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 9"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:nether_bricks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:nether_bricks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_NETHERBRICK" ] \
        || fail "vanilla nether_bricks became $got, expected $EXPECT_NETHERBRICK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:cracked_nether_bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cracked_nether_bricks -> $got"
    [ "$got" = "chisel:mosaic/nether_brick" ] \
        || fail "the group's last vanilla member became $got, expected chisel:mosaic/nether_brick"

    setblock 0 100 -1 chisel:pillar/nether_brick
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    state=$(block_state 0 100 -1)
    echo "  chisel:pillar/nether_brick -> $got $state"
    [ "$got" = "chisel:slant/nether_brick" ] \
        || fail "the nether-brick pillar became $got, expected chisel:slant/nether_brick"

    setblock 0 100 -1 chisel:slant/nether_brick
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:slant/nether_brick -> $got"
    [ "$got" = "minecraft:nether_bricks" ] \
        || fail "the last nether-brick style wrapped to $got, expected minecraft:nether_bricks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 10: the white_wool group and family isolation =="
    # A fresh chisel, as at phase 9: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 10"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:white_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:white_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_WHITEWOOL" ] \
        || fail "vanilla white_wool became $got, expected $EXPECT_WHITEWOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/white_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/white_wool -> $got"
    [ "$got" = "chisel:llama/white_wool" ] \
        || fail "the legacy style became $got, expected chisel:llama/white_wool"

    setblock 0 100 -1 chisel:llama/white_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/white_wool -> $got"
    [ "$got" = "minecraft:white_wool" ] \
        || fail "the last white-wool style wrapped to $got, expected minecraft:white_wool"

    setblock 0 100 -1 minecraft:gravel
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:gravel -> $got (a block outside every family)"
    [ "$got" = "minecraft:gravel" ] \
        || fail "a gravel block entered the white-wool walk: $got"

    echo "== phase 11: the black_wool group and family isolation =="
    # A fresh chisel, as at phase 10: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 11"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:black_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:black_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BLACKWOOL" ] \
        || fail "vanilla black_wool became $got, expected $EXPECT_BLACKWOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/black_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/black_wool -> $got"
    [ "$got" = "chisel:llama/black_wool" ] \
        || fail "the black legacy style became $got, expected chisel:llama/black_wool"

    setblock 0 100 -1 chisel:llama/black_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/black_wool -> $got"
    [ "$got" = "minecraft:black_wool" ] \
        || fail "the last black-wool style wrapped to $got, expected minecraft:black_wool"

    setblock 0 100 -1 minecraft:white_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:white_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/white_wool" ] \
        || fail "white_wool became $got, expected chisel:legacy/white_wool"

    echo "== phase 12: the blue_wool group and family isolation =="
    # A fresh chisel, as at phase 11: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 12"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:blue_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:blue_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BLUEWOOL" ] \
        || fail "vanilla blue_wool became $got, expected $EXPECT_BLUEWOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/blue_wool -> $got"
    [ "$got" = "chisel:llama/blue_wool" ] \
        || fail "the blue legacy style became $got, expected chisel:llama/blue_wool"

    setblock 0 100 -1 chisel:llama/blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/blue_wool -> $got"
    [ "$got" = "minecraft:blue_wool" ] \
        || fail "the last blue-wool style wrapped to $got, expected minecraft:blue_wool"

    setblock 0 100 -1 minecraft:black_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:black_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/black_wool" ] \
        || fail "black_wool became $got, expected chisel:legacy/black_wool"

    echo "== phase 13: the brown_wool group and family isolation =="
    # A fresh chisel, as at phase 12: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 13"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:brown_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:brown_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BROWN_WOOL" ] \
        || fail "vanilla brown_wool became $got, expected $EXPECT_BROWN_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/brown_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/brown_wool -> $got"
    [ "$got" = "chisel:llama/brown_wool" ] \
        || fail "the brown legacy style became $got, expected chisel:llama/brown_wool"

    setblock 0 100 -1 chisel:llama/brown_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/brown_wool -> $got"
    [ "$got" = "minecraft:brown_wool" ] \
        || fail "the last brown-wool style wrapped to $got, expected minecraft:brown_wool"

    setblock 0 100 -1 minecraft:blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:blue_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/blue_wool" ] \
        || fail "blue_wool became $got, expected chisel:legacy/blue_wool"

    echo "== phase 14: the cyan_wool group and family isolation =="
    # A fresh chisel, as at phase 13: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 14"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:cyan_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:cyan_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_CYAN_WOOL" ] \
        || fail "vanilla cyan_wool became $got, expected $EXPECT_CYAN_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/cyan_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/cyan_wool -> $got"
    [ "$got" = "chisel:llama/cyan_wool" ] \
        || fail "the cyan legacy style became $got, expected chisel:llama/cyan_wool"

    setblock 0 100 -1 chisel:llama/cyan_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/cyan_wool -> $got"
    [ "$got" = "minecraft:cyan_wool" ] \
        || fail "the last cyan-wool style wrapped to $got, expected minecraft:cyan_wool"

    setblock 0 100 -1 minecraft:brown_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:brown_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/brown_wool" ] \
        || fail "brown_wool became $got, expected chisel:legacy/brown_wool"

    echo "== phase 15: the green_wool group and family isolation =="
    # A fresh chisel, as at phase 14: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 15"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:green_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:green_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GREEN_WOOL" ] \
        || fail "vanilla green_wool became $got, expected $EXPECT_GREEN_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/green_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/green_wool -> $got"
    [ "$got" = "chisel:llama/green_wool" ] \
        || fail "the green legacy style became $got, expected chisel:llama/green_wool"

    setblock 0 100 -1 chisel:llama/green_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/green_wool -> $got"
    [ "$got" = "minecraft:green_wool" ] \
        || fail "the last green-wool style wrapped to $got, expected minecraft:green_wool"

    setblock 0 100 -1 minecraft:cyan_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cyan_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/cyan_wool" ] \
        || fail "cyan_wool became $got, expected chisel:legacy/cyan_wool"

    echo "== phase 16: the gray_wool group and family isolation =="
    # A fresh chisel, as at phase 15: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 16"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:gray_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:gray_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GRAY_WOOL" ] \
        || fail "vanilla gray_wool became $got, expected $EXPECT_GRAY_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/gray_wool -> $got"
    [ "$got" = "chisel:llama/gray_wool" ] \
        || fail "the gray legacy style became $got, expected chisel:llama/gray_wool"

    setblock 0 100 -1 chisel:llama/gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/gray_wool -> $got"
    [ "$got" = "minecraft:gray_wool" ] \
        || fail "the last gray-wool style wrapped to $got, expected minecraft:gray_wool"

    setblock 0 100 -1 minecraft:green_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:green_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/green_wool" ] \
        || fail "green_wool became $got, expected chisel:legacy/green_wool"

    echo "== phase 17: the light_blue_wool group and family isolation =="
    # A fresh chisel, as at phase 16: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 17"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:light_blue_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_blue_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIGHT_BLUE_WOOL" ] \
        || fail "vanilla light_blue_wool became $got, expected $EXPECT_LIGHT_BLUE_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/light_blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/light_blue_wool -> $got"
    [ "$got" = "chisel:llama/light_blue_wool" ] \
        || fail "the light_blue legacy style became $got, expected chisel:llama/light_blue_wool"

    setblock 0 100 -1 chisel:llama/light_blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/light_blue_wool -> $got"
    [ "$got" = "minecraft:light_blue_wool" ] \
        || fail "the last light_blue-wool style wrapped to $got, expected minecraft:light_blue_wool"

    setblock 0 100 -1 minecraft:gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:gray_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/gray_wool" ] \
        || fail "gray_wool became $got, expected chisel:legacy/gray_wool"

    echo "== phase 18: the light_gray_wool group and family isolation =="
    # A fresh chisel, as at phase 17: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 18"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:light_gray_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_gray_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIGHT_GRAY_WOOL" ] \
        || fail "vanilla light_gray_wool became $got, expected $EXPECT_LIGHT_GRAY_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/light_gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/light_gray_wool -> $got"
    [ "$got" = "chisel:llama/light_gray_wool" ] \
        || fail "the light-gray legacy style became $got, expected chisel:llama/light_gray_wool"

    setblock 0 100 -1 chisel:llama/light_gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/light_gray_wool -> $got"
    [ "$got" = "minecraft:light_gray_wool" ] \
        || fail "the last light-gray-wool style wrapped to $got, expected minecraft:light_gray_wool"

    setblock 0 100 -1 minecraft:light_blue_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_blue_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/light_blue_wool" ] \
        || fail "light_blue_wool became $got, expected chisel:legacy/light_blue_wool"

    echo "== phase 19: the lime_wool group and family isolation =="
    # A fresh chisel, as at phase 18: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 19"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:lime_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:lime_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIME_WOOL" ] \
        || fail "vanilla lime_wool became $got, expected $EXPECT_LIME_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/lime_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/lime_wool -> $got"
    [ "$got" = "chisel:llama/lime_wool" ] \
        || fail "the lime legacy style became $got, expected chisel:llama/lime_wool"

    setblock 0 100 -1 chisel:llama/lime_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/lime_wool -> $got"
    [ "$got" = "minecraft:lime_wool" ] \
        || fail "the last lime-wool style wrapped to $got, expected minecraft:lime_wool"

    setblock 0 100 -1 minecraft:light_gray_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_gray_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/light_gray_wool" ] \
        || fail "light_gray_wool became $got, expected chisel:legacy/light_gray_wool"

    echo "== phase 20: the magenta_wool group and family isolation =="
    # A fresh chisel, as at phase 19: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 20"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:magenta_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:magenta_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_MAGENTA_WOOL" ] \
        || fail "vanilla magenta_wool became $got, expected $EXPECT_MAGENTA_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/magenta_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/magenta_wool -> $got"
    [ "$got" = "chisel:llama/magenta_wool" ] \
        || fail "the magenta legacy style became $got, expected chisel:llama/magenta_wool"

    setblock 0 100 -1 chisel:llama/magenta_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/magenta_wool -> $got"
    [ "$got" = "minecraft:magenta_wool" ] \
        || fail "the last magenta-wool style wrapped to $got, expected minecraft:magenta_wool"

    setblock 0 100 -1 minecraft:lime_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:lime_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/lime_wool" ] \
        || fail "lime_wool became $got, expected chisel:legacy/lime_wool"

    echo "== phase 21: the orange_wool group and family isolation =="
    # A fresh chisel, as at phase 20: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 21"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:orange_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:orange_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_ORANGE_WOOL" ] \
        || fail "vanilla orange_wool became $got, expected $EXPECT_ORANGE_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/orange_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/orange_wool -> $got"
    [ "$got" = "chisel:llama/orange_wool" ] \
        || fail "the orange legacy style became $got, expected chisel:llama/orange_wool"

    setblock 0 100 -1 chisel:llama/orange_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/orange_wool -> $got"
    [ "$got" = "minecraft:orange_wool" ] \
        || fail "the last orange-wool style wrapped to $got, expected minecraft:orange_wool"

    setblock 0 100 -1 minecraft:magenta_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:magenta_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/magenta_wool" ] \
        || fail "magenta_wool became $got, expected chisel:legacy/magenta_wool"

    echo "== phase 22: the pink_wool group and family isolation =="
    # A fresh chisel, as at phase 21: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 22"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:pink_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:pink_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PINK_WOOL" ] \
        || fail "vanilla pink_wool became $got, expected $EXPECT_PINK_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/pink_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/pink_wool -> $got"
    [ "$got" = "chisel:llama/pink_wool" ] \
        || fail "the pink legacy style became $got, expected chisel:llama/pink_wool"

    setblock 0 100 -1 chisel:llama/pink_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/pink_wool -> $got"
    [ "$got" = "minecraft:pink_wool" ] \
        || fail "the last pink-wool style wrapped to $got, expected minecraft:pink_wool"

    setblock 0 100 -1 minecraft:orange_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:orange_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/orange_wool" ] \
        || fail "orange_wool became $got, expected chisel:legacy/orange_wool"

    echo "== phase 23: the purple_wool group and family isolation =="
    # A fresh chisel, as at phase 22: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 23"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:purple_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:purple_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PURPLE_WOOL" ] \
        || fail "vanilla purple_wool became $got, expected $EXPECT_PURPLE_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/purple_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/purple_wool -> $got"
    [ "$got" = "chisel:llama/purple_wool" ] \
        || fail "the purple legacy style became $got, expected chisel:llama/purple_wool"

    setblock 0 100 -1 chisel:llama/purple_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/purple_wool -> $got"
    [ "$got" = "minecraft:purple_wool" ] \
        || fail "the last purple-wool style wrapped to $got, expected minecraft:purple_wool"

    setblock 0 100 -1 minecraft:pink_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:pink_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/pink_wool" ] \
        || fail "pink_wool became $got, expected chisel:legacy/pink_wool"

    echo "== phase 24: the red_wool group and family isolation =="
    # A fresh chisel, as at phase 23: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 24"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:red_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:red_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_RED_WOOL" ] \
        || fail "vanilla red_wool became $got, expected $EXPECT_RED_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/red_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/red_wool -> $got"
    [ "$got" = "chisel:llama/red_wool" ] \
        || fail "the red legacy style became $got, expected chisel:llama/red_wool"

    setblock 0 100 -1 chisel:llama/red_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/red_wool -> $got"
    [ "$got" = "minecraft:red_wool" ] \
        || fail "the last red-wool style wrapped to $got, expected minecraft:red_wool"

    setblock 0 100 -1 minecraft:purple_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:purple_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/purple_wool" ] \
        || fail "purple_wool became $got, expected chisel:legacy/purple_wool"

    echo "== phase 25: the yellow_wool group and family isolation =="
    # A fresh chisel, as at phase 24: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 25"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:yellow_wool
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:yellow_wool -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_YELLOW_WOOL" ] \
        || fail "vanilla yellow_wool became $got, expected $EXPECT_YELLOW_WOOL"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:legacy/yellow_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:legacy/yellow_wool -> $got"
    [ "$got" = "chisel:llama/yellow_wool" ] \
        || fail "the yellow legacy style became $got, expected chisel:llama/yellow_wool"

    setblock 0 100 -1 chisel:llama/yellow_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:llama/yellow_wool -> $got"
    [ "$got" = "minecraft:yellow_wool" ] \
        || fail "the last yellow-wool style wrapped to $got, expected minecraft:yellow_wool"

    setblock 0 100 -1 minecraft:red_wool
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:red_wool -> $got (the other wool family still converts)"
    [ "$got" = "chisel:legacy/red_wool" ] \
        || fail "red_wool became $got, expected chisel:legacy/red_wool"

    echo "== phase 26: the lapis_block group and family isolation =="
    # A fresh chisel, as at phase 25: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 26"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:lapis_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:lapis_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LAPIS_BLOCK" ] \
        || fail "vanilla lapis_block became $got, expected $EXPECT_LAPIS_BLOCK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:ornate/lapis_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:ornate/lapis_block -> $got"
    [ "$got" = "chisel:ornatelayer/lapis_block" ] \
        || fail "the ornate style became $got, expected chisel:ornatelayer/lapis_block"

    setblock 0 100 -1 chisel:zelda/lapis_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zelda/lapis_block -> $got"
    [ "$got" = "minecraft:lapis_block" ] \
        || fail "the last lapis style wrapped to $got, expected minecraft:lapis_block"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 27: the diamond_block group and family isolation =="
    # A fresh chisel, as at phase 26: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 27"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:diamond_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:diamond_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_DIAMOND_BLOCK" ] \
        || fail "vanilla diamond_block became $got, expected $EXPECT_DIAMOND_BLOCK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:fourornate/diamond_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:fourornate/diamond_block -> $got"
    [ "$got" = "chisel:gem/diamond_block" ] \
        || fail "the fourornate style became $got, expected chisel:gem/diamond_block"

    setblock 0 100 -1 chisel:zelda/diamond_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zelda/diamond_block -> $got"
    [ "$got" = "minecraft:diamond_block" ] \
        || fail "the last diamond style wrapped to $got, expected minecraft:diamond_block"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 28: the dirt group and family isolation =="
    # A fresh chisel, as at phase 27: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 28"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:dirt
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:dirt -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_DIRT" ] \
        || fail "vanilla dirt became $got, expected $EXPECT_DIRT"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:bricks/dirt
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:bricks/dirt -> $got"
    [ "$got" = "chisel:bricks2/dirt" ] \
        || fail "the bricks style became $got, expected chisel:bricks2/dirt"

    setblock 0 100 -1 chisel:vertical/dirt
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/dirt -> $got"
    [ "$got" = "minecraft:dirt" ] \
        || fail "the last dirt style wrapped to $got, expected minecraft:dirt"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 29: the acacia_planks group and family isolation =="
    # A fresh chisel, as at phase 28: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 29"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:acacia_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:acacia_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_ACACIA_PLANKS" ] \
        || fail "vanilla acacia_planks became $got, expected $EXPECT_ACACIA_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:crude_horizontal/acacia_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:crude_horizontal/acacia_planks -> $got"
    [ "$got" = "chisel:crude_paneling/acacia_planks" ] \
        || fail "the crude_horizontal style became $got, expected chisel:crude_paneling/acacia_planks"

    setblock 0 100 -1 chisel:vertical/acacia_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/acacia_planks -> $got"
    [ "$got" = "minecraft:acacia_planks" ] \
        || fail "the last acacia-planks style wrapped to $got, expected minecraft:acacia_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 30: the birch_planks group and family isolation =="
    # A fresh chisel, as at phase 29: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 30"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:birch_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:birch_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BIRCH_PLANKS" ] \
        || fail "vanilla birch_planks became $got, expected $EXPECT_BIRCH_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:crude_horizontal/birch_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:crude_horizontal/birch_planks -> $got"
    [ "$got" = "chisel:crude_paneling/birch_planks" ] \
        || fail "the crude_horizontal style became $got, expected chisel:crude_paneling/birch_planks"

    setblock 0 100 -1 chisel:vertical/birch_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/birch_planks -> $got"
    [ "$got" = "minecraft:birch_planks" ] \
        || fail "the last birch-planks style wrapped to $got, expected minecraft:birch_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 31: the crimson_planks group and family isolation =="
    # A fresh chisel, as at phase 30: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 31"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:crimson_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:crimson_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_CRIMSON_PLANKS" ] \
        || fail "vanilla crimson_planks became $got, expected $EXPECT_CRIMSON_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:crude_horizontal/crimson_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:crude_horizontal/crimson_planks -> $got"
    [ "$got" = "chisel:crude_paneling/crimson_planks" ] \
        || fail "the crude_horizontal style became $got, expected chisel:crude_paneling/crimson_planks"

    setblock 0 100 -1 chisel:vertical/crimson_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/crimson_planks -> $got"
    [ "$got" = "minecraft:crimson_planks" ] \
        || fail "the last crimson-planks style wrapped to $got, expected minecraft:crimson_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 32: the dark_oak_planks group and family isolation =="
    # A fresh chisel, as at phase 31: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 32"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:dark_oak_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:dark_oak_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_DARK_OAK_PLANKS" ] \
        || fail "vanilla dark_oak_planks became $got, expected $EXPECT_DARK_OAK_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:crude_horizontal/dark_oak_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:crude_horizontal/dark_oak_planks -> $got"
    [ "$got" = "chisel:crude_paneling/dark_oak_planks" ] \
        || fail "the crude_horizontal style became $got, expected chisel:crude_paneling/dark_oak_planks"

    setblock 0 100 -1 chisel:vertical/dark_oak_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/dark_oak_planks -> $got"
    [ "$got" = "minecraft:dark_oak_planks" ] \
        || fail "the last dark-oak-planks style wrapped to $got, expected minecraft:dark_oak_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 34: the gold_block group and family isolation =="
    # A fresh chisel, as at phase 33: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 34"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:gold_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:gold_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GOLD_BLOCK" ] \
        || fail "vanilla gold_block became $got, expected $EXPECT_GOLD_BLOCK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:brick/gold_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:brick/gold_block -> $got"
    [ "$got" = "chisel:cart/gold_block" ] \
        || fail "the brick style became $got, expected chisel:cart/gold_block"

    setblock 0 100 -1 chisel:star/gold_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:star/gold_block -> $got"
    [ "$got" = "minecraft:gold_block" ] \
        || fail "the last gold style wrapped to $got, expected minecraft:gold_block"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 35: the jungle_planks group and family isolation =="
    # A fresh chisel, as at phase 34: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 35"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:jungle_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:jungle_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_JUNGLE_PLANKS" ] \
        || fail "vanilla jungle_planks became $got, expected $EXPECT_JUNGLE_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:braid/jungle_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/jungle_planks -> $got"
    [ "$got" = "chisel:crude_horizontal/jungle_planks" ] \
        || fail "the braid style became $got, expected chisel:crude_horizontal/jungle_planks"

    setblock 0 100 -1 chisel:vertical/jungle_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/jungle_planks -> $got"
    [ "$got" = "minecraft:jungle_planks" ] \
        || fail "the last jungle style wrapped to $got, expected minecraft:jungle_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 36: the oak_planks group and family isolation =="
    # A fresh chisel, as at phase 35: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 36"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:oak_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:oak_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_OAK_PLANKS" ] \
        || fail "vanilla oak_planks became $got, expected $EXPECT_OAK_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:braid/oak_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/oak_planks -> $got"
    [ "$got" = "chisel:crude_horizontal/oak_planks" ] \
        || fail "the braid style became $got, expected chisel:crude_horizontal/oak_planks"

    setblock 0 100 -1 chisel:vertical/oak_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/oak_planks -> $got"
    [ "$got" = "minecraft:oak_planks" ] \
        || fail "the last oak style wrapped to $got, expected minecraft:oak_planks"

    echo "== phase 37: the spruce_planks group and family isolation =="
    # A fresh chisel, as at phase 36: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 37"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:spruce_planks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:spruce_planks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_SPRUCE_PLANKS" ] \
        || fail "vanilla spruce_planks became $got, expected $EXPECT_SPRUCE_PLANKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:braid/spruce_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/spruce_planks -> $got"
    [ "$got" = "chisel:crude_horizontal/spruce_planks" ] \
        || fail "the braid style became $got, expected chisel:crude_horizontal/spruce_planks"

    setblock 0 100 -1 chisel:vertical/spruce_planks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vertical/spruce_planks -> $got"
    [ "$got" = "minecraft:spruce_planks" ] \
        || fail "the last spruce style wrapped to $got, expected minecraft:spruce_planks"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 38: the iron_block group and family isolation =="
    # A fresh chisel, as at phase 37: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 38"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:iron_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:iron_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_IRON_BLOCK" ] \
        || fail "vanilla iron_block became $got, expected $EXPECT_IRON_BLOCK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:brick/iron_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:brick/iron_block -> $got"
    [ "$got" = "chisel:coin_heads/iron_block" ] \
        || fail "the brick style became $got, expected chisel:coin_heads/iron_block"

    setblock 0 100 -1 chisel:vents/iron_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:vents/iron_block -> $got"
    [ "$got" = "minecraft:iron_block" ] \
        || fail "the last iron style wrapped to $got, expected minecraft:iron_block"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 39: the glass group and family isolation =="
    # A fresh chisel, as at phase 38: no bundle lock may ride into the walk.
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 39"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:glass
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:glass -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GLASS" ] \
        || fail "vanilla glass became $got, expected $EXPECT_GLASS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:bubble/glass
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:bubble/glass -> $got"
    [ "$got" = "chisel:chinese/glass" ] \
        || fail "the bubble style became $got, expected chisel:chinese/glass"

    setblock 0 100 -1 chisel:thin/glass
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:thin/glass -> $got"
    [ "$got" = "minecraft:glass" ] \
        || fail "the last glass style wrapped to $got, expected minecraft:glass"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== phase 40: the glass loot table is gated on silk touch =="
    # The chisel never mines, so this leg takes a pickaxe in survival: glass without
    # silk touch drops nothing, and the style drops itself with it.
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give minecraft:stone_pickaxe 1 >/dev/null || fail "cannot give the stone pickaxe"
    ctl wait 2
    ctl select minecraft:stone_pickaxe >/dev/null || fail "cannot select the stone pickaxe"
    ctl wait 2
    setblock 2 100 -1 chisel:thin/glass
    mine 2 100 -1 20
    got=$(block_id 2 100 -1)
    dropped=$(count_item chisel:thin/glass)
    echo "  chisel:thin/glass with the stone pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the glass style to be mined"
    [ "$dropped" -eq 0 ] \
        || fail "glass without silk touch dropped $dropped of itself, expected 0 (loot table)"

    enchant_reply=$(ctl command "enchant @s minecraft:silk_touch 1")
    echo "  enchant: $enchant_reply"
    ctl wait 2
    setblock 2 100 -1 chisel:bubble/glass
    mine 2 100 -1 20
    got=$(block_id 2 100 -1)
    dropped=$(count_item chisel:bubble/glass)
    echo "  chisel:bubble/glass with the silk-touch pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the bubble style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the silk-touch pickaxe dropped $dropped of the glass style, expected 1 (loot table)"

    echo "== phase 41: the redstone_block group and family isolation =="
    # Phase 40 left the player in survival with a pickaxe: back to creative, fresh chisel.
    ctl command "gamemode creative @s" >/dev/null
    ctl command "clear @s" >/dev/null
    # Phase 40's silk-touch loot can still lie on the ground here (or be picked up in the
    # middle of the next dig), and `chisel_items` counts ground and held chisel block items:
    # in run 50462251168 that unrelated drop made this phase's "the conversion mined nothing"
    # delta read 1 -> 0. Clear the leftover item entities so the count measures this
    # conversion only.
    ctl command "kill @e[type=minecraft:item]" >/dev/null
    ctl wait 2
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 41"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 minecraft:redstone_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  minecraft:redstone_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_REDSTONE" ] \
        || fail "vanilla redstone_block became $got, expected $EXPECT_REDSTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 chisel:array/redstone_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:array/redstone_block -> $got"
    [ "$got" = "chisel:braid/redstone_block" ] \
        || fail "the array style became $got, expected chisel:braid/redstone_block"

    setblock 0 100 -1 chisel:twist/redstone_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    state=$(block_state 0 100 -1)
    echo "  chisel:twist/redstone_block -> $got $state"
    [ "$got" = "minecraft:redstone_block" ] \
        || fail "the last redstone style wrapped to $got, expected minecraft:redstone_block"

    setblock 0 100 -1 minecraft:andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:andesite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_andesite" ] \
        || fail "andesite became $got, expected minecraft:polished_andesite"

    echo "== phase 42: the black_concrete group and family isolation =="
    # Phase 41 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/black_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/black_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:black_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:black_concrete -> $got"
    [ "$got" = "chisel:array/black_concrete" ] \
        || fail "vanilla black_concrete became $got, expected chisel:array/black_concrete"

    setblock 0 100 -1 chisel:zag/black_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/black_concrete -> $got"
    [ "$got" = "minecraft:black_concrete" ] \
        || fail "the last black-concrete style wrapped to $got, expected minecraft:black_concrete"

    setblock 0 100 -1 minecraft:redstone_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:redstone_block -> $got (the other family still converts)"
    [ "$got" = "chisel:array/redstone_block" ] \
        || fail "redstone_block became $got, expected chisel:array/redstone_block"

    echo "== phase 43: the blue_concrete group and family isolation =="
    # Phase 42 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/blue_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/blue_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BLUE_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_BLUE_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:blue_concrete -> $got"
    [ "$got" = "chisel:array/blue_concrete" ] \
        || fail "vanilla blue_concrete became $got, expected chisel:array/blue_concrete"

    setblock 0 100 -1 chisel:zag/blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/blue_concrete -> $got"
    [ "$got" = "minecraft:blue_concrete" ] \
        || fail "the last blue-concrete style wrapped to $got, expected minecraft:blue_concrete"

    setblock 0 100 -1 minecraft:black_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:black_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/black_concrete" ] \
        || fail "black_concrete became $got, expected chisel:array/black_concrete"

    echo "== phase 44: the brown_concrete group and family isolation =="
    # Phase 43 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/brown_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/brown_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BROWN_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_BROWN_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:brown_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:brown_concrete -> $got"
    [ "$got" = "chisel:array/brown_concrete" ] \
        || fail "vanilla brown_concrete became $got, expected chisel:array/brown_concrete"

    setblock 0 100 -1 chisel:zag/brown_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/brown_concrete -> $got"
    [ "$got" = "minecraft:brown_concrete" ] \
        || fail "the last brown-concrete style wrapped to $got, expected minecraft:brown_concrete"

    setblock 0 100 -1 minecraft:blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:blue_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/blue_concrete" ] \
        || fail "blue_concrete became $got, expected chisel:array/blue_concrete"

    echo "== phase 45: the bricks group and family isolation =="
    # Phase 44 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/bricks
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/bricks -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_BRICKS" ] \
        || fail "the chisel left $got, expected $EXPECT_BRICKS"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:bricks -> $got"
    [ "$got" = "chisel:array/bricks" ] \
        || fail "vanilla bricks became $got, expected chisel:array/bricks"

    setblock 0 100 -1 chisel:zag/bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/bricks -> $got"
    [ "$got" = "minecraft:bricks" ] \
        || fail "the last bricks style wrapped to $got, expected minecraft:bricks"

    setblock 0 100 -1 minecraft:brown_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:brown_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/brown_concrete" ] \
        || fail "brown_concrete became $got, expected chisel:array/brown_concrete"

    echo "== phase 46: the cobblestone group and family isolation =="
    # Phase 45 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/cobblestone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/cobblestone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_COBBLESTONE" ] \
        || fail "the chisel left $got, expected $EXPECT_COBBLESTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:cobblestone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cobblestone -> $got"
    [ "$got" = "chisel:array/cobblestone" ] \
        || fail "vanilla cobblestone became $got, expected chisel:array/cobblestone"

    setblock 0 100 -1 chisel:zag/cobblestone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/cobblestone -> $got"
    [ "$got" = "minecraft:cobblestone" ] \
        || fail "the last cobblestone style wrapped to $got, expected minecraft:cobblestone"

    setblock 0 100 -1 minecraft:bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:bricks -> $got (the other family still converts)"
    [ "$got" = "chisel:array/bricks" ] \
        || fail "bricks became $got, expected chisel:array/bricks"

    echo "== phase 47: the cyan_concrete group and family isolation =="
    # Phase 46 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/cyan_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/cyan_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_CYAN_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_CYAN_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:cyan_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cyan_concrete -> $got"
    [ "$got" = "chisel:array/cyan_concrete" ] \
        || fail "vanilla cyan_concrete became $got, expected chisel:array/cyan_concrete"

    setblock 0 100 -1 chisel:zag/cyan_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/cyan_concrete -> $got"
    [ "$got" = "minecraft:cyan_concrete" ] \
        || fail "the last cyan_concrete style wrapped to $got, expected minecraft:cyan_concrete"

    setblock 0 100 -1 minecraft:cobblestone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:cobblestone -> $got (the other family still converts)"
    [ "$got" = "chisel:array/cobblestone" ] \
        || fail "cobblestone became $got, expected chisel:array/cobblestone"

    echo "== phase 48: the diorite group and family isolation =="
    # Phase 47 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/diorite
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/diorite -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_DIORITE" ] \
        || fail "the chisel left $got, expected $EXPECT_DIORITE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "vanilla diorite became $got, expected minecraft:polished_diorite"

    setblock 0 100 -1 minecraft:polished_diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:polished_diorite -> $got"
    [ "$got" = "chisel:array/diorite" ] \
        || fail "polished diorite became $got, expected chisel:array/diorite"

    setblock 0 100 -1 chisel:zag/diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/diorite -> $got"
    [ "$got" = "minecraft:diorite" ] \
        || fail "the last diorite style wrapped to $got, expected minecraft:diorite"

    setblock 0 100 -1 minecraft:bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:bricks -> $got (the other family still converts)"
    [ "$got" = "chisel:array/bricks" ] \
        || fail "bricks became $got, expected chisel:array/bricks"

    echo "== phase 49: the end_stone group and family isolation =="
    # Phase 48 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/end_stone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/end_stone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_END_STONE" ] \
        || fail "the chisel left $got, expected $EXPECT_END_STONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:end_stone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:end_stone -> $got"
    [ "$got" = "minecraft:end_stone_bricks" ] \
        || fail "vanilla end_stone became $got, expected minecraft:end_stone_bricks"

    setblock 0 100 -1 minecraft:end_stone_bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:end_stone_bricks -> $got"
    [ "$got" = "chisel:array/end_stone" ] \
        || fail "end_stone_bricks became $got, expected chisel:array/end_stone"

    setblock 0 100 -1 chisel:zag/end_stone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/end_stone -> $got"
    [ "$got" = "minecraft:end_stone" ] \
        || fail "the last end_stone style wrapped to $got, expected minecraft:end_stone"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"
else
    echo "== counterfactual: the same break with a stone pickaxe mines the block =="
    setblock 0 100 -2 chisel:array/andesite
    before=$(chisel_items)
    mine 0 100 -2 20
    after=$(chisel_items)
    got=$(block_id 0 100 -2)
    echo "  after the mining attempt: $got (chisel block items $before -> $after)"
    if [ "$EXPECT_MINE" = 1 ]; then
        [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the block to be mined"
        [ $((after - before)) -eq 1 ] \
            || fail "the mined block left $((after - before)) items, expected 1"
        ctl entities 8 minecraft:item | jq -c '{items: [.entities[] | .item]}'
        ctl inventory | jq -c '.counts'
    fi

    echo "== counterfactual: the blackstone pillar's loot table drops itself =="
    setblock 1 100 -2 chisel:pillar/blackstone
    mine 1 100 -2 20
    got=$(block_id 1 100 -2)
    dropped=$(count_item chisel:pillar/blackstone)
    echo "  chisel:pillar/blackstone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the pillar to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined pillar dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the nether-brick mosaic's loot table drops itself =="
    setblock 2 100 -2 chisel:mosaic/nether_brick
    mine 2 100 -2 20
    got=$(block_id 2 100 -2)
    dropped=$(count_item chisel:mosaic/nether_brick)
    echo "  chisel:mosaic/nether_brick with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the block to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined mosaic dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the white-wool legacy style's loot table drops itself =="
    setblock 3 100 -2 chisel:legacy/white_wool
    mine 3 100 -2 20
    got=$(block_id 3 100 -2)
    dropped=$(count_item chisel:legacy/white_wool)
    echo "  chisel:legacy/white_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the black-wool legacy style's loot table drops itself =="
    setblock 4 100 -2 chisel:legacy/black_wool
    mine 4 100 -2 20
    got=$(block_id 4 100 -2)
    dropped=$(count_item chisel:legacy/black_wool)
    echo "  chisel:legacy/black_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the black legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined black legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the blue-wool legacy style's loot table drops itself =="
    setblock 5 100 -2 chisel:legacy/blue_wool
    mine 5 100 -2 20
    got=$(block_id 5 100 -2)
    dropped=$(count_item chisel:legacy/blue_wool)
    echo "  chisel:legacy/blue_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the blue legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined blue legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the brown-wool legacy style's loot table drops itself =="
    setblock 6 100 -2 chisel:legacy/brown_wool
    mine 6 100 -2 20
    got=$(block_id 6 100 -2)
    dropped=$(count_item chisel:legacy/brown_wool)
    echo "  chisel:legacy/brown_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the brown legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined brown legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the cyan-wool legacy style's loot table drops itself =="
    setblock 7 100 -2 chisel:legacy/cyan_wool
    mine 7 100 -2 20
    got=$(block_id 7 100 -2)
    dropped=$(count_item chisel:legacy/cyan_wool)
    echo "  chisel:legacy/cyan_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the cyan legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined cyan legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the green-wool legacy style's loot table drops itself =="
    setblock 8 100 -2 chisel:legacy/green_wool
    mine 8 100 -2 20
    got=$(block_id 8 100 -2)
    dropped=$(count_item chisel:legacy/green_wool)
    echo "  chisel:legacy/green_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the green legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined green legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the gray-wool legacy style's loot table drops itself =="
    setblock -1 100 -2 chisel:legacy/gray_wool
    mine -1 100 -2 20
    got=$(block_id -1 100 -2)
    dropped=$(count_item chisel:legacy/gray_wool)
    echo "  chisel:legacy/gray_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the gray legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined gray legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the light-blue-wool legacy style's loot table drops itself =="
    setblock 0 100 -2 chisel:legacy/light_blue_wool
    mine 0 100 -2 20
    got=$(block_id 0 100 -2)
    dropped=$(count_item chisel:legacy/light_blue_wool)
    echo "  chisel:legacy/light_blue_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the light-blue legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined light-blue legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the light-gray-wool legacy style's loot table drops itself =="
    setblock 1 100 -2 chisel:legacy/light_gray_wool
    mine 1 100 -2 20
    got=$(block_id 1 100 -2)
    dropped=$(count_item chisel:legacy/light_gray_wool)
    echo "  chisel:legacy/light_gray_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the light-gray legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined light-gray legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the lime-wool legacy style's loot table drops itself =="
    setblock 2 100 -2 chisel:legacy/lime_wool
    mine 2 100 -2 20
    got=$(block_id 2 100 -2)
    dropped=$(count_item chisel:legacy/lime_wool)
    echo "  chisel:legacy/lime_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the lime legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined lime legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the magenta-wool legacy style's loot table drops itself =="
    setblock -1 100 -2 chisel:legacy/magenta_wool
    mine -1 100 -2 20
    got=$(block_id -1 100 -2)
    dropped=$(count_item chisel:legacy/magenta_wool)
    echo "  chisel:legacy/magenta_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the magenta legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined magenta legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the orange-wool legacy style's loot table drops itself =="
    setblock 9 100 -2 chisel:legacy/orange_wool
    mine 9 100 -2 20
    got=$(block_id 9 100 -2)
    dropped=$(count_item chisel:legacy/orange_wool)
    echo "  chisel:legacy/orange_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the orange legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined orange legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the pink-wool legacy style's loot table drops itself =="
    setblock 10 100 -2 chisel:legacy/pink_wool
    mine 10 100 -2 20
    got=$(block_id 10 100 -2)
    dropped=$(count_item chisel:legacy/pink_wool)
    echo "  chisel:legacy/pink_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the pink legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined pink legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the purple-wool legacy style's loot table drops itself =="
    setblock 11 100 -2 chisel:legacy/purple_wool
    mine 11 100 -2 20
    got=$(block_id 11 100 -2)
    dropped=$(count_item chisel:legacy/purple_wool)
    echo "  chisel:legacy/purple_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the purple legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined purple legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the red-wool legacy style's loot table drops itself =="
    setblock 12 100 -2 chisel:legacy/red_wool
    mine 12 100 -2 20
    got=$(block_id 12 100 -2)
    dropped=$(count_item chisel:legacy/red_wool)
    echo "  chisel:legacy/red_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the red legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined red legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the yellow-wool legacy style's loot table drops itself =="
    setblock 13 100 -2 chisel:legacy/yellow_wool
    mine 13 100 -2 20
    got=$(block_id 13 100 -2)
    dropped=$(count_item chisel:legacy/yellow_wool)
    echo "  chisel:legacy/yellow_wool with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the yellow legacy style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined yellow legacy style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the lapis style's loot table drops itself =="
    setblock 14 100 -2 chisel:chunky/lapis_block
    mine 14 100 -2 20
    got=$(block_id 14 100 -2)
    dropped=$(count_item chisel:chunky/lapis_block)
    echo "  chisel:chunky/lapis_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the lapis style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined lapis style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the diamond style's loot table drops itself =="
    setblock 15 100 -2 chisel:bismuth/diamond_block
    mine 15 100 -2 40
    got=$(block_id 15 100 -2)
    dropped=$(count_item chisel:bismuth/diamond_block)
    echo "  chisel:bismuth/diamond_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the diamond style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined diamond style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the dirt bricks style's loot table drops itself =="
    setblock 16 100 -2 chisel:bricks/dirt
    mine 16 100 -2 20
    got=$(block_id 16 100 -2)
    dropped=$(count_item chisel:bricks/dirt)
    echo "  chisel:bricks/dirt with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the dirt style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined dirt style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the acacia-planks braid style's loot table drops itself =="
    setblock 17 100 -2 chisel:braid/acacia_planks
    mine 17 100 -2 40
    got=$(block_id 17 100 -2)
    dropped=$(count_item chisel:braid/acacia_planks)
    echo "  chisel:braid/acacia_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the acacia style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined acacia style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the birch-planks braid style's loot table drops itself =="
    setblock 18 100 -2 chisel:braid/birch_planks
    mine 18 100 -2 20
    got=$(block_id 18 100 -2)
    dropped=$(count_item chisel:braid/birch_planks)
    echo "  chisel:braid/birch_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the birch style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined birch style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the crimson-planks braid style's loot table drops itself =="
    setblock 19 100 -2 chisel:braid/crimson_planks
    mine 19 100 -2 20
    got=$(block_id 19 100 -2)
    dropped=$(count_item chisel:braid/crimson_planks)
    echo "  chisel:braid/crimson_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the crimson style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined crimson style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the dark-oak-planks braid style's loot table drops itself =="
    setblock 20 100 -2 chisel:braid/dark_oak_planks
    mine 20 100 -2 20
    got=$(block_id 20 100 -2)
    dropped=$(count_item chisel:braid/dark_oak_planks)
    echo "  chisel:braid/dark_oak_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the dark-oak style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined dark-oak style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the emerald-block bismuth style's loot table drops itself =="
    setblock 21 100 -2 chisel:bismuth/emerald_block
    mine 21 100 -2 40
    got=$(block_id 21 100 -2)
    dropped=$(count_item chisel:bismuth/emerald_block)
    echo "  chisel:bismuth/emerald_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the emerald style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined emerald style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the gold-block brick style's loot table drops itself =="
    setblock 22 100 -2 chisel:brick/gold_block
    mine 22 100 -2 40
    got=$(block_id 22 100 -2)
    dropped=$(count_item chisel:brick/gold_block)
    echo "  chisel:brick/gold_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the gold style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined gold style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the jungle-planks braid style's loot table drops itself =="
    setblock 23 100 -2 chisel:braid/jungle_planks
    mine 23 100 -2 20
    got=$(block_id 23 100 -2)
    dropped=$(count_item chisel:braid/jungle_planks)
    echo "  chisel:braid/jungle_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the jungle style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined jungle style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the oak-planks braid style's loot table drops itself =="
    setblock 24 100 -2 chisel:braid/oak_planks
    mine 24 100 -2 20
    got=$(block_id 24 100 -2)
    dropped=$(count_item chisel:braid/oak_planks)
    echo "  chisel:braid/oak_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the oak style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined oak style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the spruce-planks braid style's loot table drops itself =="
    setblock 25 100 -2 chisel:braid/spruce_planks
    mine 25 100 -2 20
    got=$(block_id 25 100 -2)
    dropped=$(count_item chisel:braid/spruce_planks)
    echo "  chisel:braid/spruce_planks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the spruce style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined spruce style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the iron-block brick style's loot table drops itself =="
    setblock 26 100 -2 chisel:brick/iron_block
    mine 26 100 -2 20
    got=$(block_id 26 100 -2)
    dropped=$(count_item chisel:brick/iron_block)
    echo "  chisel:brick/iron_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the iron style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined iron style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the redstone-block tiles_medium style's loot table drops itself =="
    setblock 27 100 -2 chisel:tiles_medium/redstone_block
    mine 27 100 -2 40
    got=$(block_id 27 100 -2)
    dropped=$(count_item chisel:tiles_medium/redstone_block)
    echo "  chisel:tiles_medium/redstone_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the redstone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined redstone style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the black-concrete array style's loot table drops itself =="
    setblock 28 100 -2 chisel:array/black_concrete
    mine 28 100 -2 20
    got=$(block_id 28 100 -2)
    dropped=$(count_item chisel:array/black_concrete)
    echo "  chisel:array/black_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the black-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined black-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the blue-concrete array style's loot table drops itself =="
    setblock 29 100 -2 chisel:array/blue_concrete
    mine 29 100 -2 20
    got=$(block_id 29 100 -2)
    dropped=$(count_item chisel:array/blue_concrete)
    echo "  chisel:array/blue_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the blue-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined blue-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the brown-concrete array style's loot table drops itself =="
    setblock 30 100 -2 chisel:array/brown_concrete
    mine 30 100 -2 20
    got=$(block_id 30 100 -2)
    dropped=$(count_item chisel:array/brown_concrete)
    echo "  chisel:array/brown_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the brown-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined brown-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the bricks array style's loot table drops itself =="
    setblock 31 100 -2 chisel:array/bricks
    mine 31 100 -2 20
    got=$(block_id 31 100 -2)
    dropped=$(count_item chisel:array/bricks)
    echo "  chisel:array/bricks with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the bricks style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined bricks style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the cobblestone array style's loot table drops itself =="
    setblock 32 100 -2 chisel:array/cobblestone
    mine 32 100 -2 20
    got=$(block_id 32 100 -2)
    dropped=$(count_item chisel:array/cobblestone)
    echo "  chisel:array/cobblestone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the cobblestone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined cobblestone style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the cyan-concrete array style's loot table drops itself =="
    setblock 33 100 -2 chisel:array/cyan_concrete
    mine 33 100 -2 20
    got=$(block_id 33 100 -2)
    dropped=$(count_item chisel:array/cyan_concrete)
    echo "  chisel:array/cyan_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the cyan-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined cyan-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the diorite array style's loot table drops itself =="
    setblock 34 100 -2 chisel:array/diorite
    mine 34 100 -2 20
    got=$(block_id 34 100 -2)
    dropped=$(count_item chisel:array/diorite)
    echo "  chisel:array/diorite with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the diorite style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined diorite style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the end_stone array style's loot table drops itself =="
    setblock 35 100 -2 chisel:array/end_stone
    mine 35 100 -2 20
    got=$(block_id 35 100 -2)
    dropped=$(count_item chisel:array/end_stone)
    echo "  chisel:array/end_stone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the end_stone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined end_stone style dropped $dropped of itself, expected 1 (loot table)"
fi

ctl quit >/dev/null 2>&1 || true
trap - EXIT
sleep 1
rm -rf "$SCRATCH" || true
if [ "$COUNTERFACTUAL" = 1 ]; then
    echo "PASS: (counterfactual, stone pickaxe) the block was mined and dropped one of itself, and the blackstone pillar, the nether-brick mosaic, the white-wool legacy style, the black-wool legacy style, the blue-wool legacy style, the brown-wool legacy style, the cyan-wool legacy style, the green-wool legacy style, the gray-wool legacy style, the light-blue-wool legacy style, the light-gray-wool legacy style, the lime-wool legacy style, the magenta-wool legacy style, the orange-wool legacy style, the pink-wool legacy style, the purple-wool legacy style, the red-wool legacy style, the yellow-wool legacy style, the lapis style, the diamond style and the dirt style, the acacia-planks style, the birch-planks style, the crimson-planks style and the dark-oak-planks style and the emerald-block style and the gold-block style and the jungle-planks style and the oak-planks style and the spruce-planks style and the iron-block style and the redstone style and the black-concrete style and the blue-concrete style and the brown-concrete style and the bricks style and the cobblestone style and the cyan-concrete style and the diorite style and the end_stone style dropped their own loot table entries"
else
    echo "PASS: 32 andesite variants, the blackstone pillar, the three nether-brick variants, the two white-wool variants, the two black-wool variants, the two blue-wool variants, the two brown-wool variants, the two cyan-wool variants, the two green-wool variants, the two gray-wool variants, the two light-blue-wool variants, the two light-gray-wool variants, the two lime-wool variants, the two magenta-wool variants, the two orange-wool variants and the two pink-wool variants and the two purple-wool variants and the two red-wool variants and the two yellow-wool variants and the nine lapis-block styles and the twelve dirt styles, the fourteen acacia-planks styles, the fourteen birch-planks styles, the fourteen crimson-planks styles, the fourteen dark-oak-planks styles and the fourteen emerald-block styles and the fourteen gold-block styles and the fourteen jungle-planks styles and the fourteen oak-planks styles and the fourteen spruce-planks styles and the fifteen iron-block styles and the twenty-seven redstone-block styles and the thirty-two black-concrete styles and the thirty-two blue-concrete styles and the thirty-two brown-concrete styles and the thirty-two bricks styles and the thirty-two cobblestone styles and the thirty-two cyan-concrete styles and the thirty-two diorite styles and the thirty-two end_stone styles placed and read back; the chisel converted array->braid, refused a restricted (adventure) player, wrapped zag->andesite, walked the vanilla pair, refused gravel, wrote axis=y, walked the blackstone group (blackstone->polished_blackstone->...->pillar->blackstone) without leaving its family, crafted the chisel from an iron ingot and a stick (both consumed), refused chisel:zag/blackstone, and a block put into the chisel locked the conversion to that block (andesite->panel, blackstone left alone, the lock persisted, a later block took it over), walked the nether_brick group (nether_bricks->chiseled_nether_bricks->...->mosaic->pillar->slant->nether_bricks) without leaving its family, walked the white_wool group (white_wool->legacy->llama->white_wool) leaving gravel alone, walked the black_wool group (black_wool->legacy->llama->black_wool) with white_wool still converting in its own family, walked the blue_wool group (blue_wool->legacy->llama->blue_wool) with black_wool still converting in its own family, walked the brown_wool group (brown_wool->legacy->llama->brown_wool) with blue_wool still converting in its own family, walked the cyan_wool group (cyan_wool->legacy->llama->cyan_wool) with brown_wool still converting in its own family, walked the green_wool group (green_wool->legacy->llama->green_wool) with cyan_wool still converting in its own family, walked the gray_wool group (gray_wool->legacy->llama->gray_wool) with green_wool still converting in its own family, walked the light_blue_wool group (light_blue_wool->legacy->llama->light_blue_wool) with gray_wool still converting in its own family, and walked the light_gray_wool group (light_gray_wool->legacy->llama->light_gray_wool) with light_blue_wool still converting in its own family, and walked the lime_wool group (lime_wool->legacy->llama->lime_wool) with light_gray_wool still converting in its own family, and walked the magenta_wool group (magenta_wool->legacy->llama->magenta_wool) with lime_wool still converting in its own family, and walked the orange_wool group (orange_wool->legacy->llama->orange_wool) with magenta_wool still converting in its own family, and walked the pink_wool group (pink_wool->legacy->llama->pink_wool) with orange_wool still converting in its own family, and walked the purple_wool group (purple_wool->legacy->llama->purple_wool) with pink_wool still converting in its own family, and walked the red_wool group (red_wool->legacy->llama->red_wool) with purple_wool still converting in its own family, and walked the yellow_wool group (yellow_wool->legacy->llama->yellow_wool) with red_wool still converting in its own family, and walked the lapis_block group (lapis_block->chunky->...->zelda->lapis_block) with andesite still converting in its own family, and walked the diamond_block group (diamond_block->bismuth->...->zelda->diamond_block) with andesite still converting in its own family, and walked the dirt group (dirt->bricks->...->vertical->dirt) with andesite still converting in its own family, and walked the acacia_planks group (acacia_planks->braid->...->vertical->acacia_planks) with andesite still converting in its own family, walked the birch_planks group (birch_planks->braid->...->vertical->birch_planks) with andesite still converting in its own family, walked the crimson_planks group (crimson_planks->braid->...->vertical->crimson_planks) with andesite still converting in its own family, walked the dark_oak_planks group (dark_oak_planks->braid->...->vertical->dark_oak_planks) with andesite still converting in its own family, walked the emerald_block group (emerald_block->bismuth->...->zelda->emerald_block) with andesite still converting in its own family, walked the gold_block group (gold_block->brick->...->star->gold_block) with andesite still converting in its own family, walked the jungle_planks group (jungle_planks->braid->...->vertical->jungle_planks) with andesite still converting in its own family, walked the oak_planks group (oak_planks->braid->...->vertical->oak_planks) with andesite still converting in its own family, walked the spruce_planks group (spruce_planks->braid->...->vertical->spruce_planks) with andesite still converting in its own family, walked the iron_block group (iron_block->brick->...->vents->iron_block) with andesite still converting in its own family, walked the glass group (glass->bubble->...->thin->glass) with andesite still converting in its own family, walked the redstone_block group (redstone_block->array->...->twist->redstone_block) with andesite still converting in its own family, walked the black_concrete group (black_concrete->array->...->zag->black_concrete) with redstone_block still converting in its own family, walked the blue_concrete group (blue_concrete->array->...->zag->blue_concrete) with black_concrete still converting in its own family, walked the brown_concrete group (brown_concrete->array->...->zag->brown_concrete) with blue_concrete still converting in its own family, walked the bricks group (bricks->array->...->zag->bricks) with brown_concrete still converting in its own family, walked the cobblestone group (cobblestone->array->...->zag->cobblestone) with bricks still converting in its own family, walked the cyan_concrete group (cyan_concrete->array->...->zag->cyan_concrete) with cobblestone still converting in its own family, walked the diorite group (diorite->polished_diorite->array->...->zag->diorite) with bricks still converting in its own family, walked the end_stone group (end_stone->end_stone_bricks->array->...->zag->end_stone) with bricks still converting in its own family; the chisel phases mined and dropped nothing; the glass loot table dropped nothing from a plain pickaxe and the style from a silk-touch one"
fi
echo "EXIT:0"
