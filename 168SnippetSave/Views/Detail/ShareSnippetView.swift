//
//  ShareSnippetView.swift
//  168SnippetSave
//

import SwiftUI

struct ShareSnippetView: View {
    let snippet: CodeSnippet
    let shareText: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                VStack(spacing: 24) {
                    if let qrImage = QRCodeGenerator.image(from: shareText) {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                    }

                    ShareLink(item: shareText) {
                        Label("Share as text", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.snippetKeyword)
                            .foregroundColor(.snippetBackground)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)

                    Text("QR code encodes the snippet title and code for quick sharing.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
        }
    }
}
