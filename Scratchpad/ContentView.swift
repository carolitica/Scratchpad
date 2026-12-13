import SwiftUI
import SwiftData
#if os(iOS)
import UIKit
#else
import AppKit
#endif

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var notes: [Note]

    var body: some View {
        NoteWebView(snapshot: snapshot, onMessage: handle)
            .ignoresSafeArea()
            .background(Color(red: 0.17, green: 0.15, blue: 0.13))
    }

    /// Every note, newest copy per id, in the shape the page expects.
    private var snapshot: [[String: Any]] {
        var newest: [String: Note] = [:]
        for note in notes where !note.noteID.isEmpty {
            if let seen = newest[note.noteID], seen.updatedAt >= note.updatedAt { continue }
            newest[note.noteID] = note
        }
        return newest.values.map { ["id": $0.noteID, "text": $0.text, "d": $0.doc, "t": $0.updatedAt] }
    }

    private func handle(_ message: [String: Any]) {
        switch message["op"] as? String {
        case "set":
            guard let id = message["id"] as? String, !id.isEmpty else { return }
            let text = message["text"] as? String ?? ""
            let doc = message["d"] as? String ?? ""
            let t = (message["t"] as? NSNumber)?.doubleValue ?? Date().timeIntervalSince1970 * 1000
            let copies = records(for: id)
            if let note = copies.first {
                guard t >= note.updatedAt else { return }
                note.text = text
                note.doc = doc
                note.updatedAt = t
                copies.dropFirst().forEach(context.delete)
            } else {
                context.insert(Note(noteID: id, text: text, doc: doc, updatedAt: t))
            }
            try? context.save()
        case "delete":
            guard let id = message["id"] as? String else { return }
            records(for: id).forEach(context.delete)
            try? context.save()
        case "copy":
            let text = message["text"] as? String ?? ""
            #if os(iOS)
            UIPasteboard.general.string = text
            #else
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            #endif
        default:
            break
        }
    }

    /// All stored copies of one note, newest first. Two devices can both create the same
    /// id (the sample notes, or an edit made offline), and CloudKit then keeps both.
    private func records(for id: String) -> [Note] {
        let descriptor = FetchDescriptor<Note>(
            predicate: #Predicate { $0.noteID == id },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }
}
