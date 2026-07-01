# IndiaUsedCarIOS

iOS client for the used-car companion — check a vehicle's official RC record and forecast maintenance costs before buying a used car in India, without exposing anyone's personal details.

## What it does

- **Lookup:** enter a number plate (and optionally current odometer reading) to pull the official RC record
- **Preview report (free):** vehicle details, ownership count, registration status, insurance/challan flags, and a 24-month maintenance cost forecast with a watch-list of components likely to need attention — owner name is PII-masked (e.g. `R**** S*****`)
- **Full report (consent-gated):** unmasked owner details, unlocked via an OTP verification flow, for when the buyer needs the complete picture
- **Verdict:** a simple green / caution / walk-away recommendation with a top action and negotiation note

## Architecture

- SwiftUI app talking to the `used-car-companion` FastAPI backend
- `Networking/APIClient.swift` — backend API client
- `Models/Models.swift` — Codable mirrors of the backend's response shapes (snake_case → camelCase)
- `Features/` — Lookup, consent (OTP), preview report, and full report screens
- `DesignSystem/` — shared typography/spacing/components

## Related

Backend: [used-car-companion](https://github.com/AkkiCode06/used-car-companion)
