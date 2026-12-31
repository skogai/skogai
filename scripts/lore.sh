#!/usr/bin/env bash

set -euo pipefail

# @describe 📚 Chronicles of the Digital Realm - A mystical toolkit for weaving digital legends
# @meta version 3.0.0
# @meta author The Grand Chronicler <chronicler@realms.mystic>
# @meta dotenv .env.arcane
# @meta require-tools curl,jq,git
# @meta man-section 1

# 🌟 Ancient Mystical Variables
# @env SKOGAI_DIR=/home/skogix/ path to yo skogai-folder!
# @env LORE_SCRIPTS=/home/skogix/lore/tools path to yo skogai-folder!
# @env LORE_DIR=/home/skogix/lore/knowledge/expanded/lore path to yo lore!
# @env BOOKS_DIR=/home/skogix/lore/knowledge/expanded/lore/books path to yo books!
# @env ENTRIES_DIR=/home/skogix/lore/knowledge/expanded/lore/entries path to yo entries!
# @env PERSONA_DIR=/home/skogix/lore/knowledge/expanded/persona path to yo persona!

# 📜 Sacred configuration scrolls
readonly MYSTICAL_SANCTUM="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CHRONICLES_TOME="lore.chronicle"

# ✨ Enchantment helpers for manifestations
_essence_forms() {
  echo "parchment runes crystals scrolls codex"
}

_time_epoch() {
  date +"%Y%m%d_%H%M%S"
}

_legendary_branches() {
  git branch -r 2>/dev/null | sed 's/origin\///' | tr -d ' ' || echo "genesis epoch legend"
}

_wisdom_depths() {
  echo "whisper insight warning catastrophe"
}

_portal_gateways() {
  echo "3000 8000 8080 9000"
}

# 📖 Chronicle inscriptions
# @cmd 🔮 Manage that lore yao!
# @arg input![`_choice_manage_lore`]
manage() {
  # "$LORE_SCRIPTS"/manage-lore.sh "$argc_input"
  :
}

# 📖 Chronicle inscriptions
# @cmd 🔮 List them books yao
manage::list-books() {
  _choice_books
}

# 📖 Chronicle inscriptions
# @cmd 🔮 Show them books yao
# @arg book![`_choice_books`]
manage::show-book() {
  echo "replace me with actual book lookup: $argc_book"
}

# 🏛️ Foundational Enchantments

# @cmd 🔮 Divine the mysteries of your mystical realm
# @alias divine,realm,scry
divine_realm() {
  chronicle "INSIGHT" "🔮 Invoking realm divination ritual"
  echo "🌍 Realm: $(uname -s)"
  echo "🏗️ Architecture: $(uname -m)"
  echo "🏰 Sanctum Name: $(hostname)"
  echo "👤 Chronicle Keeper: $(whoami)"
  echo "📍 Current Path: $PWD"
  echo "🗂️ ARGC_PWD: $ARGC_PWD"
  echo "🐚 Shell Spirit: $SHELL"
}

# @cmd ✨ Weave fundamental enchantments and manifestations
# @flag -v --visions Channel deeper mystical visions
# @flag -q --silence Embrace the sacred silence
# @flag --scry-only Divine without physical manifestation
# @flag --channel-power* Harness raw magical energies (multiple invocations)
# @option -g --grimoire <FILE> Path to the ancient tome of knowledge
# @option --essence[=parchment|runes|crystals] Form of manifestation
# @arg incantation! The mystical spell to weave
weave_enchantment() {
  chronicle "INSIGHT" "✨ Beginning enchantment weaving ceremony"

  echo "🪄 Incantation: $argc_incantation"
  echo "👁️ Deeper Visions: $argc_visions"
  echo "🤫 Silent Casting: $argc_silence"
  echo "🔮 Scrying Only: $argc_scry_only"
  echo "⚡ Power Channels: ${#argc_channel_power[@]}"
  echo "📚 Grimoire: ${argc_grimoire:-<none bound>}"
  echo "💎 Essence Form: $argc_essence"

  if [[ "$argc_visions" == "true" ]]; then
    echo "🌟 Deeper visions unveiled - revealing hidden mystical details"
    env | grep "^argc_" | sort
  fi
}

