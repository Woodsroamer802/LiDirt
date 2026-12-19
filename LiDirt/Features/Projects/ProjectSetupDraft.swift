import Foundation

struct ProjectSetupDraft: Equatable {
    var name: String = ""
    var customerName: String = ""
    var jobLocation: String = ""
    var workStartDate: Date = Date()
    var workEndDate: Date = Date()
    var hourEstimateText: String = ""
    var hourlyRateText: String = ""
    var equipmentCostText: String = ""
    var materials: [InvoiceMaterialLine] = []
    var materialQuery: String = ""
    var selectedMaterial: PriceCatalogItem?
    var materialQuantityText: String = "1"

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canCreate: Bool { !trimmedName.isEmpty }

    mutating func addSelectedMaterial() {
        guard let item = selectedMaterial ?? InvoiceCalculator.suggestedFinish(query: materialQuery) else { return }
        let quantity = Self.parseNumber(materialQuantityText) ?? 1
        guard quantity > 0 else { return }
        materials.append(
            InvoiceMaterialLine(
                catalogId: item.id,
                name: item.name,
                unit: item.unit.displayName,
                quantity: quantity,
                unitPrice: item.priceAvg
            )
        )
        selectedMaterial = nil
        materialQuery = ""
        materialQuantityText = "1"
    }

    func makeProject(defaultHourlyRate: Double?) -> Project {
        Project(
            name: trimmedName,
            address: jobLocation.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty,
            customerName: customerName.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty,
            workStartDate: workStartDate,
            workEndDate: workEndDate,
            hourEstimate: Self.parseNumber(hourEstimateText),
            hourlyRate: Self.parseNumber(hourlyRateText) ?? defaultHourlyRate,
            equipmentCost: Self.parseNumber(equipmentCostText),
            materials: materials
        )
    }

    static func parseNumber(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let value = Double(cleaned), value >= 0 else { return nil }
        return value
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
