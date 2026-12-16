import { colourMix, colourOver, contrastRatio, extraColour } from "../../theme/web/index.ts";
import type { Tokens } from "../../theme/web/index.ts";

export interface CardColours { paper: string; paperText: string; paperAccent: string }
export interface CardReadablePair {
  foreground: "paperText" | "paperAccent";
  background: "paper";
  ratio: number;
  minimum: number;
  passes: boolean;
}

export class CardThemeError extends Error {
  readonly code = 1;
  readonly data: CardReadablePair[];
  constructor(pairs: CardReadablePair[]) {
    super("Card colours are not readable");
    this.name = "UnreadableCardTheme";
    this.data = pairs;
  }
}

export function cardColours(tokens: Tokens): CardColours {
  const c = tokens.colour, base = c.surface.base, dark = tokens.scheme === "dark";
  const panel = colourOver(c.surface.default, base), text = colourOver(c.text.primary, base);
  const paper = colourOver(extraColour(tokens, "paper") ?? (dark ? text : panel), base);
  const paperText = colourOver(extraColour(tokens, "paperText") ?? (dark ? base : text), paper);
  const written = extraColour(tokens, "paperAccent");
  let paperAccent = written ?? paperText;
  if (written === null) {
    const error = colourOver(c.status.error, paper);
    for (let step = 0; step <= 10; step++) {
      const mixed = colourMix(error, paperText, step / 10);
      if (contrastRatio(mixed, paper) >= 4.5) { paperAccent = mixed; break; }
    }
  }
  const result = { paper, paperText, paperAccent: colourOver(paperAccent, paper) };
  const pairs = (["paperText", "paperAccent"] as const).map(foreground => {
    const ratio = contrastRatio(result[foreground], paper);
    return { foreground, background: "paper" as const, ratio, minimum: 4.5, passes: ratio >= 4.5 };
  }).filter(pair => !pair.passes);
  if (pairs.length) throw new CardThemeError(pairs);
  return result;
}
