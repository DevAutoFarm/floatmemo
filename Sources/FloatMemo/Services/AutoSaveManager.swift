import Foundation
import Combine
import os.log
import AppKit

@MainActor
class AutoSaveManager {
    private let saveSubject = PassthroughSubject<Void, Never>()
    private var cancellable: AnyCancellable?
    private let dataStore: DataStore
    private let logger = Logger(subsystem: "io.github.floatmemo.FloatMemo", category: "AutoSave")

    init(dataStore: DataStore) {
        self.dataStore = dataStore
        cancellable = saveSubject
            .debounce(for: .milliseconds(AppConstants.AutoSave.debounceMilliseconds), scheduler: DispatchQueue.main)
            .sink { [weak self] in
                self?.performSave()
            }

        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.performSave()
            }
        }
    }

    func markDirty() {
        saveSubject.send()
    }

    func saveImmediately() {
        performSave()
    }

    private func performSave() {
        dataStore.save()
    }
}
