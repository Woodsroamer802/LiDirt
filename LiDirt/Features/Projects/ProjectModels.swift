import Foundation

struct InvoiceMaterialLine: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var catalogId: String
    var name: String
    var unit: String
    var quantity: Double
    var unitPrice: Double

    var lineTotal: Double { quantity * unitPrice }

    init(
        id: UUID = UUID(),
        catalogId: String,
        name: String,
        unit: String,
        quantity: Double,
        unitPrice: Double
    ) {
        self.id = id
        self.catalogId = catalogId
        self.name = name
        self.unit = unit
        self.quantity = quantity
        self.unitPrice = unitPrice
    }
}

struct Project: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var name: String
    var address: String?
    var createdAt: Date
    var updatedAt: Date
    var scanSummaries: [ScanSummary]
    /// Phone focus rectangle on the fused map; used for zoom and offline snapshot.
    var jobSite: JobSiteBounds?
    var customerName: String?
    var workStartDate: Date?
    var workEndDate: Date?
    var hourEstimate: Double?
    var hourlyRate: Double?
    var equipmentCost: Double?
    var materials: [InvoiceMaterialLine]

    var scanCountLabel: String {
        scanSummaries.count == 1 ? "1 scan" : "\(scanSummaries.count) scans"
    }

    init(
        id: UUID = UUID(),
        name: String,
        address: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        scanSummaries: [ScanSummary] = [],
        jobSite: JobSiteBounds? = nil,
        customerName: String? = nil,
        workStartDate: Date? = nil,
        workEndDate: Date? = nil,
        hourEstimate: Double? = nil,
        hourlyRate: Double? = nil,
        equipmentCost: Double? = nil,
        materials: [InvoiceMaterialLine] = []
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.scanSummaries = scanSummaries
        self.jobSite = jobSite
        self.customerName = customerName
        self.workStartDate = workStartDate
        self.workEndDate = workEndDate
        self.hourEstimate = hourEstimate
        self.hourlyRate = hourlyRate
        self.equipmentCost = equipmentCost
        self.materials = materials
    }

    enum CodingKeys: String, CodingKey {
        case id, name, address, createdAt, updatedAt, scanSummaries, jobSite
        case customerName, workStartDate, workEndDate
        case hourEstimate, hourlyRate, equipmentCost, materials
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        address = try container.decodeIfPresent(String.self, forKey: .address)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        scanSummaries = try container.decodeIfPresent([ScanSummary].self, forKey: .scanSummaries) ?? []
        jobSite = try container.decodeIfPresent(JobSiteBounds.self, forKey: .jobSite)
        customerName = try container.decodeIfPresent(String.self, forKey: .customerName)
        workStartDate = try container.decodeIfPresent(Date.self, forKey: .workStartDate)
        workEndDate = try container.decodeIfPresent(Date.self, forKey: .workEndDate)
        hourEstimate = try container.decodeIfPresent(Double.self, forKey: .hourEstimate)
        hourlyRate = try container.decodeIfPresent(Double.self, forKey: .hourlyRate)
        equipmentCost = try container.decodeIfPresent(Double.self, forKey: .equipmentCost)
        materials = try container.decodeIfPresent([InvoiceMaterialLine].self, forKey: .materials) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(address, forKey: .address)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(scanSummaries, forKey: .scanSummaries)
        try container.encodeIfPresent(jobSite, forKey: .jobSite)
        try container.encodeIfPresent(customerName, forKey: .customerName)
        try container.encodeIfPresent(workStartDate, forKey: .workStartDate)
        try container.encodeIfPresent(workEndDate, forKey: .workEndDate)
        try container.encodeIfPresent(hourEstimate, forKey: .hourEstimate)
        try container.encodeIfPresent(hourlyRate, forKey: .hourlyRate)
        try container.encodeIfPresent(equipmentCost, forKey: .equipmentCost)
        try container.encode(materials, forKey: .materials)
    }
}

struct ScanSummary: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var projectId: UUID
    var capturedAt: Date
    var qualityScore: Int?
    var coverageRatio: Double?
    var passCount: Int
    var uploadStatus: ScanUploadStatus
    var localPackagePath: String?

    init(
        id: UUID = UUID(),
        projectId: UUID,
        capturedAt: Date = Date(),
        qualityScore: Int? = nil,
        coverageRatio: Double? = nil,
        passCount: Int = 0,
        uploadStatus: ScanUploadStatus = .localOnly,
        localPackagePath: String? = nil
    ) {
        self.id = id
        self.projectId = projectId
        self.capturedAt = capturedAt
        self.qualityScore = qualityScore
        self.coverageRatio = coverageRatio
        self.passCount = passCount
        self.uploadStatus = uploadStatus
        self.localPackagePath = localPackagePath
    }
}

enum ScanUploadStatus: String, Codable, Sendable {
    case localOnly
    case queued
    case uploading
    case accepted
    case failed
}

struct ControlPin: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var label: String
    var x: Double
    var y: Double
    var z: Double

    init(id: UUID = UUID(), label: String, x: Double, y: Double, z: Double) {
        self.id = id
        self.label = label
        self.x = x
        self.y = y
        self.z = z
    }
}
