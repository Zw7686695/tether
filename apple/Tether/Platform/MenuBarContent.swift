//
//  MenuBarContent.swift
//  Tether
//
//  The macOS menu bar menu.
//

#if os(macOS)
import SwiftUI

struct MenuBarContent: View {
    @Environment(TetherViewModel.self) private var viewModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        if viewModel.appState == .connected {
            Text("已连接到 \(viewModel.connectedDeviceName ?? "电脑")")
            Button("发送剪贴板") {
                viewModel.sendClipboard()
            }
            Button("获取剪贴板") {
                viewModel.requestClipboard()
            }
        } else {
            Text("未连接")
        }

        Divider()

        Button("打开 Tether") {
            openWindow(id: "main")
            NSApp.activate()
        }
        Divider()
        Button("退出 Tether") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
#endif
