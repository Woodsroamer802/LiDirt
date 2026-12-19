import SwiftUI

struct InvoiceSectionView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var selectedProjectId: UUID?
    @State private var customerText = ""
    @State private var locationText = ""
    @State private var workStartDate = Date()
    @State private var workEndDate = Date()
    @State private var hourText = ""
    @State private var rateText = ""
    @State private var equipmentText = ""
    @State private var materialQuery = ""
    @State private var selectedMaterial: PriceCatalogItem?
    @State private var materialQuantityText = "1"
    @State private var invoiceProject: Project?

    private var projects: [Project] {
        environment.projectStore.projects.sorted { $0.updatedAt > $1.updatedAt }
    }

    private var project: Project? {
        if let selectedProjectId {
            return environment.projectStore.project(id: selectedProjectId)
        }
        return projects.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("INVOICE")
                        .font(LiDirtTypography.sectionLabel)
                        .tracking(1.4)
                        .foregroundStyle(LiDirtColors.textMuted)
                    Text("Estimate and finished invoice")
                        .font(LiDirtTypography.headline)
                        .foregroundStyle(LiDirtColors.textPrimary)
                }
                Spacer()
            }

            if projects.isEmpty {
                Text("Create a project from Start new scan, then enter hours, rate, equipment, and materials here.")
                    .font(LiDirtTypography.body)
                    .foregroundStyle(LiDirtColors.textMuted)
            } else if let project {
                Picker("Project", selection: Binding(
                    get: { selectedProjectId ?? project.id },
                    set: { newId in
                        persistInputs(into: self.project, pushCloud: false)
                        selectedProjectId = newId
                        load(environment.projectStore.project(id: newId))
                    }
                )) {
                    ForEach(projects) { item in
                        Text(item.name).tag(item.id)
                    }
                }
                .pickerStyle(.menu)
                .tint(LiDirtColors.constructionYellow)

                labeledTextField("Customer name", text: $customerText, decimal: false)
                labeledTextField("Job location", text: $locationText, decimal: false)
                DatePicker("Work start", selection: $workStartDate, displayedComponents: .date)
                    .font(LiDirtTypography.body)
                    .foregroundStyle(LiDirtColors.textPrimary)
                    .tint(LiDirtColors.constructionYellow)
                DatePicker("Work end", selection: $workEndDate, displayedComponents: .date)
                    .font(LiDirtTypography.body)
                    .foregroundStyle(LiDirtColors.textPrimary)
                    .tint(LiDirtColors.constructionYellow)

                labeledTextField("Hour estimate", text: $hourText, decimal: true)
                labeledTextField("Hourly rate", text: $rateText, decimal: true)
                labeledTextField("Equipment cost", text: $equipmentText, decimal: true)

                MaterialSearchField(query: $materialQuery, selected: $selectedMaterial)
                labeledTextField("Material quantity", text: $materialQuantityText, decimal: true)
                Button("Add material") {
                    addMaterial(to: project)
                }
                .buttonStyle(LiDirtSecondaryButtonStyle())
                .disabled(selectedMaterial == nil && InvoiceCalculator.suggestedFinish(query: materialQuery) == nil)

                ForEach(project.materials) { line in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(line.name)
                                .font(LiDirtTypography.body)
                                .foregroundStyle(LiDirtColors.textPrimary)
                            Text("\(InvoiceCalculator.quantity(line.quantity)) \(line.unit) · \(InvoiceCalculator.money(line.lineTotal))")
                                .font(LiDirtTypography.mono)
                                .foregroundStyle(LiDirtColors.textMuted)
                        }
                        Spacer()
                        Button("Remove") {
                            removeMaterial(line.id, from: project)
                        }
                        .font(LiDirtTypography.caption)
                        .foregroundStyle(LiDirtColors.danger)
                    }
                }

                let totals = InvoiceCalculator.totals(for: savedProject(from: project))
                VStack(alignment: .leading, spacing: 4) {
                    totalRow("Labor", totals.labor)
                    totalRow("Equipment", totals.equipment)
                    totalRow("Materials", totals.materials)
                    totalRow("Estimated cost", totals.estimatedCost, emphasize: true)
                }

                Button("Create finished invoice") {
                    persistInputs(into: project, pushCloud: true)
                    invoiceProject = environment.projectStore.project(id: project.id) ?? savedProject(from: project)
                }
                .buttonStyle(LiDirtPrimaryButtonStyle())
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LiDirtColors.gunmetalElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(LiDirtColors.hairline, lineWidth: 1)
                )
        )
        .onAppear {
            if selectedProjectId == nil {
                selectedProjectId = projects.first?.id
            }
            load(project)
        }
        .onDisappear {
            persistInputs(into: project, pushCloud: true)
        }
        .onChange(of: hourText) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: rateText) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: equipmentText) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: customerText) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: locationText) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: workStartDate) { _, _ in persistInputs(into: project, pushCloud: false) }
        .onChange(of: workEndDate) { _, _ in persistInputs(into: project, pushCloud: false) }
        .sheet(item: $invoiceProject) { invoiceProject in
            FinishedInvoiceView(project: invoiceProject)
                .environmentObject(environment)
        }
    }

    private func labeledTextField(_ title: String, text: Binding<String>, decimal: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(LiDirtTypography.formSection)
                .foregroundStyle(LiDirtColors.textMuted)
            TextField(title, text: text)
                .keyboardType(decimal ? .decimalPad : .default)
                .font(decimal ? LiDirtTypography.mono : LiDirtTypography.body)
                .foregroundStyle(LiDirtColors.textPrimary)
                .padding(10)
                .background(LiDirtColors.gunmetalDeep, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private func totalRow(_ title: String, _ value: Double, emphasize: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(emphasize ? LiDirtTypography.headline : LiDirtTypography.body)
                .foregroundStyle(LiDirtColors.textPrimary)
            Spacer()
            Text(InvoiceCalculator.money(value))
                .font(LiDirtTypography.mono)
                .foregroundStyle(emphasize ? LiDirtColors.constructionYellow : LiDirtColors.textSecondary)
        }
    }

    private func load(_ project: Project?) {
        guard let project else { return }
        customerText = project.customerName ?? ""
        locationText = project.address ?? ""
        workStartDate = project.workStartDate ?? Date()
        workEndDate = project.workEndDate ?? project.workStartDate ?? Date()
        hourText = project.hourEstimate.map(InvoiceCalculator.quantity) ?? ""
        rateText = (project.hourlyRate ?? environment.defaultHourlyRate).map(InvoiceCalculator.quantity) ?? ""
        equipmentText = project.equipmentCost.map(InvoiceCalculator.quantity) ?? ""
        materialQuery = ""
        selectedMaterial = nil
        materialQuantityText = "1"
    }

    private func savedProject(from project: Project) -> Project {
        var updated = project
        updated.customerName = customerText.trimmingCharacters(in: .whitespacesAndNewlines).nilIfBlank
        updated.address = locationText.trimmingCharacters(in: .whitespacesAndNewlines).nilIfBlank
        updated.workStartDate = workStartDate
        updated.workEndDate = workEndDate
        updated.hourEstimate = ProjectSetupDraft.parseNumber(hourText)
        updated.hourlyRate = ProjectSetupDraft.parseNumber(rateText)
        updated.equipmentCost = ProjectSetupDraft.parseNumber(equipmentText)
        return updated
    }

    private func persistInputs(into project: Project?, pushCloud: Bool) {
        guard var project else { return }
        let next = savedProject(from: project)
        let unchanged = next.customerName == project.customerName
            && next.address == project.address
            && sameDay(next.workStartDate, project.workStartDate)
            && sameDay(next.workEndDate, project.workEndDate)
            && next.hourEstimate == project.hourEstimate
            && next.hourlyRate == project.hourlyRate
            && next.equipmentCost == project.equipmentCost
        guard !unchanged else {
            if pushCloud {
                Task { await environment.pushProject(project) }
            }
            return
        }
        project = next
        environment.projectStore.update(project)
        if pushCloud {
            Task { await environment.pushProject(project) }
        }
    }

    private func sameDay(_ lhs: Date?, _ rhs: Date?) -> Bool {
        switch (lhs, rhs) {
        case (nil, nil):
            return true
        case let (left?, right?):
            return Calendar.current.isDate(left, inSameDayAs: right)
        default:
            return false
        }
    }

    private func addMaterial(to project: Project) {
        guard let item = selectedMaterial ?? InvoiceCalculator.suggestedFinish(query: materialQuery) else { return }
        let quantity = ProjectSetupDraft.parseNumber(materialQuantityText) ?? 1
        guard quantity > 0 else { return }
        var updated = savedProject(from: project)
        updated.materials.append(
            InvoiceMaterialLine(
                catalogId: item.id,
                name: item.name,
                unit: item.unit.displayName,
                quantity: quantity,
                unitPrice: item.priceAvg
            )
        )
        environment.projectStore.update(updated)
        selectedMaterial = nil
        materialQuery = ""
        materialQuantityText = "1"
        Task { await environment.pushProject(updated) }
    }

    private func removeMaterial(_ id: UUID, from project: Project) {
        var updated = savedProject(from: project)
        updated.materials.removeAll { $0.id == id }
        environment.projectStore.update(updated)
        Task { await environment.pushProject(updated) }
    }
}

