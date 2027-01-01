extension AssemblyFieldwork {
    /// The slides follow each participant's extended arm. Keep the
    /// speaker's hand clear of the second demonstration. A bow from
    /// an observer means attending to a report, never casting a vote.
    func gestures(_ index: Int, play: (Int, Int, String, Bool) -> Void) {
        switch kind {
        case .lesson:
            if index == 0 {
                play(674, 758, "wave", false)
                play(790, 976, "give", false)
                play(1011, 1100, "bow", true)
            } else {
                play(715, 803, "bow", false)
                play(830, 1002, "give", false)
                play(1031, 1110, "wave", false)
            }
        case .correction:
            if index == 0 {
                play(698, 783, "wave", false)
                play(797, 939, "give", false)
                play(995, 1082, "bow", true)
            } else {
                play(740, 827, "bow", true)
                play(926, 1024, "wave", false)
                play(1050, 1119, "bow", false)
            }
        default:
            let formal = kind == .opening || kind == .finding
            switch index {
            case 0:
                play(671, 750, formal ? "wave" : "bow", false)
                play(774, 904, "give", false)
                play(936, 1013, "bow", true)
                play(1034, 1126, formal ? "bow" : "wave", false)
            case 1:
                play(695, 773, "bow", true)
                play(793, 874, kind == .inspection ? "wave" : "bow", false)
                play(895, 1029, "give", false)
                play(1043, 1120, "bow", !formal)
            case 2:
                play(735, 807, "bow", true)
                play(851, 935, kind == .assessment ? "wave" : "bow", false)
                play(987, 1078, formal ? "wave" : "bow", true)
            default:
                play(748, 845, "bow", false)
                play(937, 1024, "wave", false)
                play(1045, 1101, "bow", true)
            }
        }
    }
}
