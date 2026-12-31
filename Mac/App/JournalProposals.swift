import SwiftUI

extension CollectiveStatus {
    var journalLabel: String {
        switch self {
        case .debating: return "In discussion"
        case .approved: return "Approved"
        case .completed: return "Completed"
        case .failed: return "Fell through"
        }
    }
}

/// An idea can compete for labour before it has an address. Use the
/// proposal number even when several repairs concern the very same site.
struct JournalProposals: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var selection: Int?

    var body: some View {
        let projects = book.state.collective.projects.sorted {
            ($0.updated, $0.id) > ($1.updated, $1.id)
        }
        let open = projects.filter { $0.status.active }
        if let current = projects.first(where: { $0.id == selection }) ?? open.first ?? projects.first {
            JournalSplit {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            section("Under way", open, current)
                            section("Recent outcomes", projects.filter { !$0.status.active }, current)
                        }.padding(.horizontal, 14).padding(.bottom, 14)
                    }.onAppear { reader.scrollTo(current.id) }
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        JournalProposalSummary(book: book, project: current, bundle: bundle)
                        JournalProposalTrail(book: book, project: current)
                    }.padding(20)
                }.id(current.id)
            }
        } else {
            SocietyEmpty(symbol: "person.3", title: "Working together",
                         explanation: "When a neighbour proposes a project, follow the discussion, offers and work here. Refresh after the next village morning.")
        }
    }

    @ViewBuilder private func section(_ title: String, _ group: [CollectiveProject], _ selected: CollectiveProject) -> some View {
        if !group.isEmpty {
            JournalLabel(title).padding(.leading, 10).padding(.top, 16).padding(.bottom, 5)
            ForEach(group, id: \.id) { item in
                SocietyIndexRow(title: item.kind.title + (item.repair ? " repair" : ""),
                                detail: item.leader.name + "  ·  " + item.status.journalLabel +
                                    "\n" + JournalBook.watched(item.opened),
                                selected: selected.id == item.id) { selection = item.id }
            }
        }
    }
}

private struct JournalProposalSummary: View {
    let book: JournalBook
    let project: CollectiveProject
    let bundle: Bundle

    var body: some View {
        HStack(spacing: 14) {
            if let person = book.people[project.leader.id] {
                JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle, width: 58)
                    .id(person.id)
            }
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    JournalLabel(project.leader.name + "  ·  " + project.street.panel.rawValue, JournalInk.silk)
                    Spacer()
                    JournalLabel(project.status.journalLabel, JournalInk.silk)
                }
                Text(project.kind.title + (project.repair ? " repair" : "")).font(JournalInk.title(26))
                Text("Original need  ·  " + project.reason)
                    .font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }.foregroundStyle(JournalInk.paper)
        }.padding(14).background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))

        let reputation = book.state.collective.reputation(project.leader.id)
        let shifts = project.repair ? "\(project.shifts) of 1 shift" : "\(project.shifts) of 3 shifts"
        HStack {
            Label(project.shortage, systemImage: project.status.active ? "clock" :
                    project.status == .failed ? "xmark.circle" : "checkmark.seal")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(project.status == .failed ? JournalInk.lacquer : JournalInk.pine)
            Spacer()
            JournalNote(shifts + "  ·  Leadership " + (reputation > 0 ? "+" : "") + String(reputation))
                .help("Current standing across recent proposals. Each completed project adds two points and each failed project removes one.")
        }
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
            entry("In favour  ·  \(project.supporters.count)", project.supporters)
            entry("Opposed  ·  \(project.opponents.count)", project.opponents)
            entry("Labour", project.workers)
            entry("Funding", project.funders)
            entry("Materials", project.suppliers)
        }
        if let paid = project.authorised {
            let cost = project.repair ? "One coin for materials" : "One coin for the work and one for materials"
            JournalNote(cost + ", paid on " + JournalBook.watched(paid) + ".")
        } else if let requester = project.request, let tick = project.requested, project.status.active {
            JournalNote("\(requester.name) asked for another day on " + JournalBook.watched(tick) +
                        ". Payment is on hold until \(project.leader.name) answers or the pledge expires.")
        } else {
            JournalNote(project.status == .failed ? "The proposal closed without a charge." :
                        project.repair ? "The repair needs one coin for materials. No household has paid yet." :
                        "Funding and materials are pledges of one coin each. No household has paid yet.")
        }
        JournalRule()
    }

    @ViewBuilder private func entry(_ title: String, _ participants: [PlacePerson]) -> some View {
        if !participants.isEmpty {
            GridRow {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
                Text(participants.map(\.name).joined(separator: ", "))
                    .font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }.accessibilityElement(children: .combine)
        }
    }
}
