import SwiftUI

/// One-time planning acknowledgment shown after sign-in.
struct OnboardingAcknowledgmentView: View {
    @EnvironmentObject private var environment: AppEnvironment

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Before you start")
                        .font(LiDirtTypography.pageTitle)
                        .foregroundStyle(LiDirtColors.textPrimary)
                    Text("LiDirt is a field planning aid. Review this once, then it stays out of the way.")
                        .font(LiDirtTypography.body)
                        .foregroundStyle(LiDirtColors.textMuted)

                    acknowledgmentBlock(ScanPackageWriter.disclaimer)
                    acknowledgmentBlock(GISDisclaimer.contourMap)
                    acknowledgmentBlock(ScanOrientationSnapshot.phoneDisclaimer)
                    acknowledgmentBlock("Material quantities and invoices are planning estimates — not a certified takeoff or survey.")
                    acknowledgmentBlock("USGS 3DEP foundation + phone LiDAR detail (GPS/compass place). Not a certified survey.")

                    Button("I understand") {
                        environment.acknowledgeDisclaimers()
                    }
                    .buttonStyle(LiDirtPrimaryButtonStyle())
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .background(LiDirtColors.gunmetal.ignoresSafeArea())
            .navigationTitle("Acknowledgment")
            .navigationBarTitleDisplayMode(.inline)
        }
        .interactiveDismissDisabled()
    }

    private func acknowledgmentBlock(_ text: String) -> some View {
        Text(text)
            .font(LiDirtTypography.body)
            .foregroundStyle(LiDirtColors.textSecondary)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LiDirtColors.cardSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
