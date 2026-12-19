import SwiftUI

struct ProjectSetupSheet: View {
    @EnvironmentObject private var environment: AppEnvironment
    @Binding var draft: ProjectSetupDraft
    var onCancel: () -> Void
    var onCreate: (Project) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Project name", text: $draft.name)
                    TextField("Customer name", text: $draft.customerName)
                    TextField("Job location", text: $draft.jobLocation)
                    DatePicker("Work start", selection: $draft.workStartDate, displayedComponents: .date)
                    DatePicker("Work end", selection: $draft.workEndDate, displayedComponents: .date)
                } header: {
                    LiDirtTypography.sectionHeader("Job")
                }

                Section {
                    TextField("Hour estimate", text: $draft.hourEstimateText)
                        .keyboardType(.decimalPad)
                        .font(LiDirtTypography.mono)
                    TextField("Hourly rate", text: $draft.hourlyRateText)
                        .keyboardType(.decimalPad)
                        .font(LiDirtTypography.mono)
                    TextField("Equipment cost", text: $draft.equipmentCostText)
                        .keyboardType(.decimalPad)
                        .font(LiDirtTypography.mono)
                } header: {
                    LiDirtTypography.sectionHeader("Labor and equipment")
                }

                Section {
                    MaterialSearchField(query: $draft.materialQuery, selected: $draft.selectedMaterial)
                    TextField("Quantity", text: $draft.materialQuantityText)
                        .keyboardType(.decimalPad)
                        .font(LiDirtTypography.mono)
                    Button("Add material") {
                        draft.addSelectedMaterial()
                    }
                    .disabled(draft.selectedMaterial == nil && InvoiceCalculator.suggestedFinish(query: draft.materialQuery) == nil)

                    ForEach(draft.materials) { line in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(line.name)
                                    .font(LiDirtTypography.body)
                                Text("\(InvoiceCalculator.quantity(line.quantity)) \(line.unit) · \(InvoiceCalculator.money(line.lineTotal))")
                                    .font(LiDirtTypography.mono)
                                    .foregroundStyle(LiDirtColors.textMuted)
                            }
                            Spacer()
                            Button("Remove", role: .destructive) {
                                draft.materials.removeAll { $0.id == line.id }
                            }
                            .font(LiDirtTypography.caption)
                        }
                    }
                } header: {
                    LiDirtTypography.sectionHeader("Materials")
                }
            }
            .scrollContentBackground(.hidden)
            .background(LiDirtColors.gunmetal)
            .navigationTitle("New project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(draft.makeProject(defaultHourlyRate: environment.defaultHourlyRate))
                    }
                    .disabled(!draft.canCreate)
                }
            }
            .onAppear {
                if draft.hourlyRateText.isEmpty, let rate = environment.defaultHourlyRate {
                    draft.hourlyRateText = InvoiceCalculator.quantity(rate)
                }
            }
        }
        .presentationDetents([.large])
    }
}
