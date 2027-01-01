#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# -gt 1 || ( $# == 1 && "$1" != --bundles-only && "$1" != --parallel ) ]]; then
    echo "Usage: bash Mac/test.sh [--bundles-only|--parallel]" >&2
    exit 2
fi
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for name in Stillwick.app Stillwick.saver; do
    codesign --verify --strict "Build/$name"
    for media in sky.jpg Skygarden.mp4 West.jpg West.mp4 East.jpg East.mp4; do
        cmp "Motion/$media" "Build/$name/Contents/Resources/$media"
    done
    for source in Motion/villagers/{smith/Smith,calico/Calico}.{json,png} \
        Motion/seasons/plates/Season-{Skygarden,West,East}-{spring,summer,autumn,winter}.png \
        Motion/seasons/Night{Crickets,Cicadas,Water}.wav Motion/foley/PostOffice.wav \
        Motion/families/Neck.json \
        Motion/cart/{Family-mender,Cart}.{json,png} \
        Motion/post/Family-post-*.{json,png} \
        Motion/places/Family-place-*.{json,png} \
        Motion/stories/Hall.png Motion/stories/Family-story-*.{json,png} \
        Motion/production/Family-{sower,reaper,miller,tailor,embroiderer,apron,joiner}.{json,png} \
        Motion/families/Successor-baker-{road,shop,prepare,action,finish,social,salon}.{json,png} \
        Motion/families/Family-{child,youth,successor,elder,adult,retired,girl,maiden,woman,grandad,florist,carpenter,doctor,teacher,clockmaker,musician,parent,father,bride,groom}.{json,png} \
        Motion/neighbours/Neighbour-fisher-river.{json,png} \
        Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,child,merchant,tea}-social.{json,png} \
        Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,tea}-salon.{json,png} \
        Motion/neighbours/Neighbour-{baker,fruit,post,elder,child,merchant,tea}-{prepare,action,finish}.{json,png} \
        Motion/neighbours/Neighbour-{baker,fruit,post,merchant,tea}-station.{json,png} \
        Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,child,merchant,tea}-{road,shop}.{json,png}; do
        cmp "$source" "Build/$name/Contents/Resources/${source##*/}"
    done
    for media in Apprentice.png Hair.png Head.png Steps.png StepsStone.png Delivery.json MarketMask.png BridgeMask.png Loaves.png; do
        cmp "Motion/residents/$media" "Build/$name/Contents/Resources/$media"
    done
done
for worker in infer dialogue forecast civic policy policy_stress research_grid review; do
    cmp "Mac/Language/$worker.py" "Build/Stillwick.app/Contents/Resources/Language/$worker.py"
done
[[ ! -e Build/Stillwick.saver/Contents/Resources/Language ]]
case "${STILLWICK_TEST_LLM:-}" in
    "") ;;
    8|14) export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py" ;;
    *) echo "Set STILLWICK_TEST_LLM to 8 or 14" >&2; exit 2 ;;
esac
cmp Build/Stillwick.{app,saver}/Contents/Resources/Resting.poses
cmp Build/Stillwick.{app,saver}/Contents/Resources/Resting.cells
diff -qr Build/Stillwick.{app,saver}/Contents/Resources/MotionPages
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization)
"${swift[@]}" Mac/Recovery/PairHost.swift -o "$tmp/pair"
"$tmp/pair" test
bash -n Mac/Recovery/stage.sh
bash -n Mac/Recovery/StageChecks.sh
bash Mac/Tests/ReleaseChecks.sh
"${swift[@]}" Mac/Shared/PowerPolicy.swift Mac/Desktop/DesktopPolicy.swift \
    Mac/Tests/DesktopPolicyTests.swift -o "$tmp/policy"
