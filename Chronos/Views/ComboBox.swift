//
//  ComboBox.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ComboBox

/// A text field that presents selectable suggestions in a popup when its text changes.
///
/// Suggestions come from a query closure or a case-sensitive prefix filter over strings.
/// Rows and the field label can be customized; default rows show the string and an
/// `arrow.forward.to.line` symbol.
/// Empty results or results exceeding `maxItems` hide all suggestions rather than truncate them.
/// The threshold defaults to 12.
/// Tapping a row assigns `selection` and dismisses the popup without separately writing `text`.
/// String overloads with an omitted selection binding derive it from `text`, so those taps update the text.
struct ComboBox<CollectionType: RandomAccessCollection, Content: View, Title: View>: View
        where CollectionType.Element: Identifiable & Equatable {

    // MARK: - Life cycle methods

    /// Creates a query-backed combo box with custom suggestion rows and a custom field label.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content,
            @ViewBuilder label: @escaping () -> Title) {
        self._text = text
        self._selection = selection
        self.maxItems = maxItems ?? 12
        self.items = items
        self.prompt = prompt
        self.content = content
        self.label = label
    }

    /// Creates a prefix-filtered string combo box with custom rows and a custom field label.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (String) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems
        ) { newValue in
            items.filter {
                $0.starts(with: newValue)
            }
        } content: {
            content($0)
        } label: {
            label()
        }
    }

    /// Creates a query-backed combo box with custom rows, a custom label, and a localized prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content,
            @ViewBuilder label: @escaping () -> Title) {
        self.init(
                text: text,
                selection: selection,
                prompt: Text(prompt),
                maxItems: maxItems,
                items: items,
                content: content,
                label: label)
    }

    /// Creates a prefix-filtered string combo box with custom rows, a custom label, and a localized prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: Text(prompt),
                maxItems: maxItems,
                items: items,
                content: content,
                label: label)
    }

    /// Creates a query-backed combo box with custom rows, a custom label, and a literal prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    ///   - label: Builds the text field's label.
    init<S: StringProtocol>(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: S,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content,
            @ViewBuilder label: @escaping () -> Title) {
        self.init(
                text: text,
                selection: selection,
                prompt: Text(prompt),
                maxItems: maxItems,
                items: items,
                content: content,
                label: label)
    }

    /// Creates a prefix-filtered string combo box with custom rows, a custom label, and a literal prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init<S: StringProtocol>(
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: Text(prompt),
                maxItems: maxItems,
                items: items,
                content: content,
                label: label)
    }

    /// Creates a query-backed combo box with custom rows and a localized field title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows and a localized field title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a query-backed combo box with custom rows and localized title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows and localized title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a query-backed combo box with custom rows, a localized title, and a literal prompt.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: S,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows, a localized title, and a literal prompt.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a query-backed combo box with custom rows and a literal field title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows and a literal field title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a query-backed combo box with custom rows, a literal title, and a localized prompt.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows, a literal title, and a localized prompt.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a query-backed combo box with custom rows and literal title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Binding assigned on a suggestion tap, without a separate write to `text`.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns suggestions for the changed text, with no additional filtering by the control.
    ///   - content: Builds the view for each suggestion row.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>,
            prompt: S2,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where Title == Text {
        self.init(
                text: text,
                selection: selection,
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a prefix-filtered string combo box with custom rows and literal title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - content: Builds the view for each matching string.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<CollectionType.Element?>? = nil,
            prompt: S2,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder content: @escaping (CollectionType.Element) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items,
                content: content) {
            Text(title)
        }
    }

    /// Creates a string combo box from an array builder with custom rows and a custom field label.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content,
                label: label)
    }

    /// Creates an array-builder combo box with custom rows, a custom label, and a localized prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content,
                label: label)
    }

    /// Creates an array-builder combo box with custom rows, a custom label, and a literal prompt.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    ///   - label: Builds the text field's label.
    init<S: StringProtocol>(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String] {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content,
                label: label)
    }

    /// Creates a string combo box from an array builder with custom rows and a localized field title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates an array-builder combo box with custom rows and localized title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates an array-builder combo box with custom rows, a localized title, and a literal prompt.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates a string combo box from an array builder with custom rows and a literal field title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates an array-builder combo box with custom rows, a literal title, and a localized prompt.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates an array-builder combo box with custom rows and literal title and prompt text.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - content: Builds the view for each matching string.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S2,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder content: @escaping (String) -> Content
    ) where CollectionType == [String], Title == Text {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items(),
                content: content)
    }

    /// Creates a query-backed string combo box with default string-and-arrow rows and a custom label.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a prefix-filtered string combo box with default string-and-arrow rows and a custom label.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a query-backed string combo box with default rows, a custom label, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a prefix-filtered string combo box with default rows, a custom label, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a query-backed string combo box with default rows, a custom label, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    ///   - label: Builds the text field's label.
    init<S: StringProtocol>(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a prefix-filtered string combo box with default rows, a custom label, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    ///   - label: Builds the text field's label.
    init<S1: StringProtocol>(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S1,
            maxItems: Int? = nil,
            items: CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates a query-backed string combo box with default string-and-arrow rows and a localized title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default string-and-arrow rows and a localized title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a query-backed string combo box with default rows and localized title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default rows and localized title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a query-backed string combo box with default rows, a localized title, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default rows, a localized title, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a query-backed string combo box with default string-and-arrow rows and a literal title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default string-and-arrow rows and a literal title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a query-backed string combo box with default rows, a literal title, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default rows, a literal title, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a query-backed string combo box with default rows and literal title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text passed to `items` when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Result-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Returns string suggestions for the changed text, with no additional filtering by the control.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S2,
            maxItems: Int? = nil,
            items: @escaping (String) -> CollectionType
    ) where Title == Text, CollectionType.Element == String, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates a prefix-filtered string combo box with default rows and literal title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: Strings filtered using case-sensitive `starts(with:)` against the changed text.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S2,
            maxItems: Int? = nil,
            items: CollectionType
    ) where Title == Text, CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default string-and-arrow rows and a custom label.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates an array-builder string combo box with default rows, a custom label, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - label: Builds the text field's label.
    init(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates an array-builder string combo box with default rows, a custom label, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    ///   - label: Builds the text field's label.
    init<S: StringProtocol>(
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType,
            @ViewBuilder label: @escaping () -> Title
    ) where CollectionType == [String], Content == Label<Text, Image> {
        self.init(
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        } label: {
            label()
        }
    }

    /// Creates an array-builder string combo box with default string-and-arrow rows and a localized title.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default rows and localized title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default rows, a localized title, and a literal prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Localization key used for the text field's `Text` label.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init<S: StringProtocol>(
            _ title: LocalizedStringKey,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default string-and-arrow rows and a literal title.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Optional `Text` placeholder; defaults to `nil`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: Text? = nil,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default rows, a literal title, and a localized prompt.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Localization key converted to the placeholder's `Text`.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init<S: StringProtocol>(
            _ title: S,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: LocalizedStringKey,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    /// Creates an array-builder string combo box with default rows and literal title and prompt text.
    ///
    /// Rows display the string and an `arrow.forward.to.line` symbol.
    ///
    /// - Parameters:
    ///   - title: Literal text for the field's `Text` label, not a localization key.
    ///   - text: Editable field text used as the prefix when it changes.
    ///   - selection: Optional selection binding; `nil` derives it from `text`, so taps update the text.
    ///     With a supplied binding, taps assign only that binding, not `text` separately.
    ///   - prompt: Literal placeholder text, not a localization key.
    ///   - maxItems: Matching-count threshold; `nil` uses 12.
    ///     Exceeding it suppresses all suggestions rather than truncating them.
    ///   - items: `ArrayBuilder` evaluated once during initialization to produce strings.
    ///     The resulting array is filtered with case-sensitive `starts(with:)` as the text changes.
    init<S1: StringProtocol, S2: StringProtocol>(
            _ title: S1,
            text: Binding<String>,
            selection: Binding<String?>? = nil,
            prompt: S2,
            maxItems: Int? = nil,
            @ArrayBuilder<String> items: () -> CollectionType
    ) where CollectionType == [String], Title == Text, Content == Label<Text, Image> {
        self.init(
                title,
                text: text,
                selection: selection ?? Binding(text),
                prompt: prompt,
                maxItems: maxItems,
                items: items()) {
            Label($0, systemImage: "arrow.forward.to.line")
        }
    }

    // MARK: - Properties

    /// Editable field text whose changes refresh the suggestions through `items`.
    ///
    /// A suggestion tap changes this text only through a selection binding that writes back to it,
    /// as the default String selection binding does.
    @Binding var text: String

    /// The selected suggestion, assigned when a row is tapped and the popup is dismissed.
    ///
    /// Assigning a supplied selection binding does not separately write to `text`.
    /// String overloads can instead derive this binding from `text` when no binding is supplied.
    @Binding var selection: CollectionType.Element?

    /// Optional placeholder displayed by the text field when its text is empty.
    let prompt: Text?

    /// Suggestion-count threshold applied when the text changes, defaulting to 12.
    ///
    /// Results exceeding this count suppress the entire suggestion list; they are not truncated.
    let maxItems: Int

    var body: some View {
        TextField(text: $text, prompt: prompt, label: label)
                .popup(isPresented: isPresentingPopup) {
                    if let presentedItems {
                        VStack(alignment: .leading) {
                            ForEach(presentedItems) { item in
                                content(item)
                                        .onTapGesture {
                                            selection = item
                                            self.presentedItems = nil
                                        }
                                if item != presentedItems.last {
                                    Divider()
                                }
                            }
                        }
                                .padding()
                    }
                }
                .onChange(of: text) { newValue in
                    let newItems = items(newValue)
                    presentedItems = (!newItems.isEmpty && newItems.count <= maxItems).then(newItems)
                }
    }

    @State private var presentedItems: CollectionType?

    private var isPresentingPopup: Binding<Bool> {
        Binding(
                get: {
                    presentedItems != nil
                },
                set: { newValue in
                    presentedItems = newValue.then(items(text))
                }
        )
    }

    // MARK: - Methods

    /// Resolves suggestions for changed text before the result count is checked against `maxItems`.
    ///
    /// Query initializers store the supplied closure without adding filtering.
    /// Array and array-builder initializers store a case-sensitive string prefix filter.
    let items: (String) -> CollectionType

    /// Builds each suggestion row to which the control adds its selection tap gesture.
    ///
    /// Default string rows use a `Label` with the string and an `arrow.forward.to.line` symbol.
    let content: (CollectionType.Element) -> Content

    /// Builds the text field's label, either custom content or `Text` derived from the title.
    let label: () -> Title

}


// MARK: ComboBox_Previews

class ComboBox_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        List {
            ComboBox("City", text: .constant("c"), selection: .constant(nil)) {
                "Cupertino"
                "Chicago"
                "Monaco"
                "San Francisco"
                "New York"
            }
        }
    }

}
