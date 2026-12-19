import SwiftUI

/// Field Overview home — everything reachable from here (no bottom tabs).
struct OverviewView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var showSettings = false
    @State private var showNewProject = false
    @State private var setupDraft = ProjectSetupDraft()
    @State private var openedProjectId: UUID?

    private var projects: [Project] {
        environment.projectStore.projects.sorted { $0.updatedAt > $1.updatedAt }
    }

    private var greetingName: String {
        if let email = environment.authService.currentUser?.email,
           let local = email.split(separator: "@").first, !local.isEmpty {
            return local.capitalized
        }
        return "there"
    }

    private var savedCompanyName: String {
        environment.companyName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var savedContractorName: String {
        environment.contractorName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var homeTitle: String {
        if !savedCompanyName.isEmpty, !savedContractorName.isEmpty {
            return "\(savedCompanyName), \(savedContractorName)"
        }
        return "Good \(dayPart), \(greetingName)."
    }

    private var totalScans: Int {
        projects.reduce(0) { $0 + $1.scanSummaries.count }
    }

    private var packagedModelCount: Int {
        projects.reduce(0) { partial, project in
            partial + project.scanSummaries.filter { $0.localPackagePath != nil }.count
        }
    }

    private var dateEyebrow: String {
        Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                quickLinks
                startScanCTA
                recentProjects
                deviceStrip
            }
            .padding(20)
        }
        .background(
            ZStack {
                LiDirtColors.gunmetal
                RadialGradient(
                    colors: [
                        LiDirtColors.constructionYellow.opacity(0.05),
                        .clear
                    ],
                    center: UnitPoint(x: 0.85, y: -0.05),
                    startRadius: 20,
                    endRadius: 320
                )
            }
            .ignoresSafeArea()
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 8) {
                    BrandMark(size: 28)
                    HStack(spacing: 0) {
                        Text("Li")
                            .foregroundStyle(LiDirtColors.textPrimary)
                        Text("Dirt")
                            .foregroundStyle(LiDirtColors.constructionYellow)
                    }
                    .font(LiDirtTypography.wordmark)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("LiDirt")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(environment)
        }
        .sheet(isPresented: $showNewProject) {
            ProjectSetupSheet(
                draft: $setupDraft,
                onCancel: {
                    setupDraft = ProjectSetupDraft()
                    showNewProject = false
                },
                onCreate: { project in
                    let created = environment.projectStore.createProject(project)
                    setupDraft = ProjectSetupDraft()
                    showNewProject = false
                    openedProjectId = created.id
                    Task { await environment.pushProject(created) }
                }
            )
            .environmentObject(environment)
        }
        .navigationDestination(isPresented: Binding(
            get: { openedProjectId != nil },
            set: { if !$0 { openedProjectId = nil } }
        )) {
            if let openedProjectId {
                ProjectDetailView(projectId: openedProjectId, selectJobSiteIfNeeded: true)
            }
        }
        .task {
            await environment.syncFromCloud()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dateEyebrow.uppercased())
                .font(LiDirtTypography.sectionEyebrow)
                .tracking(1.4)
                .foregroundStyle(LiDirtColors.textMuted)
            Text(homeTitle)
                .font(LiDirtTypography.pageTitle)
                .foregroundStyle(LiDirtColors.textPrimary)
            Text("Here’s what’s happening across your job sites.")
                .font(LiDirtTypography.body)
                .foregroundStyle(LiDirtColors.textMuted)
        }
    }

    private var dayPart: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "morning"
        case 12..<17: return "afternoon"
        default: return "evening"
        }
    }

    private var quickLinks: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            NavigationLink(value: WorkspaceRoute.projects) {
                homeCard(
                    title: "Projects",
                    subtitle: projects.isEmpty
                        ? "No projects yet"
                        : "\(projects.count) \(projects.count == 1 ? "project" : "projects") · \(totalScans == 1 ? "1 scan" : "\(totalScans) scans")",
                    icon: "folder.fill"
                )
            }
            .buttonStyle(.plain)

            NavigationLink(value: WorkspaceRoute.models) {
                homeCard(
                    title: "3D Models",
                    subtitle: packagedModelCount == 0
                        ? "No models yet"
                        : "\(packagedModelCount) ready",
                    icon: "cube.transparent"
                )
            }
            .buttonStyle(.plain)

            NavigationLink(value: WorkspaceRoute.priceBook) {
                homeCard(
                    title: "Price Book",
                    subtitle: "\(RegionalPriceCatalog.default.materials.count) OH / PA / WV items",
                    icon: "dollarsign.circle"
                )
            }
            .buttonStyle(.plain)

            NavigationLink(value: WorkspaceRoute.liveMap) {
                homeCard(
                    title: "Live map",
                    subtitle: DeviceCapability.canStartScan ? "GPS and street map" : "Street map only",
                    icon: "location.north.line"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func homeCard(title: String, subtitle: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(LiDirtColors.constructionYellow)
                .frame(width: 28, height: 28)
                .background(LiDirtColors.gunmetalDeep, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(title)
                .font(LiDirtTypography.headline)
                .foregroundStyle(LiDirtColors.textPrimary)
            Text(subtitle)
                .font(LiDirtTypography.caption)
                .foregroundStyle(LiDirtColors.textMuted)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LiDirtColors.cardSurface)
        )
    }

    private var startScanCTA: some View {
        Button {
            setupDraft = ProjectSetupDraft()
            showNewProject = true
        } label: {
            Label("Start new scan", systemImage: "viewfinder")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(LiDirtPrimaryButtonStyle())
    }

    private var recentProjects: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("YOUR WORKSPACE")
                        .font(LiDirtTypography.sectionLabel)
                        .tracking(1.4)
                        .foregroundStyle(LiDirtColors.textMuted)
                    Text("Recent projects")
                        .font(LiDirtTypography.headline)
                        .foregroundStyle(LiDirtColors.textPrimary)
                }
                Spacer()
                NavigationLink(value: WorkspaceRoute.projects) {
                    Text("View all")
                        .font(LiDirtTypography.caption)
                        .foregroundStyle(LiDirtColors.constructionYellow)
                }
            }

            if projects.isEmpty {
                Text("No projects yet. Tap Start new scan to set up a job and capture.")
                    .font(LiDirtTypography.body)
                    .foregroundStyle(LiDirtColors.textMuted)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(panelBackground)
            } else {
                ForEach(projects.prefix(4)) { project in
                    NavigationLink(value: WorkspaceRoute.project(project.id)) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(LiDirtColors.gunmetalDeep)
                                    .frame(width: 44, height: 44)
                                Image(systemName: "map")
                                    .foregroundStyle(LiDirtColors.constructionYellow)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(project.name)
                                    .font(LiDirtTypography.headline)
                                    .foregroundStyle(LiDirtColors.textPrimary)
                                Text(project.address?.isEmpty == false
                                     ? project.address!
                                     : "\(project.scanCountLabel) · updated \(project.updatedAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(LiDirtTypography.caption)
                                    .foregroundStyle(LiDirtColors.textMuted)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(LiDirtColors.textMuted)
                        }
                        .padding(12)
                        .background(panelBackground)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var deviceStrip: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(DeviceCapability.canStartScan ? LiDirtColors.coverageGood : LiDirtColors.coverageThin)
                .frame(width: 8, height: 8)
            Text(DeviceCapability.canStartScan
                 ? "LiDAR capture available on this device."
                 : "LiDAR Pro required for field capture.")
                .font(LiDirtTypography.caption)
                .foregroundStyle(LiDirtColors.textSecondary)
            Spacer()
        }
        .padding(12)
        .background(panelBackground)
    }

    private var panelBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(LiDirtColors.gunmetalElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(LiDirtColors.hairline, lineWidth: 1)
            )
    }
}
