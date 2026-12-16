# Card graphics instructions

## For the agent
Select `pkg:clod/com.clodhub/card-graphics`; connect `theme` to the theme component. Set `backStyle`, `cornerStyle` and `cardWidth` from the recipe's look answer only if the user asked for something other than the defaults. Rank labels come from the `translations` component (keys the recipe defines); do not add strings here.

- Select package `pkg:clod/com.clodhub/card-graphics` version `0.13.0`.
- Settings to configure:
  - `backStyle` (string, identifier; optional; default `stripes`)
  - `cornerStyle` (string, identifier; optional; default `rounded`)
  - `cardWidth` (integer; optional; default `56`)
- Connect the provided `card-graphics` (com.clodhub/card-graphics 2.0.0) to the consumer that needs it.
- Supply `theme` (com.clodhub/theme 2.0.0) from the component that provides it.
- No accounts or keys are needed.

## For the developer
Supply card pictures (optional) named `card-back-<theme>.png` and `card-<theme>-jack|queen|king.png` and an `artFor` that finds them. Supply `rankLabel` if the application is translated. Keep `card-model` the single source of truth: change pip layouts there, regenerate fixtures with `node tests/make-fixtures.ts`, and update the Swift and Kotlin models to match.

## How to check
From the component directory:

- `node --import=./tests/theme-loader.mjs --test tests/web.test.ts` (web, required-local; tools: node 26.14)
- `python3 tests/native.py apple` (apple, platform; tools: python3 3.12, swiftc 6.4, xcrun 72)
- `python3 tests/native.py android` (android, platform; tools: java 26.0, kotlinc 2.4, python3 3.12)
- `python3 -m clod review <digest> --store STORE --policy POLICY --trusted --allow-network` runs the packaged checks.
