extension Villager {
    private static func feminine(_ appearance: Int) -> Bool {
        [0,3,6,9,10,12,15].contains(appearance % 16)
    }

    var feminine: Bool { Self.feminine(appearance) }
    var name: String { Self.name(id: id, appearance: appearance) }

    /// Archive rows carry an ID and appearance even after the last person
    /// who knew this resident has died. Keep earlier names stable.
    static func name(id: Int, appearance: Int) -> String {
        guard id >= 0 else { return "Unknown" }
        if founders.indices.contains(id) { return founders[id] }
        let names = feminine(appearance) ? feminineNames : masculineNames
        return names[(id - founders.count) % names.count]
    }

    private static let founders = [
        "Mina","Bram","Otto","Aya","Louis","Taro","Nora","Pip","Silas",
        "Bea","Flora","Jules","Ida","Theo","Hugo","Lina","Rosa","Noel"
    ]
    private static let feminineNames = [
        "May","Nina","Ava","June","Sara","Meg","Alma","Millie","Lila","Vera","Mia","Pola",
        "Alba","Wren","Ruth","Nell","Eve","Ivy","Lara","Hana","Cora","Belle","Iris","Mara",
        "Eva","Holly","Alia","Kit","Tess","Ruby","Pia","Elsie","Uma","Etta","Rose","Jade",
        "Nia","Yuki","Liv","Emi","Clara","Fay","Ana","Fern","Lily","Vi","Daisy","Sage"
    ]
    private static let masculineNames = [
        "Tom","Milo","Finn","Lin","Will","Luca","Leo","Ken","Reed","Oli","Cam","Kai",
        "Ben","Jasper","Remy","Max","Felix","Eli","Ari","Sol","Jude","Gus","Arlo","Emil",
        "Sam","Oskar","Nico","Alfie","Toby","Seth","Seb","Ed","Rio","Dean","Ivo","Ren",
        "Gil","Tad","Abe","Hank","Ray","Cal","Poe","Ash","Ian","Ira","Jack","Kota"
    ]
}
