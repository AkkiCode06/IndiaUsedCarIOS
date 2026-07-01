//
//  LookupView.swift
//  The free hook: type a plate, get a masked verification + maintenance preview.
//

import SwiftUI

struct LookupView: View {
    @Binding var path: NavigationPath

    @State private var rc = ""
    @State private var kmText = ""
    @State private var loading = false
    @State private var errorMessage: String?

    private var canSubmit: Bool {
        rc.trimmingCharacters(in: .whitespaces).count >= 4 && !loading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                VStack(alignment: .leading, spacing: Space.md) {
                    Eyebrow("Used-car companion")
                    Headline("Know the car before you pay for it.", size: FontScale.f40)
                    BodyText("Type a number plate. We check the official RC record and forecast what this specific car will cost to keep — without exposing anyone's personal details.")
                }
                .padding(.top, Space.sm)

                VStack(alignment: .leading, spacing: Space.md) {
                    EditorialField(
                        label: "Registration number",
                        placeholder: "MH12AB1234",
                        text: $rc,
                        autocaps: .characters
                    )
                    EditorialField(
                        label: "Odometer (optional)",
                        placeholder: "e.g. 84000",
                        text: $kmText,
                        keyboard: .numberPad
                    )
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: FontScale.f15))
                        .foregroundStyle(Theme.danger)
                        .lineSpacing(4)
                }

                Button(action: submit) {
                    HStack(spacing: Space.sm) {
                        if loading { ProgressView().tint(Theme.bgPrimary) }
                        Text(loading ? "Checking…" : "Check this car")
                    }
                }
                .buttonStyle(PrimaryButtonStyle(enabled: canSubmit))
                .disabled(!canSubmit)

                Hairline().padding(.vertical, Space.sm)
                HonestyNote()
            }
            .padding(.horizontal, Space.lg)
            .padding(.bottom, Space.xxl)
        }
        .scrollDismissesKeyboard(.interactively)
        .editorialBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func submit() {
        errorMessage = nil
        loading = true
        let plate = rc.trimmingCharacters(in: .whitespaces)
        let km = Int(kmText.filter(\.isNumber))
        Task {
            defer { loading = false }
            do {
                let report = try await APIClient.shared.preview(rc: plate, currentKm: km)
                path.append(PreviewRoute(rc: plate, report: report))
            } catch {
                errorMessage = (error as? APIError)?.message ?? error.localizedDescription
            }
        }
    }
}
