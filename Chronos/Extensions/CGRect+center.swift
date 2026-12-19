//
//  CGRect+center.swift
//  Chronos
//

import Foundation


// MARK: CGRect

extension CGRect {

    // MARK: + center

    /// The point halfway between the rectangle's minimum and maximum coordinates on each axis.
    var center: CGPoint {
        CGPoint(x: midX, y: midY)
    }

}
