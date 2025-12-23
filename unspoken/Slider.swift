import SwiftUI
import UIKit

// MARK: - Модели
struct PollItem: Identifiable {
    let id = UUID()
    let category: String
    let color: Color
    let options: [Filter]?
}

struct Filter: Identifiable, Equatable, Hashable {
    let id = UUID()
    let title: String
    let icon: String?
    let isAdult: Bool
    let color: Color?
    
    init(title: String, icon: String? = nil, isAdult: Bool = false, color: Color? = nil) {
        self.title = title
        self.icon = icon
        self.isAdult = isAdult
        self.color = color
    }
}

struct Question: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let category: String
}

// MARK: - Главный экран
struct HonestPollView: View {
    @State private var selectedFilter: Filter? = nil
    @Namespace private var cardsNamespace
    @State private var favorites: Set<UUID> = []
    @State private var selectedTab: Int = 0
    @State private var polls: [PollItem]
    
    // Состояния для экрана вопросов
    @State private var showSwipe = false
    @State private var currentQuestions: [Question] = []
    @State private var currentColor: Color = .gray
    
    // Тема из окружения
    @Environment(\.colorScheme) private var colorScheme
    
    init() {
        let filters: [Filter] = [
            Filter(title: "emotions", icon: "face.smiling.fill", color: .pink),
            Filter(title: "feelings", icon: "heart.text.square.fill", color: .red),
            Filter(title: "intimacy", icon: "heart.circle.fill", color: .purple),
            Filter(title: "emotional", icon: "theatermasks.circle.fill", color: .orange),
            Filter(title: "worldview", icon: "globe", color: .blue),
            Filter(title: "alignment", icon: "slider.horizontal.3", color: .teal),
            Filter(title: "romance", icon: "sparkles", color: .pink),
            Filter(title: "flirt", icon: "message.circle.fill", color: .yellow),
            Filter(title: "premium", icon: "star.circle.fill", color: .gray),
            Filter(title: "conflict", icon: "bolt.circle.fill", color: .orange),
            Filter(title: "differences", icon: "circle.lefthalf.filled", color: .indigo),
            Filter(title: "honesty", icon: "checkmark.seal.fill", color: .green),
            Filter(title: "growth", icon: "arrow.up.right.circle.fill", color: .mint),
            Filter(title: "18+", icon: "exclamationmark.octagon.fill", isAdult: true, color: .red),
            Filter(title: "values", icon: "list.bullet", color: .cyan),
            Filter(title: "beliefs", icon: "book.closed.fill", color: .blue.opacity(0.7)),
            Filter(title: "future", icon: "calendar", color: .green.opacity(0.7)),
            Filter(title: "plans", icon: "calendar.badge.clock", color: .green),
            Filter(title: "goals", icon: "target", color: .mint),
            Filter(title: "dreams", icon: "moon.stars.fill", color: .purple.opacity(0.8)),
            Filter(title: "fun", icon: "gamecontroller.fill", color: .yellow),
            Filter(title: "playful", icon: "face.smiling.fill", color: .orange),
            Filter(title: "humor", icon: "face.smiling.fill", color: .pink.opacity(0.8)),
            Filter(title: "lighthearted", icon: "sun.max.fill", color: .yellow.opacity(0.8)),
            Filter(title: "memories", icon: "photo.on.rectangle", color: .purple),
            Filter(title: "nostalgia", icon: "clock.arrow.circlepath", color: .indigo),
            Filter(title: "connection", icon: "link", color: .teal),
            Filter(title: "bonding", icon: "person.2.fill", color: .blue),
            Filter(title: "selfgrowth", icon: "arrow.up.right.circle.fill", color: .mint),
            Filter(title: "reflection", icon: "rectangle.and.text.magnifyingglass", color: .gray),
            Filter(title: "learning", icon: "book.fill", color: .blue.opacity(0.9))
        ]
        let byTitle = Dictionary(uniqueKeysWithValues: filters.map { ($0.title.lowercased(), $0) })
        func makeFilters(named titles: [String]) -> [Filter] {
            titles.compactMap { byTitle[$0.lowercased()] }
        }
        _polls = State(initialValue: [
            PollItem(
                category: "emotions & feelings",
                color: Color(red: 0.95, green: 0.75, blue: 0.7),
                options: makeFilters(named: ["emotions", "feelings", "intimacy", "emotional"])
            ),
            PollItem(
                category: "values & beliefs",
                color: Color(red: 0.5, green: 0.7, blue: 0.85),
                options: makeFilters(named: ["values", "beliefs", "worldview", "alignment"])
            ),
            PollItem(
                category: "relationships & intimacy",
                color: Color(red: 0.85, green: 0.5, blue: 0.4),
                options: makeFilters(named: ["intimacy", "romance", "flirt", "premium"])
            ),
            PollItem(
                category: "conflicts & differences",
                color: Color(red: 0.9, green: 0.6, blue: 0.3),
                options: makeFilters(named: ["conflict", "differences", "honesty", "growth"])
            ),
            PollItem(
                category: "future & goals",
                color: Color(red: 0.4, green: 0.8, blue: 0.6),
                options: makeFilters(named: ["future", "plans", "goals", "dreams"])
            ),
            PollItem(
                category: "fun & games",
                color: Color(red: 0.95, green: 0.85, blue: 0.35),
                options: makeFilters(named: ["fun", "playful", "humor", "lighthearted"])
            ),
            PollItem(
                category: "memories & moments",
                color: Color(red: 0.75, green: 0.6, blue: 0.9),
                options: makeFilters(named: ["memories", "nostalgia", "connection", "bonding"])
            ),
            PollItem(
                category: "self-discovery",
                color: Color(red: 0.6, green: 0.9, blue: 0.75),
                options: makeFilters(named: ["selfgrowth", "reflection", "learning", "intimacy"])
            )
        ])
        self.filters = filters
    }
    
