import SwiftUI

struct ChatScreen: View {
    @ObservedObject var vm: ChatViewModel
    private let samples = [
        "What is aspirin used for?",
        "What are the side effects of ibuprofen?",
        "What causes high blood pressure?",
        "How is type 2 diabetes treated?"
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        if vm.messages.isEmpty { emptyState }
                        ForEach(vm.messages) { message in
                            MessageBubble(message: message, vm: vm).id(message.id)
                        }
                        if vm.isSending {
                            HStack(spacing: 8) { ProgressView().controlSize(.small); Text("Searching the archive…").font(.footnote).foregroundStyle(.secondary) }
                                .padding(.horizontal).id("sending")
                        }
                    }.padding()
                }
                .background(Color(.systemGroupedBackground))
                .onChange(of: vm.messages.count) { _ in
                    let target: AnyHashable = vm.messages.last.map { AnyHashable($0.id) } ?? AnyHashable("sending")
                    withAnimation { proxy.scrollTo(target, anchor: .bottom) }
                }
            }
            inputBar
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ask the archive, not a model").font(.title3.weight(.semibold))
            Text("Answers are verbatim excerpts from the local Wikipedia snapshot, with citations. If the archive does not support an answer, Grounded Wiki refuses.")
                .font(.footnote).foregroundStyle(.secondary)
            FlowLayout(spacing: 8) {
                ForEach(samples, id: \.self) { sample in
                    Button(sample) { vm.sendQuestion(sample) }.buttonStyle(.bordered).tint(.green)
                }
            }.padding(.top, 4)
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color(.separator), lineWidth: 0.5))
    }

    private var inputBar: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("Ask a question", text: $vm.input, axis: .vertical)
                .textFieldStyle(.roundedBorder).lineLimit(1...4).submitLabel(.send)
                .onSubmit { vm.sendQuestion() }
            Button { vm.sendQuestion() } label: { Image(systemName: "arrow.up.circle.fill").font(.system(size: 30)) }
                .disabled(vm.isSending || vm.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Send")
        }
        .padding(.horizontal).padding(.vertical, 10).background(.bar).overlay(Divider(), alignment: .top)
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    @ObservedObject var vm: ChatViewModel
    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 8) {
                if message.role == .user {
                    Text(message.text)
                } else if let error = message.error {
                    Text("Couldn't answer").font(.headline)
                    Text(error).font(.footnote).foregroundStyle(.secondary)
                    Button("Try again") { vm.sendQuestion(message.text) }.buttonStyle(.bordered)
                } else if let answer = message.answer {
                    AnswerCard(answer: answer, vm: vm)
                } else {
                    Text(message.text)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(message.role == .user ? Color.accentColor.opacity(0.12) : Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            if message.role == .assistant { Spacer(minLength: 24) }
        }
    }
}

struct AnswerCard: View {
    let answer: AskResponse
    @ObservedObject var vm: ChatViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(answer.refused ? "Not grounded in this archive" : "Grounded answer").font(.headline)
            if answer.refused {
                Text(answer.reason ?? "The archive does not contain enough support for that question.").font(.subheadline).foregroundStyle(.secondary)
                if !answer.nearby.isEmpty {
                    Text("Nearby articles").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    ForEach(answer.nearby) { item in
                        Button { vm.openReader(pathOrURL: item.url) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title).font(.subheadline.weight(.medium))
                                if !item.snippet.isEmpty { Text(item.snippet).font(.caption).foregroundStyle(.secondary).lineLimit(2) }
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }.buttonStyle(.plain)
                    }
                }
            } else {
                ForEach(answer.units) { unit in UnitCard(unit: unit, snapshotDate: answer.snapshot.date, vm: vm) }
                Text("Quoted verbatim from the archive snapshot \(answer.snapshot.date). No model wrote these words.")
                    .font(.caption2).foregroundStyle(.secondary)
                Text("Note: citations point to a relevant article/section; the exact subsection may not be the one you expected.")
                    .font(.caption2).foregroundStyle(.tertiary)
            }
        }
    }
}

struct UnitCard: View {
    let unit: AnswerUnit
    let snapshotDate: String
    @ObservedObject var vm: ChatViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(unit.unitType.replacingOccurrences(of: "_", with: " "))
                    .font(.caption2.weight(.semibold)).padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.green.opacity(0.12), in: Capsule())
                Spacer()
            }
            Text(unit.text).font(.body).textSelection(.enabled)
            if let table = unit.table, !table.cells.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    if !table.caption.isEmpty { Text(table.caption).font(.caption.weight(.semibold)) }
                    ForEach(Array(table.cells.prefix(12).enumerated()), id: \.offset) { _, cell in
                        Text("• \(cell)").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(8).background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
            }
            if !unit.images.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(unit.images) { image in
                            if let url = vm.resolveURL(image.url) {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .success(let img): img.resizable().scaledToFill()
                                    default: Color(.tertiarySystemFill).overlay(Image(systemName: "photo").foregroundStyle(.secondary))
                                    }
                                }
                                .frame(width: 120, height: 90).clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
            Button { vm.openReader(pathOrURL: unit.citation.url) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(unit.citation.article) · \(unit.citation.section)").font(.caption.weight(.semibold))
                    Text("Open source article").font(.caption2)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }.buttonStyle(.plain).foregroundStyle(Color.accentColor)
        }
        .padding(10)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5))
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    struct Row { var items: [(index: Int, x: CGFloat, size: CGSize)]; var y: CGFloat; var height: CGFloat; var width: CGFloat }
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: rows.last.map { $0.y + $0.height } ?? 0)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for row in rows {
            for item in row.items {
                subviews[item.index].place(at: CGPoint(x: bounds.minX + item.x, y: bounds.minY + row.y), proposal: ProposedViewSize(item.size))
            }
        }
    }
    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .greatestFiniteMagnitude
        var rows: [Row] = []; var x: CGFloat = 0; var y: CGFloat = 0; var rowHeight: CGFloat = 0; var items: [(index: Int, x: CGFloat, size: CGSize)] = []
        for (i, sub) in subviews.enumerated() {
            let size = sub.sizeThatFits(.unspecified)
            if !items.isEmpty && x + size.width > maxWidth {
                rows.append(Row(items: items, y: y, height: rowHeight, width: max(0, x - spacing))); y += rowHeight + spacing; x = 0; rowHeight = 0; items = []
            }
            items.append((i, x, size)); x += size.width + spacing; rowHeight = max(rowHeight, size.height)
        }
        if !items.isEmpty { rows.append(Row(items: items, y: y, height: rowHeight, width: max(0, x - spacing))) }
        return rows
    }
}
