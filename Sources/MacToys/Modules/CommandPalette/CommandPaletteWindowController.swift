import AppKit

/// A Spotlight-style floating search panel: a borderless-looking text field
/// at the top, a live-filtered list below. Arrow keys/Return/Escape are
/// intercepted via the standard `doCommandBySelector` text-field-delegate
/// hook rather than fighting the field editor for key events directly.
final class CommandPaletteWindowController: NSWindowController, NSWindowDelegate, NSTextFieldDelegate, NSTableViewDataSource, NSTableViewDelegate {
    private var searchField: NSTextField!
    private var tableView: NSTableView!

    private let builtInCommands: [PaletteCommand]
    private var allCommands: [PaletteCommand] = []
    private var filtered: [PaletteCommand] = []

    init(builtInCommands: [PaletteCommand]) {
        self.builtInCommands = builtInCommands
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 560, height: 420),
                             styleMask: [.titled, .closable, .fullSizeContentView],
                             backing: .buffered,
                             defer: false)
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        super.init(window: panel)
        panel.delegate = self
        buildLayout()
    }

    required init?(coder: NSCoder) { fatalError() }

    var isVisible: Bool { window?.isVisible ?? false }

    // MARK: - Layout

    private func buildLayout() {
        guard let window else { return }
        let contentView = NSView(frame: NSRect(x: 0, y: 0, width: 560, height: 420))

        let field = NSTextField(frame: NSRect(x: 16, y: 372, width: 528, height: 34))
        field.font = .systemFont(ofSize: 20)
        field.placeholderString = "Search apps and commands…"
        field.isBordered = false
        field.focusRingType = .none
        field.backgroundColor = .clear
        field.delegate = self
        field.autoresizingMask = [.width, .minYMargin]
        contentView.addSubview(field)
        searchField = field

        let separator = NSBox(frame: NSRect(x: 0, y: 368, width: 560, height: 1))
        separator.boxType = .separator
        separator.autoresizingMask = [.width, .minYMargin]
        contentView.addSubview(separator)

        let scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 560, height: 366))
        scrollView.autoresizingMask = [.width, .height]
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let table = NSTableView()
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("main"))
        column.width = 540
        table.addTableColumn(column)
        table.headerView = nil
        table.rowHeight = 44
        table.backgroundColor = .clear
        table.selectionHighlightStyle = .regular
        table.dataSource = self
        table.delegate = self
        table.target = self
        table.doubleAction = #selector(rowDoubleClicked)
        table.intercellSpacing = NSSize(width: 0, height: 2)
        scrollView.documentView = table
        tableView = table

        contentView.addSubview(scrollView)
        window.contentView = contentView
    }

    // MARK: - Show / hide

    func show() {
        allCommands = builtInCommands + AppCommandSource.scan()
        applyFilter(query: "")
        searchField.stringValue = ""

        NSApp.activate(ignoringOtherApps: true)
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        window?.makeFirstResponder(searchField)
    }

    func hide() {
        window?.orderOut(nil)
    }

    // MARK: - Filtering

    func controlTextDidChange(_ obj: Notification) {
        applyFilter(query: searchField.stringValue)
    }

    private func applyFilter(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        filtered = trimmed.isEmpty ? allCommands : allCommands.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
        tableView.reloadData()
        if !filtered.isEmpty {
            tableView.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
        }
    }

    // MARK: - Keyboard navigation

    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        switch commandSelector {
        case #selector(NSResponder.moveDown(_:)):
            moveSelection(by: 1)
            return true
        case #selector(NSResponder.moveUp(_:)):
            moveSelection(by: -1)
            return true
        case #selector(NSResponder.insertNewline(_:)):
            executeSelected()
            return true
        case #selector(NSResponder.cancelOperation(_:)):
            hide()
            return true
        default:
            return false
        }
    }

    private func moveSelection(by delta: Int) {
        guard !filtered.isEmpty else { return }
        let next = min(max(tableView.selectedRow + delta, 0), filtered.count - 1)
        tableView.selectRowIndexes(IndexSet(integer: next), byExtendingSelection: false)
        tableView.scrollRowToVisible(next)
    }

    private func executeSelected() {
        let row = tableView.selectedRow
        guard filtered.indices.contains(row) else { return }
        let command = filtered[row]
        hide()
        command.action()
    }

    @objc private func rowDoubleClicked() {
        executeSelected()
    }

    // MARK: - Table view

    func numberOfRows(in tableView: NSTableView) -> Int { filtered.count }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let identifier = NSUserInterfaceItemIdentifier("cell")
        let cell: NSTableCellView
        if let reused = tableView.makeView(withIdentifier: identifier, owner: self) as? NSTableCellView {
            cell = reused
        } else {
            cell = NSTableCellView()
            cell.identifier = identifier

            let imageView = NSImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            let textField = NSTextField(labelWithString: "")
            textField.translatesAutoresizingMaskIntoConstraints = false
            cell.addSubview(imageView)
            cell.addSubview(textField)
            cell.imageView = imageView
            cell.textField = textField

            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 10),
                imageView.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 28),
                imageView.heightAnchor.constraint(equalToConstant: 28),
                textField.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
                textField.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -10),
                textField.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
            ])
        }

        let command = filtered[row]
        cell.imageView?.image = command.icon
        cell.textField?.stringValue = command.title
        return cell
    }
}
