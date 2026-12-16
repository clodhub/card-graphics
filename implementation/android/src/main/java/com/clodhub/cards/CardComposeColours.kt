package com.clodhub.cards

import androidx.compose.ui.graphics.Color

internal class CardComposeColours(value: CardColours) {
    val paper = Color(value.paper)
    val paperText = Color(value.paperText)
    val paperAccent = Color(value.paperAccent)
}
