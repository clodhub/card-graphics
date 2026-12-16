package com.clodhub.cards

import com.clodhub.theme.*

data class CardColours(val paper: Long, val paperText: Long, val paperAccent: Long)
data class CardReadablePair(val foreground: String, val background: String, val ratio: Double, val minimum: Double, val passes: Boolean)
class CardThemeException(val data: List<CardReadablePair>) : IllegalArgumentException("Card colours are not readable") {
    val name = "UnreadableCardTheme"
    val code = 1
}

fun cardColours(tokens: ThemeTokens): CardColours {
    val c = tokens.colour
    val base = c.surface.base
    val dark = tokens.scheme == "dark"
    val panel = colourOver(c.surface.default, base)
    val text = colourOver(c.text.primary, base)
    val paper = colourOver(extraColour(tokens, "paper") ?: if (dark) text else panel, base)
    val ink = colourOver(extraColour(tokens, "paperText") ?: if (dark) base else text, paper)
    val written = extraColour(tokens, "paperAccent")
    var accent = written ?: ink
    if (written == null) {
        val error = colourOver(c.status.error, paper)
        for (step in 0..10) {
            val mixed = colourMix(error, ink, step.toDouble() / 10)
            if (contrastRatio(mixed, paper) >= 4.5) { accent = mixed; break }
        }
    }
    val result = CardColours(paper, ink, colourOver(accent, paper))
    val pairs = listOf("paperText" to result.paperText, "paperAccent" to result.paperAccent).mapNotNull { (name, colour) ->
        val ratio = contrastRatio(colour, paper)
        if (ratio < 4.5) CardReadablePair(name, "paper", ratio, 4.5, false) else null
    }
    if (pairs.isNotEmpty()) throw CardThemeException(pairs)
    return result
}
