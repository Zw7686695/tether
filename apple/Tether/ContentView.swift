//
//  ContentView.swift
//  Tether
//
//  Created by Zack Bartel on 4/12/26.
//

import SwiftUI
import TetherFramework

struct ContentView: View {
    @Environment(TetherViewModel.self) private var viewModel

    var body: some View {
        @Bindable var vm = viewModel

        TabView(selection: $vm.selectedTab) {
            Tab("仪表盘", systemImage: "antenna.radiowaves.left.and.right", value: AppTab.dashboard) {
                DashboardView()
            }

            Tab("剪贴板", systemImage: "clipboard", value: AppTab.clipboard) {
                ClipboardView()
            }

            Tab("文件", systemImage: "arrow.up.arrow.down", value: AppTab.files) {
                FilesView()
            }

            #if os(iOS)
            Tab("相机", systemImage: "web.camera", value: AppTab.camera) {
                CameraView()
            }
            #endif

            Tab("设置", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView()
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tint(.teal)
        .sheet(isPresented: $vm.showPairingSheet) {
            PairingView()
                .environment(viewModel)
                .interactiveDismissDisabled()
        }
        .alert("错误", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { vm.errorMessage = nil } }
        )) {
            Button("好") { vm.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

#Preview {
    ContentView()
        .environment(TetherViewModel())
}
