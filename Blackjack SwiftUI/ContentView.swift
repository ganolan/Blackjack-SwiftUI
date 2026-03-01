//
//  ContentView.swift
//  Blackjack SwiftUI
//
//  Created by Graham Nolan on 1/3/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var deck: [String] = []
    @State private var dealerHand: [String] = []
    @State private var playerHand: [String] = []
    @State private var dealerHandValue: Int = 0
    @State private var playerHandValue: Int = 0
    @State private var dealerTurn: Bool = true
    @State private var statusMessage: String = ""
    private let maxHandSize = 5
    
    
    var body: some View {
        VStack {
            // Dealer hand value display.
            HStack {
                Text("Dealer hand value:")
                Text(String(dealerHandValue))
                    .font(.headline)
            }
            // Dealer cards.
            CardFanView(cards: dealerHand)
            
            // Main deal button.
            Button("Deal Card") {
                dealCard()
            }
            .buttonStyle(.borderedProminent)
            .padding(.vertical, 20)
            .disabled(deck.isEmpty)
            
            // Status text for winner/full hand.
            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.subheadline)
                    .foregroundStyle(.red)
            }
            
            // Player cards.
            CardFanView(cards: playerHand)
            // Player hand value display.
            HStack {
                Text("Player hand value:")
                Text(String(playerHandValue))
                    .font(.headline)
            }
        }
        .padding(.horizontal, 20)
        .onAppear {
            // Build and shuffle the deck once.
            if deck.isEmpty {
                deck = createDeck()
                deck.shuffle()
            }
        }
    }
    
    // Alternate: dealer then player
    private func dealCard() {
        // Quit if the deck is empty.
        guard !deck.isEmpty else { return }
        
        // Take a card off the top of the deck and read its value
        let dealtCard = deck.removeFirst()
        let dealtCardValue = cardValue(for: dealtCard)

        if dealerTurn && dealerHand.count < maxHandSize{
            dealerHand.append(dealtCard)
            dealerHandValue += dealtCardValue
            dealerTurn = false
        } else if !dealerTurn && playerHand.count < maxHandSize {
            playerHand.append(dealtCard)
            playerHandValue += dealtCardValue
            dealerTurn = true
        }

        statusMessage = checkWinner()
    }
    
    private func checkWinner() -> String {
        // Wait until both hands are full.
        if dealerHand.count < maxHandSize || playerHand.count < maxHandSize {
            return "Keep dealing..."
        }

        // Compare totals to decide the winner.
        if dealerHandValue > playerHandValue {
            return "Dealer wins"
        } else if playerHandValue > dealerHandValue {
            return "Player wins"
        } else {
            return "Tie"
        }
    }
    
    private func cardValue(for cardName: String) -> Int {
        // Last two characters are the number (e.g., "Spades05")
        return Int(cardName.suffix(2)) ?? 0
    }

    private func createDeck() -> [String] {
        // Names like "Spades01", "Hearts13"
        let suits = ["Spades", "Hearts", "Diamonds", "Clubs"]
        var blankDeck: [String] = []
        
        for suit in suits {
            for rank in 1...13 {
                let number = rank < 10 ? "0\(rank)" : "\(rank)"
                blankDeck.append(suit + number)
            }
        }
        
        return blankDeck
    }

}

#Preview {
    ContentView()
}

struct CardFanView: View {
    let cards: [String]

    var body: some View {
        // Slight overlap to create a simple fan.
        HStack(spacing: -30) {
            
            // Display the image for each card in the cards array
            ForEach(cards, id: \.self) { cardName in
                // cardName matches the image file name in Assets
                Image(cardName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 120)
            }
        }
        // Keep a consistent height for the card row.
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
    }

}
