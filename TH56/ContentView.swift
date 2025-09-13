//
//  ContentView.swift
//  TH56
//
//  Created by IGOR on 10/09/2025.
//

import SwiftUI

// MARK: - Color Theme
extension Color {
    static let mindBloomMidnightBlue = Color(hex: "#0B0C2A")
    static let mindBloomViolet = Color(hex: "#4B0082")
    static let mindBloomTurquoise = Color(hex: "#1DE9B6")
    static let mindBloomPink = Color(hex: "#FF4081")
    static let mindBloomGold = Color(hex: "#FFD700")
    static let mindBloomLavender = Color(hex: "#CDA4FF")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - User Progress Data Model
class UserProgressManager: ObservableObject {
    @Published var gamesPlayed: Int = 0
    @Published var totalScore: Int = 0
    @Published var currentStreak: Int = 0
    @Published var bestStreak: Int = 0
    @Published var memoryGameScore: Int = 0
    @Published var patternGameScore: Int = 0
    @Published var quickGameScore: Int = 0
    @Published var logicGameScore: Int = 0
    @Published var hasCompletedOnboarding: Bool = false
    
    init() {
        loadProgress()
    }
    
    func saveProgress() {
        UserDefaults.standard.set(gamesPlayed, forKey: "gamesPlayed")
        UserDefaults.standard.set(totalScore, forKey: "totalScore")
        UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
        UserDefaults.standard.set(bestStreak, forKey: "bestStreak")
        UserDefaults.standard.set(memoryGameScore, forKey: "memoryGameScore")
        UserDefaults.standard.set(patternGameScore, forKey: "patternGameScore")
        UserDefaults.standard.set(quickGameScore, forKey: "quickGameScore")
        UserDefaults.standard.set(logicGameScore, forKey: "logicGameScore")
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
    }
    
    func loadProgress() {
        gamesPlayed = UserDefaults.standard.integer(forKey: "gamesPlayed")
        totalScore = UserDefaults.standard.integer(forKey: "totalScore")
        currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        bestStreak = UserDefaults.standard.integer(forKey: "bestStreak")
        memoryGameScore = UserDefaults.standard.integer(forKey: "memoryGameScore")
        patternGameScore = UserDefaults.standard.integer(forKey: "patternGameScore")
        quickGameScore = UserDefaults.standard.integer(forKey: "quickGameScore")
        logicGameScore = UserDefaults.standard.integer(forKey: "logicGameScore")
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    func resetProgress() {
        gamesPlayed = 0
        totalScore = 0
        currentStreak = 0
        bestStreak = 0
        memoryGameScore = 0
        patternGameScore = 0
        quickGameScore = 0
        logicGameScore = 0
        saveProgress()
    }
    
    func completeGame(score: Int, gameType: String) {
        gamesPlayed += 1
        totalScore += score
        currentStreak += 1
        if currentStreak > bestStreak {
            bestStreak = currentStreak
        }
        
        switch gameType {
        case "memory":
            memoryGameScore = max(memoryGameScore, score)
        case "pattern":
            patternGameScore = max(patternGameScore, score)
        case "quick":
            quickGameScore = max(quickGameScore, score)
        case "logic":
            logicGameScore = max(logicGameScore, score)
        default:
            break
        }
        
        saveProgress()
    }
}

// MARK: - Custom Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.mindBloomTurquoise, Color.mindBloomTurquoise.opacity(0.8)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(.white)
            .font(.system(.headline, design: .default).weight(.semibold))
            .clipShape(RoundedRectangle(cornerRadius: 25))
            .shadow(color: Color.mindBloomTurquoise.opacity(0.3), radius: configuration.isPressed ? 5 : 10, x: 0, y: configuration.isPressed ? 2 : 5)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.mindBloomPink)
            .foregroundColor(.white)
            .font(.system(.subheadline, design: .default).weight(.medium))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Onboarding Screen
struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @ObservedObject var progressManager: UserProgressManager
    @State private var currentPage = 0
    @State private var animateContent = false
    
