import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Grounded Wiki").font(.title2.weight(.semibold))
                    Text("Citation-only Wikipedia Q&A. Answers are verbatim excerpts from a local ZIM archive snapshot, with links to the exact source article/section. No model-generated answer text.")
                        .foregroundStyle(.secondary)
                    GroupBox("What it guarantees") {
                        VStack(alignment: .leading, spacing: 8) {
                            label("Verbatim source text only")
                            label("Citation to article/section")
                            label("Explicit refusal when support is missing")
                            label("Offline-friendly local archive model")
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    GroupBox("iOS modes") {
                        VStack(alignment: .leading, spacing: 8) {
                            label("Server mode: connects to a running Grounded Wiki backend")
                            label("On-device mode: local ZIM selection with explicit status (native libzim query integration needed for full local answering)")
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Text("Grounded Wiki — Copyright (c) 2026 Bogdan Merza. GPL-3.0-or-later.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }
            .navigationTitle("About")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
    private func label(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) { Image(systemName: "checkmark.circle").foregroundStyle(.green); Text(text) }
    }
}
