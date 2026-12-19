import XCTest
@testable import LiDirt

final class InvoiceCalculatorTests: XCTestCase {
    func testEstimatedCostAddsLaborEquipmentAndMaterials() {
        var project = Project(name: "Pad")
        project.hourEstimate = 10
        project.hourlyRate = 85
        project.equipmentCost = 400
        project.materials = [
            InvoiceMaterialLine(
                catalogId: "agg-57-2b",
                name: "#57",
                unit: "ton",
                quantity: 4,
                unitPrice: 45
            )
        ]

        let totals = InvoiceCalculator.totals(for: project)
        XCTAssertEqual(totals.labor, 850, accuracy: 0.001)
        XCTAssertEqual(totals.equipment, 400, accuracy: 0.001)
        XCTAssertEqual(totals.materials, 180, accuracy: 0.001)
        XCTAssertEqual(totals.estimatedCost, 1430, accuracy: 0.001)
    }

    func testMaterialSearchSuggestsPriceBookFinish() {
        let finish = InvoiceCalculator.suggestedFinish(query: "screened")
        XCTAssertEqual(finish?.id, "earth-topsoil")
        XCTAssertTrue(finish?.name.localizedCaseInsensitiveContains("Topsoil") == true)
    }

    func testLegacyProjectJSONStillDecodes() throws {
        let json = """
        [{
          "id": "11111111-1111-1111-1111-111111111111",
          "name": "Old site",
          "createdAt": "2026-01-01T00:00:00Z",
          "updatedAt": "2026-01-02T00:00:00Z",
          "scanSummaries": []
        }]
        """.data(using: .utf8)!
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let projects = try decoder.decode([Project].self, from: json)
        XCTAssertEqual(projects.first?.name, "Old site")
        XCTAssertEqual(projects.first?.materials, [])
    }

    func testMaterialSuggestionsFilterPriceBook() {
        let matches = InvoiceCalculator.suggestions(query: "topsoil")
        XCTAssertEqual(matches.map(\.id), ["earth-topsoil"])
    }

    func testWorkDatesFormatsRange() {
        let start = Date(timeIntervalSince1970: 1_767_225_600)
        let end = Date(timeIntervalSince1970: 1_767_398_400)
        XCTAssertTrue(InvoiceCalculator.workDates(start: start, end: end).contains("–"))
        XCTAssertEqual(InvoiceCalculator.workDates(start: nil, end: nil), "Dates not set")
    }
}
