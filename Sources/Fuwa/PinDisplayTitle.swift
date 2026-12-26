extension PinSnapshot {
    private var baseDisplayTitle: String { windowTitle.isEmpty ? applicationName : windowTitle }

    /// The coordinator publishes newest first. Number matching windows in pin order
    /// so adding a third one does not change the first two labels.
    func displayTitle(in pins: [PinSnapshot]) -> String {
        let title = baseDisplayTitle
        guard !isRegionPin else { return title }
        let matches = pins.reversed().filter {
            !$0.isRegionPin && $0.bundleIdentifier == bundleIdentifier &&
                $0.applicationName == applicationName && $0.baseDisplayTitle == title
        }
        guard matches.count > 1, let index = matches.firstIndex(where: { $0.id == id }) else {
            return title
        }
        return "\(title) · \(index + 1)"
    }
}
