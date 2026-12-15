//
//  ModelPreviewView.swift
//  CityGuide
//
//  Created by Arthur Nacar on 13.12.2026.
//

import RealityKit
import SwiftUI

struct ModelPreviewView: View {
    // Hint is shown until RealityKit finds a horizontal surface
    @State private var isSurfaceFound = false

    var body: some View {
        RealityView { content in
            // Use the device camera and track the real world (AR mode)
            content.camera = .spatialTracking
        }
        .overlay(alignment: .top) {
            if !isSurfaceFound {
                // Instructions to scan the area
                Label("Move your iPhone to find a surface", systemImage: "viewfinder")
                    .padding()
                    .background(.regularMaterial, in: .capsule)
                    .padding(.top, 60)
            }
        }
    }
}

// MARK: - Gestures
private extension ModelPreviewView { }

// MARK: - Entities
private extension ModelPreviewView { }
