//
//  PomodoroProgressViewStyle.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: PomodoroProgressViewStyle

/// Frames Pomodoro progress in a rounded track with theme colors on supported systems.
struct PomodoroProgressViewStyle: ProgressViewStyle {

    // MARK: - Properties

    /// Supplies the foreground track color and background-colored progress tint.
    let theme: Theme

    // MARK: - Methods

    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10.0)
                    .if(.iOS15) { $0.fill(theme.foregroundColor) }
                    .frame(height: 20.0)
            ProgressView(configuration)
                    .if(.iOS15) { $0.tint(theme.backgroundColor) }
                    .frame(height: 12.0)
                    .padding(.horizontal)
        }
    }

}

// MARK: PomodoroProgressViewStyle_Previews

struct PomodoroProgressViewStyle_Previews: PreviewProvider {

    static var previews: some View {
        ProgressView(value: 0.4)
                .progressViewStyle(PomodoroProgressViewStyle(theme: .yellow))
                .previewLayout(.sizeThatFits)
    }

}
