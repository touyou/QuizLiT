import AppIntents

// Siri AI（27.3）がツールとして呼べる Intent。型に @available を付けると 27.2 以前の
// Shortcuts・Spotlight から消えるので、適合だけを拡張で足す。ToolIntent は 27.2 の SDK に無いので、
// AppIntents のモジュール版（27.3 = 301.2）で切り分ける。
#if canImport(AppIntents, _version: 301.2)

@available(iOS 27.3, macOS 27.3, visionOS 27.3, *)
extension StartCategoryQuizIntent: ToolIntent {}

@available(iOS 27.3, macOS 27.3, visionOS 27.3, *)
extension StartMixedQuizIntent: ToolIntent {}

@available(iOS 27.3, macOS 27.3, visionOS 27.3, *)
extension StartAIQuizIntent: ToolIntent {}

#endif
