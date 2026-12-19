import Foundation

struct InvoiceTotals: Equatable, Sendable {
    var labor: Double
    var equipment: Double
    var materials: Double

    var estimatedCost: Double { labor + equipment + materials }
}

enum InvoiceCalculator {
    static func totals(for project: Project) -> InvoiceTotals {
        let hours = max(project.hourEstimate ?? 0, 0)
        let rate = max(project.hourlyRate ?? 0, 0)
        let equipment = max(project.equipmentCost ?? 0, 0)
        let materials = project.materials.reduce(0) { $0 + max($1.lineTotal, 0) }
        return InvoiceTotals(
            labor: hours * rate,
            equipment: equipment,
            materials: materials
        )
    }

    static func money(_ value: Double) -> String {
        String(format: "$%.2f", value)
    }

    static func quantity(_ value: Double) -> String {
        if value == value.rounded() {
            return String(format: "%.0f", value)
        }
        return String(format: "%g", value)
    }

    static func workDates(start: Date?, end: Date?) -> String {
        let formatter = Date.FormatStyle(date: .abbreviated, time: .omitted)
        switch (start, end) {
        case let (start?, end?) where Calendar.current.isDate(start, inSameDayAs: end):
            return start.formatted(formatter)
        case let (start?, end?):
            return "\(start.formatted(formatter)) – \(end.formatted(formatter))"
        case let (start?, nil):
            return start.formatted(formatter)
        case let (nil, end?):
            return end.formatted(formatter)
        default:
            return "Dates not set"
        }
    }

    static func suggestions(query: String, catalog: RegionalPriceCatalog = .default) -> [PriceCatalogItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return catalog.materials }
        return catalog.materials.filter { item in
            item.name.localizedCaseInsensitiveContains(trimmed)
                || item.category.localizedCaseInsensitiveContains(trimmed)
        }
    }

    /// Completes typed text to the first matching Price Book name when the prefix is unique enough.
    static func suggestedFinish(query: String, catalog: RegionalPriceCatalog = .default) -> PriceCatalogItem? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let matches = suggestions(query: trimmed, catalog: catalog)
        if let exact = matches.first(where: { $0.name.compare(trimmed, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }) {
            return exact
        }
        return matches.first { $0.name.lowercased().hasPrefix(trimmed.lowercased()) } ?? matches.first
    }
}