    let onboardingPages = [
        OnboardingPage(
            icon: "brain.head.profile",
            title: "Train Your Mind",
            description: "Challenge yourself with engaging puzzles and memory games designed to boost cognitive abilities"
        ),
        OnboardingPage(
            icon: "target",
            title: "Track Progress",
            description: "Monitor your improvement with detailed statistics and achieve new personal records"
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "Unlock Potential",
            description: "Discover the power of consistent mental training and watch your skills bloom"
        )
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.mindBloomMidnightBlue, Color.mindBloomViolet]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Page content
                VStack(spacing: 30) {
                    Image(systemName: onboardingPages[currentPage].icon)
                        .font(.system(size: 80))
                        .foregroundColor(Color.mindBloomGold)
                        .scaleEffect(animateContent ? 1.0 : 0.5)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6), value: animateContent)
                    
                    VStack(spacing: 16) {
                        Text(onboardingPages[currentPage].title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(onboardingPages[currentPage].description)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 30)
                    .animation(.easeOut(duration: 0.8).delay(0.2), value: animateContent)
                }
                
                Spacer()
                
                // Page indicator and buttons
                VStack(spacing: 30) {
                    HStack(spacing: 12) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.mindBloomGold : Color.white.opacity(0.3))
                                .frame(width: 12, height: 12)
                                .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        }
                    }
                    
                    if currentPage < onboardingPages.count - 1 {
                        Button("Continue") {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                currentPage += 1
                                animateContent = false
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                animateContent = true
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    } else {
                        Button("Get Started") {
                            progressManager.hasCompletedOnboarding = true
                            progressManager.saveProgress()
                            withAnimation(.easeInOut(duration: 0.5)) {
                                showOnboarding = false
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            animateContent = true
        }
        .onChange(of: currentPage) { _ in
            animateContent = true
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

// MARK: - Home Screen
struct HomeView: View {
    @ObservedObject var progressManager: UserProgressManager
    @State private var selectedGame: GameType?
    @State private var showSettings = false
    
    enum GameType: String, CaseIterable, Identifiable {
        var id: String { self.rawValue }
        case memory = "Memory Master"
        case pattern = "Pattern Puzzle"
        case quick = "Quick Thinking"
        case logic = "Logic Challenge"
        
        var icon: String {
            switch self {
            case .memory: return "brain"
            case .pattern: return "square.grid.3x3"
            case .quick: return "bolt.fill"
            case .logic: return "puzzlepiece.fill"
            }
        }
        
        var description: String {
            switch self {
            case .memory: return "Test your memory skills"
            case .pattern: return "Solve visual patterns"
            case .quick: return "Fast-paced challenges"
            case .logic: return "Think logically"
            }
        }
        
        var color: Color {
            switch self {
            case .memory: return .mindBloomTurquoise
            case .pattern: return .mindBloomPink
            case .quick: return .mindBloomGold
            case .logic: return .mindBloomLavender
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.mindBloomMidnightBlue, Color.mindBloomViolet]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("MindBloom")
                                        .font(.largeTitle)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Train your brain daily")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                
                                Spacer()
                                
                                Button(action: { showSettings = true }) {
                                    Image(systemName: "gearshape.fill")
                                        .font(.title2)
                                        .foregroundColor(.mindBloomGold)
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                            
                            // Progress summary
                            HStack(spacing: 20) {
                                StatCard(title: "Games", value: "\(progressManager.gamesPlayed)", color: .mindBloomTurquoise)
                                StatCard(title: "Score", value: "\(progressManager.totalScore)", color: .mindBloomPink)
                                StatCard(title: "Streak", value: "\(progressManager.currentStreak)", color: .mindBloomGold)
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Games grid
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(GameType.allCases, id: \.self) { game in
                                GameCard(game: game) {
                                    selectedGame = game
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer(minLength: 100)
                    }
                }
            }
        }
        .sheet(item: $selectedGame) { game in
            GameView(gameType: game, progressManager: progressManager)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(progressManager: progressManager)
        }
    }
}

// MARK: - Game Card Component
struct GameCard: View {
    let game: HomeView.GameType
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(game.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: game.icon)
                        .font(.title)
                        .foregroundColor(game.color)
                }
                
                VStack(spacing: 8) {
                    Text(game.rawValue)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text(game.description)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.mindBloomLavender.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.mindBloomLavender.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// MARK: - Stat Card Component
struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.mindBloomLavender.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Game View
struct GameView: View {
    let gameType: HomeView.GameType
    @ObservedObject var progressManager: UserProgressManager
    @Environment(\.dismiss) private var dismiss
    @State private var gameScore = 0
    @State private var gameCompleted = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.mindBloomMidnightBlue, Color.mindBloomViolet]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.mindBloomTurquoise)
                    
                    Spacer()
                    
                    Text(gameType.rawValue)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("Score: \(gameScore)")
                        .font(.subheadline)
                        .foregroundColor(.mindBloomGold)
                }
                .padding()
                
                Spacer()
                
                // Game content based on type
                switch gameType {
                case .memory:
                    MemoryGameView(score: $gameScore, gameCompleted: $gameCompleted)
                case .pattern:
                    PatternPuzzleView(score: $gameScore, gameCompleted: $gameCompleted)
                case .quick:
                    QuickThinkingView(score: $gameScore, gameCompleted: $gameCompleted)
                case .logic:
                    LogicChallengeView(score: $gameScore, gameCompleted: $gameCompleted)
                }
                
                Spacer()
                
                if gameCompleted {
                    Button("Complete Game") {
                        let gameTypeString = switch gameType {
                        case .memory: "memory"
                        case .pattern: "pattern"
                        case .quick: "quick"
                        case .logic: "logic"
                        }
                        progressManager.completeGame(score: gameScore, gameType: gameTypeString)
                        dismiss()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

// MARK: - Memory Game
struct MemoryGameView: View {
    @Binding var score: Int
    @Binding var gameCompleted: Bool
    @State private var cards: [MemoryCard] = []
    @State private var flippedCards: [Int] = []
    @State private var matchedCards: [Int] = []
    @State private var moves = 0
    @State private var showingCards = false
    @State private var currentLevel = 1
    @State private var timeRemaining = 60
    @State private var gameActive = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var cardSymbols: [String] {
        let allSymbols = ["🌟", "🎯", "🚀", "💎", "🎨", "🌈", "⚡", "🔥", "🎭", "🎪", "⭐", "🌙", "☀️", "🌍", "🎵", "🎸", "🎹", "🎺", "🎻", "🎤", "🏆", "🎊", "🎁", "🎀", "🔮", "💫", "🌺", "🦋", "🐙", "🎈", "🎲", "🎯", "🎪", "🎨", "🎭", "🎬"]
        let pairsNeeded = min(currentLevel + 3, 18) // Start with 4 pairs, max 18 pairs (level 10)
        return Array(allSymbols.prefix(pairsNeeded))
    }
    
    var body: some View {
        VStack(spacing: 20) {
            if !gameActive {
                VStack(spacing: 20) {
                    Text("Memory Challenge")
                        .font(.title2)
                        .foregroundColor(.white)
                    
                    Text("Find all matching pairs before time runs out!")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                    
                    Button("Start Level \(currentLevel)") {
                        startGame()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
            } else {
                HStack(spacing: 20) {
                    VStack {
                        Text("Level \(currentLevel)")
                            .font(.headline)
                            .foregroundColor(.mindBloomGold)
                    }
                    
                    Spacer()
                    
                    HStack {
                        Image(systemName: "timer")
                            .foregroundColor(.mindBloomPink)
                        Text("\(timeRemaining)s")
                            .foregroundColor(.white)
                            .font(.headline)
                    }
                    
                    HStack {
                        Image(systemName: "hand.tap")
                            .foregroundColor(.mindBloomTurquoise)
                        Text("\(moves)")
                            .foregroundColor(.white)
                            .font(.headline)
                    }
                }
            
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: currentLevel >= 7 ? 6 : (currentLevel >= 4 ? 5 : 4)), spacing: 6) {
                    ForEach(0..<cards.count, id: \.self) { index in
                        MemoryCardView(
                            card: cards[index],
                            isFlipped: flippedCards.contains(index) || matchedCards.contains(index),
                            isMatched: matchedCards.contains(index)
                        ) {
                            cardTapped(at: index)
                        }
                    }
                }
                .padding(.horizontal)
                
                if matchedCards.count == cards.count && cards.count > 0 {
                    VStack(spacing: 16) {
                        Text("Level Complete!")
                            .font(.title)
                            .foregroundColor(.mindBloomGold)
                        
                        Text("Time bonus: +\(timeRemaining * 2) points")
                            .font(.body)
                            .foregroundColor(.mindBloomTurquoise)
                    }
                    .padding()
                } else if timeRemaining == 0 && gameActive {
                    VStack(spacing: 16) {
                        Text("Time's Up!")
                            .font(.title)
                            .foregroundColor(.mindBloomPink)
                        
                        Text("Final Score: \(score)")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding()
                }
            }
        }
        .onReceive(timer) { _ in
            if gameActive && timeRemaining > 0 {
                timeRemaining -= 1
                if timeRemaining == 0 {
                    endGame()
                }
            }
        }
    }
    
    func startGame() {
        gameActive = true
        moves = 0
        timeRemaining = max(30, 60 - (currentLevel - 1) * 5) // Decrease time as level increases
        setupGame()
    }
    
    func setupGame() {
        var newCards: [MemoryCard] = []
        for symbol in cardSymbols {
            newCards.append(MemoryCard(symbol: symbol))
            newCards.append(MemoryCard(symbol: symbol))
        }
        cards = newCards.shuffled()
        flippedCards = []
        matchedCards = []
        
        // Show all cards briefly at start
        flippedCards = Array(0..<cards.count)
        showingCards = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + min(3.0, Double(currentLevel) * 0.5 + 1.5)) {
            withAnimation {
                flippedCards.removeAll()
                showingCards = false
            }
        }
    }
    
    func cardTapped(at index: Int) {
        guard !showingCards && !matchedCards.contains(index) && flippedCards.count < 2 else { return }
        
        if flippedCards.contains(index) { return }
        
        flippedCards.append(index)
        
        if flippedCards.count == 2 {
            moves += 1
            checkForMatch()
        }
    }
    
    func checkForMatch() {
        guard flippedCards.count == 2 else { return }
        
        let firstIndex = flippedCards[0]
        let secondIndex = flippedCards[1]
        
        if cards[firstIndex].symbol == cards[secondIndex].symbol {
            // Match found
            matchedCards.append(contentsOf: flippedCards)
            flippedCards.removeAll()
            
            // Calculate score
            let baseScore = currentLevel * 10
            let moveBonus = max(0, (cardSymbols.count * 2 - moves) * 2)
            score += baseScore + moveBonus
            
            // Check if level is complete
            if matchedCards.count == cards.count {
                let timeBonus = timeRemaining * 2
                score += timeBonus
                
                // Остановить таймер сразу при завершении уровня
                if currentLevel >= 10 {
                    gameActive = false
                    gameCompleted = true
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        // Next level
                        currentLevel += 1
                        startGame()
                    }
                }
            }
        } else {
            // No match, flip cards back after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation {
                    flippedCards.removeAll()
                }
            }
        }
    }
    
    func endGame() {
        gameActive = false
        gameCompleted = true
    }
}

struct MemoryCard {
    let id = UUID()
    let symbol: String
}

struct MemoryCardView: View {
    let card: MemoryCard
    let isFlipped: Bool
    let isMatched: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isMatched ? Color.mindBloomGold.opacity(0.3) : Color.mindBloomLavender.opacity(0.8))
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isMatched ? Color.mindBloomGold : Color.mindBloomTurquoise, lineWidth: 2)
                    )
                
                if isFlipped {
                    Text(card.symbol)
                        .font(.title)
                } else {
                    Image(systemName: "questionmark")
                        .font(.title2)
                        .foregroundColor(.mindBloomTurquoise)
                }
            }
        }
        .disabled(isFlipped && !isMatched)
        .animation(.easeInOut(duration: 0.3), value: isFlipped)
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject var progressManager: UserProgressManager
    @Environment(\.dismiss) private var dismiss
    @State private var showResetAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.mindBloomMidnightBlue, Color.mindBloomViolet]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Statistics Section
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Statistics")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            VStack(spacing: 16) {
                                StatisticRow(title: "Games Played", value: "\(progressManager.gamesPlayed)", icon: "gamecontroller", color: .mindBloomTurquoise)
                                StatisticRow(title: "Total Score", value: "\(progressManager.totalScore)", icon: "star.fill", color: .mindBloomGold)
                                StatisticRow(title: "Current Streak", value: "\(progressManager.currentStreak)", icon: "flame.fill", color: .mindBloomPink)
                                StatisticRow(title: "Best Streak", value: "\(progressManager.bestStreak)", icon: "trophy.fill", color: .mindBloomGold)
                                StatisticRow(title: "Memory Master Best", value: "\(progressManager.memoryGameScore)", icon: "brain", color: .mindBloomTurquoise)
                                StatisticRow(title: "Pattern Game Best", value: "\(progressManager.patternGameScore)", icon: "square.grid.3x3", color: .mindBloomPink)
                                StatisticRow(title: "Quick Thinking Best", value: "\(progressManager.quickGameScore)", icon: "bolt.fill", color: .mindBloomGold)
                                StatisticRow(title: "Logic Challenge Best", value: "\(progressManager.logicGameScore)", icon: "puzzlepiece.fill", color: .mindBloomLavender)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Reset Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Data Management")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                            
                            Button("Reset All Progress") {
                                showResetAlert = true
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .padding(.horizontal, 24)
                        }
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.mindBloomTurquoise)
                }
            }
        }
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                progressManager.resetProgress()
            }
        } message: {
            Text("Are you sure you want to reset all your progress? This action cannot be undone.")
        }
    }
}

