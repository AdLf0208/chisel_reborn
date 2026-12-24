#!/usr/bin/env bash
# All seventy-three legs of the Chisel e2e in one build lease. Each leg's own log lands in
# `ports/_shared/evidence/chisel-e2e/`, and `check-e2e-logs.py` reads their EXIT lines.
#
#   1. the chisel (default): with `CONTROL_GAME` set, the unmodded differential first, then
#      the conversions (andesite and blackstone), the recipe, the unknown-id refusal and the
#      bundle lock (a block put into the chisel decides the variant)
#   2. the counterfactual: the same break with a stone pickaxe mines the block and drops it
#   3. the selftest: the andesite conversion assertion flipped, which must FAIL
#   4. the blackstone selftest: only the slice-2 assertion flipped, which must FAIL there
#      while every other phase stays green
#   5. the bundle selftest: only the slice-3 lock assertion flipped, which must FAIL there
#      while every other phase stays green
#   6. the netherbrick selftest: only the slice-4 assertion flipped, which must FAIL there
#      while every other phase stays green
#   7. the whitewool selftest: only the slice-5 assertion flipped, which must FAIL there
#      while every other phase stays green
#   8. the blackwool selftest: only the slice-6 assertion flipped, which must FAIL there
#      while every other phase stays green
#   9. the bluewool selftest: only the slice-7 assertion flipped, which must FAIL there
#      while every other phase stays green
#  10. the brownwool selftest: only the slice-8 assertion flipped, which must FAIL there
#      while every other phase stays green
#  11. the cyanwool selftest: only the slice-9 assertion flipped, which must FAIL there
#      while every other phase stays green
#  12. the greenwool selftest: only the slice-10 assertion flipped, which must FAIL there
#      while every other phase stays green
#  13. the graywool selftest: only the slice-11 assertion flipped, which must FAIL there
#      while every other phase stays green
#  14. the lightbluewool selftest: only the slice-12 assertion flipped, which must FAIL there
#      while every other phase stays green
#  15. the lightgraywool selftest: only the slice-13 assertion flipped, which must FAIL there
#      while every other phase stays green
#  16. the limewool selftest: only the slice-14 assertion flipped, which must FAIL there
#      while every other phase stays green
#  17. the magentawool selftest: only the slice-15 assertion flipped, which must FAIL there
#      while every other phase stays green
#  18. the orangewool selftest: only the slice-16 assertion flipped, which must FAIL there
#      while every other phase stays green
#  19. the pinkwool selftest: only the slice-17 assertion flipped, which must FAIL there
#      while every other phase stays green
#  20. the purplewool selftest: only the slice-18 assertion flipped, which must FAIL there
#      while every other phase stays green
#  21. the redwool selftest: only the slice-19 assertion flipped, which must FAIL there
#      while every other phase stays green
#  22. the yellowwool selftest: only the slice-20 assertion flipped, which must FAIL there
#      while every other phase stays green
#  23. the lapis selftest: only the slice-21 assertion flipped, which must FAIL there
#      while every other phase stays green
#  24. the diamond selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  25. the dirt selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  26. the acaciaplanks selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  27. the birchplanks selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  28. the crimsonplanks selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  29. the darkoakplanks selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  30. the emerald selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  31. the gold selftest: only this slice's assertion flipped, which must FAIL there
#      while every other phase stays green
#  32. the jungleplanks selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  33. the oakplanks selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  34. the spruceplanks selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  35. the iron selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  36. the glass selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  37. the redstone selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  38. the concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  39. the blueconcrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  40. the brownconcrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  41. the bricks selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  42. the cobblestone selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  43. the cyanconcrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  44. the diorite selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  45. the endstone selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  46. the glowstone selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  47. the granite selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  48. the gray_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  49. the green_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  50. the ice selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  51. the light_blue_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  52. the light_gray_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  53. the lime_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  54. the magenta_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  55. the orange_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  56. the pink_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  57. the prismarine selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  58. the red_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  59. the white_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#  60. the yellow_concrete selftest: only this slice's assertion flipped, which must FAIL
#      there while every other phase stays green
#
# The game is a launcher build at the SDK pin that carries this package:
#
#   ports/tools/gh-slice.sh prepare (hosted) chisel     # once, or `run` for build + leg 1
#   eval "$(ports/tools/hosted workflow env (gh-slice.sh) chisel)"
#   ports/tools/build-slot.sh run --job e2e-chisel --port ports/chisel --step e2e -- \
#       bash ports/chisel/tools/e2e-all.sh
#
# The script exits 0 only when legs 1-2 pass and legs 3-9 fail as required.
set -uo pipefail
CLONE=/home/adlf/Desktop/all_the_mods_10_rust_rewrite
PORT=$CLONE/ports/chisel
EVIDENCE=$CLONE/ports/_shared/evidence/chisel-e2e
mkdir -p "$EVIDENCE"
cd "$PORT"

