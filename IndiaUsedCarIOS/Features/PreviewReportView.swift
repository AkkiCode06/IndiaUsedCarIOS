//
//  PreviewReportView.swift
//  The free, PII-masked report. Risk flags + verdict + maintenance forecast.
//

import SwiftUI

/// Carries the typed plate alongside the (rc-less) preview report so downstream
/// screens — notably the consent flow — know which RC to act on.
struct PreviewRoute: Hashable {
    let rc: String
    let report: PreviewReport
}

struct PreviewReportView: View {
    let rc: String
    let report: PreviewReport
    @Binding var path: NavigationPath
    @State private var showConsent = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                header
                if let verdict = report.verdict, verdict.tier != nil {
                    VerdictCard(verdict: verdict)
                }
                flagsSection
                MaintenanceSection(maintenance: report.maintenance)
                Hairline()
                consentCallout
                HonestyNote()
            }
            .padding(.horizontal, Space.lg)
            .padding(.bottom, Space.xxl)
        }
        .editorialBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showConsent) {
            ConsentView(rc: rc) { full in
                showConsent = false
                path.append(full)
            }
            .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Eyebrow("Preview report")
            Headline(report.vehicle.title.isEmpty ? "Vehicle" : report.vehicle.title, size: FontScale.f32)
            if let variant = report.vehicle.variant {
                Text(variant)
                    .font(.system(size: FontScale.f17))
                    .foregroundStyle(Theme.textSecondary)
            }
            HStack(spacing: Space.md) {
                Label(ownerLabel, systemImage: "person.crop.circle")
                Label(report.registered, systemImage: "mappin.and.ellipse")
            }
            .font(.system(size: FontScale.f15))
            .foregroundStyle(Theme.textMuted)
            .padding(.top, Space.xs)
        }
        .padding(.top, Space.sm)
    }

    private var ownerLabel: String {
        let owner = report.ownerName.isEmpty ? "—" : report.ownerName
        return "\(owner) · owner \(report.ownerCount)"
    }

    private var flagsSection: some View {
        Card {
            Eyebrow("Record check")
            VStack(spacing: Space.md) {
                FlagRow(label: "Insurance",
                        value: (report.flags.insuranceValid ?? false) ? "Valid" : "Lapsed",
                        tone: (report.flags.insuranceValid ?? false) ? Theme.success : Theme.danger)
                Hairline()
                FlagRow(label: "Loan / hypothecation",
                        value: (report.flags.hypothecation ?? false) ? "Active" : "Clear",
                        tone: (report.flags.hypothecation ?? false) ? Theme.warning : Theme.success)
                Hairline()
                FlagRow(label: "RC status",
                        value: (report.flags.rcStatus ?? "—").capitalized,
                        tone: rcTone(report.flags.rcStatus))
                Hairline()
                FlagRow(label: "Pending challans",
                        value: challanValue,
                        tone: (report.flags.challanCount ?? 0) > 0 ? Theme.warning : Theme.success)
            }
        }
    }

    private var challanValue: String {
        let count = report.flags.challanCount ?? 0
        if count == 0 { return "None" }
        let total = report.flags.challanTotalInr ?? 0
        return "\(count) · \(Fmt.inr(total))"
    }

    private func rcTone(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "active": return Theme.success
        case "blacklisted", "scrapped": return Theme.danger
        default: return Theme.textPrimary
        }
    }

    private var consentCallout: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Headline("Own this car?", size: FontScale.f26)
            BodyText("Verify with the mobile number on the RC to unlock the full report — including owner and address — and share it securely with a buyer.")
            Button("Verify ownership") { showConsent = true }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.top, Space.xs)
        }
    }
}

struct VerdictCard: View {
    let verdict: Verdict

    private var tier: VerdictTier? {
        verdict.tier.flatMap(VerdictTier.init(rawValue:))
    }
    private var tone: Color {
        switch tier {
        case .green: return Theme.success
        case .caution: return Theme.warning
        case .walkAway: return Theme.danger
        case nil: return Theme.textSecondary
        }
    }

    var body: some View {
        Card {
            HStack(spacing: Space.sm) {
                Circle().fill(tone).frame(width: 10, height: 10)
                Eyebrow(tier?.label ?? "Verdict")
                    .foregroundStyle(tone)
            }
            if let summary = verdict.summary {
                Text(summary)
                    .font(Serif.font(FontScale.f21))
                    .foregroundStyle(Theme.textPrimary)
                    .lineSpacing(4)
            }
            if let action = verdict.topAction {
                FlagRow(label: "Do next", value: action)
            }
            if let note = verdict.negotiationNote {
                Hairline()
                Text("Leverage: \(note)")
                    .font(.system(size: FontScale.f15))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(4)
            }
        }
    }
}
