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
#   0z20. the gray_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:gray_concrete`).
#   0z21. the green_concrete family's thirty-two styles: the same round trip, plus the
#      pillar's and twist's axis bindings and default (the template is
#      `minecraft:green_concrete`).
#   0z22. the ice family's thirty-two styles: the same round trip, plus the pillar's and
#      twist's axis bindings and default (the template is `minecraft:ice`, a translucent
#      block: the mesher reads its IceBlock class for the ice render path, which is
#      upstream's `Chisel.translucentBlocks` client render layer at this pin).
#   0z23. the light_blue_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:light_blue_concrete`).
#   0z24. the light_gray_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:light_gray_concrete`).
#   0z25. the lime_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:lime_concrete`).
#   0z26. the magenta_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:magenta_concrete`).
#   0z27. the orange_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:orange_concrete`).
#   0z28. the pink_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:pink_concrete`).
#   0z29. the prismarine family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:prismarine`).
#   0z30. the purple_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:purple_concrete`).
#   0z31. the purpur family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:purpur_block`, `EzReg`'s special case).
#   0z32. the quartz family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:quartz_block`, `EzReg`'s special case, with the five vanilla
#      quartz forms in its group).
#   0z33. the red_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:red_concrete`).
#   0z34. the white_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:white_concrete`).
#   0z35. the yellow_concrete family's thirty-two styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:yellow_concrete`).
#   0z36. the coal_block family's thirty-three styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:coal_block`).
#   0z37. the stone family's thirty-five styles: the same round trip, plus
#      the pillar's and twist's axis bindings and default (the template is
#      `minecraft:stone`).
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
#   50. the ice group: the array style converts to braid, vanilla ice walks into array, the
#      last style (zag) wraps back to vanilla ice, with another family still converting
#      inside its own family.
#   51. the ice loot table: in survival with a plain pickaxe an ice style melts into
#      water and drops nothing; with silk touch it drops itself.
#   52. the light_blue_concrete group: the array style converts to braid, vanilla
#      light_blue_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   53. the light_gray_concrete group: the array style converts to braid, vanilla
#      light_gray_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   54. the lime_concrete group: the array style converts to braid, vanilla
#      lime_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   55. the magenta_concrete group: the array style converts to braid, vanilla
#      magenta_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   56. the orange_concrete group: the array style converts to braid, vanilla
#      orange_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   57. the pink_concrete group: the array style converts to braid, vanilla
#      pink_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   58. the prismarine group: the array style converts to braid, vanilla
#      prismarine walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   59. the purple_concrete group: the array style converts to braid, vanilla
#      purple_concrete walks into array, the last style (zag) wraps back to vanilla,
#      with another family still converting inside its own family.
#   60. the purpur group: the array style converts to braid, vanilla purpur walks
#      purpur_block -> purpur_pillar -> array, the last style (zag) wraps back to
#      purpur_block, with another family still converting inside its own family.
#   61. the quartz group: the array style converts to braid, vanilla quartz walks
#      quartz_block -> chiseled_quartz_block -> quartz_bricks -> quartz_pillar ->
#      smooth_quartz -> array, the last style (zag) wraps back to quartz_block,
#      with another family still converting inside its own family.
#   62. the red_concrete group: the array style converts to braid, vanilla
#      red_concrete walks into array, the last style (zag) wraps back to
#      red_concrete, with another family still converting inside its own family.
#   63. the white_concrete group: the array style converts to braid, vanilla
#      white_concrete walks into array, the last style (zag) wraps back to
#      white_concrete, with another family still converting inside its own family.
#   69. the yellow_concrete group: the array style converts to braid, vanilla
#      yellow_concrete walks into array, the last style (zag) wraps back to
#      yellow_concrete, with another family still converting inside its own family.
#   70. the coal_block group: the array style converts to braid, vanilla
#      coal_block walks into array, the last style (zag) wraps back to
#      coal_block, with another family still converting inside its own family.
#   71. the stone group: the array style converts to braid, the six vanilla
#      stone forms walk in order into array, the last style (zag) wraps back to
#      stone, with another family still converting inside its own family.
#   75. the jar's tool tags: a dirt style answers `mineable/shovel` (and not `pickaxe`)
#      and is mined by a wooden shovel; an iron-block style answers `needs_stone_tool`
#      (not `needs_iron_tool`), stays unbroken and drops nothing from a wooden pickaxe and
#      drops itself from a stone pickaxe; a diamond-block style answers `needs_iron_tool`
#      (not `needs_stone_tool`), stays from a stone pickaxe and drops from an iron one; a
#      glass style answers `c:glass_blocks` and the one style the jar omits does not.
#   76. the jar's one remaining translation (`es_mx`; the jar ships no `ru_ru`/`zh_cn`):
#      the give feedback names `chisel:array/andesite` "Array Andesite" in en_us, then the
#      language is switched to es_mx through the game's own option path and the same give
#      reply names it "Formación Andesita"; the language is switched back.
#   77. the creative tab: the game's merged creative inventory lists the chisel tab with
#      every carried item, and in game the tab (paged after vanilla's) is opened and its
#      first grid slots read back as the chisel and the andesite array.
#   78. the mod sound: a conversion plays the jar's own `chisel:chisel_sound` event (the
#      count in `ctl status`'s `heard` map goes up by one) and a refused dig plays nothing;
#      the package declares the event in its `assets/chisel/sounds.json` and ships the
#      `.ogg` it names.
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
# SELFTEST=glowstone flips only the glowstone one (phase 50).
# SELFTEST=granite flips only the granite one (phase 52).
# SELFTEST=grayconcrete flips only the gray-concrete one (phase 53).
# SELFTEST=greenconcrete flips only the green-concrete one (phase 54).
# SELFTEST=ice flips only the ice one (phase 55).
# SELFTEST=lightblueconcrete flips only the light-blue-concrete one (phase 57).
# SELFTEST=lightgrayconcrete flips only the light-gray-concrete one (phase 58).
# SELFTEST=limeconcrete flips only the lime-concrete one (phase 59).
# SELFTEST=magentaconcrete flips only the magenta-concrete one (phase 60).
# SELFTEST=orangeconcrete flips only the orange-concrete one (phase 61).
# SELFTEST=pinkconcrete flips only the pink-concrete one (phase 62).
# SELFTEST=prismarine flips only the prismarine one (phase 63).
# SELFTEST=purpleconcrete flips only the purple-concrete one (phase 64).
# SELFTEST=purpur flips only the purpur one (phase 65).
# SELFTEST=quartz flips only the quartz one (phase 66).
# SELFTEST=redconcrete flips only the red-concrete one (phase 67).
# SELFTEST=whiteconcrete flips only the white-concrete one (phase 68).
# SELFTEST=yellowconcrete flips only the yellow-concrete one (phase 69).
# SELFTEST=coalblock flips only the coal-block one (phase 70).
# SELFTEST=stone flips only the stone one (phase 71).
# SELFTEST=sandstone flips only the sandstone one (phase 72).
# SELFTEST=redsandstone flips only the red-sandstone one (phase 73).
# SELFTEST=deepslate flips only the deepslate one (phase 74).
# SELFTEST=tooltags flips only the shovel-tag membership (phase 75).
# SELFTEST=translations flips only the es_mx name expectation (phase 76).
# SELFTEST=creativetabgrid flips only the creative tab's first two grid slots (phase 77).
# SELFTEST=sound flips only the conversion's heard delta (phase 78).
# SELFTEST=creativetab flips only the catalog readback's first tab item (phase 79).
# SELFTEST=creativetabedit flips only the edit lane's inserted-tab count (phase 79b).
# SELFTEST=creativetabsearchedit flips only the Search edit lane's item count (phase 79c).
# SELFTEST=creativetabappend flips only the Append edit lane's item count (phase 79d).
# SELFTEST=creativetabsearchappend flips only the standalone Search Append lane's item count (phase 79e).
# Any of them must FAIL: the proof the scenario can fail.

set -euo pipefail

CLONE=/home/adlf/Desktop/all_the_mods_10_rust_rewrite
PORT=$CLONE/ports/chisel
# A launcher-built game carries the mod; `horizon-ctl` must come from the same build (the
# shared binary is published per pin, and none exists at 0b14f8a yet). The port's own fast
# build is the default because `tools/horizon.py` is retired: nothing here builds a game.
CTL=${CTL:-$PORT/target/horizon-cargo/fast/horizon-ctl}
GAME=${GAME:-$PORT/target/horizon-cargo/fast/horizon-client}
# An optional game built WITHOUT this package: the differential leg below proves the ids
# come from the package rather than from the engine.
CONTROL_GAME=${CONTROL_GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1}}
SOCK=${SOCK:-/tmp/opencode/chisel-e2e-run.sock}
COUNTERFACTUAL=${COUNTERFACTUAL:-0}
SELFTEST=${SELFTEST:-0}
# Where `ctl screenshot` writes its frames (the hosted workflow exports e2e-shots/, uploaded
# as the e2e-shots-<runid> artifact); unset means no frame is taken.
SHOT_DIR=${SHOT_DIR:-}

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
# Phase 50's expected result, flipped by the glowstone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (bismuth).
EXPECT_GLOWSTONE=chisel:bismuth/glowstone
if [ "$SELFTEST" = glowstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/glowstone in place)"
    EXPECT_GLOWSTONE=chisel:array/glowstone
fi
# Phase 52's expected result, flipped by the granite selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_GRANITE=chisel:braid/granite
if [ "$SELFTEST" = granite ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/granite in place)"
    EXPECT_GRANITE=chisel:array/granite
fi
# Phase 53's expected result, flipped by the gray_concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_GRAY_CONCRETE=chisel:braid/gray_concrete
if [ "$SELFTEST" = grayconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/gray_concrete in place)"
    EXPECT_GRAY_CONCRETE=chisel:array/gray_concrete
fi
# Phase 54's expected result, flipped by the green_concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_GREEN_CONCRETE=chisel:braid/green_concrete
if [ "$SELFTEST" = greenconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/green_concrete in place)"
    EXPECT_GREEN_CONCRETE=chisel:array/green_concrete
fi
# Phase 55's expected result, flipped by the ice selftest only: the array style is placed and
# dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_ICE=chisel:braid/ice
if [ "$SELFTEST" = ice ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/ice in place)"
    EXPECT_ICE=chisel:array/ice
fi
# Phase 57's expected result, flipped by the light_blue_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_LIGHT_BLUE_CONCRETE=chisel:braid/light_blue_concrete
if [ "$SELFTEST" = lightblueconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/light_blue_concrete in place)"
    EXPECT_LIGHT_BLUE_CONCRETE=chisel:array/light_blue_concrete
fi
# Phase 58's expected result, flipped by the light_gray_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_LIGHT_GRAY_CONCRETE=chisel:braid/light_gray_concrete
if [ "$SELFTEST" = lightgrayconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/light_gray_concrete in place)"
    EXPECT_LIGHT_GRAY_CONCRETE=chisel:array/light_gray_concrete
fi
# Phase 59's expected result, flipped by the lime_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_LIME_CONCRETE=chisel:braid/lime_concrete
if [ "$SELFTEST" = limeconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/lime_concrete in place)"
    EXPECT_LIME_CONCRETE=chisel:array/lime_concrete
fi
# Phase 60's expected result, flipped by the magenta_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_MAGENTA_CONCRETE=chisel:braid/magenta_concrete
if [ "$SELFTEST" = magentaconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/magenta_concrete in place)"
    EXPECT_MAGENTA_CONCRETE=chisel:array/magenta_concrete
fi
# Phase 61's expected result, flipped by the orange_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_ORANGE_CONCRETE=chisel:braid/orange_concrete
if [ "$SELFTEST" = orangeconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/orange_concrete in place)"
    EXPECT_ORANGE_CONCRETE=chisel:array/orange_concrete
fi
# Phase 62's expected result, flipped by the pink_concrete selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_PINK_CONCRETE=chisel:braid/pink_concrete
if [ "$SELFTEST" = pinkconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/pink_concrete in place)"
    EXPECT_PINK_CONCRETE=chisel:array/pink_concrete
fi
# Phase 63's expected result, flipped by the prismarine selftest only: the array
# style is placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_PRISMARINE=chisel:braid/prismarine
if [ "$SELFTEST" = prismarine ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/prismarine in place)"
    EXPECT_PRISMARINE=chisel:array/prismarine
fi
EXPECT_PURPLE_CONCRETE=chisel:braid/purple_concrete
if [ "$SELFTEST" = purpleconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/purple_concrete in place)"
    EXPECT_PURPLE_CONCRETE=chisel:array/purple_concrete
fi
# Phase 65's expected result, flipped by the purpur selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_PURPUR=chisel:braid/purpur
if [ "$SELFTEST" = purpur ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/purpur in place)"
    EXPECT_PURPUR=chisel:array/purpur
fi
# Phase 66's expected result, flipped by the quartz selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_QUARTZ=chisel:braid/quartz
if [ "$SELFTEST" = quartz ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/quartz in place)"
    EXPECT_QUARTZ=chisel:array/quartz
fi
# Phase 67's expected result, flipped by the red-concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_RED_CONCRETE=chisel:braid/red_concrete
if [ "$SELFTEST" = redconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/red_concrete in place)"
    EXPECT_RED_CONCRETE=chisel:array/red_concrete
fi
# Phase 68's expected result, flipped by the white-concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_WHITE_CONCRETE=chisel:braid/white_concrete
if [ "$SELFTEST" = whiteconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/white_concrete in place)"
    EXPECT_WHITE_CONCRETE=chisel:array/white_concrete
fi
# Phase 69's expected result, flipped by the yellow-concrete selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_YELLOW_CONCRETE=chisel:braid/yellow_concrete
if [ "$SELFTEST" = yellowconcrete ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/yellow_concrete in place)"
    EXPECT_YELLOW_CONCRETE=chisel:array/yellow_concrete
fi
# Phase 70's expected result, flipped by the coal-block selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_COAL_BLOCK=chisel:braid/coal_block
if [ "$SELFTEST" = coalblock ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/coal_block in place)"
    EXPECT_COAL_BLOCK=chisel:array/coal_block
