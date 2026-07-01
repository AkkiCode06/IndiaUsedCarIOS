//
//  ContentView.swift
//  IndiaUsedCarIOS
//
//  Root navigation. Lookup -> masked preview -> (consent) -> full report.
//

import SwiftUI

struct ContentView: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            LookupView(path: $path)
                .navigationDestination(for: PreviewRoute.self) { route in
                    PreviewReportView(rc: route.rc, report: route.report, path: $path)
                }
                .navigationDestination(for: FullReport.self) { report in
                    FullReportView(report: report)
                }
        }
        .tint(Theme.accent)
    }
}

#Preview {
    ContentView()
}
