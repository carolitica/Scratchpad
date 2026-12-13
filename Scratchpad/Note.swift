import Foundation
import SwiftData

/// One note. Field names match what the legal-pad page sends over the bridge.
/// CloudKit needs every property to have a default and allows no unique constraints,
/// so `noteID` is matched by hand (see `ContentView.records(for:)`).
@Model
final class Note {
    /// The page's own id for the note ("n…" for new notes, "s1"–"s3" for the samples).
    var noteID: String = ""
    /// Plain text of the note; the first non-empty line is its title.
    var text: String = ""
    /// Formatted body as a JSON string: lines of {i: indent, k: checkbox, r: [[text, strike, color]]}.
    var doc: String = ""
    /// Last edit, in milliseconds since 1970 (JavaScript time), used to pick the newest copy.
    var updatedAt: Double = 0

    init(noteID: String, text: String, doc: String, updatedAt: Double) {
        self.noteID = noteID
        self.text = text
        self.doc = doc
        self.updatedAt = updatedAt
    }
}
