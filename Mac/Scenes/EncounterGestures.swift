extension AssemblyEncounter {
    /// The first two people are the named speakers. Others can examine
    /// the records without appearing to shake hands or to sign anything.
    func gestures(_ index: Int, against: Bool, play: (Int, Int, String, Bool) -> Void) {
        switch kind {
        case .amendment:
            if index == 0 {
                play(673, 770, "bow", choice != .refuseTerms)
                play(794, 964, "give", false)
                play(993, 1095, choice == .refuseTerms ? "bow" : "wave", false)
            } else {
                play(711, 806, "wave", false)
                play(835, 995, "give", false)
                play(1031, 1120, "bow", !against)
            }
        case .lesson:
            if index == 0 {
                play(670, 768, "bow", false)
                play(790, 976, "give", false)
                play(1015, 1128, "wave", false)
            } else {
                play(682, 746, "wave", false)
                play(753, 814, "bow", true)
                play(830, 1002, "give", false)
                play(1040, 1120, "bow", false)
            }
        case .evidence, .debate:
            let evidence = kind == .evidence
            switch index {
            case 0:
                play(665, 756, evidence ? "bow" : "wave", false)
                play(774, 904, "give", false)
                play(940, 1011, "bow", !against)
                play(1030, 1127, against ? "wave" : "bow", false)
            case 1:
                play(698, 758, "bow", true)
                play(787, 872, evidence ? "bow" : "wave", false)
                play(895, 1029, "give", false)
                play(1050, 1121, "bow", true)
            case 2:
                play(711, 772, "bow", true)
                play(820, 922, "wave", false)
                play(995, 1084, "bow", !against)
            default:
                play(735, 833, "bow", false)
                play(929, 1043, against || !evidence ? "wave" : "bow", false)
            }
        }
    }
}