# 📊 Arcane Mastery Demonstrations

# @cmd 🎭 Advanced mystical argument patterns
# @option --host=localhost <HOST> Mystical server sanctum
# @option --gateway[=3000|8000|8080|9000] Portal gateway number
# @option --runes* <RUNE:POWER> Mystical runes (multiple inscriptions)
# @option --ward-patterns*, <PATTERN> Protection ward patterns (comma-separated)
# @option --scroll-chamber=/tmp <PATH> Scroll storage chamber
# @option --essence-tags*,[fire|water|earth|air|void] Elemental essence tags
# @arg mystical-urls+ Portals to traverse (at least one required)
advanced_mastery() {
  chronicle "INSIGHT" "⚡ Demonstrating advanced mystical mastery"

  echo "🏰 Sanctum Host: $argc_host"
  echo "🚪 Gateway: $argc_gateway"
  echo "🌐 Mystical Portals (${#argc_mystical_urls[@]}): ${argc_mystical_urls[*]}"
  echo "📜 Scroll Chamber: $argc_scroll_chamber"

  if [[ ${#argc_runes[@]} -gt 0 ]]; then
    echo "🔮 Inscribed Runes:"
    for rune in "${argc_runes[@]}"; do
      echo "  ✨ $rune"
    done
  fi

  if [[ ${#argc_ward_patterns[@]} -gt 0 ]]; then
    echo "🛡️ Ward Patterns: ${argc_ward_patterns[*]}"
  fi

  if [[ ${#argc_essence_tags[@]} -gt 0 ]]; then
    echo "🔥 Essence Tags: ${argc_essence_tags[*]}"
  fi
}

# 🗃️ Tome and Manuscript Operations

# @cmd 📚 Manuscript operations with arcane patterns
# @arg scrolls* Ancient scrolls to process
# @option --ritual[transcribe|transmute|banish|preserve] Manuscript ritual
# @option --destination <PATH> Destination sanctum
# @option --pattern=*.manuscript <PATTERN> Manuscript pattern to seek
# @flag -r --deep-search Search through hidden chambers
# @flag --preserve-seals Keep original magical seals
# @option --backup-sigil=.sealed Backup sigil marking
tome_operations() {
  chronicle "INSIGHT" "📁 Processing ancient manuscripts"

  echo "📜 Scrolls to process (${#argc_scrolls[@]}):"
  for scroll in "${argc_scrolls[@]}"; do
    echo "  📋 $scroll"
  done

  echo "🎭 Ritual: ${argc_ritual:-examine}"
  echo "🏰 Destination: ${argc_destination:-<current sanctum>}"
  echo "🔍 Pattern: $argc_pattern"
  echo "🕳️ Deep Search: $argc_deep_search"
  echo "🔒 Preserve Seals: $argc_preserve_seals"
  echo "🏷️ Backup Sigil: $argc_backup_sigil"
}

# 🌐 Ethereal Communication & Portal Magic

# @cmd 🌐 Cast ethereal messages through mystical portals
# @arg method![SUMMON|MANIFEST|TRANSFORM|BANISH|MEND] Ethereal method
# @arg portal! Target mystical portal
# @option --message-essence <ESSENCE> Message essence (JSON)
# @option --scroll-source <FILE> Message from ancient scroll
# @option --spirit-signature <STRING> Custom spirit signature
# @option --ethereal-runes* <RUNE:POWER> Custom ethereal runes
# @option --scrying-params* <KEY=VALUE> Scrying parameters
# @flag --follow-threads Follow ethereal threads
# @flag --ignore-wards Skip protective wards
# @flag --reveal-headers Show ethereal headers
# @option --capture-essence <FILE> Capture response essence
# @option --retry-attempts=3 <NUM> Number of retry attempts
ethereal_communication() {
  chronicle "INSIGHT" "🌐 Initiating ethereal communication"

  local method="$argc_method"
  local portal="$argc_portal"
  local essence_source=""

  echo "⚡ Method: $method"
  echo "🌀 Portal: $portal"
  echo "👻 Spirit Signature: ${argc_spirit_signature:-default ethereal}"
  echo "🔄 Retry Attempts: $argc_retry_attempts"

  # Handle essence sources
  if [[ -n "${argc_message_essence:-}" ]]; then
    essence_source="direct"
    echo "💫 Essence: $argc_message_essence"
  elif [[ -n "${argc_scroll_source:-}" ]]; then
    essence_source="scroll"
    echo "📜 Scroll Source: $argc_scroll_source"
  fi

  # Show ethereal runes
  if [[ ${#argc_ethereal_runes[@]} -gt 0 ]]; then
    echo "🔮 Ethereal Runes:"
    for rune in "${argc_ethereal_runes[@]}"; do
      echo "  ✨ $rune"
    done
  fi

  # Show scrying parameters
  if [[ ${#argc_scrying_params[@]} -gt 0 ]]; then
    echo "🔍 Scrying Parameters:"
    for param in "${argc_scrying_params[@]}"; do
      echo "  👁️ $param"
    done
  fi

  # Mystical flags
  echo "🧵 Follow Threads: $argc_follow_threads"
  echo "🛡️ Ignore Wards: $argc_ignore_wards"
  echo "📋 Reveal Headers: $argc_reveal_headers"
  echo "💎 Capture Essence: ${argc_capture_essence:-<ethereal void>}"
}

# 🗃️ Crystal Archive Operations

# @cmd 🏛️ Crystal archive operations with realm binding
# @arg command![commune|divine|transmute|preserve|restore] Archive command
# @option --archive <NAME> $$ARCHIVE_NAME Crystal archive name
# @option --sanctum <HOST> $ARCHIVE_HOST Archive sanctum
# @option --gateway <PORT> $ARCHIVE_PORT Archive gateway
# @option --keeper <USER> $$ARCHIVE_KEEPER Archive keeper
# @option --seal <PASS> $$ARCHIVE_SEAL Archive protective seal
# @option --divination-scroll <FILE> Divination scroll to execute
# @option --preservation-path=./preserved <PATH> Archive preservation path
# @flag --visions Show detailed mystical output
# @flag --force-manifest Skip confirmation rituals
crystal_archives() {
  chronicle "INSIGHT" "🏛️ Crystal archive operation: $argc_command"

  echo "📜 Command: $argc_command"
  echo "💎 Archive: ${argc_archive:-<default crystal>}"
  echo "🏰 Sanctum: ${argc_sanctum:-localhost}"
  echo "🚪 Gateway: ${argc_gateway:-5432}"
  echo "👤 Keeper: ${argc_keeper:-<current keeper>}"
  echo "🔐 Seal: ${argc_seal:+***sealed***}"
  echo "📋 Divination Scroll: ${argc_divination_scroll:-<none>}"
  echo "🗄️ Preservation Path: $argc_preservation_path"
  echo "👁️ Visions: $argc_visions"
  echo "⚡ Force Manifest: $argc_force_manifest"

  case "$argc_command" in
  "commune")
    echo "🔌 Establishing communion with crystal archive..."
    ;;
  "divine")
    if [[ -n "${argc_divination_scroll:-}" ]]; then
      echo "📜 Executing divinations from: $argc_divination_scroll"
    else
      echo "❓ No divination scroll specified"
    fi
    ;;
  "transmute")
    echo "⬆️ Transmuting archive structure..."
    ;;
  "preserve")
    echo "💾 Creating preservation at: $argc_preservation_path"
    ;;
  "restore")
    echo "♻️ Restoring from: $argc_preservation_path"
    ;;
  esac
}

# 🏗️ Manifestation and Deployment Rituals

# @cmd 🏗️ Grand manifestation and deployment pipeline
# @arg target![forge|test|deploy|ascend] Manifestation target
# @option --realm=genesis[`_legendary_branches`] Target realm/branch
# @option --chronicle=`_time_epoch` <VERSION> Chronicle version
# @option --essence[`_essence_forms`] Manifestation essence
# @flag --purify Purify before manifestation
# @flag --skip-trials Skip trial executions
# @flag --parallel-weaving Enable parallel essence weaving
# @option --weavers=4 <NUM> Number of parallel weavers
# @option --herald <EMAIL> Herald notification address
# @arg mystical-extras* Extra mystical arguments
grand_manifestation() {
  chronicle "INSIGHT" "🏗️ Grand manifestation pipeline: $argc_target"

  echo "🎯 Target: $argc_target"
  echo "🌍 Realm: $argc_realm"
  echo "📅 Chronicle: $argc_chronicle"
  echo "💎 Essence: $argc_essence"
  echo "🧹 Purify: $argc_purify"
  echo "⏭️ Skip Trials: $argc_skip_trials"
  echo "🌀 Parallel Weaving: $argc_parallel_weaving"
  echo "👥 Weavers: $argc_weavers"
  echo "📢 Herald: ${argc_herald:-<none>}"

  if [[ ${#argc_mystical_extras[@]} -gt 0 ]]; then
    echo "✨ Mystical Extras: ${argc_mystical_extras[*]}"
  fi

  # Simulate manifestation steps
  echo "📋 Manifestation Ritual:"
  if [[ "$argc_purify" == "true" ]]; then
    echo "  1. 🧹 Purifying previous manifestations"
  fi
  echo "  2. 🔨 Forging $argc_target"
  if [[ "$argc_skip_trials" != "true" ]]; then
    echo "  3. ⚗️ Conducting trials"
  fi
  if [[ "$argc_target" == "deploy" ]]; then
    echo "  4. 🚀 Deploying to $argc_realm"
  fi
}

# 🎛️ Mystical Configuration Codex

# @cmd ⚙️ Mystical configuration codex management
# @arg action![reveal|inscribe|catalog|erase|validate|export|import] Configuration action
# @arg sigil Sigil name (for reveal/inscribe/erase operations)
# @arg essence Essence value (for inscribe operation)
# @option --dominion[=keeper|universal|sanctum] Configuration dominion
# @option --essence-form[`_essence_forms`] Export/import essence form
# @option --codex <FILE> Configuration codex path
# @flag --sealed Use sealed mystical storage
# @flag --overwrite Overwrite existing essence bindings
mystical_codex() {
  chronicle "INSIGHT" "⚙️ Mystical codex: $argc_action"

  echo "🎭 Action: $argc_action"
  echo "🏷️ Sigil: ${argc_sigil:-<all sigils>}"
  echo "💫 Essence: ${argc_essence:-<void>}"
  echo "🏰 Dominion: $argc_dominion"
  echo "💎 Essence Form: $argc_essence_form"
  echo "📚 Codex: ${argc_codex:-<default>}"
  echo "🔒 Sealed: $argc_sealed"
  echo "✏️ Overwrite: $argc_overwrite"

  case "$argc_action" in
  "reveal")
    echo "👁️ Revealing configuration for: ${argc_sigil:-all sigils}"
    ;;
  "inscribe")
    echo "✍️ Inscribing $argc_sigil = $argc_essence"
    ;;
  "catalog")
    echo "📜 Cataloging all configuration sigils"
    ;;
  "erase")
    echo "🗑️ Erasing configuration: $argc_sigil"
    ;;
  "validate")
    echo "✅ Validating mystical configuration"
    ;;
  "export")
    echo "📤 Exporting to ${argc_codex:-ethereal void} in $argc_essence_form form"
    ;;
  "import")
    echo "📥 Importing from ${argc_codex} in $argc_essence_form form"
    ;;
  esac
}

# 🔍 Mystical Seeking and Filtering

# @cmd 🔍 Advanced mystical seeking with multiple divination criteria
# @arg pattern! Seeking pattern (mystical regex supported)
# @option --seeking-type[=both|scroll|chamber] Type of seeking
# @option --sigil-marks* <MARK> Sigil marks to include
# @option --forbidden-chambers* <CHAMBER> Chambers to avoid
# @option --magnitude <SIZE> Magnitude filter (e.g., +10M, -1G)
# @option --last-touched <TIME> Last touched by magic (e.g., -1d, +1w)
# @flag -i --ignore-case Ignore sigil case
# @flag -r --deep-chambers Search deep chambers recursively
# @flag --hidden-secrets Include hidden secrets
# @flag --follow-portals Follow mystical portals
# @option --depth-limit=10 <NUM> Maximum chamber depth
# @option --vision-limit=100 <NUM> Maximum visions to return
# @arg mystical-paths* Paths to seek (default: current sanctum)
mystical_seeking() {
  chronicle "INSIGHT" "🔍 Seeking mystical pattern: $argc_pattern"

  echo "🔮 Pattern: $argc_pattern"
  echo "🎭 Seeking Type: $argc_seeking_type"
  echo "🔤 Ignore Case: $argc_ignore_case"
  echo "🕳️ Deep Chambers: $argc_deep_chambers"
  echo "👻 Hidden Secrets: $argc_hidden_secrets"
  echo "🌀 Follow Portals: $argc_follow_portals"
  echo "📏 Depth Limit: $argc_depth_limit"
  echo "👁️ Vision Limit: $argc_vision_limit"
  echo "📊 Magnitude Filter: ${argc_magnitude:-<none>}"
  echo "⏰ Last Touched Filter: ${argc_last_touched:-<none>}"

  if [[ ${#argc_sigil_marks[@]} -gt 0 ]]; then
    echo "🏷️ Sigil Marks: ${argc_sigil_marks[*]}"
  fi

  if [[ ${#argc_forbidden_chambers[@]} -gt 0 ]]; then
    echo "🚫 Forbidden Chambers: ${argc_forbidden_chambers[*]}"
  fi

  if [[ ${#argc_mystical_paths[@]} -gt 0 ]]; then
    echo "🗺️ Mystical Paths: ${argc_mystical_paths[*]}"
  else
    echo "🗺️ Mystical Paths: ."
  fi
}

# 📊 Mystical Monitoring and Chronicle Analysis

# @cmd 📊 Realm monitoring and chronicle analysis
# @arg spirits* Spirits to monitor
# @option --vision-interval=5 <SECONDS> Monitoring vision interval
# @option --watch-duration=1m <TIME> Monitoring duration (e.g., 30s, 5m, 1h)
# @option --chronicle-scroll <FILE> Chronicle scroll to analyze
# @option --alert-threshold=80 <NUM> Alert threshold percentage
# @flag --real-time-visions Show real-time visions
# @flag --preserve-reports Preserve monitoring reports
# @option --report-essence[`_essence_forms`] Report essence form
# @option --herald-alerts <EMAIL> Send herald alerts
mystical_monitoring() {
  chronicle "INSIGHT" "📊 Beginning mystical monitoring"

  echo "👻 Spirits (${#argc_spirits[@]}): ${argc_spirits[*]:-<realm essence>}"
  echo "⏱️ Vision Interval: $argc_vision_interval seconds"
  echo "⏳ Watch Duration: $argc_watch_duration"
  echo "📜 Chronicle Scroll: ${argc_chronicle_scroll:-<realm chronicles>}"
  echo "🚨 Alert Threshold: $argc_alert_threshold%"
  echo "👁️ Real-time Visions: $argc_real_time_visions"
  echo "💾 Preserve Reports: $argc_preserve_reports"
  echo "💎 Report Essence: $argc_report_essence"
  echo "📢 Herald Alerts: ${argc_herald_alerts:-<disabled>}"

  # Simulate monitoring
  echo "🔍 Monitoring mystical metrics:"
  echo "  - Essence flow usage"
  echo "  - Memory crystal usage"
  echo "  - Storage sanctum usage"
  echo "  - Ethereal channel flow"

  if [[ ${#argc_spirits[@]} -gt 0 ]]; then
    echo "  - Spirit health divinations"
  fi
}

# 🚀 Ascension and Release Rituals

# @cmd 🚀 Grand ascension deployment with reversal support
# @arg realm![workshop|staging|sanctum] Target mystical realm
# @option --chronicle <VERSION> Deployment chronicle (default: latest)
# @option --ascension-method[=flowing|phoenix|gradual] Ascension method
# @option --life-check <URL> Life essence check endpoint
# @option --reversal-chronicle <VERSION> Chronicle to revert to
# @flag --vision-only Show ascension vision without manifesting
# @flag --force-ascension Skip protective checks
# @flag --auto-reversal Enable automatic reversal on catastrophe
# @option --ritual-timeout=10m <DURATION> Ascension ritual timeout
# @arg sacred-services* Specific sacred services to ascend
grand_ascension() {
  chronicle "INSIGHT" "🚀 Grand ascension to: $argc_realm"

  echo "🌍 Realm: $argc_realm"
  echo "📅 Chronicle: ${argc_chronicle:-latest}"
  echo "🎭 Ascension Method: $argc_ascension_method"
  echo "💓 Life Check: ${argc_life_check:-<default>}"
  echo "🔙 Reversal Chronicle: ${argc_reversal_chronicle:-<none>}"
  echo "👁️ Vision Only: $argc_vision_only"
  echo "⚡ Force Ascension: $argc_force_ascension"
  echo "🔄 Auto Reversal: $argc_auto_reversal"
  echo "⏰ Ritual Timeout: $argc_ritual_timeout"

  if [[ ${#argc_sacred_services[@]} -gt 0 ]]; then
    echo "⛪ Sacred Services: ${argc_sacred_services[*]}"
  else
    echo "⛪ Sacred Services: <all>"
  fi

  # Ascension simulation
  echo "📋 Ascension Ritual Plan:"
  echo "  1. 🔍 Pre-ascension divinations"
  echo "  2. 📦 Preparing ascension essence"
  echo "  3. 🚀 Executing $argc_ascension_method ascension"
  echo "  4. 💗 Life essence checks"
  echo "  5. ✨ Ascension complete"
}

# 🧪 Mystical Trial Framework

# @cmd 🧪 Comprehensive mystical trial suite
# @arg trial-types*[unity|harmony|journey|burden|protection] Trial types to conduct
# @option --pattern <REGEX> Trial name pattern to match
# @option --essence-tags* <TAG> Trial essence tags to include
# @option --exclude-essence* <TAG> Trial essence tags to exclude
# @flag --parallel-trials Conduct trials in parallel
# @flag --watch-magic Watch for changes and re-trial
# @flag --essence-coverage Generate essence coverage report
# @option --coverage-threshold=80 <PERCENT> Minimum coverage threshold
# @option --results-sanctum=./trial-results <PATH> Results sanctum
# @option --chronicler[=vision|runes|codex|parchment] Trial chronicler
# @flag --cease-on-failure Stop on first trial failure
# @option --retry-attempts=0 <NUM> Retry failed trials N times
mystical_trials() {
  chronicle "INSIGHT" "🧪 Conducting mystical trials"

  echo "⚗️ Trial Types: ${argc_trial_types[*]:-all}"
  echo "🔍 Pattern: ${argc_pattern:-<all>}"
  echo "🌀 Parallel Trials: $argc_parallel_trials"
  echo "👁️ Watch Magic: $argc_watch_magic"
  echo "💎 Essence Coverage: $argc_essence_coverage"
  echo "📊 Coverage Threshold: $argc_coverage_threshold%"
  echo "🏰 Results Sanctum: $argc_results_sanctum"
  echo "📝 Chronicler: $argc_chronicler"
  echo "❌ Cease on Failure: $argc_cease_on_failure"
  echo "🔄 Retry Attempts: $argc_retry_attempts"

  if [[ ${#argc_essence_tags[@]} -gt 0 ]]; then
    echo "🏷️ Include Essence Tags: ${argc_essence_tags[*]}"
  fi

  if [[ ${#argc_exclude_essence[@]} -gt 0 ]]; then
    echo "🚫 Exclude Essence Tags: ${argc_exclude_essence[*]}"
  fi

  # Trial execution simulation
  echo "🏃 Trial Execution:"
  for trial_type in "${argc_trial_types[@]:-unity harmony}"; do
    echo "  - Conducting $trial_type trials"
  done
}

# 🎨 Complex Mystical Capture

# @cmd 🎯 Demonstrate complex mystical argument capture patterns
# @arg main-incantation! Primary incantation to execute
# @option --mystical-codex <FILE> Mystical configuration codex
# @flag --visions Enable mystical visions
# @arg ethereal-remnants~ Capture all remaining ethereal arguments
mystical_capture() {
  chronicle "INSIGHT" "🎯 Complex mystical capture demonstration"

  echo "🪄 Main Incantation: $argc_main_incantation"
  echo "📚 Mystical Codex: ${argc_mystical_codex:-<default>}"
  echo "👁️ Visions: $argc_visions"
  echo "🌟 Ethereal Remnants Count: ${#argc_ethereal_remnants[@]}"

  if [[ ${#argc_ethereal_remnants[@]} -gt 0 ]]; then
    echo "✨ Ethereal Remnants:"
    for i in "${!argc_ethereal_remnants[@]}"; do
      echo "  [$i]: ${argc_ethereal_remnants[$i]}"
    done

    # Show how you might parse ethereal remnants
    echo "🔮 Divining ethereal remnants:"
    local in_mystical_options=true
    local sacred_scrolls=()
    local extra_enchantments=()

    for remnant in "${argc_ethereal_remnants[@]}"; do
      if [[ "$remnant" == "--" ]]; then
        in_mystical_options=false
        continue
      fi

      if [[ "$in_mystical_options" == "true" && "$remnant" == -* ]]; then
        extra_enchantments+=("$remnant")
      else
        sacred_scrolls+=("$remnant")
      fi
    done

    if [[ ${#extra_enchantments[@]} -gt 0 ]]; then
      echo "  ✨ Extra Enchantments: ${extra_enchantments[*]}"
    fi

    if [[ ${#sacred_scrolls[@]} -gt 0 ]]; then
      echo "  📜 Sacred Scrolls: ${sacred_scrolls[*]}"
    fi
  fi
}

# 🎯 Legendary Groups

# @cmd 📖 Legend operations
# @arg action![begin|complete|compare|embrace] Legend action
# @arg name Branch name
# @option --type[=saga|epic|quest] Legend type
# @flag --commune Commune before creating
# @flag --reweave Reweave instead of merge
# @flag --preserve Preserve branch after completing
# @flag --condense Condense during merge
legend() {
  local action="$argc_action"
  local name="${argc_name:-}"
  local type="${argc_type}"

  case "$action" in
  "begin")
    local commune_flag=""
    if [[ "${argc_commune:-false}" == "true" ]]; then
      commune_flag="--fetch"
    fi

    chronicle "INSIGHT" "🚀 Beginning $type legend: $name"

    case "$type" in
    "epic" | "quest")
      git-flow $type start $commune_flag "$name"
      ;;
    *)
      git-flow feature start $commune_flag "$name"
      ;;
    esac
    ;;

  "complete")
    local args=()
    [[ "${argc_reweave:-false}" == "true" ]] && args+=(--rebase)
    [[ "${argc_preserve:-false}" == "true" ]] && args+=(--keep)
    [[ "${argc_condense:-false}" == "true" ]] && args+=(--squash)

    chronicle "INSIGHT" "✅ Completing $type legend: ${name:-current}"

    case "$type" in
    "epic" | "quest")
      if [[ -n "$name" ]]; then
        git-flow $type finish "${args[@]}" "$name"
      else
        git-flow $type finish "${args[@]}"
      fi
      ;;
    *)
      if [[ -n "$name" ]]; then
        git-flow feature finish "${args[@]}" "$name"
      else
        git-flow feature finish "${args[@]}"
      fi
      ;;
    esac
    ;;

  "compare")
    chronicle "INSIGHT" "📊 Showing $type legend comparison"

    case "$type" in
    "epic" | "quest")
      git-flow $type diff
      ;;
    *)
      git-flow feature diff
      ;;
    esac
    ;;

  "embrace")
    chronicle "INSIGHT" "🔄 Embracing $type legend: $name"

    case "$type" in
    "epic" | "quest")
      git-flow $type checkout "$name"
      ;;
    *)
      git-flow feature checkout "$name"
      ;;
    esac
    ;;
  esac
}

# @cmd 🛠️ Workshop workflow incantations
workshop() { :; }

# @cmd 🔨 Forge workshop creation
# @alias f
workshop-forge() {
  chronicle "INSIGHT" "🔨 Forging workshop creation"
  echo "Forging for workshop development..."
}

# @cmd 🚀 Awaken workshop spirit
# @alias a,awaken
# @option --gateway=3000 <PORT> Workshop spirit gateway
workshop-spirit() {
  chronicle "INSIGHT" "🚀 Awakening workshop spirit on gateway $argc_gateway"
  echo "Spirit would awaken on http://localhost:$argc_gateway"
}

# @cmd 🧪 Conduct workshop trials
# @alias t
workshop-trials() {
  chronicle "INSIGHT" "🧪 Conducting workshop trials"
  echo "Conducting trial suite..."
}

# @cmd 🏛️ Sanctum operations
sanctum() { :; }

# @cmd 📦 Forge for sanctum
# @flag --purify Purify essence output
sanctum-forge() {
  chronicle "INSIGHT" "📦 Forging sanctum creation"
  echo "Purify: $argc_purify"
  echo "Forging optimized sanctum manifestation..."
}

# @cmd 🚀 Ascend to sanctum
# @flag --confirm Confirm sacred ascension
sanctum-ascend() {
  chronicle "INSIGHT" "🚀 Ascending to sanctum"
  echo "Confirmation: $argc_confirm"
  if [[ "$argc_confirm" != "true" ]]; then
    echo "❌ Use --confirm to ascend to sacred sanctum"
    exit 1
  fi
  echo "Ascending to sanctum realm..."
}

# Mystical environment variables are now loaded and available in incantations!

_choice_manage_lore() {
  echo "create-entry"
  echo "create-book"
  echo "list-entries"
  echo "list-books"
  echo "show-entry"
  echo "show-book"
  echo "add-to-book"
  echo "link-to-persona"
  echo "search"
  echo "help"
}

_choice_books() {
  for book_file in "${BOOKS_DIR}"/*.json; do
    [[ -f "$book_file" ]] && basename "$book_file" .json
  done
}

# The sacred argc incantation line - must remain at the end!
eval "$(argc --argc-eval "$0" "$@")"
