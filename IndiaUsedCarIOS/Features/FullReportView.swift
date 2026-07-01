//
//  FullReportView.swift
//  Consent-unlocked report. Shows owner PII (by consent) and a shareable link
//  the owner can hand to a buyer.
//

import SwiftUI

struct FullReportView: View {
    let report: FullReport

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                header
                ownerCard
                recordCard
                MaintenanceSection(maintenance: report.maintenance)
                if let token = report.shareToken, !token.isEmpty {
                    shareCard(token: token)
                }
                HonestyNote()
            }
            .padding(.horizontal, Space.lg)
            .padding(.bottom, Space.xxl)
        }
        .editorialBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Eyebrow("Full report · unlocked by consent")
                .foregroundStyle(Theme.accent)
            Headline(report.vehicle.title.isEmpty ? "Vehicle" : report.vehicle.title, size: FontScale.f32)
            if let variant = report.vehicle.variant {
                Text(variant)
                    .font(.system(size: FontScale.f17))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(.top, Space.sm)
    }

    private var ownerCard: some View {
        Card {
            Eyebrow("Registered owner")
            if let name = report.ownerName, !name.isEmpty {
                Text(name)
                    .font(Serif.font(FontScale.f21))
                    .foregroundStyle(Theme.textPrimary)
            }
            if let address = report.address, !address.isEmpty {
                Text(address)
                    .font(.system(size: FontScale.f15))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(4)
            }
        }
    }

    private var recordCard: some View {
        Card {
            Eyebrow("Record")
            VStack(spacing: Space.md) {
                FlagRow(label: "Owner number", value: report.vehicle.ownerCount.map(String.init) ?? "—")
                Hairline()
                FlagRow(label: "Registered region", value: report.vehicle.regRegion ?? "—")
                Hairline()
                FlagRow(label: "Fuel · transmission",
                        value: [report.vehicle.fuel, report.vehicle.transmission]
                            .compactMap { $0 }.joined(separator: " · ").capitalized)
                Hairline()
                FlagRow(label: "Insurance",
                        value: insuranceValue,
                        tone: (report.vehicle.insuranceValid ?? false) ? Theme.success : Theme.danger)
                Hairline()
                FlagRow(label: "Loan / hypothecation",
                        value: (report.vehicle.hypothecation ?? false) ? "Active" : "Clear",
                        tone: (report.vehicle.hypothecation ?? false) ? Theme.warning : Theme.success)
                Hairline()
                FlagRow(label: "Fitness · PUC",
                        value: "\(boolWord(report.vehicle.fitnessValid)) · \(boolWord(report.vehicle.pucValid))")
            }
        }
    }

    private var insuranceValue: String {
        let valid = (report.vehicle.insuranceValid ?? false) ? "Valid" : "Lapsed"
        if let expiry = report.vehicle.insuranceExpiry { return "\(valid) · \(expiry)" }
        return valid
    }

    private func boolWord(_ b: Bool?) -> String {
        guard let b else { return "—" }
        return b ? "Valid" : "Expired"
    }

    private func shareCard(token: String) -> some View {
        Card {
            Eyebrow("Share with a buyer")
            BodyText("This link lets a buyer see the full report because you consented to share it — they never query your plate directly.")
            let link = APIConfig.baseURL.appendingPathComponent("report/\(token)").absoluteString
            Text(link)
                .font(.system(size: FontScale.f13, design: .monospaced))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .truncationMode(.middle)
            ShareLink(item: link) {
                Text("Share link")
                    .font(.system(size: FontScale.f17, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Theme.textPrimary)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
            }
        }
    }
}