fi
# Phase 71's expected result, flipped by the stone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_STONE=chisel:braid/stone
if [ "$SELFTEST" = stone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/stone in place)"
    EXPECT_STONE=chisel:array/stone
fi
# Phase 72's expected result, flipped by the sandstone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (bevel_creeper).
EXPECT_SANDSTONE=chisel:bevel_creeper/sandstone
if [ "$SELFTEST" = sandstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/sandstone in place)"
    EXPECT_SANDSTONE=chisel:array/sandstone
fi
# Phase 73's expected result, flipped by the red-sandstone selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (bevel_skeleton).
EXPECT_RED_SANDSTONE=chisel:bevel_skeleton/red_sandstone
if [ "$SELFTEST" = redsandstone ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/red_sandstone in place)"
    EXPECT_RED_SANDSTONE=chisel:array/red_sandstone
fi
# Phase 74's expected result, flipped by the deepslate selftest only: the array style is
# placed and dug, and an unlocked chisel turns it into the next member (braid).
EXPECT_DEEPSLATE=chisel:braid/deepslate
if [ "$SELFTEST" = deepslate ]; then
    echo "(selftest: must fail) asserting the chisel leaves chisel:array/deepslate in place)"
    EXPECT_DEEPSLATE=chisel:array/deepslate
fi
# Phase 75's expected tag membership, flipped by the tooltags selftest only: a dirt style is
# in `mineable/shovel`, so the selftest asserts the opposite and phase 75 fails there.
EXPECT_SHOVEL_TAG=1
if [ "$SELFTEST" = tooltags ]; then
    echo "(selftest: must fail) asserting a dirt style is not in mineable/shovel)"
    EXPECT_SHOVEL_TAG=0
fi
# Phase 76's expected es_mx name, flipped by the translations selftest only: the carried
# file translates the name, so the selftest asserts the English one and phase 76 fails there.
EXPECT_ES_NAME="Formación Andesita"
if [ "$SELFTEST" = translations ]; then
    echo "(selftest: must fail) asserting the es_mx give reply names the block in English)"
    EXPECT_ES_NAME="Array Andesite"
fi
# Phase 77's expected grid heads, flipped by the creativetabgrid selftest only: the chisel
# tab lists the chisel first, then the andesite array, so the selftest asserts the reverse.
EXPECT_TAB_FIRST=chisel:chisel
EXPECT_TAB_SECOND=chisel:array/andesite
if [ "$SELFTEST" = creativetabgrid ]; then
    echo "(selftest: must fail) asserting the chisel tab's first slots are the andesite array, then the chisel)"
    EXPECT_TAB_FIRST=chisel:array/andesite
    EXPECT_TAB_SECOND=chisel:chisel
fi
# Phase 79's expected first catalog item, flipped by the creativetab selftest only: the
# carried tab lists the chisel first, so the selftest asserts the andesite array.
EXPECT_CATALOG_FIRST=chisel:chisel
if [ "$SELFTEST" = creativetab ]; then
    echo "(selftest: must fail) asserting the chisel tab's first catalog item is the andesite array)"
    EXPECT_CATALOG_FIRST=chisel:array/andesite
fi
# Phase 79b's expected edited-tab count, flipped by the creativetabedit selftest only: one
# InsertBefore on the 1,294-item tab makes 1,295.
EXPECT_EDIT_COUNT=1295
if [ "$SELFTEST" = creativetabedit ]; then
    echo "(selftest: must fail) asserting the edited catalog kept the default item count)"
    EXPECT_EDIT_COUNT=1294
fi
# Phase 79d's expected edited-tab count after `append`: one control stack appended to
# the 1,294-item tab makes 1,295, with the first two items unchanged.
EXPECT_APPEND_COUNT=1295
if [ "$SELFTEST" = creativetabappend ]; then
    echo "(selftest: must fail) asserting the appended catalog kept the default item count)"
    EXPECT_APPEND_COUNT=1294
fi
# Phase 79c's expected Search list size after `searchafter`: one distinct named stack
# is inserted into Search only, so 3329 -> 3330. The wait loop always waits for the
# real 3330 catalog, while the selftest flips only the asserted value to 3329 so the
# inverted assertion fails on the real edit instead of matching the baseline early.
EXPECT_SEARCH=3330
EXPECT_SEARCH_ASSERT=3330
if [ "$SELFTEST" = creativetabsearchedit ]; then
    echo "(selftest: must fail) asserting the Search catalog kept the default item count)"
    EXPECT_SEARCH_ASSERT=3329
fi
# Phase 79e's expected Search list size after the standalone `searchappend` mode:
# 3329 -> 3330. The wait loop always waits for the real 3330 catalog, while the
# selftest flips only the asserted value to 3329 so the inversion fails on the
# real edit rather than matching the baseline early.
EXPECT_SEARCH_APPEND_ASSERT=3330
if [ "$SELFTEST" = creativetabsearchappend ]; then
    echo "(selftest: must fail) asserting the standalone Search Append kept the default item count)"
    EXPECT_SEARCH_APPEND_ASSERT=3329
fi
# Phase 78's expected `heard` delta for one conversion, flipped by the sound selftest only.
EXPECT_SOUND=1
if [ "$SELFTEST" = sound ]; then
    echo "(selftest: must fail) asserting the conversion is silent)"
    EXPECT_SOUND=0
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
# How many times a sound event has been played: `ctl status` carries the client's `heard`
# map of every positional sound it played, with or without an audio device
# (horizon-client-render/src/audio.rs, the control reply's `status["heard"]`).
heard() { ctl status | jq --arg id "$1" '.heard[$id] // 0'; }
# The BlockPredicateArgument test of the block at a position against a tag
# (`execute if block … #tag`), made observable: the predicate's `run` writes a marker
# block, so the marker exists exactly when the tag is carried and lists the block. A tag
# the game does not know is a command error and writes nothing, which is a non-member.
tag_member() { # tag_member X Y Z TAG EXPECTED(1|0) LABEL
    local reply got member
    setblock 5 100 5 minecraft:air
    reply=$(ctl command "execute if block $1 $2 $3 #$4 run setblock 5 100 5 minecraft:redstone_block" 2>&1) || true
    ctl wait 1
    got=$(block_id 5 100 5)
    if [ "$got" = "minecraft:redstone_block" ]; then member=1; else member=0; fi
    echo "  $6: #$4 at $1 $2 $3 -> marker $got (member=$member, expected $5; reply ${reply:-none})"
    [ "$member" = "$5" ] || fail "$6: expected #$4 membership $5, got $member"
    setblock 5 100 5 minecraft:air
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
    ctl give chisel:array/glowstone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/glowstone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/glowstone, so the ids did not come from the package"
    ctl give chisel:array/granite 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/granite")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/granite, so the ids did not come from the package"
    ctl give chisel:array/gray_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/gray_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/gray_concrete, so the ids did not come from the package"
    ctl give chisel:array/green_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/green_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/green_concrete, so the ids did not come from the package"
    ctl give chisel:array/ice 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/ice")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/ice, so the ids did not come from the package"
    ctl give chisel:array/light_blue_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/light_blue_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/light_blue_concrete, so the ids did not come from the package"
    ctl give chisel:array/light_gray_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/light_gray_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/light_gray_concrete, so the ids did not come from the package"
    ctl give chisel:array/lime_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/lime_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/lime_concrete, so the ids did not come from the package"
    ctl give chisel:array/magenta_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/magenta_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/magenta_concrete, so the ids did not come from the package"
    ctl give chisel:array/orange_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/orange_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/orange_concrete, so the ids did not come from the package"
    ctl give chisel:array/pink_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/pink_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/pink_concrete, so the ids did not come from the package"
    ctl give chisel:array/prismarine 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/prismarine")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/prismarine, so the ids did not come from the package"
    ctl give chisel:array/purple_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/purple_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/purple_concrete, so the ids did not come from the package"
    ctl give chisel:array/purpur 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/purpur")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/purpur, so the ids did not come from the package"
    ctl give chisel:array/quartz 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/quartz")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/quartz, so the ids did not come from the package"
    ctl give chisel:array/red_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/red_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/red_concrete, so the ids did not come from the package"
    ctl give chisel:array/white_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/white_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/white_concrete, so the ids did not come from the package"
    ctl give chisel:array/yellow_concrete 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/yellow_concrete")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/yellow_concrete, so the ids did not come from the package"
    ctl give chisel:array/coal_block 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/coal_block")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/coal_block, so the ids did not come from the package"
    ctl give chisel:array/stone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/stone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/stone, so the ids did not come from the package"
    ctl give chisel:array/sandstone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/sandstone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/sandstone, so the ids did not come from the package"
    ctl give chisel:array/red_sandstone 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/red_sandstone")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/red_sandstone, so the ids did not come from the package"
    ctl give chisel:array/deepslate 1 >/dev/null 2>&1 || true
    ctl wait 3
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "chisel:array/deepslate")] | length == 0' >/dev/null \
        || fail "the control game has chisel:array/deepslate, so the ids did not come from the package"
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

echo "== vision: one frame of the blackstone pillar in the world =="
# The replacement pillar texture (port's own drawing, 0.2.76): the block places and reads
# back by id above, and the frame proves the new model and texture render.
setblock 0 100 -1 chisel:pillar/blackstone
if [ -n "$SHOT_DIR" ]; then
    mkdir -p "$SHOT_DIR"
    reply=$(ctl look-at-block 0 100 -1 south 2 2>&1) || fail "cannot aim at the blackstone frame: $reply"
    echo "  aim: $reply"
    ctl wait 2
    reply=$(ctl screenshot "$SHOT_DIR/blackstone-pillar.png" 2>&1) || fail "could not take the blackstone frame: $reply"
    echo "  frame: $SHOT_DIR/blackstone-pillar.png ($reply)"
else
    echo "  (SHOT_DIR unset: no frame taken in this leg)"
fi
setblock 0 100 -1 minecraft:air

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

echo "== vision: one frame of the nether_brick pillar in the world =="
# The replacement pillar texture (port's own drawing, 0.2.76): the block places and reads
# back by id above, and the frame proves the new model and texture render.
setblock 0 100 -1 chisel:pillar/nether_brick
if [ -n "$SHOT_DIR" ]; then
    mkdir -p "$SHOT_DIR"
    reply=$(ctl look-at-block 0 100 -1 south 2 2>&1) || fail "cannot aim at the nether-brick frame: $reply"
    echo "  aim: $reply"
    ctl wait 2
    reply=$(ctl screenshot "$SHOT_DIR/nether-brick-pillar.png" 2>&1) || fail "could not take the nether-brick frame: $reply"
    echo "  frame: $SHOT_DIR/nether-brick-pillar.png ($reply)"
else
    echo "  (SHOT_DIR unset: no frame taken in this leg)"
fi
setblock 0 100 -1 minecraft:air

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

echo "== phase 0z18: the glowstone family's variants place and read back =="
for style in array bismuth braid chaotic_medium chaotic_small circular cracked cracked_bricks dent encased_bricks french jellybean large_tile large_tile_bismuth layer mosaic neon neon_panel ornate panel pillar prism road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_medium_bismuth tiles_small triple_bricks twist; do
    setblock 0 100 -2 "chisel:$style/glowstone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/glowstone" ] || fail "setblock chisel:$style/glowstone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/glowstone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/glowstone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the glowstone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/glowstone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/glowstone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the glowstone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/glowstone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/glowstone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the glowstone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z19: the granite family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/granite"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/granite" ] || fail "setblock chisel:$style/granite read back as $got"