    let filters: [Filter]
    
    private var filterByTitle: [String: Filter] {
        Dictionary(uniqueKeysWithValues: filters.map { ($0.title.lowercased(), $0) })
    }
    
    private func filters(named titles: [String]) -> [Filter] {
        titles.compactMap { filterByTitle[$0.lowercased()] }
    }
    
    private var visiblePolls: [PollItem] {
        guard let selected = selectedFilter else { return polls }
        return polls.compactMap { poll in
            guard let opts = poll.options else { return nil }
            let hasSelected = opts.contains { $0.title.caseInsensitiveCompare(selected.title) == .orderedSame }
            return hasSelected ? poll : nil
        }
    }
    
    // Динамический фон для темы
    private var appBackground: LinearGradient {
        if colorScheme == .light {
            return LinearGradient(
                colors: [Color(.systemGroupedBackground), Color(.secondarySystemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [Color(red: 0.08, green: 0.08, blue: 0.1), Color(red: 0.05, green: 0.05, blue: 0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // Home
                NavigationStack {
                    ZStack {
                        appBackground
                            .ignoresSafeArea()
                        VStack(spacing: 0) {
                            headerView
                            filterBar
                            ScrollView(.vertical, showsIndicators: false) {
                                VStack(spacing: 25) {
                                    ForEach(Array(visiblePolls.enumerated()), id: \.element.id) { index, poll in
                                        PollCard(
                                            poll: poll,
                                            isFavorite: favorites.contains(poll.id),
                                            onToggleFavorite: {
                                                if favorites.contains(poll.id) {
                                                    favorites.remove(poll.id)
                                                } else {
                                                    favorites.insert(poll.id)
                                                }
                                            },
                                            filteredOptionsOverride: nil,
                                            onOpen: {
                                                // NEW: загружаем вопросы из JSON
                                                let key = mapCategoryKey(from: poll.category)
                                                do {
                                                    let strings = try QuestionsRepository.shared.questions(for: key, limit: 40, shuffle: true)
                                                    currentQuestions = strings.map { Question(text: $0, category: poll.category) }
                                                } catch {
                                                    // fallback: если что-то не так — пустой массив
                                                    currentQuestions = []
                                                    print("Failed to load questions: \(error)")
                                                }
                                                currentColor = poll.color
                                                showSwipe = true
                                            }
                                        )
                                        .transition(
                                            .asymmetric(
                                                insertion:
                                                    .opacity
                                                    .combined(with: .scale(scale: 0.96))
                                                    .combined(with: .move(edge: .bottom)),
                                                removal:
                                                    .opacity
                                                    .combined(with: .move(edge: .top))
                                            )
                                        )
                                        .animation(
                                            .spring(response: 0.7, dampingFraction: 0.85)
                                                .delay(0.05 * Double(index)),
                                            value: selectedFilter?.id
                                        )
                                        .matchedGeometryEffect(id: poll.id, in: cardsNamespace, isSource: true)
                                    }
                                }
                                .padding(.top, 20)
                                .padding(.bottom, 120)
                                .id(selectedFilter?.id ?? UUID())
                            }
                        }
                    }
                }
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)
                
                // Favorites
                NavigationStack {
                    ZStack {
                        appBackground
                            .ignoresSafeArea()
                        VStack(spacing: 0) {
                            HStack {
                                Text("favorites")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "heart.circle.fill")
                                    .font(.title3)
                                    .padding(12)
                                    .background(Circle().fill(Color.primary.opacity(0.1)))
                                    .foregroundColor(.primary)
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                            
                            filterBar
                            
                            ScrollView(.vertical, showsIndicators: false) {
                                VStack(spacing: 25) {
                                    let favoritePolls: [PollItem] = polls.filter { favorites.contains($0.id) }
                                    
                                    let visibleFavorites: [PollItem] = {
                                        guard let selected = selectedFilter else { return favoritePolls }
                                        return favoritePolls.compactMap { poll in
                                            guard let opts = poll.options else { return nil }
                                            let hasSelected = opts.contains { $0.title.caseInsensitiveCompare(selected.title) == .orderedSame }
                                            return hasSelected ? poll : nil
                                        }
                                    }()
                                    
                                    if visibleFavorites.isEmpty {
                                        VStack(spacing: 12) {
                                            Image(systemName: "heart.slash")
                                                .font(.system(size: 38, weight: .semibold))
                                                .foregroundColor(.primary.opacity(0.8))
                                            Text("No favorites yet")
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                            Text(selectedFilter == nil ? "Add cards to your favorites to see them here." : "No favorites match the selected filter.")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                            
                                            Button {
                                                selectedTab = 0
                                            } label: {
                                                HStack(spacing: 8) {
                                                    Image(systemName: "line.3.horizontal.decrease.circle")
                                                    Text("Browse all")
                                                }
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 10)
                                                .background(Color.primary.opacity(0.15))
                                                .foregroundColor(.primary)
                                                .clipShape(Capsule())
                                            }
                                            .padding(.top, 4)
                                        }
                                        .padding(.top, 60)
                                    } else {
                                        ForEach(Array(visibleFavorites.enumerated()), id: \.element.id) { _, poll in
                                            PollCard(
                                                poll: poll,
                                                isFavorite: favorites.contains(poll.id),
                                                onToggleFavorite: {
                                                    if favorites.contains(poll.id) {
                                                        favorites.remove(poll.id)
                                                    } else {
                                                        favorites.insert(poll.id)
                                                    }
                                                },
                                                filteredOptionsOverride: nil,
                                                onOpen: {
                                                    let key = mapCategoryKey(from: poll.category)
                                                    do {
                                                        let strings = try QuestionsRepository.shared.questions(for: key, limit: 40, shuffle: true)
                                                        currentQuestions = strings.map { Question(text: $0, category: poll.category) }
                                                    } catch {
                                                        currentQuestions = []
                                                        print("Failed to load questions: \(error)")
                                                    }
                                                    currentColor = poll.color
                                                    showSwipe = true
                                                }
                                            )
                                        }
                                    }
                                }
                                .padding(.top, 20)
                                .padding(.bottom, 120)
                                .id("favorites-\(selectedFilter?.id.uuidString ?? "all")-\(favorites.count)")
                            }
                        }
                    }
                }
                .tabItem { Label("Favorites", systemImage: "heart.fill") }
                .tag(1)
                
                // Settings заглушка
                NavigationStack {
                    SettingsView()
                }
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(2)
            }

            // Floating add button (hide on Settings tab)
            if selectedTab != 2 && selectedTab != 1 {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            print("Plus tapped")
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(colorScheme == .light ? .white : .black)
                                .frame(width: 72, height: 72)
                                .background(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: colorScheme == .light ? [.black, .black.opacity(0.9)] : [.white, .white.opacity(0.9)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
                                )
                        }
                        .buttonStyle(.plain)
                        .scaleEffect(1.0)
                        .pressableScale()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
                .ignoresSafeArea(.keyboard)
            }
        }
        .fullScreenCover(isPresented: $showSwipe) {
            QuestionSwipeView(questions: currentQuestions, categoryColor: currentColor) { answers in
                print("Answers:", answers)
            }
            .id(currentQuestions.map(\.id).hashValue ^ currentColor.hashValue)
        }
    }
    
    // MARK: - Сабвью
    private var headerView: some View {
        HStack {
            Text("unspoken")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "star.circle.fill")
                .font(.title3)
                .padding(12)
                .background(Circle().fill(Color.primary.opacity(0.1)))
                .foregroundColor(.primary)
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                Button {
                    if selectedTab == 0 {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            selectedFilter = nil
                        }
                    } else {
                        selectedFilter = nil
                    }
                } label: {
                    Label("All", systemImage: "line.3.horizontal.decrease.circle.fill")
                        .labelStyle(.titleAndIcon)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(selectedFilter == nil ? Color.primary.opacity(0.15) : Color.clear)
                        .foregroundColor(selectedFilter == nil ? .primary : .secondary)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.primary.opacity(0.1), lineWidth: 1))
                        .scaleEffect(selectedFilter == nil ? 1.0 : 0.98)
                        .animation(.easeOut(duration: 0.15), value: selectedFilter == nil)
                }
                
