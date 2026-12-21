//
//  ModelPreviewView.swift
//  CityGuide
//
//  Created by Arthur Nacar on 13.12.2026.
//

import RealityKit
import SwiftUI

struct ModelPreviewView: View {
    // 2.4 Hint is shown until RealityKit finds a horizontal surface
    @State private var isSurfaceFound = false

    // 2.3 Entities are stored in @State, so they are created only once and gestures can access them
    // 2.1 Root of our scene, describes the space
    @State private var rootEntity = Entity()
    // 2.2 Plane anchor describes the detected plane
    @State private var planeAnchor = AnchorEntity(.plane(.horizontal, classification: .any, minimumBounds: [0.1, 0.1]))
    @State private var floor = Entity()
    @State private var house = Entity()
    @State private var tree: Entity?

    // 1.2 Tracking session gives us real positions of anchors (needed for hit testing)
    @State private var session = SpatialTrackingSession()
    // 2.4 Subscription has to be kept, otherwise we stop receiving events
    @State private var anchoredSubscription: EventSubscription?

    // 5.4 House scale and rotation at the start of the gesture
    @State private var initialScale: SIMD3<Float>?
    @State private var initialOrientation: simd_quatf?

    var body: some View {
        RealityView { content in
            // 1.1 Use the device camera and track the real world (AR mode)
            content.camera = .spatialTracking

            // 1.2 Start tracking planes in the real world
            let configuration = SpatialTrackingSession.Configuration(tracking: [.plane])
            _ = await session.run(configuration)

            // 5.2 Invisible floor, used to find where the user tapped on the plane
            floor.components.set(CollisionComponent(
                shapes: [.generateBox(width: 4, height: 0.001, depth: 4)],
                filter: CollisionFilter(group: .invisibleFloor, mask: .all)
            ))
            // 5.1 Entity has to have InputTargetComponent to receive gestures
            floor.components.set(InputTargetComponent())
            planeAnchor.addChild(floor)

            // 3.1 Build the house and set its position 0.5 meter in front of the anchor
            await makeHouse()
            house.position = [0, 0, -0.5]
            planeAnchor.addChild(house)

            // 6.3 Load tree once, we will clone it on every tap
            tree = try? await Entity(named: "tree")

            // 2.2 Plane anchor lives in our root
            rootEntity.addChild(planeAnchor)
            // 2.1 Add the root entity to the scene
            content.add(rootEntity)

            // 2.4 Hide the hint when the anchor is attached to a real plane
            anchoredSubscription = content.subscribe(to: SceneEvents.AnchoredStateChanged.self, on: planeAnchor) { event in
                withAnimation {
                    isSurfaceFound = event.isAnchored
                }
            }
        }
        // 5.6 Add gestures to the view
        .gesture(moveGesture)
        .simultaneousGesture(scaleGesture.simultaneously(with: rotateGesture))
        // 6.1 Add tap gesture to the view
        .gesture(placeTreeGesture)
        .overlay(alignment: .top) {
            if !isSurfaceFound {
                // 2.4 Instructions to scan the area
                Label("Move your iPhone to find a surface", systemImage: "viewfinder")
                    .padding()
                    .background(.regularMaterial, in: .capsule)
                    .padding(.top, 60)
            }
        }
    }
}

// MARK: - Gestures
private extension ModelPreviewView {
    // 5.3 Move the house over the floor
    var moveGesture: some Gesture {
        DragGesture()
            .targetedToEntity(house)
            .onChanged { value in
                // 5.3 Find the floor under the finger (only floor, not the house itself)
                guard let hit = value.hitTest(point: value.location, in: .local, mask: .invisibleFloor).first else {
                    return
                }

                house.setPosition(hit.position, relativeTo: nil)
            }
    }

    // 5.4 Pinch to scale the house
    var scaleGesture: some Gesture {
        MagnifyGesture()
            .targetedToEntity(house)
            .onChanged { value in
                let startScale = initialScale ?? house.scale
                initialScale = startScale

                house.scale = startScale * Float(value.magnification)
            }
            .onEnded { _ in
                initialScale = nil
            }
    }

