import SwiftUI
import WebKit

struct ReaderSheet: View {
    let target: ReaderTarget
    @ObservedObject var vm: ChatViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                switch target {
                case .remote(let url):
                    WebReader(url: url)
                case .local(let value):
                    if let url = URL(string: value), url.scheme == "file" {
                        WebReader(url: url)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Local reader unavailable").font(.headline)
                            Text("This citation points to local ZIM content:").foregroundStyle(.secondary)
                            Text(value).font(.footnote.monospaced()).textSelection(.enabled)
                            Text("Full on-device article rendering requires native libzim integration. Use Server mode to open the full article reader.")
                                .font(.footnote).foregroundStyle(.secondary)
                            Spacer()
                        }.padding()
                    }
                }
            }
            .navigationTitle("Source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Close") { vm.closeReader(); dismiss() } }
                if case .remote(let url) = target {
                    ToolbarItem(placement: .topBarTrailing) { Link(destination: url) { Image(systemName: "safari") } }
                }
            }
        }
    }
}

private struct WebReader: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url))
        return webView
    }
    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url != url { webView.load(URLRequest(url: url)) }
    }
}