                ForEach(filters) { filter in
                    Button {
                        if selectedTab == 0 {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                selectedFilter = filter
                            }
                        } else {
                            selectedFilter = filter
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if let icon = filter.icon {
                                Image(systemName: icon)
                            }
                            Text(filter.title)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background((selectedFilter == filter ? Color.primary.opacity(0.15) : Color.clear))
                        .foregroundColor(selectedFilter == filter ? .primary : .secondary)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.primary.opacity(0.1), lineWidth: 1))
                        .scaleEffect(selectedFilter == filter ? 1.0 : 0.98)
                        .animation(.easeOut(duration: 0.15), value: selectedFilter == filter)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom, 20)
        }
    }
    
    // Маппинг видимых “крупных” категорий к ключам JSON
    private func mapCategoryKey(from categoryTitle: String) -> CategoryKey {
        let lower = categoryTitle.lowercased()
        if lower.contains("emotion") || lower.contains("feeling") {
            return .emotionsFeelings
        }
        if lower.contains("jealousy") || lower.contains("boundaries") || lower.contains("conflict") || lower.contains("difference") {
            return .jealousyBoundaries
        }
        if lower.contains("future") || lower.contains("goal") || lower.contains("commitment") || lower.contains("plans") {
            return .futureCommitment
        }
        if lower.contains("intimacy") || lower.contains("relationship") || lower.contains("romance") || lower.contains("flirt") {
            return .intimacyDesire
        }
        if lower.contains("fun") || lower.contains("games") || lower.contains("daily") {
            return .funDailyLife
        }
        if lower.contains("secret") || lower.contains("confession") || lower.contains("honesty") {
            return .secretsConfessions
        }
        if lower.contains("self") || lower.contains("growth") || lower.contains("discovery") || lower.contains("learning") || lower.contains("reflection") {
            return .personalGrowthChange
        }
        // Дефолт — эмоции
        return .emotionsFeelings
    }
}