    // 5.5 Rotate the house with two fingers around the vertical (Y) axis
    var rotateGesture: some Gesture {
        RotateGesture()
            .targetedToEntity(house)
            .onChanged { value in
                let startOrientation = initialOrientation ?? house.orientation
                initialOrientation = startOrientation

                // 5.5 Minus, because positive rotation on screen is clockwise
                let rotation = simd_quatf(angle: -Float(value.rotation.radians), axis: [0, 1, 0])
                house.orientation = startOrientation * rotation
            }
            .onEnded { _ in
                initialOrientation = nil
            }
    }

    // 6.1 Tap on the floor to place a tree
    var placeTreeGesture: some Gesture {
        SpatialTapGesture()
            .targetedToEntity(floor)
            .onEnded { value in
                guard
                    // 6.2 Hit test finds the floor under the finger
                    let hit = value.hitTest(point: value.location, in: .local, mask: .invisibleFloor).first,
                    // 6.3 Clone the loaded tree
                    let tree = tree?.clone(recursive: true)
                else {
                    return
                }

                // 6.3 Make the tree bigger
                tree.scale *= 4
                // 7. BONUS: flat 2D tree, non-uniform scaling squashes the Z axis
                // tree.scale *= [1, 1, 0.05]
                planeAnchor.addChild(tree)
                // 6.2 Hit position is in world space, so place the tree relative to the world (nil)
                tree.setPosition(hit.position, relativeTo: nil)
            }
    }
}

// MARK: - Entities
private extension ModelPreviewView {
    // 3.1 House is an empty entity, base, roof and pin are its children
    func makeHouse() async {
        guard
            let base = await makeBase(),
            let roof = await makeRoof()
        else {
            return
        }

        // 3.5 Move the base up, so the house stands on the floor, and put the roof on top
        let baseHeight = base.visualBounds(relativeTo: nil).size.y
        base.position = [0, baseHeight / 2, 0]
        roof.position = [0, baseHeight, 0]
        house.addChild(base)
        house.addChild(roof)

        // 4.2 Put the pin above the roof (bounds in the house's local space)
        let pin = makePin()
        pin.position = [0, house.visualBounds(relativeTo: house).max.y + 0.05, 0]
        house.addChild(pin)

        // 5.1 Generate collision shapes to enable interactions
        house.generateCollisionShapes(recursive: true)
        house.components.set(InputTargetComponent())
    }

    func makeBase() async -> ModelEntity? {
        // 3.2 Load texture from the assets
        guard let texture = try? await TextureResource(named: "stone-texture") else {
            return nil
        }

        // 3.3 Material - how it looks, unlit material is not affected by the light
        var material = UnlitMaterial()
        material.color = .init(texture: .init(texture))

        // 3.3 Mesh - the shape, ModelEntity = mesh + material
        let mesh = MeshResource.generateBox(size: [0.2, 0.15, 0.3])
        return ModelEntity(mesh: mesh, materials: [material])
    }

    func makeRoof() async -> Entity? {
        // 3.4 Load usdz model from the bundle
        try? await Entity(named: "roof")
    }

    func makePin() -> ModelEntity {
        // 4.1 Create pin head
        let pinHead = ModelEntity(
            mesh: .generateSphere(radius: 0.02),
            materials: [SimpleMaterial(color: .red, isMetallic: true)]
        )

        // 4.1 Create pin body
        let pin = ModelEntity(
            mesh: .generateCylinder(height: 0.1, radius: 0.005),
            materials: [SimpleMaterial(color: .gray, isMetallic: true)]
        )

        // 4.2 Offset the head from the body center (position is relative to the parent)
        pinHead.position = [0, 0.05, 0]
        pin.addChild(pinHead)
        return pin
    }
}

// 5.2 Custom collision group, so hit tests can look only for the floor
extension CollisionGroup {
    static let invisibleFloor = CollisionGroup(rawValue: 1 << 1)
}