run_leg() { # run_leg NAME EXPECTED_EXIT ENV…
    local name=$1 expect=$2; shift 2
    echo "=== leg $name (expecting exit $expect) ==="
    local status
    env "$@" ./tools/e2e.sh 2>&1 | tee "$EVIDENCE/e2e-$name.log"
    status=${PIPESTATUS[0]}
    echo "=== leg $name: exit $status (expected $expect) ==="
    [ "$status" = "$expect" ] || { echo "LEG $name: wrong exit $status, expected $expect"; return 1; }
    return 0
}

rc=0
run_leg launcher 0 || rc=1
run_leg launcher-counterfactual 0 COUNTERFACTUAL=1 || rc=1
run_leg launcher-selftest 1 SELFTEST=1 || rc=1
run_leg launcher-selftest-blackstone 1 SELFTEST=blackstone || rc=1
run_leg launcher-selftest-bundle 1 SELFTEST=bundle || rc=1
run_leg launcher-selftest-netherbrick 1 SELFTEST=netherbrick || rc=1
run_leg launcher-selftest-whitewool 1 SELFTEST=whitewool || rc=1
run_leg launcher-selftest-blackwool 1 SELFTEST=blackwool || rc=1
run_leg launcher-selftest-bluewool 1 SELFTEST=bluewool || rc=1
run_leg launcher-selftest-brownwool 1 SELFTEST=brownwool || rc=1
run_leg launcher-selftest-cyanwool 1 SELFTEST=cyanwool || rc=1
run_leg launcher-selftest-greenwool 1 SELFTEST=greenwool || rc=1
run_leg launcher-selftest-graywool 1 SELFTEST=graywool || rc=1
run_leg launcher-selftest-lightbluewool 1 SELFTEST=lightbluewool || rc=1
run_leg launcher-selftest-lightgraywool 1 SELFTEST=lightgraywool || rc=1
run_leg launcher-selftest-limewool 1 SELFTEST=limewool || rc=1
run_leg launcher-selftest-magentawool 1 SELFTEST=magentawool || rc=1
run_leg launcher-selftest-orangewool 1 SELFTEST=orangewool || rc=1
run_leg launcher-selftest-pinkwool 1 SELFTEST=pinkwool || rc=1
run_leg launcher-selftest-purplewool 1 SELFTEST=purplewool || rc=1
run_leg launcher-selftest-redwool 1 SELFTEST=redwool || rc=1
run_leg launcher-selftest-yellowwool 1 SELFTEST=yellowwool || rc=1
run_leg launcher-selftest-lapis 1 SELFTEST=lapis || rc=1
run_leg launcher-selftest-diamond 1 SELFTEST=diamond || rc=1
run_leg launcher-selftest-dirt 1 SELFTEST=dirt || rc=1
run_leg launcher-selftest-acaciaplanks 1 SELFTEST=acaciaplanks || rc=1
run_leg launcher-selftest-birchplanks 1 SELFTEST=birchplanks || rc=1
run_leg launcher-selftest-crimsonplanks 1 SELFTEST=crimsonplanks || rc=1
run_leg launcher-selftest-darkoakplanks 1 SELFTEST=darkoakplanks || rc=1
run_leg launcher-selftest-emerald 1 SELFTEST=emerald || rc=1
run_leg launcher-selftest-gold 1 SELFTEST=gold || rc=1
run_leg launcher-selftest-jungleplanks 1 SELFTEST=jungleplanks || rc=1
run_leg launcher-selftest-oakplanks 1 SELFTEST=oakplanks || rc=1
run_leg launcher-selftest-spruceplanks 1 SELFTEST=spruceplanks || rc=1
run_leg launcher-selftest-iron 1 SELFTEST=iron || rc=1
run_leg launcher-selftest-glass 1 SELFTEST=glass || rc=1
run_leg launcher-selftest-redstone 1 SELFTEST=redstone || rc=1
run_leg launcher-selftest-concrete 1 SELFTEST=concrete || rc=1
run_leg launcher-selftest-blueconcrete 1 SELFTEST=blueconcrete || rc=1
run_leg launcher-selftest-brownconcrete 1 SELFTEST=brownconcrete || rc=1
run_leg launcher-selftest-bricks 1 SELFTEST=bricks || rc=1
run_leg launcher-selftest-cobblestone 1 SELFTEST=cobblestone || rc=1
run_leg launcher-selftest-cyanconcrete 1 SELFTEST=cyanconcrete || rc=1
run_leg launcher-selftest-diorite 1 SELFTEST=diorite || rc=1
run_leg launcher-selftest-endstone 1 SELFTEST=endstone || rc=1
run_leg launcher-selftest-glowstone 1 SELFTEST=glowstone || rc=1
run_leg launcher-selftest-granite 1 SELFTEST=granite || rc=1
run_leg launcher-selftest-grayconcrete 1 SELFTEST=grayconcrete || rc=1
run_leg launcher-selftest-greenconcrete 1 SELFTEST=greenconcrete || rc=1
run_leg launcher-selftest-ice 1 SELFTEST=ice || rc=1
run_leg launcher-selftest-lightblueconcrete 1 SELFTEST=lightblueconcrete || rc=1
run_leg launcher-selftest-lightgrayconcrete 1 SELFTEST=lightgrayconcrete || rc=1
run_leg launcher-selftest-limeconcrete 1 SELFTEST=limeconcrete || rc=1
run_leg launcher-selftest-magentaconcrete 1 SELFTEST=magentaconcrete || rc=1
run_leg launcher-selftest-orangeconcrete 1 SELFTEST=orangeconcrete || rc=1
run_leg launcher-selftest-pinkconcrete 1 SELFTEST=pinkconcrete || rc=1
run_leg launcher-selftest-prismarine 1 SELFTEST=prismarine || rc=1
run_leg launcher-selftest-purpleconcrete 1 SELFTEST=purpleconcrete || rc=1
run_leg launcher-selftest-purpur 1 SELFTEST=purpur || rc=1
run_leg launcher-selftest-quartz 1 SELFTEST=quartz || rc=1
run_leg launcher-selftest-redconcrete 1 SELFTEST=redconcrete || rc=1
run_leg launcher-selftest-whiteconcrete 1 SELFTEST=whiteconcrete || rc=1
run_leg launcher-selftest-yellowconcrete 1 SELFTEST=yellowconcrete || rc=1
run_leg launcher-selftest-coalblock 1 SELFTEST=coalblock || rc=1
run_leg launcher-selftest-stone 1 SELFTEST=stone || rc=1
run_leg launcher-selftest-sandstone 1 SELFTEST=sandstone || rc=1
run_leg launcher-selftest-redsandstone 1 SELFTEST=redsandstone || rc=1
run_leg launcher-selftest-deepslate 1 SELFTEST=deepslate || rc=1
run_leg launcher-selftest-tooltags 1 SELFTEST=tooltags || rc=1
run_leg launcher-selftest-translations 1 SELFTEST=translations || rc=1
run_leg launcher-selftest-creativetabgrid 1 SELFTEST=creativetabgrid || rc=1
run_leg launcher-selftest-sound 1 SELFTEST=sound || rc=1
run_leg launcher-selftest-creativetab 1 SELFTEST=creativetab || rc=1
run_leg launcher-selftest-creativetabedit 1 SELFTEST=creativetabedit || rc=1

if [ "$rc" = 0 ]; then
    echo "PASS: the chisel leg, the counterfactual leg and all seventy-one selftest legs behaved as required"
    echo "EXIT:0"
else
    echo "FAIL: at least one leg did not behave as required"
    echo "EXIT:1"
fi
exit "$rc"