// MARK: - Карточка опроса
struct PollCard: View {
    let poll: PollItem
    let isFavorite: Bool
    let onToggleFavorite: () -> Void
    let filteredOptionsOverride: [Filter]?
    let onOpen: (() -> Void)?
    
    @State private var burstKey: Int = 0
    @State private var showBurst: Bool = false
    @State private var isPressed: Bool = false
    @State private var appear: Bool = false
    
    init(
        poll: PollItem,
        isFavorite: Bool,
        onToggleFavorite: @escaping () -> Void,
        filteredOptionsOverride: [Filter]? = nil,
        onOpen: (() -> Void)? = nil
    ) {
        self.poll = poll
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
        self.filteredOptionsOverride = filteredOptionsOverride
        self.onOpen = onOpen
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 15) {
                Text(poll.category)
                    .font(.system(size: 22, weight: .bold))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                
                if let options = (filteredOptionsOverride ?? poll.options) {
                    FlowLayout(alignment: .leading, spacingX: 8, spacingY: 8) {
                        ForEach(options) { filter in
                            HStack(spacing: 6) {
                                if let icon = filter.icon {
                                    Image(systemName: icon)
                                }
                                Text(filter.title)
                            }
                            .font(.system(size: 14, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                (filter.color ?? .white).opacity(0.28),
                                                (filter.color ?? .white).opacity(0.16)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.white.opacity(0.25), lineWidth: 0.8)
                                    )
                            )
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 8)
                            .animation(.spring(response: 0.6, dampingFraction: 0.85).delay(Double(options.firstIndex(of: filter) ?? 0) * 0.03), value: appear)
                        }
                    }
                }
            }
            .padding(25)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    // Базовая форма
                    PollCardShape()
                        .fill(
                            LinearGradient(
                                colors: [
                                    poll.color.opacity(0.9),
                                    poll.color.opacity(0.7)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Сверху «стеклянный» слой
                    PollCardShape()
                        .fill(.ultraThinMaterial)
                        .opacity(0.25)
                    
                    // Обводка с градиентом
                    PollCardShape()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.45),
                                    Color.white.opacity(0.15),
                                    Color.white.opacity(0.35)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.1
                        )
                        .blendMode(.plusLighter)
                }
            )
            .background(
                // Мягкая тень/свечение
                PollCardShape()
                    .fill(poll.color.opacity(0.45))
                    .blur(radius: 40)
                    .opacity(0.5)
                    .offset(y: 10)
            )
            .clipShape(PollCardShape())
            .padding(.horizontal)
            .scaleEffect(isPressed ? 0.985 : 1.0)
            .onAppear {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.85)) {
                    appear = true
                }
            }
            // Открытие по тапу
            .onTapGesture {
                onOpen?()
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            // Лёгкий long-press
            .onLongPressGesture(minimumDuration: 0.05, pressing: { pressing in
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    isPressed = pressing
                }
            }, perform: {})
            
            // Favorite + частицы — фикс смещения
            ZStack {
                // Фиксируем область сердечка по размеру, чтобы layout не прыгал
                ZStack {
                    Button {
                        let willBecomeFavorite = !isFavorite
                        onToggleFavorite()
                        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                        if willBecomeFavorite {
                            burstKey &+= 1
                            showBurst = true
                            Task { @MainActor in
                                try? await Task.sleep(nanoseconds: 800_000_000)
                                showBurst = false
                            }
                        }
                    } label: {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(isFavorite ? .red : .white)
                            .frame(width: 38, height: 38)
                            .background(
                                // Заменили материал на контролируемый прозрачный фон, чтобы не «вспыхивал» белым
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.14),
                                                Color.white.opacity(0.06)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                                    .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                    // Отключаем неявные анимации layout при смене heart/heart.fill
                    .animation(nil, value: isFavorite)
                    .transaction { t in t.animation = nil }
                }
                .frame(width: 56, height: 56) // фиксированная зона сердечка
            }
            .padding(.trailing, 28)
            .padding(.top, 18)
        }
    }
}

