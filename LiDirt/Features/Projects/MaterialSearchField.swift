import SwiftUI

/// Price Book material picker with typeahead suggestions and tap-to-finish.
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

            if selected == nil {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(matches.prefix(8))) { item in
                        Button {
                            apply(item)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(LiDirtTypography.body)
                                    .foregroundStyle(LiDirtColors.textPrimary)
                                    .multilineTextAlignment(.leading)
                                Text("\(item.category) · \(item.lineSummary)")
                                    .font(LiDirtTypography.caption)
                                    .foregroundStyle(LiDirtColors.textMuted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }
                    if matches.isEmpty {
                        Text("No Price Book matches")
                            .font(LiDirtTypography.caption)
                            .foregroundStyle(LiDirtColors.textMuted)
                            .padding(.vertical, 8)
                    }
                }
                .padding(.horizontal, 10)
                .background(LiDirtColors.gunmetalDeep, in: RoundedRectangle(cornerRadius: 8))
            }

            if let selected {
                Text("\(selected.category) · \(selected.unit.displayName) · avg \(InvoiceCalculator.money(selected.priceAvg))")
                    .font(LiDirtTypography.caption)
                    .foregroundStyle(LiDirtColors.constructionYellow)
            }
        }
    }

    private func apply(_ item: PriceCatalogItem) {
        selected = item
        query = item.name
    }
}