done
setblock 0 100 -2 'chisel:pillar/granite[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/granite[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the granite pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/granite[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/granite[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the granite twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/granite'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/granite (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the granite pillar's default axis is not y: $state" ;; esac

echo "== phase 0z20: the gray_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/gray_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/gray_concrete" ] || fail "setblock chisel:$style/gray_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/gray_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/gray_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the gray_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/gray_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/gray_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the gray_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/gray_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/gray_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the gray_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z21: the green_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/green_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/green_concrete" ] || fail "setblock chisel:$style/green_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/green_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/green_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the green_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/green_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/green_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the green_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/green_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/green_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the green_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z22: the ice family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/ice"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/ice" ] || fail "setblock chisel:$style/ice read back as $got"
done
setblock 0 100 -2 'chisel:pillar/ice[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/ice[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the ice pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/ice[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/ice[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the ice twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/ice'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/ice (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the ice pillar's default axis is not y: $state" ;; esac

echo "== phase 0z23: the light_blue_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/light_blue_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/light_blue_concrete" ] || fail "setblock chisel:$style/light_blue_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/light_blue_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/light_blue_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the light_blue_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/light_blue_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/light_blue_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the light_blue_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/light_blue_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/light_blue_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the light_blue_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z24: the light_gray_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/light_gray_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/light_gray_concrete" ] || fail "setblock chisel:$style/light_gray_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/light_gray_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/light_gray_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the light_gray_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/light_gray_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/light_gray_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the light_gray_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/light_gray_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/light_gray_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the light_gray_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z25: the lime_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/lime_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/lime_concrete" ] || fail "setblock chisel:$style/lime_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/lime_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/lime_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the lime_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/lime_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/lime_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the lime_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/lime_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/lime_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the lime_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z26: the magenta_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/magenta_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/magenta_concrete" ] || fail "setblock chisel:$style/magenta_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/magenta_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/magenta_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the magenta_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/magenta_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/magenta_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the magenta_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/magenta_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/magenta_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the magenta_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z27: the orange_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/orange_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/orange_concrete" ] || fail "setblock chisel:$style/orange_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/orange_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/orange_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the orange_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/orange_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/orange_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the orange_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/orange_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/orange_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the orange_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z28: the pink_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/pink_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/pink_concrete" ] || fail "setblock chisel:$style/pink_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/pink_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/pink_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the pink_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/pink_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/pink_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the pink_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/pink_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/pink_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the pink_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z29: the prismarine family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/prismarine"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/prismarine" ] || fail "setblock chisel:$style/prismarine read back as $got"
done
setblock 0 100 -2 'chisel:pillar/prismarine[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/prismarine[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the prismarine pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/prismarine[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/prismarine[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the prismarine twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/prismarine'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/prismarine (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the prismarine pillar's default axis is not y: $state" ;; esac

echo "== phase 0z30: the purple_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/purple_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/purple_concrete" ] || fail "setblock chisel:$style/purple_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/purple_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/purple_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the purple-concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/purple_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/purple_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the purple-concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/purple_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/purple_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the purple-concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z31: the purpur family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/purpur"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/purpur" ] || fail "setblock chisel:$style/purpur read back as $got"
done
setblock 0 100 -2 'chisel:pillar/purpur[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/purpur[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the purpur pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/purpur[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/purpur[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the purpur twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/purpur'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/purpur (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the purpur pillar's default axis is not y: $state" ;; esac

echo "== phase 0z32: the quartz family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/quartz"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/quartz" ] || fail "setblock chisel:$style/quartz read back as $got"
done
setblock 0 100 -2 'chisel:pillar/quartz[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/quartz[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the quartz pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/quartz[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/quartz[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the quartz twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/quartz'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/quartz (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the quartz pillar's default axis is not y: $state" ;; esac

echo "== phase 0z33: the red_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/red_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/red_concrete" ] || fail "setblock chisel:$style/red_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/red_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/red_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the red_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/red_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/red_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the red_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/red_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/red_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the red_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z34: the white_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/white_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/white_concrete" ] || fail "setblock chisel:$style/white_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/white_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/white_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the white_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/white_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/white_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the white_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/white_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/white_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the white_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z35: the yellow_concrete family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/yellow_concrete"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/yellow_concrete" ] || fail "setblock chisel:$style/yellow_concrete read back as $got"
done
setblock 0 100 -2 'chisel:pillar/yellow_concrete[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/yellow_concrete[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the yellow_concrete pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/yellow_concrete[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/yellow_concrete[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the yellow_concrete twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/yellow_concrete'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/yellow_concrete (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the yellow_concrete pillar's default axis is not y: $state" ;; esac

echo "== phase 0z36: the coal_block family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_bricks large_tile masonry mosaic ornate panel pillar prism raw road slant small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/coal_block"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/coal_block" ] || fail "setblock chisel:$style/coal_block read back as $got"
done
setblock 0 100 -2 'chisel:pillar/coal_block[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/coal_block[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the coal_block pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/coal_block[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/coal_block[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the coal_block twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/coal_block'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/coal_block (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the coal_block pillar's default axis is not y: $state" ;; esac

echo "== phase 0z37: the stone family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile largeornate layer mosaic ornate panel pillar poison prism raw road slant small_bricks soft_bricks solid_bricks sunken tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/stone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/stone" ] || fail "setblock chisel:$style/stone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/stone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/stone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the stone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/stone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/stone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the stone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/stone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/stone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the stone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z38: the sandstone family's variants place and read back =="
for style in array bevel_creeper braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french glyphs jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/sandstone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/sandstone" ] || fail "setblock chisel:$style/sandstone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/sandstone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/sandstone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the sandstone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/sandstone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/sandstone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the sandstone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/sandstone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/sandstone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the sandstone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z39: the red_sandstone family's variants place and read back =="
for style in array bevel_skeleton braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french glyphs jellybean large_tile layer mosaic ornate panel pillar prism raw road slant small small_bricks soft_bricks solid_bricks tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/red_sandstone"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/red_sandstone" ] || fail "setblock chisel:$style/red_sandstone read back as $got"
done
setblock 0 100 -2 'chisel:pillar/red_sandstone[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/red_sandstone[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the red_sandstone pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/red_sandstone[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/red_sandstone[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the red_sandstone twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/red_sandstone'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/red_sandstone (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the red_sandstone pillar's default axis is not y: $state" ;; esac

echo "== phase 0z40: the deepslate family's variants place and read back =="
for style in array braid chaotic_bricks chaotic_medium chaotic_small circular cracked cracked_bricks cut dent encased_bricks french jellybean large_tile largeornate layer mosaic ornate panel pillar poison prism raw road slant small_bricks soft_bricks solid_bricks sunken tiles_medium tiles_small triple_bricks twist weaver zag; do
    setblock 0 100 -2 "chisel:$style/deepslate"
    got=$(block_id 0 100 -2)
    [ "$got" = "chisel:$style/deepslate" ] || fail "setblock chisel:$style/deepslate read back as $got"
done
setblock 0 100 -2 'chisel:pillar/deepslate[axis=x]'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/deepslate[axis=x] -> $state"
case "$state" in *"axis=x"*) ;; *) fail "the deepslate pillar did not keep axis=x: $state" ;; esac
setblock 0 100 -2 'chisel:twist/deepslate[axis=z]'
state=$(block_state 0 100 -2)
echo "  chisel:twist/deepslate[axis=z] -> $state"
case "$state" in *"axis=z"*) ;; *) fail "the deepslate twist did not keep axis=z: $state" ;; esac
setblock 0 100 -2 'chisel:pillar/deepslate'
state=$(block_state 0 100 -2)
echo "  chisel:pillar/deepslate (no properties) -> $state"
case "$state" in *"axis=y"*) ;; *) fail "the deepslate pillar's default axis is not y: $state" ;; esac

# The creative tab is data, and the game's mod-content root carries the list it merged.
# The root is `<cwd>/.horizon-cache/mod-content/<stamp>/` (mod_content.rs ROOT_NAME: one
# folder per mod set) and the run's cwd is $SCRATCH - the old check read
# `$SCRATCH/game/.horizon-cache/mod-content/creative-inventory.json`, one directory too
# high and under the wrong root, so it skipped every run. A build that writes no merged
# inventory says so in the log; phase 77 proves the tab in game either way.
CREATIVE=$(ls "$SCRATCH"/.horizon-cache/mod-content/*/creative-inventory.json \
    "$SCRATCH"/game/.horizon-cache/mod-content/*/creative-inventory.json 2>/dev/null | head -1 || true)
if [ -n "$CREATIVE" ] && [ -f "$CREATIVE" ]; then
    tab_count=$(jq '[.tabs[] | select(.id == "chisel:chisel") | .items | length][0] // 0' "$CREATIVE")
    carried=$(jq '.items | length' "$PORT/data/chisel/horizon/creative_tab/chisel.json")
    echo "  the merged creative inventory lists the chisel tab: $tab_count items (carried $carried)"
    [ "$tab_count" = "$carried" ] \
        || fail "the merged chisel tab has $tab_count items, expected $carried"
    for id in chisel:chisel chisel:array/andesite; do
        jq -e --arg id "$id" '[.tabs[] | select(.id == "chisel:chisel") | .items[]] | any(contains($id))' \
            "$CREATIVE" >/dev/null || fail "the creative tab misses $id"
    done