struct PollCardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cornerRadius: CGFloat = 35
        path.addRoundedRect(in: rect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius))
        return path
    }
}

// MARK: - Эмиттер частиц
private struct ParticleBurstView: View {
    enum ShapeKind {
        case circle
        case heart
        case mixed
    }
    
    struct Particle: Identifiable {
        let id = UUID()
        let angle: Angle
        let speed: CGFloat
        let size: CGFloat
        let color: Color
        let rotation: Angle
        let isHeart: Bool
    }
    
    let key: Int
    let colors: [Color]
    let shape: ShapeKind
    let count: Int
    let radius: CGFloat
    let spread: Angle
    let lifetime: Double
    
    @State private var progress: CGFloat = 0
    
    private var particles: [Particle] {
        let full = spread.radians
        return (0..<count).map { _ in
            let angle = Angle(radians: Double.random(in: 0...(full)))
            let speed = CGFloat.random(in: radius * 0.6 ... radius * 1.1)
            let size = CGFloat.random(in: 4 ... 10)
            let color = colors.randomElement() ?? .white
            let rot = Angle.degrees(Double.random(in: 0 ... 360))
            let isHeart: Bool = {
                switch shape {
                case .circle: return false
                case .heart: return true
                case .mixed: return Bool.random()
                }
            }()
            return Particle(angle: angle, speed: speed, size: size, color: color, rotation: rot, isHeart: isHeart)
        }
    }
    
