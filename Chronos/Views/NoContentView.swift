//
//  NoContentView.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: NoContentView

/// Displays a centered empty-state message with optional explanation and illustration.
struct NoContentView: View {

    // MARK: - Life cycle methods

    /// Creates an empty-state card using literal strings and an optional resizable illustration.
    init(title: String = "There is nothing here", headline: String, caption: String? = nil, image: Image? = nil) {
        self.title = title
        self.headline = headline
        self.caption = caption
        self.image = image
    }

    // MARK: - Properties

    /// An optional illustration scaled to fit below the message.
    let image: Image?

    /// The prominent title introducing the empty state.
    let title: String

    /// The main explanation displayed immediately below the title.
    let headline: String

    /// Optional supporting detail displayed in a smaller font.
    let caption: String?

    var body: some View {
        Wrapper {
            VStack {
                Text(title)
                    .font(.title)
                    .foregroundColor(.white)
                Text(headline)
                    .font(.headline)
                    .foregroundColor(.white)
                if let caption {
                    Text(caption)
                            .font(.caption)
                            .padding(.top)
                }
                if let image = image {
                    HStack {
                        Spacer()
                        image.resizable().aspectRatio(contentMode: .fit)
                        Spacer()
                    }
                            .padding(.top)
                }
                Spacer()
            }
                    .padding()
                    .background(Color(uiColor: Asset.noContentViewBackgroundColor.color))
                    .cornerRadius(16)
                    .multilineTextAlignment(.center)
        }
                .padding()
    }

    // MARK: - Methods
}


// MARK: NoContentView_Previews

class NoContentView_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NoContentView(
                title: "Lorem Ipsum",
                headline: "Lorem Ipsum Dolor Sit Amet",
                caption: """
                         Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut \
                         labore et dolore magna aliqua.
                         """)
    }

}