else
    echo "  (no merged creative-inventory.json under the game cache: the tab list is not written to a file)"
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

    echo "== phase 50: the glowstone group and family isolation =="
    # Phase 49 left the fresh chisel in hand: the family's own walk is all this phase needs.
    setblock 0 100 -1 chisel:array/glowstone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/glowstone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GLOWSTONE" ] \
        || fail "the chisel left $got, expected $EXPECT_GLOWSTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:glowstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:glowstone -> $got"
    [ "$got" = "chisel:array/glowstone" ] \
        || fail "vanilla glowstone became $got, expected chisel:array/glowstone"

    setblock 0 100 -1 chisel:twist/glowstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:twist/glowstone -> $got"
    [ "$got" = "minecraft:glowstone" ] \
        || fail "the last glowstone style wrapped to $got, expected minecraft:glowstone"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"

    echo "== phase 51: the glowstone loot table (dust, then silk touch) =="
    # Like glass (phase 40): the chisel never mines, so this leg takes a pickaxe in
    # survival. Without silk touch the jar's table drops 2-4 glowstone dust, never the
    # block; with silk touch it drops the block itself.
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give minecraft:stone_pickaxe 1 >/dev/null || fail "cannot give the stone pickaxe"
    ctl wait 2
    ctl select minecraft:stone_pickaxe >/dev/null || fail "cannot select the stone pickaxe"
    ctl wait 2
    setblock 2 100 -1 chisel:array/glowstone
    mine 2 100 -1 20
    got=$(block_id 2 100 -1)
    dropped=$(count_item chisel:array/glowstone)
    dust=$(count_item minecraft:glowstone_dust)
    echo "  chisel:array/glowstone with the stone pickaxe: $got (block dropped $dropped, dust $dust)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the glowstone style to be mined"
    [ "$dropped" -eq 0 ] \
        || fail "glowstone without silk touch dropped $dropped of the block, expected 0 (loot table)"
    [ "$dust" -ge 2 ] && [ "$dust" -le 4 ] \
        || fail "glowstone without silk touch dropped $dust dust, expected 2-4 (loot table)"

    enchant_reply=$(ctl command "enchant @s minecraft:silk_touch 1")
    echo "  enchant: $enchant_reply"
    ctl wait 2
    setblock 2 100 -1 chisel:bismuth/glowstone
    mine 2 100 -1 20
    got=$(block_id 2 100 -1)
    dropped=$(count_item chisel:bismuth/glowstone)
    echo "  chisel:bismuth/glowstone with the silk-touch pickaxe: $got (block dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the bismuth style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the silk-touch pickaxe dropped $dropped of the glowstone style, expected 1 (loot table)"
    ctl command "gamemode creative @s" >/dev/null
    ctl command "clear @s" >/dev/null

    echo "== phase 52: the granite group and family isolation =="
    # Phase 51 cleared the inventory for the pickaxe legs: give a fresh chisel.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 52"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/granite
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/granite -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GRANITE" ] \
        || fail "the chisel left $got, expected $EXPECT_GRANITE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:granite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:granite -> $got"
    [ "$got" = "minecraft:polished_granite" ] \
        || fail "vanilla granite became $got, expected minecraft:polished_granite"

    setblock 0 100 -1 minecraft:polished_granite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:polished_granite -> $got"
    [ "$got" = "chisel:array/granite" ] \
        || fail "polished granite became $got, expected chisel:array/granite"

    setblock 0 100 -1 chisel:zag/granite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/granite -> $got"
    [ "$got" = "minecraft:granite" ] \
        || fail "the last granite style wrapped to $got, expected minecraft:granite"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"

    echo "== vision: one frame of a granite style in the world =="
    # The last assertion before the frame: the block is placed and read back by id, and the
    # frame is read against that (the model and its texture render, not just the registry id).
    # The cell right in front of the player: the one the phases have aimed at all along, so
    # nothing can stand between the eye and the target.
    setblock 0 100 -1 chisel:pillar/granite
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the granite frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/granite-pillar.png" 2>&1) || fail "could not take the granite frame: $reply"
        echo "  frame: $SHOT_DIR/granite-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 53: the gray_concrete group and family isolation =="
    # Phase 52 left the chisel in hand; a fresh one keeps this phase independent of any lock.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 53"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/gray_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/gray_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GRAY_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_GRAY_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:gray_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:gray_concrete -> $got"
    [ "$got" = "chisel:array/gray_concrete" ] \
        || fail "vanilla gray concrete became $got, expected chisel:array/gray_concrete"

    setblock 0 100 -1 chisel:zag/gray_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/gray_concrete -> $got"
    [ "$got" = "minecraft:gray_concrete" ] \
        || fail "the last gray-concrete style wrapped to $got, expected minecraft:gray_concrete"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"

    echo "== vision: one frame of a gray_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/gray_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the gray_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/gray-concrete-pillar.png" 2>&1) || fail "could not take the gray_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/gray-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 54: the green_concrete group and family isolation =="
    # Phase 53 left the chisel in hand; a fresh one keeps this phase independent of any lock.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 54"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/green_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/green_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_GREEN_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_GREEN_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:green_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:green_concrete -> $got"
    [ "$got" = "chisel:array/green_concrete" ] \
        || fail "vanilla green concrete became $got, expected chisel:array/green_concrete"

    setblock 0 100 -1 chisel:zag/green_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/green_concrete -> $got"
    [ "$got" = "minecraft:green_concrete" ] \
        || fail "the last green-concrete style wrapped to $got, expected minecraft:green_concrete"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"

    echo "== vision: one frame of a green_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/green_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the green_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/green-concrete-pillar.png" 2>&1) || fail "could not take the green_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/green-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 55: the ice group and family isolation =="
    # Phase 54 left the chisel in hand; a fresh one keeps this phase independent of any lock.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 55"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/ice
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/ice -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_ICE" ] \
        || fail "the chisel left $got, expected $EXPECT_ICE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:ice
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:ice -> $got"
    [ "$got" = "chisel:array/ice" ] \
        || fail "vanilla ice became $got, expected chisel:array/ice"

    setblock 0 100 -1 chisel:zag/ice
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/ice -> $got"
    [ "$got" = "minecraft:ice" ] \
        || fail "the last ice style wrapped to $got, expected minecraft:ice"

    setblock 0 100 -1 minecraft:diorite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:diorite -> $got (the other family still converts)"
    [ "$got" = "minecraft:polished_diorite" ] \
        || fail "diorite became $got, expected minecraft:polished_diorite"

    echo "== vision: one frame of an ice style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render through the ice path, not just the
    # registry id.
    setblock 0 100 -1 chisel:pillar/ice
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the ice frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/ice-pillar.png" 2>&1) || fail "could not take the ice frame: $reply"
        echo "  frame: $SHOT_DIR/ice-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 56: the ice loot table is gated on silk touch =="
    # The chisel never mines, so this leg takes a pickaxe in survival: ice without silk
    # touch drops nothing, and the style drops itself with it.
    ctl command "gamemode survival @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2
    ctl give minecraft:stone_pickaxe 1 >/dev/null || fail "cannot give the stone pickaxe"
    ctl wait 2
    ctl select minecraft:stone_pickaxe >/dev/null || fail "cannot select the stone pickaxe"
    ctl wait 2
    setblock 2 100 -1 chisel:array/ice
    mine 2 100 -1 20
    got=$(block_id 2 100 -1)
    dropped=$(count_item chisel:array/ice)
    echo "  chisel:array/ice with the stone pickaxe: $got (dropped $dropped)"
    # The template is `minecraft:ice`: `IceBlock.playerDestroy` turns mined ice into water
    # unless the tool prevents melting (silk touch), and the loot table drops nothing.
    [ "$got" = "minecraft:water" ] \
        || fail "the pickaxe left $got, expected the ice style to melt into minecraft:water"
    [ "$dropped" -eq 0 ] \
        || fail "ice without silk touch dropped $dropped of itself, expected 0 (loot table)"

    enchant_reply=$(ctl command "enchant @s minecraft:silk_touch 1")
    echo "  enchant: $enchant_reply"
    ctl wait 2
    # The dropped item entity and the inventory sync are separate server steps, and this
    # read has raced them (runs 50658002702/50660870310 read 0 while the block was mined).
    # Read over a short window; if the whole window misses, re-place and re-mine once. The
    # diagnostics on a double miss keep a real loot defect distinguishable from the race.
    dropped=0
    for attempt in 1 2; do
        setblock 2 100 -1 chisel:braid/ice
        mine 2 100 -1 20
        got=$(block_id 2 100 -1)
        for _ in 1 2 3 4; do
            n=$(count_item chisel:braid/ice)
            [ "$n" -gt "$dropped" ] && dropped=$n
            [ "$dropped" -ge 1 ] && break
            ctl wait 10
        done
        echo "  chisel:braid/ice with the silk-touch pickaxe (attempt $attempt): $got (dropped $dropped)"
        [ "$dropped" -ge 1 ] && break
    done
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the braid style to be mined"
    [ "$dropped" -ge 1 ] || {
        echo "  item entities (8): $(ctl entities 8 minecraft:item | head -c 600)"
        echo "  item entities (64): $(ctl entities 64 minecraft:item | head -c 600)"
        echo "  inventory: $(ctl inventory | head -c 600)"
        fail "the silk-touch pickaxe dropped $dropped of the ice style, expected 1 (loot table)"
    }
    ctl command "gamemode creative @s" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl wait 2

    echo "== phase 57: the light_blue_concrete group and family isolation =="
    # Phase 56 left a pickaxe in hand; a fresh chisel keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 57"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/light_blue_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/light_blue_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIGHT_BLUE_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_LIGHT_BLUE_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:light_blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_blue_concrete -> $got"
    [ "$got" = "chisel:array/light_blue_concrete" ] \
        || fail "vanilla light blue concrete became $got, expected chisel:array/light_blue_concrete"

    setblock 0 100 -1 chisel:zag/light_blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/light_blue_concrete -> $got"
    [ "$got" = "minecraft:light_blue_concrete" ] \
        || fail "the last light-blue-concrete style wrapped to $got, expected minecraft:light_blue_concrete"

    setblock 0 100 -1 minecraft:ice
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:ice -> $got (the other family still converts)"
    [ "$got" = "chisel:array/ice" ] \
        || fail "ice became $got, expected chisel:array/ice"

    echo "== vision: one frame of a light_blue_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/light_blue_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the light_blue_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/light-blue-concrete-pillar.png" 2>&1) || fail "could not take the light_blue_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/light-blue-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 58: the light_gray_concrete group and family isolation =="
    # Phase 57 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 58"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/light_gray_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/light_gray_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIGHT_GRAY_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_LIGHT_GRAY_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:light_gray_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_gray_concrete -> $got"
    [ "$got" = "chisel:array/light_gray_concrete" ] \
        || fail "vanilla light gray concrete became $got, expected chisel:array/light_gray_concrete"

    setblock 0 100 -1 chisel:zag/light_gray_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/light_gray_concrete -> $got"
    [ "$got" = "minecraft:light_gray_concrete" ] \
        || fail "the last light-gray-concrete style wrapped to $got, expected minecraft:light_gray_concrete"

    setblock 0 100 -1 minecraft:light_blue_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_blue_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/light_blue_concrete" ] \
        || fail "light blue concrete became $got, expected chisel:array/light_blue_concrete"

    echo "== vision: one frame of a light_gray_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/light_gray_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the light_gray_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/light-gray-concrete-pillar.png" 2>&1) || fail "could not take the light_gray_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/light-gray-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 59: the lime_concrete group and family isolation =="
    # Phase 58 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 59"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/lime_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/lime_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_LIME_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_LIME_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:lime_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:lime_concrete -> $got"
    [ "$got" = "chisel:array/lime_concrete" ] \
        || fail "vanilla lime concrete became $got, expected chisel:array/lime_concrete"

    setblock 0 100 -1 chisel:zag/lime_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/lime_concrete -> $got"
    [ "$got" = "minecraft:lime_concrete" ] \
        || fail "the last lime-concrete style wrapped to $got, expected minecraft:lime_concrete"

    setblock 0 100 -1 minecraft:light_gray_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:light_gray_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/light_gray_concrete" ] \
        || fail "light gray concrete became $got, expected chisel:array/light_gray_concrete"

    echo "== vision: one frame of a lime_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/lime_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the lime_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/lime-concrete-pillar.png" 2>&1) || fail "could not take the lime_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/lime-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 60: the magenta_concrete group and family isolation =="
    # Phase 59 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 60"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/magenta_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/magenta_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_MAGENTA_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_MAGENTA_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:magenta_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:magenta_concrete -> $got"
    [ "$got" = "chisel:array/magenta_concrete" ] \
        || fail "vanilla magenta concrete became $got, expected chisel:array/magenta_concrete"

    setblock 0 100 -1 chisel:zag/magenta_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/magenta_concrete -> $got"
    [ "$got" = "minecraft:magenta_concrete" ] \
        || fail "the last magenta-concrete style wrapped to $got, expected minecraft:magenta_concrete"

    setblock 0 100 -1 minecraft:lime_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:lime_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/lime_concrete" ] \
        || fail "lime concrete became $got, expected chisel:array/lime_concrete"

    echo "== vision: one frame of a magenta_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/magenta_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the magenta_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/magenta-concrete-pillar.png" 2>&1) || fail "could not take the magenta_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/magenta-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 61: the orange_concrete group and family isolation =="
    # Phase 60 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 61"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/orange_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/orange_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_ORANGE_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_ORANGE_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:orange_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:orange_concrete -> $got"
    [ "$got" = "chisel:array/orange_concrete" ] \
        || fail "vanilla orange concrete became $got, expected chisel:array/orange_concrete"

    setblock 0 100 -1 chisel:zag/orange_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/orange_concrete -> $got"
    [ "$got" = "minecraft:orange_concrete" ] \
        || fail "the last orange-concrete style wrapped to $got, expected minecraft:orange_concrete"

    setblock 0 100 -1 minecraft:magenta_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:magenta_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/magenta_concrete" ] \
        || fail "magenta concrete became $got, expected chisel:array/magenta_concrete"

    echo "== vision: one frame of an orange_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/orange_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the orange_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/orange-concrete-pillar.png" 2>&1) || fail "could not take the orange_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/orange-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 62: the pink_concrete group and family isolation =="
    # Phase 61 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 62"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/pink_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/pink_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PINK_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_PINK_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:pink_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:pink_concrete -> $got"
    [ "$got" = "chisel:array/pink_concrete" ] \
        || fail "vanilla pink concrete became $got, expected chisel:array/pink_concrete"

    setblock 0 100 -1 chisel:zag/pink_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/pink_concrete -> $got"
    [ "$got" = "minecraft:pink_concrete" ] \
        || fail "the last pink-concrete style wrapped to $got, expected minecraft:pink_concrete"

    setblock 0 100 -1 minecraft:orange_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:orange_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/orange_concrete" ] \
        || fail "orange concrete became $got, expected chisel:array/orange_concrete"

    echo "== vision: one frame of a pink_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/pink_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the pink_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/pink-concrete-pillar.png" 2>&1) || fail "could not take the pink_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/pink-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 63: the prismarine group and family isolation =="
    # Phase 62 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 63"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/prismarine
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/prismarine -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PRISMARINE" ] \
        || fail "the chisel left $got, expected $EXPECT_PRISMARINE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:prismarine
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:prismarine -> $got"
    [ "$got" = "chisel:array/prismarine" ] \
        || fail "vanilla prismarine became $got, expected chisel:array/prismarine"

    setblock 0 100 -1 chisel:zag/prismarine
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/prismarine -> $got"
    [ "$got" = "minecraft:prismarine" ] \
        || fail "the last prismarine style wrapped to $got, expected minecraft:prismarine"

    setblock 0 100 -1 minecraft:pink_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:pink_concrete -> $got (the other family still converts)"
    [ "$got" = "chisel:array/pink_concrete" ] \
        || fail "pink concrete became $got, expected chisel:array/pink_concrete"

    echo "== vision: one frame of a prismarine style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/prismarine
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the prismarine frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/prismarine-pillar.png" 2>&1) || fail "could not take the prismarine frame: $reply"
        echo "  frame: $SHOT_DIR/prismarine-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 64: the purple_concrete group and family isolation =="
    # Phase 63 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 64"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/purple_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/purple_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PURPLE_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_PURPLE_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:purple_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:purple_concrete -> $got"
    [ "$got" = "chisel:array/purple_concrete" ] \
        || fail "vanilla purple concrete became $got, expected chisel:array/purple_concrete"

    setblock 0 100 -1 chisel:zag/purple_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/purple_concrete -> $got"
    [ "$got" = "minecraft:purple_concrete" ] \
        || fail "the last purple-concrete style wrapped to $got, expected minecraft:purple_concrete"

    setblock 0 100 -1 minecraft:prismarine
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:prismarine -> $got (the other family still converts)"
    [ "$got" = "chisel:array/prismarine" ] \
        || fail "prismarine became $got, expected chisel:array/prismarine"

    echo "== vision: one frame of a purple-concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/purple_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the purple-concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/purple-concrete-pillar.png" 2>&1) || fail "could not take the purple-concrete frame: $reply"
        echo "  frame: $SHOT_DIR/purple-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 65: the purpur group and family isolation =="
    # Phase 64 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 65"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/purpur
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/purpur -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_PURPUR" ] \
        || fail "the chisel left $got, expected $EXPECT_PURPUR"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:purpur_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:purpur_block -> $got"
    [ "$got" = "minecraft:purpur_pillar" ] \
        || fail "vanilla purpur block became $got, expected minecraft:purpur_pillar"

    setblock 0 100 -1 minecraft:purpur_pillar
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:purpur_pillar -> $got"
    [ "$got" = "chisel:array/purpur" ] \
        || fail "vanilla purpur pillar became $got, expected chisel:array/purpur"

    setblock 0 100 -1 chisel:zag/purpur
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/purpur -> $got"
    [ "$got" = "minecraft:purpur_block" ] \
        || fail "the last purpur style wrapped to $got, expected minecraft:purpur_block"

    setblock 0 100 -1 minecraft:prismarine
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:prismarine -> $got (the other family still converts)"
    [ "$got" = "chisel:array/prismarine" ] \
        || fail "prismarine became $got, expected chisel:array/prismarine"

    echo "== vision: one frame of a purpur style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/purpur
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the purpur frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/purpur-pillar.png" 2>&1) || fail "could not take the purpur frame: $reply"
        echo "  frame: $SHOT_DIR/purpur-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 66: the quartz group and family isolation =="
    # Phase 65 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 66"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/quartz
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/quartz -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_QUARTZ" ] \
        || fail "the chisel left $got, expected $EXPECT_QUARTZ"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "vanilla quartz block became $got, expected minecraft:chiseled_quartz_block"

    setblock 0 100 -1 minecraft:chiseled_quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:chiseled_quartz_block -> $got"
    [ "$got" = "minecraft:quartz_bricks" ] \
        || fail "vanilla chiseled quartz became $got, expected minecraft:quartz_bricks"

    setblock 0 100 -1 minecraft:quartz_bricks
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_bricks -> $got"
    [ "$got" = "minecraft:quartz_pillar" ] \
        || fail "vanilla quartz bricks became $got, expected minecraft:quartz_pillar"

    setblock 0 100 -1 minecraft:quartz_pillar
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_pillar -> $got"
    [ "$got" = "minecraft:smooth_quartz" ] \
        || fail "vanilla quartz pillar became $got, expected minecraft:smooth_quartz"

    setblock 0 100 -1 minecraft:smooth_quartz
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:smooth_quartz -> $got"
    [ "$got" = "chisel:array/quartz" ] \
        || fail "vanilla smooth quartz became $got, expected chisel:array/quartz"

    setblock 0 100 -1 chisel:zag/quartz
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/quartz -> $got"
    [ "$got" = "minecraft:quartz_block" ] \
        || fail "the last quartz style wrapped to $got, expected minecraft:quartz_block"

    setblock 0 100 -1 minecraft:purpur_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:purpur_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:purpur_pillar" ] \
        || fail "purpur became $got, expected minecraft:purpur_pillar"

    echo "== vision: one frame of a quartz style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/quartz
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the quartz frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/quartz-pillar.png" 2>&1) || fail "could not take the quartz frame: $reply"
        echo "  frame: $SHOT_DIR/quartz-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 67: the red_concrete group and family isolation =="
    # Phase 66 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 67"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/red_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/red_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_RED_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_RED_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:red_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:red_concrete -> $got"
    [ "$got" = "chisel:array/red_concrete" ] \
        || fail "vanilla red concrete became $got, expected chisel:array/red_concrete"

    setblock 0 100 -1 chisel:zag/red_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/red_concrete -> $got"
    [ "$got" = "minecraft:red_concrete" ] \
        || fail "the last red_concrete style wrapped to $got, expected minecraft:red_concrete"

    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    echo "== vision: one frame of a red_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/red_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the red_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/red-concrete-pillar.png" 2>&1) || fail "could not take the red_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/red-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 68: the white_concrete group and family isolation =="
    # Phase 67 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 68"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/white_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/white_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_WHITE_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_WHITE_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:white_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:white_concrete -> $got"
    [ "$got" = "chisel:array/white_concrete" ] \
        || fail "vanilla white concrete became $got, expected chisel:array/white_concrete"

    setblock 0 100 -1 chisel:zag/white_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/white_concrete -> $got"
    [ "$got" = "minecraft:white_concrete" ] \
        || fail "the last white_concrete style wrapped to $got, expected minecraft:white_concrete"

    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    echo "== vision: one frame of a white_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/white_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the white_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/white-concrete-pillar.png" 2>&1) || fail "could not take the white_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/white-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 69: the yellow_concrete group and family isolation =="
    # Phase 68 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 69"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/yellow_concrete
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/yellow_concrete -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_YELLOW_CONCRETE" ] \
        || fail "the chisel left $got, expected $EXPECT_YELLOW_CONCRETE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:yellow_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:yellow_concrete -> $got"
    [ "$got" = "chisel:array/yellow_concrete" ] \
        || fail "vanilla yellow concrete became $got, expected chisel:array/yellow_concrete"

    setblock 0 100 -1 chisel:zag/yellow_concrete
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/yellow_concrete -> $got"
    [ "$got" = "minecraft:yellow_concrete" ] \
        || fail "the last yellow_concrete style wrapped to $got, expected minecraft:yellow_concrete"

    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    echo "== vision: one frame of a yellow_concrete style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/yellow_concrete
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the yellow_concrete frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/yellow-concrete-pillar.png" 2>&1) || fail "could not take the yellow_concrete frame: $reply"
        echo "  frame: $SHOT_DIR/yellow-concrete-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 70: the coal_block group and family isolation =="
    # Phase 69 left a chisel in hand; a fresh one keeps this phase independent of it.
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 70"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/coal_block
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/coal_block -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_COAL_BLOCK" ] \
        || fail "the chisel left $got, expected $EXPECT_COAL_BLOCK"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    setblock 0 100 -1 minecraft:coal_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:coal_block -> $got"
    [ "$got" = "chisel:array/coal_block" ] \
        || fail "vanilla coal block became $got, expected chisel:array/coal_block"

    setblock 0 100 -1 chisel:zag/coal_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/coal_block -> $got"
    [ "$got" = "minecraft:coal_block" ] \
        || fail "the last coal_block style wrapped to $got, expected minecraft:coal_block"

    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    echo "== vision: one frame of a coal_block style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/coal_block
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the coal_block frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/coal-block-pillar.png" 2>&1) || fail "could not take the coal_block frame: $reply"
        echo "  frame: $SHOT_DIR/coal-block-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 71: the stone group (six vanilla forms) and family isolation =="
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 71"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/stone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/stone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_STONE" ] \
        || fail "the chisel left $got, expected $EXPECT_STONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    # The six vanilla stone forms walk in VanillaChisel's order into the styles.
    for pair in "minecraft:stone|minecraft:smooth_stone" \
        "minecraft:smooth_stone|minecraft:stone_bricks" \
        "minecraft:stone_bricks|minecraft:chiseled_stone_bricks" \
        "minecraft:chiseled_stone_bricks|minecraft:cracked_stone_bricks" \
        "minecraft:cracked_stone_bricks|minecraft:mossy_stone_bricks" \
        "minecraft:mossy_stone_bricks|chisel:array/stone"; do
        from=${pair%%|*}; to=${pair#*|}
        setblock 0 100 -1 "$from"
        mine 0 100 -1
        got=$(block_id 0 100 -1)
        echo "  $from -> $got"
        [ "$got" = "$to" ] || fail "vanilla $from became $got, expected $to"
    done

    setblock 0 100 -1 chisel:zag/stone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/stone -> $got"
    [ "$got" = "minecraft:stone" ] \
        || fail "the last stone style wrapped to $got, expected minecraft:stone"

    setblock 0 100 -1 chisel:braid/andesite
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:braid/andesite -> $got (the other family still converts)"
    [ "$got" = "chisel:chaotic_bricks/andesite" ] \
        || fail "braid became $got, expected chisel:chaotic_bricks/andesite"

    echo "== vision: one frame of a stone style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/stone
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the stone frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/stone-pillar.png" 2>&1) || fail "could not take the stone frame: $reply"
        echo "  frame: $SHOT_DIR/stone-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 72: the sandstone group (four vanilla forms) and family isolation =="
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 72"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/sandstone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/sandstone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_SANDSTONE" ] \
        || fail "the chisel left $got, expected $EXPECT_SANDSTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    # The four vanilla sandstone forms walk in VanillaChisel's order into the styles.
    for pair in "minecraft:sandstone|minecraft:chiseled_sandstone" \
        "minecraft:chiseled_sandstone|minecraft:cut_sandstone" \
        "minecraft:cut_sandstone|minecraft:smooth_sandstone" \
        "minecraft:smooth_sandstone|chisel:array/sandstone"; do
        from=${pair%%|*}; to=${pair#*|}
        setblock 0 100 -1 "$from"
        mine 0 100 -1
        got=$(block_id 0 100 -1)
        echo "  $from -> $got"
        [ "$got" = "$to" ] || fail "vanilla $from became $got, expected $to"
    done

    setblock 0 100 -1 chisel:zag/sandstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/sandstone -> $got"
    [ "$got" = "minecraft:sandstone" ] \
        || fail "the last sandstone style wrapped to $got, expected minecraft:sandstone"

    # Another family still converts, and the other sandstone-coloured material is left alone:
    # its own vanilla group is not carried.
    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    setblock 0 100 -1 minecraft:red_sandstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:red_sandstone -> $got (the other sandstone-coloured family converts in its own group)"
    [ "$got" = "minecraft:chiseled_red_sandstone" ] \
        || fail "red sandstone became $got, expected minecraft:chiseled_red_sandstone"

    echo "== vision: one frame of a sandstone style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/sandstone
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the sandstone frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/sandstone-pillar.png" 2>&1) || fail "could not take the sandstone frame: $reply"
        echo "  frame: $SHOT_DIR/sandstone-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 73: the red_sandstone group (four vanilla forms) and family isolation =="
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 73"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/red_sandstone
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/red_sandstone -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_RED_SANDSTONE" ] \
        || fail "the chisel left $got, expected $EXPECT_RED_SANDSTONE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    # The four vanilla red-sandstone forms walk in VanillaChisel's order into the styles.
    for pair in "minecraft:red_sandstone|minecraft:chiseled_red_sandstone" \
        "minecraft:chiseled_red_sandstone|minecraft:cut_red_sandstone" \
        "minecraft:cut_red_sandstone|minecraft:smooth_red_sandstone" \
        "minecraft:smooth_red_sandstone|chisel:array/red_sandstone"; do
        from=${pair%%|*}; to=${pair#*|}
        setblock 0 100 -1 "$from"
        mine 0 100 -1
        got=$(block_id 0 100 -1)
        echo "  $from -> $got"
        [ "$got" = "$to" ] || fail "vanilla $from became $got, expected $to"
    done

    setblock 0 100 -1 chisel:zag/red_sandstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/red_sandstone -> $got"
    [ "$got" = "minecraft:red_sandstone" ] \
        || fail "the last red_sandstone style wrapped to $got, expected minecraft:red_sandstone"

    # Another family still converts, and the neighbouring sandstone material stays in its own:
    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    setblock 0 100 -1 minecraft:sandstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:sandstone -> $got (the neighbouring sandstone family stays in its own group)"
    [ "$got" = "minecraft:chiseled_sandstone" ] \
        || fail "sandstone became $got, expected minecraft:chiseled_sandstone"

    echo "== vision: one frame of a red-sandstone style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/red_sandstone
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the red-sandstone frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/red-sandstone-pillar.png" 2>&1) || fail "could not take the red-sandstone frame: $reply"
        echo "  frame: $SHOT_DIR/red-sandstone-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 74: the deepslate group (seven vanilla forms) and family isolation =="
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 74"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    setblock 0 100 -1 chisel:array/deepslate
    before=$(chisel_items)
    mine 0 100 -1
    after=$(chisel_items)
    got=$(block_id 0 100 -1)
    echo "  chisel:array/deepslate -> $got (chisel block items $before -> $after)"
    [ "$got" = "$EXPECT_DEEPSLATE" ] \
        || fail "the chisel left $got, expected $EXPECT_DEEPSLATE"
    [ "$after" -eq "$before" ] || fail "the conversion mined $((after - before)) items"

    # The seven vanilla deepslate forms walk in VanillaChisel's order into the styles.
    for pair in "minecraft:deepslate|minecraft:polished_deepslate" \
        "minecraft:polished_deepslate|minecraft:deepslate_bricks" \
        "minecraft:deepslate_bricks|minecraft:cracked_deepslate_bricks" \
        "minecraft:cracked_deepslate_bricks|minecraft:deepslate_tiles" \
        "minecraft:deepslate_tiles|minecraft:cracked_deepslate_tiles" \
        "minecraft:cracked_deepslate_tiles|minecraft:chiseled_deepslate" \
        "minecraft:chiseled_deepslate|chisel:array/deepslate"; do
        from=${pair%%|*}; to=${pair#*|}
        setblock 0 100 -1 "$from"
        mine 0 100 -1
        got=$(block_id 0 100 -1)
        echo "  $from -> $got"
        [ "$got" = "$to" ] || fail "vanilla $from became $got, expected $to"
    done

    setblock 0 100 -1 chisel:zag/deepslate
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  chisel:zag/deepslate -> $got"
    [ "$got" = "minecraft:deepslate" ] \
        || fail "the last deepslate style wrapped to $got, expected minecraft:deepslate"

    # Another family still converts, and a neighbouring stone-like material stays in its own:
    setblock 0 100 -1 minecraft:quartz_block
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:quartz_block -> $got (the other family still converts)"
    [ "$got" = "minecraft:chiseled_quartz_block" ] \
        || fail "quartz became $got, expected minecraft:chiseled_quartz_block"

    setblock 0 100 -1 minecraft:sandstone
    mine 0 100 -1
    got=$(block_id 0 100 -1)
    echo "  minecraft:sandstone -> $got (the neighbouring sandstone family stays in its own group)"
    [ "$got" = "minecraft:chiseled_sandstone" ] \
        || fail "sandstone became $got, expected minecraft:chiseled_sandstone"

    echo "== vision: one frame of a deepslate style in the world =="
    # Read against the parsed assertion above (the pillar places and reads back by id): the
    # frame proves the carried model and texture render, not just the registry id.
    setblock 0 100 -1 chisel:pillar/deepslate
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the deepslate frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/deepslate-pillar.png" 2>&1) || fail "could not take the deepslate frame: $reply"
        echo "  frame: $SHOT_DIR/deepslate-pillar.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 75: the jar's tool tags are carried =="
    # mineable/shovel: the jar lists the twelve dirt styles and nothing else, so a dirt
    # style answers the shovel predicate and not the pickaxe one. The predicate is the
    # tag's own read-back: before the carry the shovel tag names no chisel dirt and fails.
    setblock 0 100 -1 chisel:bricks/dirt
    tag_member 0 100 -1 minecraft:mineable/shovel "$EXPECT_SHOVEL_TAG" "a dirt style"
    tag_member 0 100 -1 minecraft:mineable/pickaxe 0 "a dirt style"

    echo "== phase 75b: a wooden shovel mines a dirt style and it drops itself =="
    # Dirt needs no tool, so the drop cannot fail on the tag alone; the predicate above is
    # the tag's proof and this leg proves the block is a normal mineable block.
    ctl command "clear @s" >/dev/null
    ctl give minecraft:wooden_shovel 1 >/dev/null || fail "cannot give the wooden shovel"
    ctl wait 2
    ctl select minecraft:wooden_shovel >/dev/null || fail "cannot select the wooden shovel"
    ctl command "gamemode survival @s" >/dev/null
    ctl wait 2
    mine 0 100 -1 20
    got=$(block_id 0 100 -1)
    dropped=$(count_item chisel:bricks/dirt)
    echo "  chisel:bricks/dirt with the wooden shovel: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the wooden shovel left $got, expected the dirt style to be mined"
    [ "$dropped" -eq 1 ] || fail "the mined dirt style dropped $dropped of itself, expected 1"
    ctl command "gamemode creative @s" >/dev/null

    echo "== phase 75c: needs_stone_tool keeps a wooden pickaxe from dropping an iron-block style =="
    setblock 0 100 -1 chisel:brick/iron_block
    tag_member 0 100 -1 minecraft:needs_stone_tool 1 "an iron-block style"
    tag_member 0 100 -1 minecraft:needs_iron_tool 0 "an iron-block style"
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl look-at-block 0 100 -1 south 2>&1) || fail "cannot aim at the tool-tag frame: $reply"
        echo "  aim: $reply"
        ctl wait 2
        reply=$(ctl screenshot "$SHOT_DIR/iron-block-brick.png" 2>&1) || fail "could not take the tool-tag frame: $reply"
        echo "  frame: $SHOT_DIR/iron-block-brick.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi
    # A wooden pickaxe is in mineable/pickaxe but not the stone tier, so the block stays:
    # 100 ticks is past the 75 a wooden pickaxe needs when needs_stone_tool does not gate it
    # and far short of the 250 the wrong tier needs. The 0.2.66 package (no needs_* tags)
    # breaks and drops it here.
    ctl command "clear @s" >/dev/null
    ctl give minecraft:wooden_pickaxe 1 >/dev/null || fail "cannot give the wooden pickaxe"
    ctl wait 2
    ctl select minecraft:wooden_pickaxe >/dev/null || fail "cannot select the wooden pickaxe"
    ctl command "gamemode survival @s" >/dev/null
    ctl wait 2
    mine 0 100 -1 100
    got=$(block_id 0 100 -1)
    dropped=$(count_item chisel:brick/iron_block)
    echo "  chisel:brick/iron_block with the wooden pickaxe: $got (dropped $dropped)"
    [ "$got" = "chisel:brick/iron_block" ] \
        || fail "the wooden pickaxe broke $got, expected the iron style to stay (needs_stone_tool)"
    [ "$dropped" -eq 0 ] \
        || fail "the wooden pickaxe dropped $dropped of the iron style, expected 0 (needs_stone_tool)"
    ctl give minecraft:stone_pickaxe 1 >/dev/null || fail "cannot give the stone pickaxe"
    ctl wait 2
    ctl select minecraft:stone_pickaxe >/dev/null || fail "cannot select the stone pickaxe"
    ctl wait 2
    mine 0 100 -1 80
    got=$(block_id 0 100 -1)
    dropped=$(count_item chisel:brick/iron_block)
    echo "  chisel:brick/iron_block with the stone pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the stone pickaxe left $got, expected the iron style to be mined"
    [ "$dropped" -eq 1 ] || fail "the stone pickaxe dropped $dropped of the iron style, expected 1"

    echo "== phase 75d: needs_iron_tool keeps a stone pickaxe from dropping a diamond-block style =="
    setblock 0 100 -1 chisel:bismuth/diamond_block
    tag_member 0 100 -1 minecraft:needs_iron_tool 1 "a diamond-block style"
    tag_member 0 100 -1 minecraft:needs_stone_tool 0 "a diamond-block style"
    # 80 ticks is past the 38 a stone pickaxe needs when needs_iron_tool does not gate it
    # and short of the 125 the wrong tier needs.
    ctl command "clear @s" >/dev/null
    ctl give minecraft:stone_pickaxe 1 >/dev/null || fail "cannot give the stone pickaxe"
    ctl wait 2
    ctl select minecraft:stone_pickaxe >/dev/null || fail "cannot select the stone pickaxe"
    ctl wait 2
    mine 0 100 -1 80
    got=$(block_id 0 100 -1)
    dropped=$(count_item chisel:bismuth/diamond_block)
    echo "  chisel:bismuth/diamond_block with the stone pickaxe: $got (dropped $dropped)"
    [ "$got" = "chisel:bismuth/diamond_block" ] \
        || fail "the stone pickaxe broke $got, expected the diamond style to stay (needs_iron_tool)"
    [ "$dropped" -eq 0 ] \
        || fail "the stone pickaxe dropped $dropped of the diamond style, expected 0 (needs_iron_tool)"
    ctl give minecraft:iron_pickaxe 1 >/dev/null || fail "cannot give the iron pickaxe"
    ctl wait 2
    ctl select minecraft:iron_pickaxe >/dev/null || fail "cannot select the iron pickaxe"
    ctl wait 2
    mine 0 100 -1 60
    got=$(block_id 0 100 -1)
    dropped=$(count_item chisel:bismuth/diamond_block)
    echo "  chisel:bismuth/diamond_block with the iron pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the iron pickaxe left $got, expected the diamond style to be mined"
    [ "$dropped" -eq 1 ] || fail "the iron pickaxe dropped $dropped of the diamond style, expected 1"
    ctl command "gamemode creative @s" >/dev/null

    echo "== phase 75e: the c:glass_blocks tag is readable =="
    # The convention tag has no vanilla behaviour, so its read-back is the assertion: a
    # listed style answers the predicate and the one style the jar omits does not.
    setblock 0 100 -1 chisel:thin/glass
    tag_member 0 100 -1 c:glass_blocks 1 "a glass style"
    setblock 0 100 -1 chisel:dungeon/glass
    tag_member 0 100 -1 c:glass_blocks 0 "the one glass style the jar's tag omits"

    echo "== phase 76: the es_mx translation names a carried block =="
    # The jar ships one translation beside en_us (es_mx; no ru_ru/zh_cn). The give
    # feedback carries the item's display name, resolved against the active language,
    # so the English name first is the differential for the Spanish one after the
    # switch. The language page's rows are Kind::Row, which `ctl ui` does not list
    # (measured on repeatable_trial_vaults at this pin), so the switch uses the game's
    # own option path - `options-set lang`, which applies exactly as the options
    # screen does (`load_language`).
    echo "  language before: $(ctl options-get lang | jq -c '.options.lang')"
    reply=$(ctl command "give @s chisel:array/andesite" 2>&1) || fail "the en_us give failed: $reply"
    echo "  en_us give reply: $reply"
    case "$reply" in
        *"Array Andesite"*) ;;
        *) fail "the en_us give reply does not name Array Andesite: $reply" ;;
    esac
    ctl options-set lang es_mx >/dev/null || fail "options-set lang es_mx was refused"
    ctl wait 20
    got_lang=$(ctl options-get lang | jq -r '.options.lang.value')
    echo "  language: $got_lang"
    [ "$got_lang" = es_mx ] || fail "the language is $got_lang, expected es_mx"
    reply=$(ctl command "give @s chisel:array/andesite" 2>&1) || fail "the es_mx give failed: $reply"
    echo "  es_mx give reply: $reply"
    case "$reply" in
        *"$EXPECT_ES_NAME"*) ;;
        *) fail "the es_mx give reply does not name $EXPECT_ES_NAME: $reply" ;;
    esac
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/translations-es_mx.png" 2>&1) || fail "could not take the es_mx frame: $reply"
        echo "  frame: $SHOT_DIR/translations-es_mx.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi
    ctl options-set lang en_us >/dev/null || fail "options-set lang en_us was refused"
    ctl wait 20
    echo "  language after: $(ctl options-get lang | jq -c '.options.lang')"

    echo "== phase 77: the creative tab is listed and its grid carries the chisel =="
    # The tab row is not a widget: `ctl ui` lists the screen's item grid as slot-900+
    # (ItemPickerMenu's display slots) but the tabs are drawn sprites. So the tab is
    # proved by navigating to it - the mod tabs are paged after vanilla's
    # (mod_content.rs: page 1+, ten to a page, top row first) - clicking its 26x32
    # button, and reading its grid back.
    ctl command "gamemode creative @s" >/dev/null
    ctl open-inventory >/dev/null || fail "open-inventory was refused"
    ctl wait 2
    ui=$(ctl ui) || fail "ui was refused"
    gw=$(echo "$ui" | jq -r '.gui_size[0] | floor')
    gh=$(echo "$ui" | jq -r '.gui_size[1] | floor')
    # Creative::creative_origin = the 195x136 panel centred in the GUI.
    ox=$(( (gw - 195) / 2 )); oy=$(( (gh - 136) / 2 ))
    echo "  gui: ${gw}x${gh}, panel origin $ox,$oy, screen $(echo "$ui" | jq -r .screen)"
    # The ">" page button: 20 square at the panel's right edge, 50 above it.
    ctl click-at $((ox + 185)) $((oy - 40)) >/dev/null || fail "the page button click was refused"
    ctl wait 2
    # The chisel tab: page 1's first top-row tab (column 0, 26x32 above the panel).
    ctl click-at $((ox + 13)) $((oy - 14)) >/dev/null || fail "the chisel tab click was refused"
    ctl wait 2
    ui=$(ctl ui) || fail "ui was refused after the tab click"
    first=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-900") | .stack.item][0] // "empty"')
    second=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-901") | .stack.item][0] // "empty"')
    echo "  the chisel tab's first grid slots: $first, $second"
    [ "$first" = "$EXPECT_TAB_FIRST" ] \
        || fail "the chisel tab's first slot is $first, expected $EXPECT_TAB_FIRST"
    [ "$second" = "$EXPECT_TAB_SECOND" ] \
        || fail "the chisel tab's second slot is $second, expected $EXPECT_TAB_SECOND"
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-tab.png" 2>&1) || fail "could not take the creative tab frame: $reply"
        echo "  frame: $SHOT_DIR/creative-tab.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi
    ctl close >/dev/null
    ctl wait 2

    echo "== phase 78: a conversion plays the mod's own sound event =="
    # `LevelRef::play_sound` sends a mod's event by name (the pin's own doc: "a mod's goes by
    # name and is heard where its resources define it"), and the client counts every positional
    # sound it plays in `ctl status`'s `heard` map - so the assertion is a count delta: one
    # conversion, one chisel:chisel_sound; a dig that writes nothing, none.
    # A fresh chisel: the earlier bundle phases leave one carrying a lock, and a locked chisel
    # writes the carried block instead of walking (the same fresh give as phase 9's).
    ctl give chisel:chisel 1 >/dev/null || fail "cannot give a fresh chisel for phase 78"
    ctl wait 2
    ctl select chisel:chisel >/dev/null || fail "cannot select the fresh chisel"
    ctl wait 2
    # The cell between the player and the target: phase 75e left a glass style there, which
    # hides every face of the block behind it.
    setblock 0 100 -1 minecraft:air
    setblock 0 100 -2 chisel:array/andesite
    before=$(heard chisel:chisel_sound)
    mine 0 100 -2
    after=$(heard chisel:chisel_sound)
    got=$(block_id 0 100 -2)
    echo "  a conversion: $got, chisel:chisel_sound $before -> $after"
    [ "$got" = "chisel:braid/andesite" ] || fail "the conversion left $got, expected chisel:braid/andesite"
    [ $((after - before)) -eq "$EXPECT_SOUND" ] \
        || fail "the conversion heard $((after - before)) chisel sound(s), expected $EXPECT_SOUND"
    setblock 0 100 -2 minecraft:gravel
    before=$(heard chisel:chisel_sound)
    mine 0 100 -2
    after=$(heard chisel:chisel_sound)
    got=$(block_id 0 100 -2)
    echo "  a refused dig: $got, chisel:chisel_sound $before -> $after"
    [ "$got" = "minecraft:gravel" ] || fail "the chisel turned gravel into $got"
    [ "$after" -eq "$before" ] \
        || fail "the refused dig played $((after - before)) chisel sound(s), expected 0"

    echo "== phase 79: the creative catalog and the Search list read back by the mod's own command =="
    # `ItemsHost::creative_tabs` / `built_creative_tabs` / `tabs_showing` and
    # `ItemsClientHost::creative_search_items` are the pin's creative-catalog API; the port's
    # /chisel creativetabs command prints them as one parsed fact per chat line. It is a
    # client command: the `command` hook hears the line before the server, so the readback is
    # the client's own catalog. The carried tab file is the oracle for the tab's count and
    # head/second/tail; the flint lines are the control (a vanilla item the tab does not list).
    carried=$PORT/data/chisel/horizon/creative_tab/chisel.json
    want_count=$(jq '.items | length' "$carried")
    want_second=$(jq -r '.items[1]' "$carried")
    want_last=$(jq -r '.items[-1]' "$carried")
    ctl chat "/chisel creativetabs" >/dev/null || fail "the catalog command was refused"
    ctl wait 2
    messages=$(ctl messages 40 | jq -r '.chat[]')
    tabs=$(echo "$messages" | grep -m1 '^chisel:creative tabs ' | awk '{print $3}')
    [ -n "$tabs" ] || fail "the catalog command printed no tab count"
    tab=$(echo "$messages" | grep -m1 '^chisel:creative tab ' || true)
    built=$(echo "$messages" | grep -m 1 -E '^chisel:creative built [0-9]+ first ' || true)
    show_chisel=$(echo "$messages" | grep -m1 '^chisel:creative showing chisel:chisel ' | awk '{print $4}')
    show_control=$(echo "$messages" | grep -m1 '^chisel:creative showing minecraft:flint ' | awk '{print $4}')
    search=$(echo "$messages" | grep -m1 '^chisel:creative search ' || true)
    echo "  $tab"
    echo "  $built"
    echo "  showing chisel:chisel: ${show_chisel:--} (control flint: ${show_control:--})"
    echo "  $search"
    got_count=$(echo "$tab" | awk '{print $3}')
    got_first=$(echo "$tab" | awk '{print $5}')
    got_second=$(echo "$tab" | awk '{print $7}')
    got_last=$(echo "$tab" | awk '{print $9}')
    got_built=$(echo "$built" | awk '{print $3}')
    got_built_first=$(echo "$built" | awk '{print $5}')
    [ "$got_count" = "$want_count" ] \
        || fail "the chisel tab read $got_count items, the carried file has $want_count"
    [ "$got_first" = "$EXPECT_CATALOG_FIRST" ] \
        || fail "the chisel tab's first item is $got_first, expected $EXPECT_CATALOG_FIRST"
    [ "$got_second" = "$want_second" ] \
        || fail "the chisel tab's second item is $got_second, expected $want_second"
    [ "$got_last" = "$want_last" ] \
        || fail "the chisel tab's last item is $got_last, expected $want_last"
    [ "$got_built" = "$got_count" ] \
        || fail "the built chisel tab read $got_built items, the pre-hook tab $got_count"
    [ "$got_built_first" = "$got_first" ] \
        || fail "the built chisel tab starts with $got_built_first, the pre-hook tab with $got_first"
    case ",$show_chisel," in
        *",chisel:chisel,"*) ;;
        *) fail "tabs_showing(chisel:chisel) does not list the chisel tab: ${show_chisel:--}" ;;
    esac
    case ",$show_control," in
        *",chisel:chisel,"*) fail "tabs_showing(minecraft:flint) lists the chisel tab: $show_control" ;;
        *) ;;
    esac
    search_chisel=$(echo "$search" | awk '{print $5}')
    search_andesite=$(echo "$search" | awk '{print $7}')
    [ "${search_chisel:-0}" -ge 1 ] \
        || fail "the Search list carries no chisel:chisel entry: $search"
    [ "${search_andesite:-0}" -ge 1 ] \
        || fail "the Search list carries no chisel:array/andesite entry: $search"
    if [ -n "$SHOT_DIR" ]; then
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog.png" 2>&1) || fail "could not take the catalog frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog.png ($reply)"
    else
        echo "  (SHOT_DIR unset: no frame taken in this leg)"
    fi

    echo "== phase 79b: the creative-tab edit lane (InsertBefore/InsertAfter/Remove) =="
    # The edit hook runs at every catalog build, so the toggle is read at the NEXT build.
    # The catalog is rebuilt on the CLIENT when its resources reload: F3+T
    # (`reloadResourcePacks` -> `spawn_pack_reload(Selection)` -> `apply_staged_pack` ->
    # `replace_catalog` + `refresh_creative_catalog`). `/reload` reloads only the
    # integrated server's data packs (its own Game rebuilds its catalog, the client's
    # stays cached), so the lane drives the client reload with the debug chord the player
    # uses. Each lane waits for the expected catalog, bounded, before asserting. The
    # default tab line is the pre-hook catalog: it must never change.
    client_reload() { # F3+T: the client's own resource-pack reload
        ctl key f3 down >/dev/null || fail "could not hold F3 for the client resource reload"
        ctl key t tap >/dev/null || fail "could not press F3+T for the client resource reload"
        ctl key f3 up >/dev/null || fail "could not release F3 after the client resource reload"
    }
    set_edit() { # set_edit MODE EXPECTED_BUILT_SUBSTRING
        local reply attempt
        ctl chat "/chisel creativetabedit $1" >/dev/null || fail "creativetabedit $1 was refused"
        ctl wait 2
        client_reload
        echo "  client reload: F3+T ($1)"
        attempt=0
        while [ "$attempt" -lt 30 ]; do
            attempt=$((attempt + 1))
            ctl wait 20
            read_built "$1 wait $attempt"
            case "$BUILT" in
                *"$2"*) return 0 ;;
            esac
        done
        echo "  the catalog never reached: $2"
        ctl logs --lines 25 2>/dev/null | tail -25 | sed 's/^/    log: /' || true
        return 0
    }
    read_built() { # read_built LABEL
        ctl chat "/chisel creativetabs" >/dev/null || fail "the catalog command was refused"
        ctl wait 4
        local messages
        messages=$(ctl messages 80 | jq -r '.chat[]')
        # `ctl messages` lists the newest line first, so the first match is this readback's.
        TAB=$(echo "$messages" | grep -m1 '^chisel:creative tab ' || true)
        BUILT=$(echo "$messages" | grep -m 1 -E '^chisel:creative built [0-9]+ first ' || true)
        BUILT_CHISEL=$(echo "$messages" | grep -m1 '^chisel:creative built showing chisel:chisel ' | awk '{print $5}')
        BUILT_FLINT=$(echo "$messages" | grep -m1 '^chisel:creative built showing minecraft:flint ' | awk '{print $5}')
        LANE=$(echo "$messages" | grep -m1 '^chisel:creative editlane ' || true)
        SEARCH=$(echo "$messages" | grep -m1 '^chisel:creative search ' || true)
        echo "  $1: $TAB"
        echo "  $1: $BUILT"
        echo "  $1: built showing chisel:chisel ${BUILT_CHISEL:--} flint ${BUILT_FLINT:--} (${LANE:-no editlane line})"
        echo "  $1: $SEARCH"
    }
    # baseline: the catalog as declared while the lane is off
    read_built off
    built_count=$(echo "$BUILT" | awk '{print $3}')
    [ "$built_count" = 1294 ] || fail "the off catalog has $built_count items, expected 1294"
    set_edit insert "built $EXPECT_EDIT_COUNT first minecraft:flint"
    read_built insert
    tab_count=$(echo "$TAB" | awk '{print $3}')
    tab_first=$(echo "$TAB" | awk '{print $5}')
    built_count=$(echo "$BUILT" | awk '{print $3}')
    built_first=$(echo "$BUILT" | awk '{print $5}')
    [ "$tab_count" = 1294 ] || fail "the default tab changed with the edit on: $TAB"
    [ "$tab_first" = chisel:chisel ] || fail "the default tab's first item changed: $TAB"
    [ "$built_count" = "$EXPECT_EDIT_COUNT" ] \
        || fail "the edited catalog has $built_count items, expected $EXPECT_EDIT_COUNT"
    [ "$built_first" = minecraft:flint ] || fail "the inserted item is not first: $built_first"
    case ",$BUILT_FLINT," in
        *",chisel:chisel,"*) ;;
        *) fail "tabs_showing(minecraft:flint) does not list the edited chisel tab: ${BUILT_FLINT:--}" ;;
    esac
    if [ -n "$SHOT_DIR" ]; then
        # Let the client reload's overlay fade out (2 s after apply) so the frame is
        # the chat HUD with this insert readback's lines, not the loading overlay.
        ctl wait 60
        sleep 4
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog-edit.png" 2>&1) || fail "could not take the edit-lane frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog-edit.png ($reply)"
    fi
    set_edit after "built 1295 first chisel:chisel second minecraft:flint"
    read_built after
    built_first=$(echo "$BUILT" | awk '{print $5}')
    built_second=$(echo "$BUILT" | awk '{print $7}')
    [ "$built_first" = chisel:chisel ] || fail "the after edit moved the first item: $built_first"
    [ "$built_second" = minecraft:flint ] || fail "the after edit did not put flint second: $built_second"
    set_edit remove "built 1293"
    read_built remove
    built_count=$(echo "$BUILT" | awk '{print $3}')
    [ "$built_count" = 1293 ] || fail "the removed catalog has $built_count items, expected 1293"
    # The pin's Remove also drops the item from the Search tab once no category tab
    # lists it, so `tabs_showing` has no tab left for the removed chisel.
    [ "$BUILT_CHISEL" = "-" ] \
        || fail "the removed item still lists tabs: ${BUILT_CHISEL:--}"
    set_edit off "built 1294 first chisel:chisel"
    read_built off
    built_count=$(echo "$BUILT" | awk '{print $3}')
    built_first=$(echo "$BUILT" | awk '{print $5}')
    [ "$built_count" = 1294 ] || fail "the off catalog has $built_count items, expected 1294"
    [ "$built_first" = chisel:chisel ] || fail "the off catalog starts with $built_first"
    if [ -n "$SHOT_DIR" ]; then
        ctl wait 60
        sleep 4
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog-edit-off.png" 2>&1) || fail "could not take the edit-lane off frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog-edit-off.png ($reply)"
    fi

    echo "== phase 79c: the creative-tab Search edit lane (InsertAfter/Remove on minecraft:search) =="
    set_edit_search() { # set_edit_search MODE EXPECTED_SEARCH_SUBSTRING
        local attempt
        ctl chat "/chisel creativetabedit $1" >/dev/null || fail "creativetabedit $1 was refused"
        ctl wait 2
        client_reload
        echo "  client reload: F3+T ($1)"
        attempt=0
        while [ "$attempt" -lt 30 ]; do
            attempt=$((attempt + 1))
            ctl wait 20
            read_built "$1 search wait $attempt"
            case "$SEARCH" in
                *"$2"*) return 0 ;;
            esac
        done
        echo "  the Search list never reached: $2"
        return 0
    }
    read_built off
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    [ "$search_count" = 3329 ] || fail "the default Search list has $search_count items, expected 3329"
    set_edit_search searchafter "chisel:creative search 3330 chisel 1 andesite 1"
    read_built searchafter
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    search_chisel=$(echo "$SEARCH" | awk '{print $5}')
    search_andesite=$(echo "$SEARCH" | awk '{print $7}')
    built_count=$(echo "$BUILT" | awk '{print $3}')
    tab_count=$(echo "$TAB" | awk '{print $3}')
    [ "$search_count" = "$EXPECT_SEARCH_ASSERT" ] \
        || fail "the Search catalog has $search_count items, expected $EXPECT_SEARCH_ASSERT"
    [ "$search_chisel" = 1 ] || fail "search chisel membership changed: $SEARCH"
    [ "$search_andesite" = 1 ] || fail "search andesite membership changed: $SEARCH"
    [ "$built_count" = 1294 ] || fail "the Search edit changed the chisel tab's built count: $BUILT"
    [ "$tab_count" = 1294 ] || fail "the Search edit changed the default tab count: $TAB"
    if [ -n "$SHOT_DIR" ]; then
        # The reload overlay fades out 2 s after apply, so this frame is the chat HUD
        # with the searchafter readback's lines.
        ctl wait 60
        sleep 4
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog-searchedit.png" 2>&1) || fail "could not take the Search edit frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog-searchedit.png ($reply)"
    fi
    set_edit_search searchremove "chisel:creative search 3329 chisel 1 andesite 1"
    read_built searchremove
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    [ "$search_count" = 3329 ] || fail "the Search Remove left $search_count items, expected 3329"
    [ "$(echo "$BUILT" | awk '{print $3}')" = 1294 ] || fail "the Search Remove changed the chisel tab: $BUILT"
    # `off` also restores the default Search list after an active InsertAfter.
    set_edit_search searchafter "chisel:creative search 3330 chisel 1 andesite 1"
    set_edit_search off "chisel:creative search 3329 chisel 1 andesite 1"
    read_built off
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    [ "$search_count" = 3329 ] || fail "off left the Search list at $search_count items, expected 3329"
    [ "$(echo "$BUILT" | awk '{print $3}')" = 1294 ] || fail "off changed the chisel tab: $BUILT"

    echo "== phase 79d: the creative-tab Append edit lane =="
    # Append adds the control stack at the end of the chisel tab (so the first two items
    # stay the chisel and the andesite array) and a distinct named stack at the end of
    # Search (so `search chisel 1 andesite 1` stays); the default tab stays unchanged.
    set_edit append "built 1295 first chisel:chisel second chisel:array/andesite"
    read_built append
    tab_count=$(echo "$TAB" | awk '{print $3}')
    built_count=$(echo "$BUILT" | awk '{print $3}')
    built_first=$(echo "$BUILT" | awk '{print $5}')
    built_second=$(echo "$BUILT" | awk '{print $7}')
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    search_chisel=$(echo "$SEARCH" | awk '{print $5}')
    search_andesite=$(echo "$SEARCH" | awk '{print $7}')
    [ "$tab_count" = 1294 ] || fail "the default tab changed with append on: $TAB"
    [ "$built_count" = "$EXPECT_APPEND_COUNT" ] \
        || fail "the appended catalog has $built_count items, expected $EXPECT_APPEND_COUNT"
    [ "$built_first" = chisel:chisel ] || fail "append moved the first item: $built_first"
    [ "$built_second" = chisel:array/andesite ] || fail "append moved the second item: $built_second"
    case ",$BUILT_FLINT," in
        *",chisel:chisel,"*) ;;
        *) fail "tabs_showing(minecraft:flint) does not list the edited chisel tab: ${BUILT_FLINT:--}" ;;
    esac
    [ "$search_count" = "$EXPECT_SEARCH" ] \
        || fail "the appended Search catalog has $search_count items, expected $EXPECT_SEARCH"
    [ "$search_chisel" = 1 ] || fail "append changed search chisel membership: $SEARCH"
    [ "$search_andesite" = 1 ] || fail "append changed search andesite membership: $SEARCH"
    if [ -n "$SHOT_DIR" ]; then
        ctl wait 60
        sleep 4
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog-append.png" 2>&1) || fail "could not take the Append edit frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog-append.png ($reply)"
    fi
    set_edit off "built 1294 first chisel:chisel"
    read_built off
    built_count=$(echo "$BUILT" | awk '{print $3}')
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    [ "$built_count" = 1294 ] || fail "off left the appended catalog at $built_count items, expected 1294"
    [ "$search_count" = 3329 ] || fail "off left Search at $search_count items, expected 3329"

    echo "== phase 79e: the standalone Search Append edit lane =="
    # `searchappend` pushes the distinct named stack at the end of Search only:
    # Search grows 3329 -> 3330 while the chisel tab's built/default counts stay 1294
    # (unlike `append`, which also appends a control stack to the chisel tab).
    set_edit off "built 1294 first chisel:chisel"
    read_built off
    [ "$(echo "$SEARCH" | awk '{print $3}')" = 3329 ] \
        || fail "the Search Append baseline has $(echo "$SEARCH" | awk '{print $3}') items, expected 3329"
    set_edit_search searchappend "chisel:creative search 3330 chisel 1 andesite 1"
    read_built searchappend
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    search_chisel=$(echo "$SEARCH" | awk '{print $5}')
    search_andesite=$(echo "$SEARCH" | awk '{print $7}')
    built_count=$(echo "$BUILT" | awk '{print $3}')
    tab_count=$(echo "$TAB" | awk '{print $3}')
    [ "$search_count" = "$EXPECT_SEARCH_APPEND_ASSERT" ] \
        || fail "the standalone Search append has $search_count items, expected $EXPECT_SEARCH_APPEND_ASSERT"
    [ "$search_chisel" = 1 ] || fail "searchappend changed search chisel membership: $SEARCH"
    [ "$search_andesite" = 1 ] || fail "searchappend changed search andesite membership: $SEARCH"
    [ "$built_count" = 1294 ] || fail "searchappend changed the chisel tab's built count: $BUILT"
    [ "$tab_count" = 1294 ] || fail "searchappend changed the default tab count: $TAB"
    if [ -n "$SHOT_DIR" ]; then
        ctl wait 60
        sleep 4
        mkdir -p "$SHOT_DIR"
        reply=$(ctl screenshot "$SHOT_DIR/creative-catalog-searchappend.png" 2>&1) \
            || fail "could not take the standalone Search Append frame: $reply"
        echo "  frame: $SHOT_DIR/creative-catalog-searchappend.png ($reply)"
    fi
    set_edit_search searchremove "chisel:creative search 3329 chisel 1 andesite 1"
    read_built searchremove
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    [ "$search_count" = 3329 ] || fail "searchremove left $search_count items, expected 3329"
    [ "$(echo "$BUILT" | awk '{print $3}')" = 1294 ] || fail "searchremove changed the chisel tab: $BUILT"
    set_edit off "built 1294 first chisel:chisel"
    read_built off
    search_count=$(echo "$SEARCH" | awk '{print $3}')
    built_count=$(echo "$BUILT" | awk '{print $3}')
    [ "$search_count" = 3329 ] || fail "off left Search at $search_count items, expected 3329"
    [ "$built_count" = 1294 ] || fail "off left the chisel tab at $built_count items, expected 1294"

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

    echo "== counterfactual: the gray-concrete array style's loot table drops itself =="
    setblock 36 100 -2 chisel:array/gray_concrete
    mine 36 100 -2 20
    got=$(block_id 36 100 -2)
    dropped=$(count_item chisel:array/gray_concrete)
    echo "  chisel:array/gray_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the gray-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined gray-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the green-concrete array style's loot table drops itself =="
    setblock 37 100 -2 chisel:array/green_concrete
    mine 37 100 -2 20
    got=$(block_id 37 100 -2)
    dropped=$(count_item chisel:array/green_concrete)
    echo "  chisel:array/green_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the green-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined green-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the quartz array style's loot table drops itself =="
    setblock 38 100 -2 chisel:array/quartz
    mine 38 100 -2 20
    got=$(block_id 38 100 -2)
    dropped=$(count_item chisel:array/quartz)
    echo "  chisel:array/quartz with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the quartz style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined quartz style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the red-concrete array style's loot table drops itself =="
    setblock 39 100 -2 chisel:array/red_concrete
    mine 39 100 -2 20
    got=$(block_id 39 100 -2)
    dropped=$(count_item chisel:array/red_concrete)
    echo "  chisel:array/red_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the red-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined red-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the white-concrete array style's loot table drops itself =="
    setblock 40 100 -2 chisel:array/white_concrete
    mine 40 100 -2 20
    got=$(block_id 40 100 -2)
    dropped=$(count_item chisel:array/white_concrete)
    echo "  chisel:array/white_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the white-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined white-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the yellow-concrete array style's loot table drops itself =="
    setblock 41 100 -2 chisel:array/yellow_concrete
    mine 41 100 -2 20
    got=$(block_id 41 100 -2)
    dropped=$(count_item chisel:array/yellow_concrete)
    echo "  chisel:array/yellow_concrete with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the yellow-concrete style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined yellow-concrete style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the coal-block array style's loot table drops itself =="
    setblock 42 100 -2 chisel:array/coal_block
    mine 42 100 -2 20
    got=$(block_id 42 100 -2)
    dropped=$(count_item chisel:array/coal_block)
    echo "  chisel:array/coal_block with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the coal-block style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined coal-block style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the stone array style's loot table drops itself =="
    setblock 43 100 -2 chisel:array/stone
    mine 43 100 -2 20
    got=$(block_id 43 100 -2)
    dropped=$(count_item chisel:array/stone)
    echo "  chisel:array/stone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the stone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined stone style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the sandstone array style's loot table drops itself =="
    setblock 44 100 -2 chisel:array/sandstone
    mine 44 100 -2 20
    got=$(block_id 44 100 -2)
    dropped=$(count_item chisel:array/sandstone)
    echo "  chisel:array/sandstone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the sandstone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined sandstone style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the red-sandstone array style's loot table drops itself =="
    setblock 45 100 -2 chisel:array/red_sandstone
    mine 45 100 -2 20
    got=$(block_id 45 100 -2)
    dropped=$(count_item chisel:array/red_sandstone)
    echo "  chisel:array/red_sandstone with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the red-sandstone style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined red-sandstone style dropped $dropped of itself, expected 1 (loot table)"

    echo "== counterfactual: the deepslate array style's loot table drops itself =="
    setblock 46 100 -2 chisel:array/deepslate
    mine 46 100 -2 20
    got=$(block_id 46 100 -2)
    dropped=$(count_item chisel:array/deepslate)
    echo "  chisel:array/deepslate with the pickaxe: $got (dropped $dropped)"
    [ "$got" = "minecraft:air" ] || fail "the pickaxe left $got, expected the deepslate style to be mined"
    [ "$dropped" -eq 1 ] \
        || fail "the mined deepslate style dropped $dropped of itself, expected 1 (loot table)"

