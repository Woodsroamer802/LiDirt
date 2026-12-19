import SwiftUI
import simd

struct ScanSessionView: View {
    @StateObject private var viewModel: ScanSessionViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    var onFinished: (UUID, HeightmapResult?, QualityMetrics, TimeInterval, [ControlPin], UUID, ScanOrientationSnapshot) -> Void

    init(
        projectId: UUID,
        onFinished: @escaping (UUID, HeightmapResult?, QualityMetrics, TimeInterval, [ControlPin], UUID, ScanOrientationSnapshot) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: ScanSessionViewModel(projectId: projectId))
        self.onFinished = onFinished
    }

    var body: some View {
        ZStack {
            #if targetEnvironment(simulator)
            simulatorPlaceholder
            #else
            ARScanView(
                pipeline: viewModel.pipeline,
                onCameraPermissionDenied: { viewModel.showCameraDenied = true },
                onCameraTransform: { transform in
                    viewModel.latestCameraTransform = transform
                }
            )
            .ignoresSafeArea()
            #endif

            VStack(spacing: 0) {
                topHUD
                Spacer()
                if case .countdown(let n) = viewModel.pipeline.passPhase {
                    countdownOverlay(n)
                }
                bottomHUD
            }
        }
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background || phase == .inactive {
                viewModel.handleBackground()
            }
        }
        .onChange(of: viewModel.didFinish) { _, finished in
            guard finished else { return }
            let metrics = viewModel.completedMetrics ?? QualityMetrics(
                coverageRatio: 0, meanSampleCount: 0, rmsResidualM: 0,
                holeRatio: 1, passCount: viewModel.pipeline.completedPassCount, qualityScore: 0
            )
            onFinished(
                viewModel.scanId,
                viewModel.completedHeightmap,
                metrics,
                viewModel.durationSec,
                viewModel.pipeline.controlPins,
                viewModel.projectId,
                viewModel.completedOrientation
            )
        }
        .alert("Camera access needed", isPresented: $viewModel.showCameraDenied) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) { dismiss() }
        } message: {
            Text("LiDirt needs the camera for LiDAR scene reconstruction. Enable camera access in Settings.")
        }
        .statusBarHidden(true)
    }

    private var topHUD: some View {
        HStack {
            iconButton(systemName: "xmark", accessibility: "Close") {
                dismiss()
            }
            Spacer()
            Image(
                systemName: viewModel.orientationService.snapshot.frameAlignedToNorth
                    ? "location.north.line.fill"
                    : "location"
            )
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(
                viewModel.orientationService.snapshot.frameAlignedToNorth
                    ? LiDirtColors.coverageGood
                    : LiDirtColors.constructionYellow
            )
            .frame(width: 48, height: 48)
            .background(.ultraThinMaterial, in: Circle())
            .accessibilityLabel("GPS status")
        }
        .padding(16)
    }

    private var bottomHUD: some View {
        Group {
            if viewModel.isFinalizing {
                ProgressView()
                    .tint(LiDirtColors.constructionYellow)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            } else {
                passControls
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [LiDirtColors.gunmetalDeep.opacity(0), LiDirtColors.gunmetalDeep.opacity(0.72)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .disabled(viewModel.isFinalizing)
    }

    @ViewBuilder
    private var passControls: some View {
        switch viewModel.pipeline.passPhase {
        case .awaitingBegin:
            HStack(spacing: 12) {
                iconButton(systemName: "mappin", accessibility: "Mark pin") {
                    viewModel.markPin()
                }
                Spacer()
                iconButton(
                    systemName: "play.fill",
                    accessibility: "Begin pass",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.beginPass()
                }
                Spacer()
                iconButton(
                    systemName: "checkmark",
                    accessibility: "Finish scan",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.finish()
                }
            }

        case .countdown:
            HStack {
                Spacer()
                iconButton(systemName: "xmark", accessibility: "Cancel countdown") {
                    viewModel.cancelCountdown()
                }
                Spacer()
            }

        case .sampling:
            HStack(spacing: 12) {
                iconButton(systemName: "pause.fill", accessibility: "Pause") {
                    viewModel.pause()
                }
                Spacer()
                iconButton(systemName: "mappin", accessibility: "Mark pin") {
                    viewModel.markPin()
                }
                Spacer()
                iconButton(
                    systemName: "stop.fill",
                    accessibility: "End pass",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.endPass()
                }
                Spacer()
                iconButton(
                    systemName: "checkmark",
                    accessibility: "Finish scan",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.finish()
                }
            }

        case .paused:
            HStack(spacing: 12) {
                iconButton(
                    systemName: "play.fill",
                    accessibility: "Resume",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.resume()
                }
                Spacer()
                iconButton(systemName: "stop.fill", accessibility: "End pass") {
                    viewModel.endPass()
                }
            }

        case .passEnded:
            HStack(spacing: 12) {
                iconButton(systemName: "arrow.right.circle.fill", accessibility: "Start next pass") {
                    viewModel.startNextPass()
                }
                Spacer()
                iconButton(
                    systemName: "checkmark",
                    accessibility: "Finish scan",
                    tint: LiDirtColors.gunmetalDeep,
                    fill: LiDirtColors.constructionYellow
                ) {
                    viewModel.finish()
                }
            }
        }
    }

    private func countdownOverlay(_ n: Int) -> some View {
        Text("\(n)")
            .font(.system(size: 120, weight: .black, design: .monospaced))
            .monospacedDigit()
            .foregroundStyle(.black)
            .frame(minWidth: 148, minHeight: 148)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LiDirtColors.constructionYellow)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(.black, lineWidth: 4)
            )
            .padding(.bottom, 24)
            .accessibilityLabel("Starting in \(n)")
    }

    private func iconButton(
        systemName: String,
        accessibility: String,
        tint: Color = LiDirtColors.textPrimary,
        fill: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 48, height: 48)
                .background {
                    if let fill {
                        Circle().fill(fill)
                    } else {
                        Circle().fill(.ultraThinMaterial)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    #if targetEnvironment(simulator)
    private var simulatorPlaceholder: some View {
        LiDirtColors.gunmetalDeep.ignoresSafeArea()
    }
    #endif
}
