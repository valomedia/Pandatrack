// swift-tools-version:5.6
//
// Package.swift
// Pandatrack build tools
//

import PackageDescription

// Keep host tools separate from the iOS dependency graph.
let package = Package(
    name: "PandatrackBuildTools",
    platforms: [.macOS(.v12)],
    dependencies: [
        .package(url: "https://github.com/SwiftGen/SwiftGen.git", exact: "6.6.3")
    ]
)
