/// Acknowledgement after a change of plan. The agreement has already
/// been recorded. Nobody has to wait for another decision on the street.
extension FamilyMarch {
    func cooperate(_ kind: StoryKind, lead: Bool, until: (Int, String, Bool) -> Void,
                   play: (String, Int, Int) -> Void) {
        switch kind {
        case .share:
            // The person carrying food bows first on arrival. The other
            // recognises the helper, then takes the load on the usual beat.
            if scene.cooperation == .delivery {
                if !lead { play("wave", 680, 76) }
                play("bow", lead ? 770 : 761, 62)
            } else if !lead {
                play("bow", 712, 75)
            }
            play("give", 842, 116)
            // Thank the carrier before turning away. Only an empty hand waves.
            play(lead ? "wave" : "bow", lead ? 1020 : 970, 80)
        case .tea:
            // A brief exchange of bows before the bowls come up.
            play("bow", lead ? 707 : 676, 55)
            until(lead ? 846 : 824, "sit", lead)
            until(lead ? 931 : 928, lead ? "listen" : "sip", lead)
            until(lead ? 1036 : 1019, lead ? "sip" : "listen", lead)
            until(lead ? 1118 : 1101, "rise", lead)
        case .walk:
            // Stagger the answer and leave a moment before the farewell.
            // StoryGesture uses a small nod at this close spacing.
            play("bow", lead ? 760 : 693, 51)
            play("wave", lead ? 965 : 865, 84)
            if !lead { play("bow", 1047, 48) }
        case .wave:
            // They agreed to stop just long enough to greet one another.
            // The carrier-free host already waved on approach.
            if lead {
                play("bow", 757, 71)
                play("wave", 848, 77)
            } else {
                play("wave", 686, 76)
                play("bow", 832, 80)
            }
        default: break
        }
    }
}

extension StoryInk {
    /// Tie the helper’s teal ribbon across the original red wrapping.
    /// Part of the same small stamp, carried by exactly one wrist.
    func deliverySash() {
        shape([(-17, 26), (-12, 30), (17, 11), (11, 7)], jade)
        line(-13, 27, 13, 10, 1.3, cream)
        oval(-1, 19, 6.8, 6.8, ink)
        oval(-1, 19, 6, 6, gold)
        flower(-1, 19, 5, cream)
    }
}
