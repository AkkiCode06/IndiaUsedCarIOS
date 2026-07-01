//
//  ReportSections.swift
//  Shared report building blocks: the cost "moment", watch-list, checklist.
//

import SwiftUI

enum Severity {
    static func color(_ s: Int) -> Color {
        switch s {
        case 4...: return Theme.danger
        case 3: return Theme.warning
        default: return Theme.textSecondary
        }
    }
    static func label(_ s: Int) -> String {
        switch s {
        case 5: return "Critical"
        case 4: return "High"
        case 3: return "Moderate"
        case 2: return "Minor"
        default: return "Low"
        }
    }
}

/// The forecast headline figure — the one bold, inverse "moment" per screen.
struct CostMoment: View {
    let band: CostBand
    let kmEst: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Eyebrow("Forecast · next 24 months")
                .foregroundStyle(Theme.bgSecondary.opacity(0.7))
            Text("\(Fmt.inr(band.low)) – \(Fmt.inr(band.high))")
                .font(Serif.font(FontScale.f40))
                .foregroundStyle(Theme.bgPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if let kmEst {
                Text("Estimated at about \(Fmt.km(kmEst)) on the clock.")
                    .font(.system(size: FontScale.f15))
                    .foregroundStyle(Theme.bgSecondary.opacity(0.75))
            }
        }
        .padding(Space.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.bgInverse)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct MaintenanceSection: View {
    let maintenance: Maintenance

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            CostMoment(band: maintenance.next24MoCostInr, kmEst: maintenance.currentKmEst)

            if maintenance.watchList.isEmpty {
                Card {
                    Text("No high-severity issues are forecast in the near term for this model and age.")
                        .font(.system(size: FontScale.f15))
                        .foregroundStyle(Theme.textSecondary)
                        .lineSpacing(5)
                }
            } else {
                VStack(alignment: .leading, spacing: Space.sm) {
                    Eyebrow("Watch list")
                    ForEach(maintenance.watchList) { item in
                        Card {
                            HStack(alignment: .firstTextBaseline) {
                                Text(item.component)
                                    .font(Serif.font(FontScale.f21))
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Text(Severity.label(item.severity))
                                    .font(.system(size: FontScale.f13, weight: .medium))
                                    .tracking(0.8)
                                    .foregroundStyle(Severity.color(item.severity))
                            }
                            Text("Typical repair: \(Fmt.inr(item.estInr.low)) – \(Fmt.inr(item.estInr.high))")
                                .font(.system(size: FontScale.f15))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
            }

            if !maintenance.inspectionChecklist.isEmpty {
                VStack(alignment: .leading, spacing: Space.sm) {
                    Eyebrow("Ask a mechanic to check")
                    ForEach(maintenance.inspectionChecklist, id: \.self) { item in
                        HStack(alignment: .firstTextBaseline, spacing: Space.sm) {
                            Text("—").foregroundStyle(Theme.accent)
                            Text(item)
                                .font(.system(size: FontScale.f17))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }
                }
            }
        }
    }
}

/// Plain-language honesty note required by the spec/privacy model.
struct HonestyNote: View {
    var body: some View {
        Text("Accident and odometer-rollback history isn't reliably available for any Indian vehicle, so we don't claim it. This report covers what the official record and our maintenance model can actually tell you.")
            .font(.system(size: FontScale.f13))
            .foregroundStyle(Theme.textMuted)
            .lineSpacing(4)
    }
}