fi

ctl quit >/dev/null 2>&1 || true
trap - EXIT
sleep 1
rm -rf "$SCRATCH" || true
if [ "$COUNTERFACTUAL" = 1 ]; then
    echo "PASS: (counterfactual, stone pickaxe) the block was mined and dropped one of itself, and the blackstone pillar, the nether-brick mosaic, the white-wool legacy style, the black-wool legacy style, the blue-wool legacy style, the brown-wool legacy style, the cyan-wool legacy style, the green-wool legacy style, the gray-wool legacy style, the light-blue-wool legacy style, the light-gray-wool legacy style, the lime-wool legacy style, the magenta-wool legacy style, the orange-wool legacy style, the pink-wool legacy style, the purple-wool legacy style, the red-wool legacy style, the yellow-wool legacy style, the lapis style, the diamond style and the dirt style, the acacia-planks style, the birch-planks style, the crimson-planks style and the dark-oak-planks style and the emerald-block style and the gold-block style and the jungle-planks style and the oak-planks style and the spruce-planks style and the iron-block style and the redstone style and the black-concrete style and the blue-concrete style and the brown-concrete style and the bricks style and the cobblestone style and the cyan-concrete style and the diorite style and the end_stone style and the gray-concrete style and the green-concrete style and the quartz style and the red-concrete style and the white-concrete style and the yellow-concrete style and the coal-block style and the stone style and the sandstone style and the red-sandstone style and the deepslate style dropped their own loot table entries"
