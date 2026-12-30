/// Keep the build and playback on the same sets of complete clips.
protocol GesturePage: RawRepresentable, CaseIterable where RawValue == String {
    var clips: [String] { get }
}
