import OSLog
import SwiftData

extension ModelContext {
    /// Saves small user edits (favourites, deletes) right away instead of waiting for autosave,
    /// so they survive the app being killed. Autosave retries later if this fails.
    func saveNow() {
        do {
            try save()
        } catch {
            Logger(subsystem: "mk.finki.agrix", category: "persistence").error("Save failed: \(error)")
        }
    }
}