struct StatisticRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
                .font(.body)
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.mindBloomLavender.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Pattern Puzzle Game
struct PatternPuzzleView: View {
    @Binding var score: Int
    @Binding var gameCompleted: Bool
    @State private var currentLevel = 1
    @State private var patterns: [PatternItem] = []
    @State private var userPattern: [PatternItem] = []
    @State private var showingPattern = true
    @State private var gameState: PatternGameState = .showing
    @State private var lives = 3
    @State private var correctAnswers = 0
    
    enum PatternGameState {
        case showing, playing, correct, wrong, finished
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Level \(currentLevel)")
                .font(.title2)
                .foregroundColor(.mindBloomGold)
            
            HStack(spacing: 20) {
                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.mindBloomPink)
                    Text("\(lives)")
                        .foregroundColor(.white)
                }
                
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.mindBloomTurquoise)
                    Text("\(correctAnswers)")
                        .foregroundColor(.white)
                }
            }
            
            VStack(spacing: 8) {
                Text(gameState == .showing ? "Memorize the sequence" : "Tap in the same order")
                    .font(.headline)
                    .foregroundColor(.white)
                
                if gameState == .playing && userPattern.count > 0 {
                    Text("Step \(userPattern.count + 1) of \(patterns.count)")
                        .font(.subheadline)
                        .foregroundColor(.mindBloomGold)
                }
            }
            
            // Pattern grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(0..<9, id: \.self) { index in
                    PatternSquareView(
                        index: index,
                        isActive: patterns.contains(where: { $0.position == index }),
                        isUserActive: userPattern.contains(where: { $0.position == index }),
                        gameState: gameState,
                        patterns: patterns
                    ) {
                        if gameState == .playing {
                            handleSquareTap(index)
                        }
                    }
                }
            }
            .padding()
            
            if gameState == .finished {
                VStack(spacing: 16) {
                    Text("Game Complete!")
                        .font(.title)
                        .foregroundColor(.mindBloomGold)
                    
                    Text("Final Score: \(score)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            startNewLevel()
        }
    }
    
    func startNewLevel() {
        patterns = generatePattern(level: currentLevel)
        userPattern = []
        gameState = .showing
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(currentLevel) * 0.8 + 1.0) {
            gameState = .playing
        }
    }
    
    func generatePattern(level: Int) -> [PatternItem] {
        let patternLength = min(level + 2, 9) // Увеличиваем до 9 элементов максимум
        var pattern: [PatternItem] = []
        var usedPositions: Set<Int> = []
        
        for i in 0..<patternLength {
            var position: Int
            repeat {
                position = Int.random(in: 0..<9)
            } while usedPositions.contains(position)
            
            usedPositions.insert(position)
            pattern.append(PatternItem(position: position, order: i))
        }
        
        return pattern
    }
    
    func handleSquareTap(_ index: Int) {
        // Найти нужный элемент в правильной последовательности
        let expectedOrder = userPattern.count
        
        if let correctPatternItem = patterns.first(where: { $0.order == expectedOrder && $0.position == index }) {
            // Правильный элемент в правильном порядке!
            userPattern.append(correctPatternItem)
            
            if userPattern.count == patterns.count {
                // Уровень завершен!
                gameState = .correct
                correctAnswers += 1
                let levelScore = currentLevel * 20
                score += levelScore
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    if currentLevel >= 12 {
                        gameState = .finished
                        gameCompleted = true
                    } else {
                        currentLevel += 1
                        startNewLevel()
                    }
                }
            }
        } else {
            // Неправильный элемент или неправильный порядок
            gameState = .wrong
            lives -= 1
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                if lives <= 0 {
                    gameState = .finished
                    gameCompleted = true
                } else {
                    startNewLevel()
                }
            }
        }
    }
}

