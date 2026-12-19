import SwiftUI

/// Price Book material picker with search, a dropdown of matches, and tap-to-finish.
struct MaterialSearchField: View {
    @Binding var query: String
    @Binding var selected: PriceCatalogItem?
    var catalog: RegionalPriceCatalog = .default

    private var matches: [PriceCatalogItem] {
        InvoiceCalculator.suggestions(query: query, catalog: catalog)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Material")
                .font(LiDirtTypography.formSection)
                .foregroundStyle(LiDirtColors.textMuted)
            TextField("Search Price Book materials", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(LiDirtTypography.body)
                .foregroundStyle(LiDirtColors.textPrimary)
                .padding(10)
                .background(LiDirtColors.gunmetalDeep, in: RoundedRectangle(cornerRadius: 8))
                .onChange(of: query) { _, newValue in
                    if let selected, selected.name != newValue {
                        self.selected = nil
                    }
                }

            if let finish = InvoiceCalculator.suggestedFinish(query: query, catalog: catalog),
               selected?.id != finish.id {
                Button {
                    apply(finish)
                } label: {
                    HStack {
                        Text("Finish:")
                            .font(LiDirtTypography.caption)
                            .foregroundStyle(LiDirtColors.textMuted)
                        Text(finish.name)
                            .font(LiDirtTypography.caption)
                            .foregroundStyle(LiDirtColors.constructionYellow)
                            .lineLimit(2)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }

            Menu {
                if matches.isEmpty {
                    Text("No Price Book matches")
                } else {
                    ForEach(matches) { item in
                        Button(item.name) {
                            apply(item)
                        }
                    }
                }
            } label: {
                HStack {
                    Text(dropdownTitle)
                        .font(LiDirtTypography.body)
                        .foregroundStyle(selected == nil ? LiDirtColors.textMuted : LiDirtColors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LiDirtColors.constructionYellow)
                }
                .padding(10)
                .background(LiDirtColors.gunmetalDeep, in: RoundedRectangle(cornerRadius: 8))
            }
            .disabled(matches.isEmpty)

            if let selected {
                Text("\(selected.category) · \(selected.unit.displayName) · avg \(InvoiceCalculator.money(selected.priceAvg))")
                    .font(LiDirtTypography.caption)
                    .foregroundStyle(LiDirtColors.constructionYellow)
            }
        }
    }

    private var dropdownTitle: String {
        if let selected { return selected.name }
        if matches.isEmpty { return "No matching materials" }
        return "Choose material"
    }

    private func apply(_ item: PriceCatalogItem) {
        selected = item
        query = item.name
    }
}
