//
//  ContentView.swift
//  interx
//
//  Created by Robin Chauhan on 01/02/26.
//

import SwiftUI
import Combine

#if canImport(UIKit)
import UIKit
#endif

#if canImport(AppKit)
import AppKit
#endif

final class ScreenCaptureObserver: ObservableObject {
    @Published var isCaptured: Bool = {
        #if canImport(UIKit)
        // Placeholder, will be immediately set in init via computeIsCaptured
        return UIScreen.screens.contains { $0.isCaptured }
        #else
        return false
        #endif
    }()

    private var cancellables = Set<AnyCancellable>()
    
    private func computeIsCaptured() -> Bool {
        #if canImport(UIKit)
        // Consider all connected screens for capture status
        return UIScreen.screens.contains { $0.isCaptured }
        #else
        return false
        #endif
    }

    init() {
        #if canImport(UIKit)
        NotificationCenter.default.publisher(for: UIScreen.capturedDidChangeNotification)
            .sink { [weak self] _ in
                self?.isCaptured = self?.computeIsCaptured() ?? false
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.isCaptured = self?.computeIsCaptured() ?? false
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                self?.isCaptured = self?.computeIsCaptured() ?? false
            }
            .store(in: &cancellables)
        #endif
    }
}

struct ContentView: View {
    @StateObject private var captureObserver = ScreenCaptureObserver()
    @State private var forceHideForShare = false
    
    private var shareBackground: Color {
        #if canImport(UIKit)
        return Color(UIColor.systemBackground)
        #elseif canImport(AppKit)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color(.white)
        #endif
    }

    private var isHiding: Bool {
        captureObserver.isCaptured || forceHideForShare
    }

    #if canImport(AppKit)
    private func updateWindowSharingType(isHidden: Bool) {
        for window in NSApplication.shared.windows {
            window.sharingType = isHidden ? .none : .readOnly
        }
    }
    #endif

    var body: some View {
        NavigationStack {
            ZStack {
                if isHiding {
                    shareBackground
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "eye.slash.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                Text("Content Hidden During Screen Share")
                                    .font(.headline)
                                    .foregroundStyle(.secondary)
                            }
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                } else {
                    VStack {
                        Image(systemName: "globe")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        Text("Hello, world!")
                    }
                    .padding()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .privacySensitive()
            .animation(.default, value: isHiding)
            .toolbar {
                #if canImport(UIKit)
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isHiding ? "Show" : "Hide for Share") {
                        forceHideForShare.toggle()
                    }
                }
                #elseif canImport(AppKit)
                ToolbarItem(placement: .automatic) {
                    Button(isHiding ? "Show" : "Hide for Share") {
                        forceHideForShare.toggle()
                    }
                }
                #endif
            }
            .onAppear {
                #if canImport(AppKit)
                updateWindowSharingType(isHidden: isHiding)
                #endif
            }
            .onChange(of: isHiding) { _, newValue in
                #if canImport(AppKit)
                updateWindowSharingType(isHidden: newValue)
                #endif
            }
        }
    }
}

#Preview {
    ContentView()
}