struct PatternItem {
    let position: Int
    let order: Int
}

struct PatternSquareView: View {
    let index: Int
    let isActive: Bool
    let isUserActive: Bool
    let gameState: PatternPuzzleView.PatternGameState
    let patterns: [PatternItem]
    let action: () -> Void
    
    var backgroundColor: Color {
        switch gameState {
        case .showing:
            return isActive ? Color.mindBloomTurquoise : Color.mindBloomLavender.opacity(0.3)
        case .playing:
            return isUserActive ? Color.mindBloomPink : Color.mindBloomLavender.opacity(0.3)
        case .correct:
            return isActive ? Color.mindBloomGold : Color.mindBloomLavender.opacity(0.3)
        case .wrong:
            return isUserActive ? Color.red : (isActive ? Color.mindBloomTurquoise : Color.mindBloomLavender.opacity(0.3))
        case .finished:
            return Color.mindBloomLavender.opacity(0.3)
        }
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.mindBloomLavender, lineWidth: 2)
                    )
                
                // Показать номер последовательности во время показа паттерна
                if gameState == .showing && isActive,
                   let patternItem = getPatternItem() {
                    Text("\(patternItem.order + 1)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: backgroundColor)
        }
        .disabled(gameState != .playing)
    }
    
    private func getPatternItem() -> PatternItem? {
        return patterns.first(where: { $0.position == index })
    }
}

