//
//  CGRect+center.swift
//  Chronos
//

import Foundation


// MARK: CGRect

extension CGRect {

    // MARK: + center

    /// The point at the rectangle's horizontal and vertical midpoints in its coordinate space.
    ///
    var center: CGPoint {
        CGPoint(x: midX, y: midY)
    }

}
