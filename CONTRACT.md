# Card graphics component

## Purpose and facilities
`card-graphics` draws a 52 card pack: a face with the rank over a small suit mark in two corners and either pips laid out as on a printed card (2 to 10), a large suit mark (ace) or, when the application supplies pictures, a court picture (jack, queen, king); a back (stripes, plain, or a picture); an empty slot; a card that arrives from the deck on a schedule; and a card that turns over. The rank is printed in the player's language through a function the application passes in (J is V in French). Sizes follow the card's width, 1.4 times taller than wide. The layout of pips, the schedule of a deal and the shape of a flip are pure data (`card-model`), the same on every platform.

Facilities: `card-graphics` (Card faces, backs, slots, dealing and flipping).

## User inputs
`backStyle` is `stripes` (default), `plain` or `art`; `art` uses back pictures the application supplies and falls back to stripes where there are none. `cornerStyle` is `rounded` (default), `soft` or `square`. `cardWidth` is the default width in pixels (8 to 600), used when a call gives no width. Card colours come from the theme: `paper` (face), `paperAccent` (red suits and the back), `onPrimary` (black suits).

- `backStyle` (string, identifier; optional; default `stripes`)
- `cornerStyle` (string, identifier; optional; default `rounded`)
- `cardWidth` (integer; optional; default `56`)

## Artefacts and dependencies
`component.json` maps every `implementation/` source into `components/card-graphics/`:

- `implementation/android/src/main/java/com/clodhub/cards/CardColours.kt` -> `components/card-graphics/android/src/main/java/com/clodhub/cards/CardColours.kt`
- `implementation/android/src/main/java/com/clodhub/cards/CardComposeColours.kt` -> `components/card-graphics/android/src/main/java/com/clodhub/cards/CardComposeColours.kt`
- `implementation/android/src/main/java/com/clodhub/cards/CardModel.kt` -> `components/card-graphics/android/src/main/java/com/clodhub/cards/CardModel.kt`
- `implementation/android/src/main/java/com/clodhub/cards/PlayingCard.kt` -> `components/card-graphics/android/src/main/java/com/clodhub/cards/PlayingCard.kt`
- `implementation/apple/Sources/CardColours.swift` -> `components/card-graphics/apple/Sources/CardColours.swift`
- `implementation/apple/Sources/CardModel.swift` -> `components/card-graphics/apple/Sources/CardModel.swift`
- `implementation/apple/Sources/PlayingCard.swift` -> `components/card-graphics/apple/Sources/PlayingCard.swift`
- `implementation/web/card-model.ts` -> `components/card-graphics/web/card-model.ts`
- `implementation/web/cards.css` -> `components/card-graphics/web/cards.css`
- `implementation/web/cards.ts` -> `components/card-graphics/web/cards.ts`
- `implementation/web/index.ts` -> `components/card-graphics/web/index.ts`
- `implementation/web/theme.ts` -> `components/card-graphics/web/theme.ts`

Dependencies: none.
`tools.lock.json` pins verification tools: node 26.14, python3 3.12, swiftc 6.4, xcrun 72, kotlinc 2.4, java 26.0. Licence: `Apache-2.0` (`LICENCE`, `NOTICE`).

## Provided interfaces
- `interfaces/card-graphics.json` defines `card-graphics` (com.clodhub/card-graphics) version 2.0.0.

## Required interfaces
- `theme` (com.clodhub/theme) version 2.0.0, supplied by the recipe or application.

## Integration
Web: import web/index.ts and link cards.css; cardEl accepts optional resolved tokens. cardColours derives paper and readable ink from shared roles when extras are absent. Apple: CardStyle(colours:) throws before drawing unreadable colours. Kotlin: CardStyle validates its palette on construction.

## Visual definition and connected examples
`visual/definition.json` maps its ports to the provided and required interfaces. `visual/examples/connected.json` connects the component to an illustrative application consumer. Both image formats and a text description are retained under `visual/output/`.

## Infrastructure
None. Local drawing only; no accounts, network or deployment.

## Verification
Package tests exercise model, layout and interaction cases. Native suites execute Swift and Kotlin model fixtures and type-check Apple drawing sources. Independent class checks exercise the public contract; actual drawing and complete application builds are recorded separately.

- `node --import=./tests/theme-loader.mjs --test tests/web.test.ts` (web, required-local; tools: node 26.14)
- `python3 tests/native.py apple` (apple, platform; tools: python3 3.12, swiftc 6.4, xcrun 72)
- `python3 tests/native.py android` (android, platform; tools: java 26.0, kotlinc 2.4, python3 3.12)

## Scenarios and presentation
A table draws five community cards, some as empty slots; a deal sends two cards to each seat one after another from the deck's position; a showdown turns a seat's cards over; a French player sees V, D, R for jack, queen, king; a recipe with its own artwork passes `artFor` and gets pictured backs and courts, while one without gets the code-drawn cards.

## Updates and removal
Patch updates replace files only. The component keeps no data; removal deletes its files and the application's imports of them.