else
    echo "PASS: 32 andesite variants, the blackstone pillar, the three nether-brick variants, the two white-wool variants, the two black-wool variants, the two blue-wool variants, the two brown-wool variants, the two cyan-wool variants, the two green-wool variants, the two gray-wool variants, the two light-blue-wool variants, the two light-gray-wool variants, the two lime-wool variants, the two magenta-wool variants, the two orange-wool variants and the two pink-wool variants and the two purple-wool variants and the two red-wool variants and the two yellow-wool variants and the nine lapis-block styles and the twelve dirt styles, the fourteen acacia-planks styles, the fourteen birch-planks styles, the fourteen crimson-planks styles, the fourteen dark-oak-planks styles and the fourteen emerald-block styles and the fourteen gold-block styles and the fourteen jungle-planks styles and the fourteen oak-planks styles and the fourteen spruce-planks styles and the fifteen iron-block styles and the twenty-seven redstone-block styles and the thirty-two black-concrete styles and the thirty-two blue-concrete styles and the thirty-two brown-concrete styles and the thirty-two bricks styles and the thirty-two cobblestone styles and the thirty-two cyan-concrete styles and the thirty-two diorite styles and the thirty-two end_stone styles and the thirty-two glowstone styles and the thirty-two granite styles and the thirty-two gray-concrete styles and the thirty-two green-concrete styles and the thirty-two ice styles and the thirty-two light-blue-concrete styles and the thirty-two light-gray-concrete styles and the thirty-two lime-concrete styles and the thirty-two magenta-concrete styles and the thirty-two orange-concrete styles and the thirty-two pink-concrete styles and the thirty-two prismarine styles and the thirty-two purple-concrete styles and the thirty-two purpur styles and the thirty-two quartz styles and the thirty-two red-concrete styles and the thirty-two white-concrete styles and the thirty-two yellow-concrete styles and the thirty-three coal-block styles and the thirty-five stone styles and the thirty-five sandstone styles and the thirty-five red-sandstone styles and the thirty-five deepslate styles placed and read back; the chisel converted array->braid, refused a restricted (adventure) player, wrapped zag->andesite, walked the vanilla pair, refused gravel, wrote axis=y, walked the blackstone group (blackstone->polished_blackstone->...->pillar->blackstone) without leaving its family, crafted the chisel from an iron ingot and a stick (both consumed), refused chisel:zag/blackstone, and a block put into the chisel locked the conversion to that block (andesite->panel, blackstone left alone, the lock persisted, a later block took it over), walked the nether_brick group (nether_bricks->chiseled_nether_bricks->...->mosaic->pillar->slant->nether_bricks) without leaving its family, walked the white_wool group (white_wool->legacy->llama->white_wool) leaving gravel alone, walked the black_wool group (black_wool->legacy->llama->black_wool) with white_wool still converting in its own family, walked the blue_wool group (blue_wool->legacy->llama->blue_wool) with black_wool still converting in its own family, walked the brown_wool group (brown_wool->legacy->llama->brown_wool) with blue_wool still converting in its own family, walked the cyan_wool group (cyan_wool->legacy->llama->cyan_wool) with brown_wool still converting in its own family, walked the green_wool group (green_wool->legacy->llama->green_wool) with cyan_wool still converting in its own family, walked the gray_wool group (gray_wool->legacy->llama->gray_wool) with green_wool still converting in its own family, walked the light_blue_wool group (light_blue_wool->legacy->llama->light_blue_wool) with gray_wool still converting in its own family, and walked the light_gray_wool group (light_gray_wool->legacy->llama->light_gray_wool) with light_blue_wool still converting in its own family, and walked the lime_wool group (lime_wool->legacy->llama->lime_wool) with light_gray_wool still converting in its own family, and walked the magenta_wool group (magenta_wool->legacy->llama->magenta_wool) with lime_wool still converting in its own family, and walked the orange_wool group (orange_wool->legacy->llama->orange_wool) with magenta_wool still converting in its own family, and walked the pink_wool group (pink_wool->legacy->llama->pink_wool) with orange_wool still converting in its own family, and walked the purple_wool group (purple_wool->legacy->llama->purple_wool) with pink_wool still converting in its own family, and walked the red_wool group (red_wool->legacy->llama->red_wool) with purple_wool still converting in its own family, and walked the yellow_wool group (yellow_wool->legacy->llama->yellow_wool) with red_wool still converting in its own family, and walked the lapis_block group (lapis_block->chunky->...->zelda->lapis_block) with andesite still converting in its own family, and walked the diamond_block group (diamond_block->bismuth->...->zelda->diamond_block) with andesite still converting in its own family, and walked the dirt group (dirt->bricks->...->vertical->dirt) with andesite still converting in its own family, and walked the acacia_planks group (acacia_planks->braid->...->vertical->acacia_planks) with andesite still converting in its own family, walked the birch_planks group (birch_planks->braid->...->vertical->birch_planks) with andesite still converting in its own family, walked the crimson_planks group (crimson_planks->braid->...->vertical->crimson_planks) with andesite still converting in its own family, walked the dark_oak_planks group (dark_oak_planks->braid->...->vertical->dark_oak_planks) with andesite still converting in its own family, walked the emerald_block group (emerald_block->bismuth->...->zelda->emerald_block) with andesite still converting in its own family, walked the gold_block group (gold_block->brick->...->star->gold_block) with andesite still converting in its own family, walked the jungle_planks group (jungle_planks->braid->...->vertical->jungle_planks) with andesite still converting in its own family, walked the oak_planks group (oak_planks->braid->...->vertical->oak_planks) with andesite still converting in its own family, walked the spruce_planks group (spruce_planks->braid->...->vertical->spruce_planks) with andesite still converting in its own family, walked the iron_block group (iron_block->brick->...->vents->iron_block) with andesite still converting in its own family, walked the glass group (glass->bubble->...->thin->glass) with andesite still converting in its own family, walked the redstone_block group (redstone_block->array->...->twist->redstone_block) with andesite still converting in its own family, walked the black_concrete group (black_concrete->array->...->zag->black_concrete) with redstone_block still converting in its own family, walked the blue_concrete group (blue_concrete->array->...->zag->blue_concrete) with black_concrete still converting in its own family, walked the brown_concrete group (brown_concrete->array->...->zag->brown_concrete) with blue_concrete still converting in its own family, walked the bricks group (bricks->array->...->zag->bricks) with brown_concrete still converting in its own family, walked the cobblestone group (cobblestone->array->...->zag->cobblestone) with bricks still converting in its own family, walked the cyan_concrete group (cyan_concrete->array->...->zag->cyan_concrete) with cobblestone still converting in its own family, walked the diorite group (diorite->polished_diorite->array->...->zag->diorite) with bricks still converting in its own family, walked the end_stone group (end_stone->end_stone_bricks->array->...->zag->end_stone) with bricks still converting in its own family, walked the glowstone group (glowstone->array->...->twist->glowstone) with bricks still converting in its own family, walked the granite group (granite->polished_granite->array->...->zag->granite) with bricks still converting in its own family, and walked the gray_concrete group (gray_concrete->array->...->zag->gray_concrete) with bricks still converting in its own family, and walked the green_concrete group (green_concrete->array->...->zag->green_concrete) with gray_concrete still converting in its own family, and walked the ice group (ice->array->...->zag->ice) with diorite still converting in its own family, and walked the light_blue_concrete group (light_blue_concrete->array->...->zag->light_blue_concrete) with ice still converting in its own family, and walked the light_gray_concrete group (light_gray_concrete->array->...->zag->light_gray_concrete) with light_blue_concrete still converting in its own family, and walked the lime_concrete group (lime_concrete->array->...->zag->lime_concrete) with light_gray_concrete still converting in its own family, and walked the magenta_concrete group (magenta_concrete->array->...->zag->magenta_concrete) with lime_concrete still converting in its own family, and walked the pink_concrete group (pink_concrete->array->...->zag->pink_concrete) with orange_concrete still converting in its own family, and walked the prismarine group (prismarine->array->...->zag->prismarine) with pink_concrete still converting in its own family, and walked the purple_concrete group (purple_concrete->array->...->zag->purple_concrete) with prismarine still converting in its own family, and walked the purpur group (purpur_block->purpur_pillar->array->...->zag->purpur_block) with purple_concrete still converting in its own family, and walked the quartz group (quartz_block->chiseled_quartz_block->quartz_bricks->quartz_pillar->smooth_quartz->array->...->zag->quartz_block) with purpur still converting in its own family, and walked the red_concrete group (red_concrete->array->...->zag->red_concrete) with quartz still converting in its own family, and walked the white_concrete group (white_concrete->array->...->zag->white_concrete) with quartz still converting in its own family, and walked the yellow_concrete group (yellow_concrete->array->...->zag->yellow_concrete) with quartz still converting in its own family, and walked the coal_block group (coal_block->array->...->zag->coal_block) with quartz still converting in its own family, and walked the stone group (stone->smooth_stone->stone_bricks->chiseled_stone_bricks->cracked_stone_bricks->mossy_stone_bricks->array->...->zag->stone) with quartz still converting in its own family, and walked the sandstone group (sandstone->chiseled_sandstone->cut_sandstone->smooth_sandstone->array->...->zag->sandstone) with quartz still converting in its own family, and walked the red_sandstone group (red_sandstone->chiseled_red_sandstone->cut_red_sandstone->smooth_red_sandstone->array->...->zag->red_sandstone) with quartz still converting in its own family, and walked the deepslate group (deepslate->polished_deepslate->deepslate_bricks->cracked_deepslate_bricks->deepslate_tiles->cracked_deepslate_tiles->chiseled_deepslate->array->...->zag->deepslate) with quartz still converting in its own family; the chisel phases mined and dropped nothing; the glass loot table dropped nothing from a plain pickaxe and the style from a silk-touch one, the glowstone loot table dropped dust (not the block) from a plain pickaxe and the style from a silk-touch one, the ice loot table melted into water and dropped nothing from a plain pickaxe, and the style from a silk-touch one; the tool tags proved: a dirt style in mineable/shovel mined by a wooden shovel, an iron-block style kept from a wooden pickaxe by needs_stone_tool and dropped by a stone one, a diamond-block style kept from a stone pickaxe by needs_iron_tool and dropped by an iron one, and c:glass_blocks readable for a glass style and absent for the one style the jar omits; a conversion played the chisel's own chisel:chisel_sound (heard +1) and a refused dig played none, and the creative catalog read back through the mod's own /chisel creativetabs command (the chisel tab listed with the carried file's item count and head/second/tail, its built copy identical, tabs_showing listing it for the chisel but not for flint, and the Search list carrying the chisel and the andesite array, and the creative-tab edit lane inserting before and after and removing one item behind /chisel creativetabedit with the default tab unchanged)"
fi
echo "EXIT:0"
