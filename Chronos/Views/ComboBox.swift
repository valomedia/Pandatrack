//
//  ComboBox.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ComboBox

/// Combines editable text with a popup of identifiable, equatable suggestions.
///
/// Text changes query the suggestion source; the popup appears only for a nonempty
/// result whose count does not exceed `maxItems`, rather than truncating larger results.
/// Choosing a row writes `selection` and closes the popup.
/// Separate selection bindings do not automatically copy a chosen value into `text`.
struct ComboBox<CollectionType: RandomAccessCollection, Content: View, Title: View>: View
        where CollectionType.Element: Identifiable & Equatable {

    // MARK: - Life cycle methods

    /// Creates a query-driven picker with a separate selection binding and custom row and field-label builders.
    ///
    /// `items` supplies matching elements for the current text; no additional filtering is applied.
    /// `prompt` is optional styled text and a nil `maxItems` permits at most twelve results.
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

    /// Creates a string-array picker with custom row and field-label builders and an optional Text prompt.
    ///
    /// Suggestions use case-sensitive prefix matching.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a localized prompt and custom row and field-label builders.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a localized prompt and custom row and label builders.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a nonlocalized prompt and custom row and field-label builders.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a nonlocalized prompt and custom row and label builders.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a localized field title, optional Text prompt, and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a localized title, optional Text prompt, and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with localized title and prompt text and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with localized title and prompt text and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a localized title, nonlocalized prompt, and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a localized title, nonlocalized prompt, and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a nonlocalized title, optional Text prompt, and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a nonlocalized title, optional Text prompt, and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with a nonlocalized title, localized prompt, and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with a nonlocalized title, localized prompt, and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates a query-driven picker with nonlocalized title and prompt strings and custom suggestion rows.
    ///
    /// The source supplies matching elements; choosing one updates only the separate selection binding.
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

    /// Creates a prefix-filtered string-array picker with nonlocalized title and prompt strings and custom rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with custom rows and field label and an optional Text prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with custom rows and field label and a localized prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with custom rows and field label and a nonlocalized prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with a localized title, optional Text prompt, and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with localized title and prompt text and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with a localized title, nonlocalized prompt, and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with a nonlocalized title, optional Text prompt, and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with a nonlocalized title, localized prompt, and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied string suggestions with nonlocalized title and prompt strings and custom rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with arrow-labeled rows, a custom field label, and optional Text prompt.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with arrow-labeled rows, a custom field label, and optional Text prompt.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with arrow-labeled rows, a custom field label, and localized prompt.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with arrow-labeled rows, a custom field label, and localized prompt.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with arrow-labeled rows, a custom field label, and nonlocalized prompt.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with arrow-labeled rows, a custom field label, and nonlocalized prompt.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with a localized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with a localized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with localized title and prompt text and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with localized title and prompt text and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with a localized title, nonlocalized prompt, and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with a localized title, nonlocalized prompt, and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with a nonlocalized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with a nonlocalized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with a nonlocalized title, localized prompt, and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with a nonlocalized title, localized prompt, and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates query-driven string suggestions with nonlocalized title and prompt strings and arrow-labeled rows.
    ///
    /// The source supplies matches without further filtering.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates prefix-filtered string-array suggestions with nonlocalized title and prompt strings and arrow-labeled rows.
    ///
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with arrow-labeled rows, a custom field label, and optional Text prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with arrow-labeled rows, a custom field label, and localized prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with arrow-labeled rows, a custom field label, and nonlocalized prompt.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with a localized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with localized title and prompt text and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with a localized title, nonlocalized prompt, and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with a nonlocalized title, optional Text prompt, and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with a nonlocalized title, localized prompt, and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// Creates builder-supplied strings with nonlocalized title and prompt strings and arrow-labeled rows.
    ///
    /// Evaluates the array builder at initialization, then filters by case-sensitive prefix.
    /// Omitting `selection` writes chosen strings directly into `text`.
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

    /// The editable query that triggers suggestion lookup when it changes.
    @Binding var text: String

    /// Receives a tapped suggestion; typing alone does not clear a separate selection binding.
    @Binding var selection: CollectionType.Element?

    /// Optional placeholder text displayed by the empty text field.
    let prompt: Text?

    /// The largest result count allowed to open the popup, defaulting to twelve.
    ///
    /// Larger result sets are hidden in full, not truncated.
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

    /// Supplies suggestions for a query; custom providers are responsible for filtering and ordering.
    let items: (String) -> CollectionType

    /// Builds a suggestion row whose tap selects the associated element.
    let content: (CollectionType.Element) -> Content

    /// Builds the text field's label, independently of its placeholder prompt.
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