"$tmp/policy"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/Tests/StreetPanelTests.swift -o "$tmp/layout"
"$tmp/layout"
"${swift[@]}" Mac/Resident/WalkClock.swift Mac/Tests/WalkClockTests.swift -o "$tmp/clock"
"$tmp/clock"
"${swift[@]}" Mac/Resident/*.swift Mac/Tests/DeliveryTests.swift -o "$tmp/delivery"
"$tmp/delivery" "$PWD/Build/Stillwick.app"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/Tests/MediaTests.swift -o "$tmp/media"
"$tmp/media" "$PWD/Build/Stillwick.app"
"${swift[@]}" -framework ScreenSaver -framework AppKit -framework AVFoundation \
    Mac/Tests/SaverSmoke.swift -o "$tmp/smoke"
"$tmp/smoke" "$PWD/Build/Stillwick.saver"
"${swift[@]}" Mac/Saver/VillageScroll.swift Mac/Tests/Stage07/ScrollTests.swift -o "$tmp/scroll"
"$tmp/scroll" "$PWD/Build/Stillwick.saver"

if [[ ${1:-} == --bundles-only ]]; then
    echo "Both signed bundles passed the resource and playback checks."
    exit 0
fi

engine=(Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift)

test_early_village() {
"${swift[@]}" Mac/Village/VillageClock.swift Mac/Playback/MovieProgress.swift \
    Mac/Tests/Stage05/MovieProgressTests.swift -o "$tmp/movie-progress"
"$tmp/movie-progress"
for suite in Engine Visibility ChangingStreets LongReplay; do
    "${swift[@]}" "${engine[@]}" "Mac/Tests/Stage05/${suite}Tests.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
for suite in File Handoff Owner Recovery Renewal Repeat; do
    "${swift[@]}" "${engine[@]}" Mac/Transport/*.swift "Mac/Tests/Stage05/${suite}Tests.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
"${swift[@]}" "${engine[@]}" Mac/Transport/*.swift Mac/Shared/PowerPolicy.swift Mac/Desktop/DesktopEvents.swift \
    Mac/Shared/InputAge.swift Mac/Playback/{PanelBatch,SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift \
    Mac/Tests/Stage05/PanelBatchTests.swift -o "$tmp/panels"
"$tmp/panels"
"${swift[@]}" "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/LiveReplyRelay.swift Mac/Tests/Stage05/ReplyTests.swift -o "$tmp/replies"
"$tmp/replies"
"${swift[@]}" Mac/Resident/Delivery.swift Mac/Shared/StreetPanel.swift Mac/Routes/*.swift \
    Mac/Tests/RouteTests.swift -o "$tmp/routes"
"$tmp/routes" "$PWD/Motion/residents/Delivery.json"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Tests/Stage05/ContinuityTests.swift -o "$tmp/continuity"
"$tmp/continuity" "$PWD/Motion/residents/Delivery.json"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Tests/Stage05/{Atlas,Scene}Tests.swift -o "$tmp/scenes"
"$tmp/scenes" "$PWD/Build/Stillwick.app"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Tests/Stage05/{Motion,MotionPlan,SmithPage,SmithLoading,Margin,GestureSheet,CalicoPage}Tests.swift -o "$tmp/motion"
"$tmp/motion" "$PWD/Build/Stillwick.app" "$PWD/Build/Stillwick.app/Contents/Resources/MotionPages"

"${swift[@]}" "${engine[@]}" Mac/Tests/Stage06/Economy*.swift -o "$tmp/economy"
"$tmp/economy"
for suite in Day Neighbour; do
    "${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/"$suite"*.swift -o "$tmp/$suite"
    if [[ "$suite" == Day ]]; then "$tmp/$suite"; else "$tmp/$suite" "$PWD/Build/Stillwick.app"; fi
done

"${swift[@]}" -O Mac/Village/Tea{Ranker,Weights}.swift Mac/Tests/Stage07/Ranker*.swift -o "$tmp/ranker"
"$tmp/ranker"
"${swift[@]}" "${engine[@]}" Mac/Tests/Stage07/HistoryTests.swift -o "$tmp/history"
"$tmp/history"
for suite in Decision InvitationRelay; do
    "${swift[@]}" "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
        Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage07/GuestComparison.swift \
        Mac/Tests/Stage08/VisitTests.swift "Mac/Tests/Stage07/${suite}Tests.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
}

test_generations() {
"${swift[@]}" -O Mac/Village/Generations/*.swift Mac/Tests/Stage08/Lineage*.swift -o "$tmp/lineage"
"$tmp/lineage"
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage08/CalendarTests.swift -o "$tmp/calendar"
"$tmp/calendar" --all
"${swift[@]}" "${engine[@]}" Mac/Tests/Stage08/Register*.swift -o "$tmp/register"
"$tmp/register"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift Mac/Tests/Stage08/FamilyVisual*.swift -o "$tmp/families"
"$tmp/families" "$PWD/Build/Stillwick.app"
}

test_seasons_to_post() {
"${swift[@]}" "${engine[@]}" Mac/Tests/Stage09/SeasonLife*.swift -o "$tmp/seasons"
"$tmp/seasons"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage09/SeasonScene*.swift -o "$tmp/weather"
"$tmp/weather" "$PWD/Build/Stillwick.app"
"${swift[@]}" Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift Mac/Playback/TeaWorker.swift \
    Mac/Transport/VillageStore.swift Mac/App/Journal*.swift Mac/Tests/Stage09/Journal*.swift -o "$tmp/journal"
"$tmp/journal"
"${swift[@]}" -D NIGHT_TEST Mac/Playback/Night*.swift Mac/Tests/Stage09/Night*.swift -o "$tmp/night"
"$tmp/night" "$PWD/Motion"

"${swift[@]}" "${engine[@]}" Mac/Tests/Stage10/Supply*.swift -o "$tmp/supply"
"$tmp/supply"
"${swift[@]}" "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage10/Help*.swift -o "$tmp/help"
"$tmp/help"
for suite in Cart Production; do
    "${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Tests/Stage06/ReviewTarget.swift Mac/Tests/Stage10/ProvisionVisual.swift Mac/Tests/Stage10/"$suite"*.swift -o "$tmp/$suite"
    "$tmp/$suite" "$PWD/Build/Stillwick.app"
done

# Stage 11 shares the existing transport and clock. Run the on-device
# choice through two processes, with an isolated ledger and no UI.
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage11/House*.swift -o "$tmp/house"
"$tmp/house"
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage11/Social*.swift -o "$tmp/stories"
"$tmp/stories"
if [[ -n "${STILLWICK_STAGE10_SNAPSHOT:-}" ]]; then
    "$tmp/stories" "$STILLWICK_STAGE10_SNAPSHOT"
fi
"${swift[@]}" Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift Mac/Playback/TeaWorker.swift \
    Mac/Transport/VillageStore.swift Mac/App/Journal*.swift Mac/Tests/Stage11/Journal*.swift -o "$tmp/profiles"
"$tmp/profiles"

for suite in Domestic StoryVisual Passenger; do
    "${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift Mac/Tests/Stage11/"$suite"*.swift -o "$tmp/$suite"
    if [[ "$suite" == Passenger ]]; then
        "$tmp/$suite"
    else
        "$tmp/$suite" "$PWD/Build/Stillwick.app"
    fi
done

# Stage 12. Use only a standalone Stage 11 SQLite backup for the optional
# year-long upgrade replay. The writer runs against a new temporary copy.
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage12/Morning*.swift -o "$tmp/morning"
"$tmp/morning"
if [[ -n "${STILLWICK_STAGE11_SNAPSHOT:-}" ]]; then
    "$tmp/morning" "$STILLWICK_STAGE11_SNAPSHOT"
fi
"${swift[@]}" -O "${engine[@]}" Mac/Shared/PostAmbience.swift Mac/Playback/Night*.swift \
    Mac/Tests/OfflineTap.swift Mac/Tests/Stage12/{PostShots,Foley*}.swift -o "$tmp/foley"
"$tmp/foley" "$PWD/Motion/foley"
"${swift[@]}" Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift Mac/Playback/TeaWorker.swift \
    Mac/Transport/VillageStore.swift Mac/App/Journal*.swift Mac/Tests/Stage12/Journal*.swift -o "$tmp/post-office"
"$tmp/post-office"
for suite in PostVisual Sky; do
    "${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift Mac/Tests/Stage12/PostShots.swift Mac/Tests/Stage12/"$suite"*.swift -o "$tmp/$suite"
    if [[ "$suite" == Sky ]]; then "$tmp/$suite"; else "$tmp/$suite" "$PWD/Build/Stillwick.app"; fi
done
}

test_planning() {
# Stage 13. Replay the family register on a disposable copy only.
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage13/Civic*.swift -o "$tmp/civic"
"$tmp/civic"
if [[ -n "${STILLWICK_STAGE12_SNAPSHOT:-}" ]]; then
    "$tmp/civic" "$STILLWICK_STAGE12_SNAPSHOT"
fi
"${swift[@]}" -O "${engine[@]}" Mac/Shared/PostAmbience.swift Mac/Playback/Night*.swift \
    Mac/Tests/OfflineTap.swift Mac/Tests/Stage13/{CraftShots,Sound*}.swift -o "$tmp/place-sounds"
"$tmp/place-sounds" "$PWD/Motion/foley"
"${swift[@]}" -O Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes,Transport}/*.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/App/Journal*.swift \
    Mac/Saver/{VillageScroll,Feed*}.swift Mac/Tests/Stage13/Feed*.swift -o "$tmp/feed"
"$tmp/feed"
for suite in Landmark Craft; do
    "${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift Mac/Tests/Stage13/"$suite"*.swift -o "$tmp/$suite"
    if [[ "$suite" == Landmark ]]; then "$tmp/$suite"; else "$tmp/$suite" "$PWD/Build/Stillwick.app"; fi
done
"${swift[@]}" Mac/Transport/SaverOverlays.swift Mac/App/VillageOverlayMenu.swift \
    Mac/Tests/Stage13/OverlayMenuTests.swift -o "$tmp/overlay-menu"
"$tmp/overlay-menu"

# Stage 14. Assess complete forecast rounds on disposable village values.
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage14/ForecastTests.swift -o "$tmp/forecasts"
"$tmp/forecasts"
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage14/PlanningRelay.swift -o "$tmp/planning-relay"
"$tmp/planning-relay"

# Stage 15. Private minds, four-season planning, and the overnight forecast.
for suite in MindCore Strategy; do
    "${swift[@]}" -O "${engine[@]}" "Mac/Tests/Stage15/${suite}Tests.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Tests/Stage15/OutlookTests.swift -o "$tmp/outlook"
"$tmp/outlook"
if [[ -n "${STILLWICK_STAGE14_SNAPSHOT:-}" ]]; then
    "$tmp/outlook" "$STILLWICK_STAGE14_SNAPSHOT/Village.sqlite"
fi

# Live meter, with an optional physical Metal trial on AC.
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage15/ProgressTests.swift -o "$tmp/progress"
"$tmp/progress"
"${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Tests/Stage15/MeterTests.swift -o "$tmp/meter"
"$tmp/meter"
if [[ "${STILLWICK_TEST_GPU:-}" == 1 ]]; then
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage15/GPUIntentTests.swift -o "$tmp/gpu-intent"
    "$tmp/gpu-intent"
fi

# Stage 16. No weights, downloads or live data required for the normal run.
for suite in ThoughtTests PlanReplay LanguageFailures; do
    "${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift "Mac/Tests/Stage16/$suite.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
if [[ "${STILLWICK_TEST_GPU:-}" == 1 ]]; then
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage16/MetalStrategyTests.swift -o "$tmp/metal-strategy"
    "$tmp/metal-strategy"
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage16/LanguageTrial.swift -o "$tmp/language"
    # The two-process relay owns the gallery proof, including GPU packets.
    env -u STILLWICK_LANGUAGE_PROOF "$tmp/language"
fi
}

test_later_stages() {
# Stage 17. Personal judgements, reliable projection and rolling inference time.
bash Mac/Tests/Stage17/check.sh
bash Mac/Tests/Stage18/check.sh
bash Mac/Tests/Stage19/check.sh
bash Mac/Tests/Stage20/check.sh
bash Mac/Tests/Stage20/CivicJournal.sh
bash Mac/Tests/Stage20/Gathering.sh Build/Stillwick.app --stills
bash Mac/Tests/Stage21/check.sh
bash Mac/Tests/Stage21/Community.sh
bash Mac/Tests/Stage22/check.sh
bash Mac/Tests/Stage22/Community.sh
bash Mac/Tests/Stage23/check.sh
bash Mac/Tests/Stage23/Journal.sh
bash Mac/Tests/Stage23/Fieldwork.sh Build/Stillwick.app --stills
}

. Mac/Tests/RunGroups.sh
