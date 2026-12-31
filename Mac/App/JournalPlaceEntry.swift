import SwiftUI

struct JournalPlaceEntry: View {
    let book: JournalBook
    let site: PlaceRecord
    let chapter: JournalPlacesPage.Chapter

    var body: some View {
        Group {
            switch chapter {
            case .places: places
            case .projects: projects
            case .legacy: legacy
            case .proposals: EmptyView() // Includes ideas with no address yet.
            }
        }.font(JournalInk.prose(16)).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var places: some View {
        if let completed = site.completed {
            JournalLabel("Opened  ·  " + JournalBook.date(completed))
            if site.custodian?.id == site.founder.id {
                Text("\(site.founder.name) started this project and still looks after it.")
            } else {
                Text("\(site.founder.name) started this project. \(site.custodian?.name ?? "The village") looks after it today.")
            }
            HStack(spacing: 20) {
                Label("\(site.visits) \(site.visits == 1 ? "visit" : "visits")", systemImage: "figure.walk")
                Label("\(site.repairs) \(site.repairs == 1 ? "care shift" : "care shifts")", systemImage: "hammer")
            }.font(.system(size: 14, weight: .medium)).foregroundStyle(JournalInk.pine)
            if let visit = book.state.places.lastVisit, visit.site == site.id {
                JournalRule()
                JournalLabel("Dawn walk   ·   Day \(visit.day)")
                Text("\(visit.visitor.name) \(visit.remembered ? "returned here" : "chose this stop") on a morning walk.")
                JournalNote(visit.learned ? "Local AI ranked the open places for this walk." :
                                "The regular rotation chose this stop.")
            }
        } else {
            JournalLabel("Work in progress")
            Text("\(site.founder.name) proposed this place on \(JournalBook.date(site.day)).")
            JournalNote("The Projects page follows the materials and the work still to come.")
        }
        if let dedication = site.dedication { Text("In memory of \(dedication.name).").italic() }
    }

    @ViewBuilder private var projects: some View {
        JournalLabel("From the workshop")
        HStack(spacing: 18) {
            ForEach(0..<3, id: \.self) { stage in
                Label(["Prepare", "Build", "Finish"][stage], systemImage: stage < site.progress ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(stage < site.progress ? JournalInk.pine : JournalInk.faint)
            }
        }.font(.system(size: 14, weight: .medium))
        if !site.contributors.isEmpty {
            Text("\(site.contributors.map(\.name).joined(separator: " and ")) each gave one coin to this project.")
        }
        if let letter = site.letter { Text("The parcel that came with letter \(letter) supplied this place.") }
        if site.supplies > 0 {
            JournalNote("Materials on hand for \(site.supplies) more \(site.supplies == 1 ? "shift" : "shifts").")
        } else if !site.built || site.wear >= 2 {
            JournalNote("Work waits for a parcel or a market order. Households keep enough for meals first.")
        }
    }

    @ViewBuilder private var legacy: some View {
        JournalLabel("In the care of \(site.custodian?.name ?? "Stillwick")")
        if let old = site.predecessor {
            Text("Care has changed hands \(site.transfers == 1 ? "once" : "\(site.transfers) times"), most recently from \(old.name).")
        } else { Text("\(site.founder.name) is the first keeper of this place.") }
        if let dedication = site.dedication { Text("Dedicated to \(dedication.name).").italic() }
        JournalRule()
        JournalLabel("People who remember")
        let memories = book.state.places.memories.reversed().filter { $0.site == site.id }
        if memories.isEmpty { JournalNote("Shared moments and childhood visits will appear here.") }
        ForEach(memories, id: \.person) { memory in
            if let person = book.state.lineage.person(memory.person) {
                if let companion = memory.companion {
                    Text("\(person.name) remembers coming here with \(companion.name).")
                } else if memory.childhood {
                    Text("\(person.name) first came here as a child.")
                } else {
                    Text("\(person.name) remembers this place from day \(memory.last).")
                }
            }
        }
    }
}