// MARK: - Quick Thinking Game
struct QuickThinkingView: View {
    @Binding var score: Int
    @Binding var gameCompleted: Bool
    @State private var currentQuestion = 0
    @State private var timeRemaining = 30
    @State private var questions: [QuickQuestion] = []
    @State private var correctAnswers = 0
    @State private var gameActive = false
    @State private var selectedAnswer: Int?
    @State private var showingResult = false
    @State private var selectedDifficulty: QuickDifficulty = .normal
    @State private var currentRound = 1
    
    enum QuickDifficulty: String, CaseIterable {
        case easy = "Easy (45s)"
        case normal = "Normal (30s)"
        case hard = "Hard (20s)"
        case extreme = "Extreme (15s)"
        
        var timeLimit: Int {
            switch self {
            case .easy: return 45
            case .normal: return 30
            case .hard: return 20
            case .extreme: return 15
            }
        }
        
        var scoreMultiplier: Int {
            switch self {
            case .easy: return 1
            case .normal: return 2
            case .hard: return 3
            case .extreme: return 5
            }
        }
    }
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 30) {
            if !gameActive {
                VStack(spacing: 20) {
                    Text("Quick Thinking Challenge")
                        .font(.title2)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Round \(currentRound) of 4")
                        .font(.headline)
                        .foregroundColor(.mindBloomGold)
                    
                    Text("Choose your difficulty:")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                    
                    VStack(spacing: 12) {
                        ForEach(QuickDifficulty.allCases, id: \.self) { difficulty in
                            Button(difficulty.rawValue) {
                                selectedDifficulty = difficulty
                                startGame()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                }
            } else {
                VStack(spacing: 20) {
                    HStack {
                        HStack {
                            Image(systemName: "timer")
                                .foregroundColor(.mindBloomPink)
                            Text("\(timeRemaining)s")
                                .foregroundColor(.white)
                                .font(.headline)
                        }
                        
                        Spacer()
                        
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.mindBloomTurquoise)
                            Text("\(correctAnswers)")
                                .foregroundColor(.white)
                                .font(.headline)
                        }
                    }
                    
                    if currentQuestion < questions.count {
                        let question = questions[currentQuestion]
                        
                        VStack(spacing: 20) {
                            Text(question.question)
                                .font(.title2)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding()
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(0..<question.options.count, id: \.self) { index in
                                    Button(question.options[index]) {
                                        selectAnswer(index)
                                    }
                                    .buttonStyle(QuickAnswerButtonStyle(
                                        isSelected: selectedAnswer == index,
                                        isCorrect: showingResult && index == question.correctAnswer,
                                        isWrong: showingResult && selectedAnswer == index && index != question.correctAnswer
                                    ))
                                    .disabled(showingResult)
                                }
                            }
                        }
                    }
                    
                    if timeRemaining == 0 {
                        VStack(spacing: 16) {
                            Text("Time's Up!")
                                .font(.title)
                                .foregroundColor(.mindBloomGold)
                            
                            Text("Correct Answers: \(correctAnswers)")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text("Final Score: \(score)")
                                .font(.headline)
                                .foregroundColor(.mindBloomTurquoise)
                        }
                    }
                }
            }
        }
        .onReceive(timer) { _ in
            if gameActive && timeRemaining > 0 {
                timeRemaining -= 1
                if timeRemaining == 0 {
                    endGame()
                }
            }
        }
    }
    
    func startGame() {
        questions = generateQuestions()
        currentQuestion = 0
        correctAnswers = 0
        timeRemaining = selectedDifficulty.timeLimit
        gameActive = true
        selectedAnswer = nil
        showingResult = false
    }
    
    func generateQuestions() -> [QuickQuestion] {
        var questions: [QuickQuestion] = []
        
        // Math questions
        for _ in 0..<20 {
            let a = Int.random(in: 1...20)
            let b = Int.random(in: 1...20)
            let operation = Int.random(in: 0...2)
            
            var question: String
            var correct: Int
            
            switch operation {
            case 0: // Addition
                question = "\(a) + \(b) = ?"
                correct = a + b
            case 1: // Subtraction
                question = "\(a + b) - \(a) = ?"
                correct = b
            default: // Multiplication
                let smallA = Int.random(in: 1...10)
                let smallB = Int.random(in: 1...10)
                question = "\(smallA) × \(smallB) = ?"
                correct = smallA * smallB
            }
            
            var options = [correct]
            while options.count < 4 {
                let wrong = correct + Int.random(in: -10...10)
                if wrong != correct && wrong > 0 && !options.contains(wrong) {
                    options.append(wrong)
                }
            }
            options.shuffle()
            
            let correctIndex = options.firstIndex(of: correct)!
            questions.append(QuickQuestion(
                question: question,
                options: options.map { "\($0)" },
                correctAnswer: correctIndex
            ))
        }
        
        // Logic questions
        let logicQuestions = [
            QuickQuestion(question: "What comes next? 2, 4, 8, 16, ?", options: ["24", "32", "20", "28"], correctAnswer: 1),
            QuickQuestion(question: "Which is different?", options: ["Cat", "Dog", "Bird", "Car"], correctAnswer: 3),
            QuickQuestion(question: "How many sides does a hexagon have?", options: ["5", "6", "7", "8"], correctAnswer: 1),
            QuickQuestion(question: "What is 50% of 80?", options: ["30", "40", "45", "35"], correctAnswer: 1),
        ]
        
        questions.append(contentsOf: logicQuestions)
        return questions.shuffled()
    }
    
    func selectAnswer(_ index: Int) {
        selectedAnswer = index
        showingResult = true
        
        if index == questions[currentQuestion].correctAnswer {
            correctAnswers += 1
            score += 10 * selectedDifficulty.scoreMultiplier
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            nextQuestion()
        }
    }
    
    func nextQuestion() {
        currentQuestion += 1
        selectedAnswer = nil
        showingResult = false
        
        if currentQuestion >= questions.count {
            currentQuestion = 0
            questions.shuffle()
        }
    }
    
    func endGame() {
        gameActive = false
        score += correctAnswers * 5 * selectedDifficulty.scoreMultiplier // Bonus points
        
        if currentRound >= 4 {
            gameCompleted = true
        } else {
            // Переход к следующему раунду
            currentRound += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                // Автоматически выбираем следующую сложность или даём выбрать
                if currentRound == 2 {
                    selectedDifficulty = .normal
                } else if currentRound == 3 {
                    selectedDifficulty = .hard
                } else if currentRound == 4 {
                    selectedDifficulty = .extreme
                }
            }
        }
    }
}

