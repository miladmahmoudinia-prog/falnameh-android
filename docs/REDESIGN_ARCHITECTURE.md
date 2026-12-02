# Falgoosha redesign architecture

## Product direction
A premium, light Persian-first fortune and self-reflection app. Visual language: warm ivory, muted plum/lilac, restrained antique gold, generous spacing, readable Persian typography, rounded editorial cards. Avoid dense dashboards, noisy gradients, tiny text, and repetitive mystical filler.

## Experience principles
- A useful home screen in the first few seconds: one daily message, clear next action, and a small set of featured readings.
- Every reading has a distinct opening, a concise summary, a deeper interpretation, and a practical reflection prompt.
- No false certainty: readings are entertainment and self-reflection, not guaranteed predictions or professional advice.
- Offline-first. Profile, saved readings, favorites, and daily activity stay on-device unless the user explicitly opts into a future sync feature.
- Jalali date entry and Persian copy throughout the core experience.

## Target code structure
```
app/src/main/java/ir/falino/app/
  MainActivity.kt                 # Activity and app entry only
  domain/
    model/                        # Fortune, card, poem, profile, reading models
    usecase/                      # Daily reading, draw spread, compatibility
  data/
    content/                      # JSON-backed reading catalog
    repository/                   # Hafez, tarot, horoscope repositories
    local/                        # Preferences and reading history
  ui/
    theme/                        # Colors, typography, shapes
    navigation/                   # Top-level destinations and back handling
    components/                   # Reusable cards, section headers, buttons
    screens/
      home/
      explore/
      hafez/
      tarot/
      horoscope/
      profile/
```

## Content model
- Hafez: source poem, title, readable verse layout, plain-language meaning, intention-specific interpretation, source attribution.
- Tarot: 78 individually authored cards. Each card needs upright and reversed meanings, love/work/personal-growth lenses, and a reflection question. Spreads must interpret the cards together, not just list three unrelated definitions.
- Daily/weekly/monthly/yearly: separate content sets and meaningful variation; avoid generating every section from one generic zodiac sentence.
- All content is stored as structured local assets so the app works without network access and can be reviewed independently of UI code.

## Return-use features
1. Daily message with a date-based refresh and a clear way to open the full reading.
2. Reading history and favorites, with a privacy-respecting local store.
3. Optional reminder chosen by the user; no unsolicited notification permission prompt.
4. Contextual recommendations after a reading, rather than a wall of unrelated features.

## Delivery sequence
1. Stabilize the build and redesign the home/discovery visual shell.
2. Extract the monolithic Compose activity into the structure above without changing package/application ID or losing existing profile data.
3. Curate Hafez and Tarot content; replace generic/combinatorial placeholder text.
4. Add local history, favorites, and optional daily reminder.
5. Validate on a real device: Persian font/readability, Jalali date flows, navigation/back behavior, small screens, accessibility, and offline behavior.

## Current implementation status
The home and discovery screens have received an initial visual refresh. This is not the finished redesign: the current source still contains legacy screens and some placeholder content. Tarot's 78-card list is currently assembled from rank/suit templates and must be replaced with individually curated card entries. The next implementation steps are code separation and content quality, followed by device-level visual QA.