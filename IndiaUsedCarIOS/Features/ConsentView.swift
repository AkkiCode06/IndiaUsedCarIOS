//
//  ConsentView.swift
//  Two-step consent: send an OTP to the RC-linked mobile, then confirm it to
//  unlock the full (PII) report. The backend rejects any phone that doesn't match
//  the number on record — this UI just surfaces that.
//

import SwiftUI

struct ConsentView: View {
    let rc: String
    var onUnlocked: (FullReport) -> Void

    @Environment(\.dismiss) private var dismiss

    private enum Step { case phone, otp }
    @State private var step: Step = .phone
    @State private var phone = ""
    @State private var otp = ""
    @State private var phoneLast4 = ""
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                Eyebrow("Verify ownership")
                switch step {
                case .phone: phoneStep
                case .otp: otpStep
                }
                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: FontScale.f15))
                        .foregroundStyle(Theme.danger)
                        .lineSpacing(4)
                }
            }
            .padding(Space.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .editorialBackground()
    }

    // MARK: - Step 1: phone

    private var phoneStep: some View {
        VStack(alignment: .leading, spacing: Space.lg) {
            VStack(alignment: .leading, spacing: Space.sm) {
                Headline("Confirm it's your car.", size: FontScale.f26)
                BodyText("Enter the mobile number registered against this RC. We'll text a one-time code to that number — only the owner can complete this.")
            }
            EditorialField(
                label: "Registered mobile",
                placeholder: "10-digit number",
                text: $phone,
                keyboard: .numberPad
            )
            Button(action: sendOtp) {
                HStack(spacing: Space.sm) {
                    if loading { ProgressView().tint(Theme.bgPrimary) }
                    Text(loading ? "Sending…" : "Send code")
                }
            }
            .buttonStyle(PrimaryButtonStyle(enabled: canSendOtp))
            .disabled(!canSendOtp)
        }
    }

    private var canSendOtp: Bool {
        phone.filter(\.isNumber).count >= 10 && !loading
    }

    // MARK: - Step 2: OTP

    private var otpStep: some View {
        VStack(alignment: .leading, spacing: Space.lg) {
            VStack(alignment: .leading, spacing: Space.sm) {
                Headline("Enter the code.", size: FontScale.f26)
                BodyText("We sent a 6-digit code to the number ending \(phoneLast4). It expires in 10 minutes.")
            }
            EditorialField(
                label: "One-time code",
                placeholder: "######",
                text: $otp,
                keyboard: .numberPad
            )
            Button(action: confirmOtp) {
                HStack(spacing: Space.sm) {
                    if loading { ProgressView().tint(Theme.bgPrimary) }
                    Text(loading ? "Verifying…" : "Unlock full report")
                }
            }
            .buttonStyle(PrimaryButtonStyle(enabled: canConfirm))
            .disabled(!canConfirm)

            Button("Use a different number") {
                step = .phone
                otp = ""
                errorMessage = nil
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }

    private var canConfirm: Bool {
        otp.filter(\.isNumber).count >= 4 && !loading
    }

    // MARK: - Actions

    private func sendOtp() {
        errorMessage = nil
        loading = true
        let number = phone.filter(\.isNumber)
        Task {
            defer { loading = false }
            do {
                let resp = try await APIClient.shared.initiate(rc: rc, phone: number)
                phoneLast4 = resp.phoneLast4
                withAnimation { step = .otp }
            } catch {
                errorMessage = (error as? APIError)?.message ?? error.localizedDescription
            }
        }
    }

    private func confirmOtp() {
        errorMessage = nil
        loading = true
        let code = otp.filter(\.isNumber)
        Task {
            defer { loading = false }
            do {
                let full = try await APIClient.shared.confirm(rc: rc, otp: code)
                onUnlocked(full)
            } catch {
                errorMessage = (error as? APIError)?.message ?? error.localizedDescription
            }
        }
    }
}