struct FinishedInvoiceView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @Environment(\.dismiss) private var dismiss
    let project: Project

    private var totals: InvoiceTotals { InvoiceCalculator.totals(for: project) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(environment.companyName.nilIfBlank ?? "Company name")
                        .font(LiDirtTypography.title)
                        .foregroundStyle(LiDirtColors.textPrimary)
                    Text(environment.contractorName.nilIfBlank ?? "Your name")
                        .font(LiDirtTypography.headline)
                        .foregroundStyle(LiDirtColors.textSecondary)

                    invoiceRow("Customer", project.customerName?.nilIfBlank ?? "Customer name")
                    invoiceRow("Job location", project.address?.nilIfBlank ?? "Job location")
                    invoiceRow("Work dates", InvoiceCalculator.workDates(start: project.workStartDate, end: project.workEndDate))

                    Divider().overlay(LiDirtColors.hairline)

                    if let hours = project.hourEstimate, let rate = project.hourlyRate {
                        invoiceRow(
                            "Labor",
                            "\(InvoiceCalculator.quantity(hours)) hr × \(InvoiceCalculator.money(rate))"
                        )
                    }
                    invoiceRow("Equipment", InvoiceCalculator.money(project.equipmentCost ?? 0))

                    ForEach(project.materials) { line in
                        invoiceRow(
                            line.name,
                            "\(InvoiceCalculator.quantity(line.quantity)) \(line.unit) · \(InvoiceCalculator.money(line.lineTotal))"
                        )
                    }

                    Divider().overlay(LiDirtColors.hairline)
                    invoiceRow("Labor", InvoiceCalculator.money(totals.labor))
                    invoiceRow("Equipment", InvoiceCalculator.money(totals.equipment))
                    invoiceRow("Materials", InvoiceCalculator.money(totals.materials))
                    HStack {
                        Text("Estimated cost")
                            .font(LiDirtTypography.headline)
                            .foregroundStyle(LiDirtColors.textPrimary)
                        Spacer()
                        Text(InvoiceCalculator.money(totals.estimatedCost))
                            .font(LiDirtTypography.mono)
                            .foregroundStyle(LiDirtColors.constructionYellow)
                    }
                }
                .padding(20)
            }
            .background(LiDirtColors.gunmetal.ignoresSafeArea())
            .navigationTitle("Invoice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func invoiceRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(LiDirtTypography.formSection)
                .foregroundStyle(LiDirtColors.textMuted)
            Text(value)
                .font(LiDirtTypography.body)
                .foregroundStyle(LiDirtColors.textPrimary)
        }
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
