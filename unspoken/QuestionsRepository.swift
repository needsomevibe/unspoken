import Foundation

// Ключи категорий из JSON (стабильные)
enum CategoryKey: String, Codable, CaseIterable {
    case emotionsFeelings
    case jealousyBoundaries
    case futureCommitment
    case intimacyDesire
    case funDailyLife
    case secretsConfessions
    case personalGrowthChange
}

// Для удобного case-insensitive маппинга строк
protocol CaseInsensitiveStringRepresentable {
    init?(caseInsensitive: String)
}

extension CaseInsensitiveStringRepresentable where Self: RawRepresentable, Self.RawValue == String, Self: CaseIterable {
    init?(caseInsensitive: String) {
        let lower = caseInsensitive.lowercased()
        if let match = Self.allCases.first(where: { $0.rawValue.lowercased() == lower }) {
            self = match
        } else {
            return nil
        }
    }
}

// Структуры для декодинга JSON
struct QuestionsCatalog: Decodable {
    let categories: [CategoryKey: CategoryBlock]

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        // Декодим как [String: CategoryBlock], затем конвертируем ключи
        let raw = try container.decode([String: CategoryBlock].self)
        var mapped: [CategoryKey: CategoryBlock] = [:]
        for (k, v) in raw {
            if let key = CategoryKey(rawValue: k) {
                mapped[key] = v
            }
        }
        self.categories = mapped
    }
}

struct CategoryBlock: Decodable {
    let displayName: String
    let questions: [String]
}

// Репозиторий загрузки/выдачи вопросов
final class QuestionsRepository {
    static let shared = QuestionsRepository()

    private var catalog: QuestionsCatalog?

    private init() {}

    func loadIfNeeded() throws {
        if catalog != nil { return }
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json") else {
            throw NSError(domain: "QuestionsRepository", code: 1, userInfo: [NSLocalizedDescriptionKey: "questions.json not found in bundle"])
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        let catalog = try decoder.decode(QuestionsCatalog.self, from: data)
        self.catalog = catalog
    }

    func questions(for key: CategoryKey, limit: Int? = nil, shuffle: Bool = true) throws -> [String] {
        try loadIfNeeded()
        guard let block = catalog?.categories[key] else { return [] }
        var list = block.questions
        if shuffle { list.shuffle() }
        if let limit = limit, limit > 0, list.count > limit {
            list = Array(list.prefix(limit))
        }
        return list
    }

    func displayName(for key: CategoryKey) throws -> String? {
        try loadIfNeeded()
        return catalog?.categories[key]?.displayName
    }
}