struct QuickQuestion {
    let question: String
    let options: [String]
    let correctAnswer: Int
}

struct QuickAnswerButtonStyle: ButtonStyle {
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
    
    var backgroundColor: Color {
        if isCorrect {
            return Color.mindBloomTurquoise
        } else if isWrong {
            return Color.red
        } else if isSelected {
            return Color.mindBloomPink
        } else {
            return Color.mindBloomLavender.opacity(0.6)
        }
    }
}

// MARK: - Logic Challenge Game
struct LogicChallengeView: View {
    @Binding var score: Int
    @Binding var gameCompleted: Bool
    @State private var currentPuzzle = 0
    @State private var puzzles: [LogicPuzzle] = []
    @State private var userAnswer: String = ""
    @State private var showingHint = false
    @State private var attempts = 0
    @State private var solvedPuzzles = 0
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Puzzle \(currentPuzzle + 1)/\(puzzles.count)")
                    .font(.headline)
                    .foregroundColor(.mindBloomGold)
                
                Spacer()
                
                Text("Solved: \(solvedPuzzles)")
                    .font(.headline)
                    .foregroundColor(.mindBloomTurquoise)
            }
            .padding(.horizontal)
            
            if currentPuzzle < puzzles.count {
                let puzzle = puzzles[currentPuzzle]
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text(puzzle.question)
                            .font(.title3)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        if puzzle.type == .sequence {
                            Text("Find the pattern and enter the next number")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        TextField("Your answer", text: $userAnswer)
                            .textFieldStyle(LogicTextFieldStyle())
                            .keyboardType(puzzle.type == .sequence ? .numberPad : .default)
                        
                        HStack(spacing: 16) {
                            Button("Submit") {
                                checkAnswer()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(userAnswer.isEmpty)
                            
                            Button(showingHint ? "Hide Hint" : "Hint") {
                                showingHint.toggle()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                        
                        if showingHint {
                            Text(puzzle.hint)
                                .font(.body)
                                .foregroundColor(.mindBloomLavender)
                                .multilineTextAlignment(.center)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.mindBloomLavender.opacity(0.1))
                                )
                        }
                        
                        if attempts > 0 {
                            Text("Attempts: \(attempts)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
            } else {
                VStack(spacing: 20) {
                    Text("All Puzzles Complete!")
                        .font(.title)
                        .foregroundColor(.mindBloomGold)
                    
                    Text("Puzzles Solved: \(solvedPuzzles)/\(puzzles.count)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Final Score: \(score)")
                        .font(.headline)
                        .foregroundColor(.mindBloomTurquoise)
                }
            }
        }
        .onAppear {
            setupPuzzles()
        }
    }
    
    func setupPuzzles() {
        puzzles = [
            LogicPuzzle(
                question: "What comes next in this sequence?\n2, 6, 12, 20, 30, ?",
                answer: "42",
                hint: "Look at the differences between consecutive numbers",
                type: .sequence
            ),
            LogicPuzzle(
                question: "I am thinking of a number. When I multiply it by 3 and add 7, I get 25. What is the number?",
                answer: "6",
                hint: "Work backwards: 25 - 7 = 18, then 18 ÷ 3 = ?",
                type: .math
            ),
            LogicPuzzle(
                question: "Complete the pattern:\n1, 1, 2, 3, 5, 8, ?",
                answer: "13",
                hint: "Each number is the sum of the two previous numbers",
                type: .sequence
            ),
            LogicPuzzle(
                question: "What is the missing number?\n4, 9, 16, 25, ?, 49",
                answer: "36",
                hint: "These are perfect squares: 2², 3², 4², 5², ?², 7²",
                type: .sequence
            ),
            LogicPuzzle(
                question: "A farmer has 17 sheep. All but 9 die. How many sheep are left?",
                answer: "9",
                hint: "Read carefully - 'all but 9' means 9 remain alive",
                type: .word
            ),
            LogicPuzzle(
                question: "What comes next?\n1, 4, 9, 16, 25, 36, ?",
                answer: "49",
                hint: "These are consecutive perfect squares",
                type: .sequence
            ),
            LogicPuzzle(
                question: "What number should replace the question mark?\n3, 7, 15, 31, 63, ?",
                answer: "127",
                hint: "Each number is double the previous plus 1",
                type: .sequence
            ),
            LogicPuzzle(
                question: "If 5 cats catch 5 mice in 5 minutes, how many cats are needed to catch 100 mice in 100 minutes?",
                answer: "5",
                hint: "Think about the rate: each cat catches 1 mouse per 5 minutes",
                type: .math
            ),
            LogicPuzzle(
                question: "Complete the sequence:\n2, 3, 5, 7, 11, 13, ?",
                answer: "17",
                hint: "These are prime numbers in order",
                type: .sequence
            ),
            LogicPuzzle(
                question: "What comes next?\n1, 8, 27, 64, 125, ?",
                answer: "216",
                hint: "These are perfect cubes: 1³, 2³, 3³, 4³, 5³, ?³",
                type: .sequence
            ),
            LogicPuzzle(
                question: "A clock shows 3:15. What is the angle between the hour and minute hands?",
                answer: "7.5",
                hint: "The minute hand moves 6° per minute, hour hand moves 0.5° per minute",
                type: .math
            ),
            LogicPuzzle(
                question: "What number comes next?\n0, 1, 4, 9, 16, 25, ?",
                answer: "36",
                hint: "These are squares: 0², 1², 2², 3², 4², 5², ?²",
                type: .sequence
            ),
            LogicPuzzle(
                question: "If you have 3 apples and you take away 2, how many do you have?",
                answer: "2",
                hint: "You took 2 apples, so you have the 2 you took",
                type: .word
            ),
            LogicPuzzle(
                question: "What's the next number?\n2, 6, 18, 54, ?",
                answer: "162",
                hint: "Each number is multiplied by 3",
                type: .sequence
            ),
            LogicPuzzle(
                question: "Complete: 100, 81, 64, 49, 36, 25, ?",
                answer: "16",
                hint: "These are perfect squares in descending order: 10², 9², 8², 7², 6², 5², ?²",
                type: .sequence
            )
        ]
    }
    
    func checkAnswer() {
        let puzzle = puzzles[currentPuzzle]
        attempts += 1
        
        if userAnswer.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) == puzzle.answer.lowercased() {
            // Correct answer!
            solvedPuzzles += 1
            let puzzleScore = max(50 - (attempts - 1) * 10, 10) // Bonus for fewer attempts
            score += puzzleScore
            
            // Move to next puzzle
            currentPuzzle += 1
            userAnswer = ""
            attempts = 0
            showingHint = false
            
            if currentPuzzle >= puzzles.count {
                gameCompleted = true
            }
        } else {
            // Wrong answer - shake animation could be added here
            if attempts >= 3 {
                showingHint = true
            }
        }
    }
}

struct LogicPuzzle {
    let question: String
    let answer: String
    let hint: String
    let type: PuzzleType
    
    enum PuzzleType {
        case sequence, math, word
    }
}

struct LogicTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.mindBloomLavender.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.mindBloomLavender, lineWidth: 1)
                    )
            )
            .foregroundColor(.white)
    }
}

// MARK: - Main Content View
struct ContentView: View {
    @StateObject private var progressManager = UserProgressManager()
    @State private var showOnboarding = false
    
    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView(showOnboarding: $showOnboarding, progressManager: progressManager)
            } else {
                HomeView(progressManager: progressManager)
            }
        }
        .onAppear {
            showOnboarding = !progressManager.hasCompletedOnboarding
        }
    }
}

#Preview {
    ContentView()
}