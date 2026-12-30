import Foundation

/// Where reports and deletion requests go.
protocol TelemetryUploading: Sendable {
    func send(_ report: Data) async throws
    func delete(install: String) async throws
}

struct TelemetryUploadError: LocalizedError, Equatable {
    var status: Int?
    var errorDescription: String? {
        status.map { "the website answered \($0)" } ?? "the website did not answer"
    }
}

// LARPPAPER sendet nichts: Der Upload an die Website des Originals und die tägliche
// Nutzerzählung sind entfernt. Das Protokoll bleibt für den lokalen Dienst und seine Tests.