    var body: some View {
        TimelineView(.animation) { _ in
            ZStack {
                ForEach(particles) { p in
                    particleView(p)
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: lifetime)) {
                    progress = 1
                }
            }
            .id(key)
        }
        .frame(width: radius * 2, height: radius * 2, alignment: .center)
    }
    
    @ViewBuilder
    private func particleView(_ p: Particle) -> some View {
        let travel = p.speed * progress
        let dx = cos(p.angle.radians) * travel
        let dy = sin(p.angle.radians) * travel
        let fade = 1 - progress
        let scale = 0.7 + 0.6 * (1 - progress)
        
        Group {
            if p.isHeart {
                Image(systemName: "heart.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                Circle()
            }
        }
        .frame(width: p.size, height: p.size)
        .foregroundStyle(p.color)
        .rotationEffect(p.rotation)
        .scaleEffect(scale)
        .opacity(Double(max(0, fade)))
        .offset(x: dx, y: dy)
        .blendMode(.plusLighter)
    }
}

// MARK: - Экран свайпа вопросов
struct QuestionSwipeView: View {
    let categoryColor: Color
    @State private var questions: [Question]
    let onFinish: (_ answers: [UUID: Bool]) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var drag: CGSize = .zero
    @State private var rotation: Angle = .zero

    // Фон реагирует на направление свайпа
    @State private var backgroundGradient: LinearGradient = LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)

    @State private var answers: [UUID: Bool] = [:]

    private let swipeThreshold: CGFloat = 120
    private let maxRotation: Double = 12

    @State private var glowPhase: CGFloat = 0

    // История свайпов для Undo
    @State private var history: [(question: Question, agree: Bool)] = []

    // Всплеск для кнопок agree/disagree
    @State private var showBurstAgree: Bool = false
    @State private var showBurstDisagree: Bool = false
    @State private var burstKeyAgree: Int = 0
    @State private var burstKeyDisagree: Int = 0

    init(questions: [Question], categoryColor: Color, onFinish: @escaping (_ answers: [UUID: Bool]) -> Void) {
        self._questions = State(initialValue: questions)
        self.categoryColor = categoryColor
        self.onFinish = onFinish
    }

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            GeometryReader { proxy in
                // Безопасные размеры
                let availableWidthRaw = proxy.size.width
                let availableHeightRaw = proxy.size.height

                // Sanitize to finite, non-negative
                let availableWidth = availableWidthRaw.isFinite ? max(0, availableWidthRaw) : 0
                let availableHeight = availableHeightRaw.isFinite ? max(0, availableHeightRaw) : 0

                let proposedWidthRaw = availableWidth - 40
                let proposedWidth = proposedWidthRaw.isFinite ? max(0, proposedWidthRaw) : 0

                let proposedHeightRaw = availableHeight * 0.56
                let proposedHeight = proposedHeightRaw.isFinite ? max(0, proposedHeightRaw) : 0

                let minSideRaw = min(proposedWidth, proposedHeight, 500)
                let minSide = minSideRaw.isFinite ? minSideRaw : 0

                let cardHeightRaw = max(0, minSide)
                let fallback: CGFloat = 320
                let safeCardHeight: CGFloat = (cardHeightRaw.isFinite && cardHeightRaw > 0) ? cardHeightRaw : fallback

                let stackMaxHeight = max(0, safeCardHeight + 72)

                VStack(spacing: 0) {
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 6)
                        .overlay(
                            GeometryReader { barProxy in
                                let total = max(1, answers.count + questions.count)
                                let done = answers.count
                                let progress = CGFloat(done) / CGFloat(total)
                                Capsule()
                                    .fill(Color.white)
                                    .frame(width: barProxy.size.width * progress)
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                    Spacer(minLength: 8)
                    ZStack {
                        if questions.count >= 2 {
                            let t = nextCardProgress
                            cardView(for: questions[1], isTop: false, cardHeight: safeCardHeight)
                                .scaleEffect(0.92 + 0.08 * t)
                                .offset(y: 18 * (1 - t))
                                .opacity(0.88 + 0.12 * t)
                                .allowsHitTesting(false)
                        }

                        if let top = questions.first {
                            cardView(for: top, isTop: true, cardHeight: safeCardHeight)
                                .offset(drag)
                                .rotationEffect(rotation)
                                .scaleEffect(topScale)
                                .opacity(topOpacity)
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            drag = value.translation
                                            let normalized = max(-1, min(1, value.translation.width / 200))
                                            rotation = .degrees(Double(normalized) * maxRotation)

                                            // Фон — зеленый при свайпе вправо, красный при свайпе влево
                                            let progress = min(1, abs(value.translation.width) / 220)
                                            let agree = value.translation.width >= 0
                                            updateBackgroundGradient(progress: progress, agree: agree)
                                        }
                                        .onEnded { value in
                                            let directionRight = value.translation.width >= 0
                                            swipeOut(agree: directionRight)
                                        }
                                )
                                // Наклейки AGREE/DISAGREE убраны
                                .padding(.horizontal, 16)
                                .transition(.identity)
                        } else {
                            doneView
                                .transition(.opacity)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: stackMaxHeight)
                    Spacer(minLength: 8)

                    // Кнопки показываем только пока есть верхняя карточка
                    if questions.first != nil {
                        HStack(spacing: 24) {
                            // DISAGREE
                            actionButtonWithBurst(system: "xmark", baseColor: .red, burstAgree: false) {
                                swipeOut(agree: false)
                            }
                            // UNDO
                            actionButton(system: "arrow.uturn.backward", color: .yellow) {
                                undoLast()
                            }
                            // AGREE
                            actionButtonWithBurst(system: "heart.fill", baseColor: .green, burstAgree: true) {
                                swipeOut(agree: true)
                            }
                        }
                        .padding(.top, 8)
                        .padding(.bottom, max(24, proxy.safeAreaInsets.bottom + 12))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.4, dampingFraction: 0.9), value: questions.first?.id)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(.container, edges: .bottom)
                .onAppear {
                    // Сброс начальных состояний
                    drag = .zero
                    rotation = .zero
                    backgroundGradient = LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)

                    withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                        glowPhase = .pi * 2
                    }
                }
                // iOS 17 API: двухпараметричный onChange
                .onChange(of: questions.first?.id) { _, _ in
                    drag = .zero
                    rotation = .zero
                    backgroundGradient = LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                }
            }
        }
    }

    private func updateBackgroundGradient(progress: CGFloat, agree: Bool) {
        let p = max(0, min(1, progress))
        let green = Color.green.opacity(0.25 + 0.35 * p)
        let red = Color.red.opacity(0.25 + 0.35 * p)
        let base = Color.black.opacity(0.6 - 0.2 * p)
        backgroundGradient = LinearGradient(
            colors: agree ? [base, green] : [base, red],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var nextCardProgress: CGFloat {
        min(1, max(0, abs(drag.width) / swipeThreshold))
    }

    private var topProgress: CGFloat {
        min(1, max(0, abs(drag.width) / swipeThreshold))
    }
    private var topOpacity: Double {
        Double(1 - 1.0 * topProgress)
    }
    private var topScale: CGFloat {
        1 - 0.10 * topProgress
    }

    private func cardView(for question: Question, isTop: Bool, cardHeight: CGFloat) -> some View {
        let corner: CGFloat = 36

        return ZStack {
            // Чистый материал без внутреннего слоя
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(.ultraThinMaterial)

            // Мягкий «блик» по краям
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.20),
                            Color.white.opacity(0.06),
                            Color.white.opacity(0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
                .blendMode(.plusLighter)
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 30)
                
                Text(question.category.uppercased())
                    .font(.system(size: 15, weight: .bold))
                    .kerning(2.0)
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 22)

                Text(question.text)
                    .font(.system(size: 28, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .lineSpacing(2)
                    .padding(.horizontal, 28)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 2)

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .frame(height: cardHeight)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .shadow(color: Color.black.opacity(0.26), radius: 18, x: 0, y: 9)
        .shadow(color: categoryColor.opacity(0.25), radius: 30, x: 0, y: 16)
    }

    private func actionButton(system: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        }) {
            Image(systemName: system)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.black)
                .frame(width: 72, height: 72)
                .background(color)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .pressableScale()
    }

    // Кнопка с «всплеском» частиц
    private func actionButtonWithBurst(system: String, baseColor: Color, burstAgree: Bool, action: @escaping () -> Void) -> some View {
        // Выбираем состояние и ключ
        let show = burstAgree ? showBurstAgree : showBurstDisagree
        let key = burstAgree ? burstKeyAgree : burstKeyDisagree

        return Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            // Запускаем всплеск
            if burstAgree {
                burstKeyAgree &+= 1
                showBurstAgree = true
            } else {
                burstKeyDisagree &+= 1
                showBurstDisagree = true
            }
            // Авто-скрытие эффекта
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 700_000_000)
                if burstAgree {
                    showBurstAgree = false
                } else {
                    showBurstDisagree = false
                }
            }
            // Выполняем действие (swipeOut)
            action()
        } label: {
            ZStack {
                Image(systemName: system)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 72, height: 72)
                    .background(baseColor)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
            }
            .overlay {
                if show {
                    ParticleBurstView(
                        key: key,
                        colors: [
                            .white,
                            .white.opacity(0.9),
                            baseColor.opacity(0.95),
                            baseColor.opacity(0.7)
                        ],
                        shape: .mixed,
                        count: 18,
                        radius: 60,
                        spread: .degrees(360),
                        lifetime: 0.7
                    )
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
        }
        .buttonStyle(.plain)
        .pressableScale()
    }

    private func swipeOut(agree: Bool) {
        guard let current = questions.first else { return }
        // Запоминаем в историю завершённый свайп
        history.append((question: current, agree: agree))
        // Сохраняем ответ
        answers[current.id] = agree

        let dx: CGFloat = agree ? 800 : -800

        withAnimation(.easeOut(duration: 0.45)) {
            drag = CGSize(width: dx, height: -40)
            rotation = .degrees(agree ? 12 : -12)
        }

        UINotificationFeedbackGenerator().notificationOccurred(agree ? .success : .warning)

        Task {
            try? await Task.sleep(nanoseconds: 460_000_000)
            await MainActor.run {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.9)) {
                    if !questions.isEmpty {
                        questions.removeFirst()
                    }
                    drag = .zero
                    rotation = .zero
                    backgroundGradient = LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                }
            }
        }
    }

    private func undoLast() {
        // Если сейчас тянем верхнюю карточку — Undo не должен возвращать её.
        guard drag == .zero else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            return
        }
        guard let last = history.popLast() else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            return
        }
        // Удаляем сохранённый ответ
        answers.removeValue(forKey: last.question.id)

        // Стартовая позиция для «влёта» обратно только для удалённой ранее карты
        let startX: CGFloat = last.agree ? 320 : -320
        let startRotation: Angle = .degrees(last.agree ? 12 : -12)

        // Ставим карту обратно наверх стека
        questions.insert(last.question, at: 0)

        // Выставляем начальные смещения/поворот и анимируем к нулю
        drag = CGSize(width: startX, height: -24)
        rotation = startRotation
        backgroundGradient = LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)

        withAnimation(.spring(response: 0.55, dampingFraction: 0.9)) {
            drag = .zero
            rotation = .zero
        }

        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private var doneView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
            Text("Done")
                .font(.title2).bold()
                .foregroundColor(.white)
            Button {
                onFinish(answers)
                dismiss()
            } label: {
                Text("Close")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .padding()
    }
}

// MARK: - Вспомогательные модификаторы
private struct PressableScale: ViewModifier {
    @GestureState private var isPressed = false
    var minScale: CGFloat = 0.96

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? minScale : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, state, _ in
                        state = true
                    }
            )
    }
}

private extension View {
    func pressableScale(minScale: CGFloat = 0.96) -> some View {
        modifier(PressableScale(minScale: minScale))
    }
}

#Preview {
    HonestPollView()
}
