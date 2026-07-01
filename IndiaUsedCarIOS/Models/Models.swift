//
//  Models.swift
//  Codable mirrors of the FastAPI responses. Decoder uses
//  .convertFromSnakeCase, so snake_case JSON maps to camelCase here.
//

import Foundation

// MARK: - Shared

struct CostBand: Codable, Hashable {
    let low: Double
    let high: Double
}

struct Vehicle: Codable, Hashable {
    let make: String?
    let model: String?
    let variant: String?
    let year: Int?
    let fuel: String?
    let transmission: String?

    var title: String {
        [String(year.map(String.init) ?? ""), make, model]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

struct WatchItem: Codable, Hashable, Identifiable {
    let component: String
    let severity: Int
    let estInr: CostBand
    var id: String { component }
}

struct Maintenance: Codable, Hashable {
    let currentKmEst: Int?
    let next24MoCostInr: CostBand   // JSON next_24mo_cost_inr -> convertFromSnakeCase makes "24Mo"
    let watchList: [WatchItem]
    let inspectionChecklist: [String]
}

struct Verdict: Codable, Hashable {
    let tier: String?
    let summary: String?
    let topAction: String?
    let negotiationNote: String?
}

// MARK: - Flags (preview tier)

struct Flags: Codable, Hashable {
    let insuranceValid: Bool?
    let hypothecation: Bool?
    let rcStatus: String?
    let challanCount: Int?
    let challanTotalInr: Double?
}

// MARK: - Preview report (free, PII masked)

struct PreviewReport: Codable, Hashable {
    let tier: String
    let vehicle: Vehicle
    let ownerCount: Int
    let registered: String
    let ownerName: String      // masked, e.g. "R**** S*****"
    let flags: Flags
    let maintenance: Maintenance
    let verdict: Verdict?
}

// MARK: - Full report (consent-gated, contains PII)

struct FullVehicle: Codable, Hashable {
    let make: String?
    let model: String?
    let variant: String?
    let year: Int?
    let fuel: String?
    let transmission: String?
    let ownerCount: Int?
    let regRegion: String?
    let insuranceValid: Bool?
    let insuranceExpiry: String?
    let hypothecation: Bool?
    let rcStatus: String?
    let fitnessValid: Bool?
    let pucValid: Bool?

    var title: String {
        [String(year.map(String.init) ?? ""), make, model]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

struct FullReport: Codable, Hashable {
    let tier: String
    let consentId: String?
    let shareToken: String?
    let ownerName: String?
    let address: String?
    let vehicle: FullVehicle
    let maintenance: Maintenance
}

// MARK: - OTP flow

struct InitiateResponse: Codable, Hashable {
    let status: String
    let phoneLast4: String
}

// MARK: - Verdict tier semantics

enum VerdictTier: String {
    case green = "GREEN"
    case caution = "CAUTION"
    case walkAway = "WALK_AWAY"

    var label: String {
        switch self {
        case .green: return "Looks clean"
        case .caution: return "Proceed with caution"
        case .walkAway: return "Consider walking away"
        }
    }
}
