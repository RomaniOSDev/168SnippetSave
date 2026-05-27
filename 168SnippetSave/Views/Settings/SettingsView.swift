//
//  SettingsView.swift
//  168SnippetSave
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        settingsHeader

                        SettingsSection(title: "Support", icon: "heart.fill", accent: .snippetString) {
                            SettingsRow(
                                title: "Rate Us",
                                subtitle: "Enjoying the app? Leave a review",
                                icon: "star.fill",
                                iconColor: .snippetString
                            ) {
                                AppLinkOpener.rateApp()
                            }
                        }

                        SettingsSection(title: "Legal", icon: "doc.text.fill", accent: .snippetKeyword) {
                            SettingsRow(
                                title: "Privacy Policy",
                                subtitle: "How we handle your data",
                                icon: "hand.raised.fill",
                                iconColor: .snippetKeyword
                            ) {
                                AppLinkOpener.open(.privacyPolicy)
                            }

                            Divider()
                                .background(Color.snippetBorder)
                                .padding(.leading, 52)

                            SettingsRow(
                                title: "Terms of Use",
                                subtitle: "Rules for using the app",
                                icon: "doc.plaintext.fill",
                                iconColor: .snippetKeyword
                            ) {
                                AppLinkOpener.open(.termsOfUse)
                            }
                        }

                        Text(appVersion)
                            .font(.caption)
                            .foregroundColor(.snippetMuted)
                            .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
        }
    }

    private var settingsHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(IDEGradients.cardSurfaceAccent)
                    .frame(width: 56, height: 56)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.snippetKeyword.opacity(0.4), lineWidth: 1)
                    )
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.snippetKeyword, .snippetString.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Settings")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                Text("App preferences & legal")
                    .font(.caption)
                    .foregroundColor(.snippetMuted)
            }
            Spacer()
        }
        .padding(.bottom, 4)
    }
}

// MARK: - Section

private struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    let accent: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(accent)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            content()
        }
        .ideCard(accent: accent, cornerRadius: 16, elevation: .raised)
    }
}

// MARK: - Row

private struct SettingsRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.18))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.snippetMuted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetMuted.opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
}
