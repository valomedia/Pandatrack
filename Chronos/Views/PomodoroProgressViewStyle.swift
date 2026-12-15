//
//  PomodoroProgressViewStyle.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: PomodoroProgressViewStyle

/// Frames Pomodoro progress in a rounded track using contrasting theme colors on iOS 15 and later.
struct PomodoroProgressViewStyle: ProgressViewStyle {

    // MARK: - Properties

    /// Supplies the track's foreground color and the progress indicator's background color.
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
