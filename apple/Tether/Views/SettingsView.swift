//
//  SettingsView.swift
//  Tether
//
//  Device identity, paired devices list, and app information.
//

import SwiftUI
import TetherFramework
#if os(macOS)
import ServiceManagement
#endif

struct SettingsView: View {
    @Environment(TetherViewModel.self) private var viewModel

    @AppStorage(AppearancePreference.storageKey, store: AppearancePreference.sharedDefaults)
    private var appearance: AppearancePreference = .system

    @State private var showDeleteConfirm = false
    @State private var fingerprintToDelete: String?
    #if os(macOS)
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    #endif

    var body: some View {
        NavigationStack {
            List {
                // This Device
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [.teal, .teal.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 40, height: 40)

                            Image(systemName: ThisDevice.symbol)
                                .font(.body.weight(.medium))
                                .foregroundStyle(.white)
                        }
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            TextField("设备名称", text: Bindable(viewModel.certificateManager).localDeviceName)
                                .font(.body.weight(.medium))
                                .submitLabel(.done)

                            Text("这台设备")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if !viewModel.certificateManager.myFingerprint.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("TLS 指纹")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(formatFingerprint(viewModel.certificateManager.myFingerprint))
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.primary)
                                .textSelection(.enabled)
                        }
                    }
                } header: {
                    Text("这台设备")
                }

                // Paired Devices
                Section {
                    if viewModel.certificateManager.knownHosts.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Image(systemName: "shield.slash")
                                    .font(.title3)
                                    .foregroundStyle(.tertiary)
                                    .accessibilityHidden(true)

                                Text("还没有已配对的设备")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 20)
                            Spacer()
                        }
                    } else {
                        ForEach(
                            Array(viewModel.certificateManager.knownHosts.sorted(by: { $0.value < $1.value })),
                            id: \.key
                        ) { fingerprint, name in
                            HStack(spacing: 14) {
                                Image(systemName: "desktopcomputer")
                                    .font(.title3)
                                    .foregroundStyle(.teal)
                                    .frame(width: 32)
                                    .accessibilityHidden(true)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(name)
                                        .font(.body.weight(.medium))

                                    Text(formatFingerprint(String(fingerprint.prefix(16))) + "…")
                                        .font(.system(.caption2, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .accessibilityElement(children: .combine)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    fingerprintToDelete = fingerprint
                                    showDeleteConfirm = true
                                } label: {
                                    Label("取消配对", systemImage: "trash")
                                }
                            }
                        }
                    }
                } header: {
                    Text("已配对的设备")
                } footer: {
                    if !viewModel.certificateManager.knownHosts.isEmpty {
                        Text("在设备上向左滑动可取消配对。")
                    }
                }

                // Sync Settings
                Section {
                    Toggle(isOn: Bindable(viewModel).autoSyncClipboard) {
                        HStack(spacing: 14) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.title3)
                                .foregroundStyle(.teal)
                                .frame(width: 32)
                                .accessibilityHidden(true)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("自动同步剪贴板")
                                    .font(.body.weight(.medium))
                                
                                Text("把远程更新写入系统剪贴板")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    #if os(macOS)
                    Toggle(isOn: Bindable(viewModel).autoShareClipboard) {
                        HStack(spacing: 14) {
                            Image(systemName: "doc.on.clipboard")
                                .font(.title3)
                                .foregroundStyle(.teal)
                                .frame(width: 32)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("自动共享复制的文本")
                                    .font(.body.weight(.medium))

                                Text("把这里复制的内容发送到电脑")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Toggle(isOn: $opensAtLogin) {
                        HStack(spacing: 14) {
                            Image(systemName: "power")
                                .font(.title3)
                                .foregroundStyle(.teal)
                                .frame(width: 32)
                                .accessibilityHidden(true)

                            Text("登录时打开")
                                .font(.body.weight(.medium))
                        }
                    }
                    .onChange(of: opensAtLogin) { _, enabled in
                        do {
                            if enabled {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            viewModel.errorMessage = "无法更改“登录时打开”：\(error.localizedDescription)"
                        }
                    }
                    #endif
                } header: {
                    Text("同步设置")
                } footer: {
                    #if os(macOS)
                    Text("来自密码管理器的内容永远不会共享。")
                    #endif
                }

                #if os(iOS)
                Section {
                    Toggle(isOn: Bindable(viewModel).backgroundDelivery) {
                        HStack(spacing: 14) {
                            Image(systemName: "bell.badge")
                                .font(.title3)
                                .foregroundStyle(.teal)
                                .frame(width: 32)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("后台接收")
                                    .font(.body.weight(.medium))

                                Text("关闭 App 时也能接收文件和剪贴板")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                #endif

                // Appearance
                Section {
                    Picker(selection: $appearance) {
                        ForEach(AppearancePreference.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "circle.lefthalf.filled")
                                .font(.title3)
                                .foregroundStyle(.teal)
                                .frame(width: 32)
                                .accessibilityHidden(true)

                            Text("外观")
                                .font(.body.weight(.medium))
                        }
                    }
                } header: {
                    Text("外观")
                } footer: {
                    Text("同样作用于分享扩展。")
                }

                // Connection
                Section {
                    HStack {
                        Text("状态")
                        Spacer()
                        ConnectionStatusView(state: viewModel.appState)
                    }

                    if !viewModel.connection.serverFingerprint.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("服务器指纹")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(formatFingerprint(viewModel.connection.serverFingerprint))
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.primary)
                                .textSelection(.enabled)
                        }
                    }
                } header: {
                    Text("连接")
                }

                // About
                Section {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text(appVersion)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }

                    DisclosureGroup("技术细节") {
                        HStack {
                            Text("协议")
                            Spacer()
                            Text("TCP + mTLS")
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Text("服务类型")
                            Spacer()
                            Text("_tether._tcp")
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Text("守护进程端口")
                            Spacer()
                            Text("5134")
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("关于")
                }
            }
            .navigationTitle("设置")
            .confirmationDialog(
                "取消设备配对",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("取消配对", role: .destructive) {
                    if let fp = fingerprintToDelete {
                        viewModel.unpair(fingerprint: fp)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("取消后，需要重新配对才能再次连接。")
            }
        }
    }

    // MARK: - Helpers

    /// Marketing version and build number from the bundle, e.g. "1.5.2 (19)".
    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        guard let build = info?["CFBundleVersion"] as? String else { return version }
        return "\(version) (\(build))"
    }

    private func formatFingerprint(_ fp: String) -> String {
        var result = ""
        for (i, char) in fp.enumerated() {
            if i > 0 && i % 2 == 0 { result += ":" }
            result.append(char)
        }
        return result
    }
}

private extension AppearancePreference {
    var label: LocalizedStringKey {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }
}

#Preview {
    SettingsView()
        .environment(TetherViewModel())
        .preferredColorScheme(.dark)
}
