import SwiftUI

struct TaskRowView: View {
    @Bindable var store: TaskStore
    let taskId: TodoTask.ID
    @Binding var expandedId: TodoTask.ID?
    @Binding var tappedId: TodoTask.ID?
    @Binding var collapsingId: TodoTask.ID?
    let namespace: Namespace.ID
    let onTap: () -> Void
    let onCollapse: () -> Void

    @State private var newSubtaskTitle: String = ""
    @State private var showingDatePicker: Bool = false
    @FocusState private var newSubtaskFocused: Bool

    private var task: TodoTask? {
        store.tasks.first(where: { $0.id == taskId })
    }

    private var isExpanded: Bool { expandedId == taskId }
    private var isTapped: Bool { tappedId == taskId }
    private var isCollapsing: Bool { collapsingId == taskId }
    private var isHighlighted: Bool { isTapped || isCollapsing }

    private var titleBinding: Binding<String> {
        Binding(
            get: { store.tasks.first(where: { $0.id == taskId })?.title ?? "" },
            set: { newValue in
                guard let i = store.tasks.firstIndex(where: { $0.id == taskId }) else { return }
                store.tasks[i].title = newValue
            }
        )
    }

    var body: some View {
        if let task {
            VStack(alignment: .leading, spacing: 0) {
                header(task)

                if isExpanded {
                    expandedBody(task)
                        .padding(.top, 12)
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .offset(y: -6)),
                                removal: .opacity
                            )
                        )
                }
            }
            .padding(.vertical, isExpanded ? 14 : 8)
            .padding(.horizontal, isExpanded ? 16 : 10)
            .background(rowBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(alignment: .leading) {
                if isExpanded {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.accentColor)
                        .frame(width: 3)
                        .padding(.vertical, 8)
                        .transition(.opacity)
                }
            }
            .shadow(
                color: .black.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: shadowY
            )
            .matchedGeometryEffect(id: "task-\(taskId)", in: namespace)
            .zIndex(isExpanded || isHighlighted ? 1 : 0)
            .contentShape(Rectangle())
            .onTapGesture {
                guard !isExpanded else { return }
                onTap()
            }
        }
    }

    @ViewBuilder
    private var rowBackground: some View {
        if isExpanded {
            Color(.secondarySystemBackground)
        } else if isHighlighted {
            Color.accentColor.opacity(0.08)
        } else {
            Color.clear
        }
    }

    private var cornerRadius: CGFloat {
        if isExpanded { return 14 }
        if isHighlighted { return 10 }
        return 0
    }

    private var shadowOpacity: Double {
        if isExpanded { return 0.12 }
        if isHighlighted { return 0.06 }
        return 0
    }

    private var shadowRadius: CGFloat {
        if isExpanded { return 8 }
        if isHighlighted { return 4 }
        return 0
    }

    private var shadowY: CGFloat {
        if isExpanded { return 3 }
        if isHighlighted { return 1 }
        return 0
    }

    @ViewBuilder
    private func header(_ task: TodoTask) -> some View {
        HStack(alignment: .center, spacing: 12) {
            CheckboxButton(isDone: task.isDone) {
                withAnimation(.snappy(duration: 0.25)) {
                    store.toggleDone(task.id)
                }
            }

            if !isExpanded, let due = task.dueDate {
                DateBadge(date: due)
            }

            Group {
                if isExpanded {
                    TextField("Title", text: titleBinding, axis: .vertical)
                        .textFieldStyle(.plain)
                        .submitLabel(.done)
                        .lineLimit(1...4)
                } else {
                    Text(task.title)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .font(.body)
            .foregroundStyle(task.isDone ? .secondary : .primary)
            .strikethrough(task.isDone, color: .secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .matchedGeometryEffect(id: "title-\(taskId)", in: namespace)

            if !isExpanded, !task.assignees.isEmpty {
                AssigneeChip(assignees: task.assignees, compact: true)
            }

            if isExpanded {
                Button(action: onCollapse) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(6)
                        .background(Circle().fill(Color(.tertiarySystemFill)))
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private func expandedBody(_ task: TodoTask) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(task.subtasks.enumerated()), id: \.element.id) { index, subtask in
                if index > 0 { Divider().padding(.leading, 30) }
                SubtaskRow(
                    subtask: subtask,
                    onToggle: {
                        withAnimation(.snappy(duration: 0.25)) {
                            store.toggleSubtask(taskId: task.id, subtaskId: subtask.id)
                        }
                    },
                    onDelete: {
                        withAnimation(.snappy(duration: 0.3)) {
                            store.deleteSubtask(taskId: task.id, subtaskId: subtask.id)
                        }
                    }
                )
            }

            if !task.subtasks.isEmpty { Divider().padding(.leading, 30) }

            HStack(spacing: 10) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
                TextField("Add subtask", text: $newSubtaskTitle)
                    .focused($newSubtaskFocused)
                    .textFieldStyle(.plain)
                    .submitLabel(.done)
                    .onSubmit(commitNewSubtask)
            }
            .padding(.vertical, 10)

            HStack(spacing: 10) {
                DueDatePillButton(date: task.dueDate) {
                    showingDatePicker = true
                }

                if !task.assignees.isEmpty {
                    AssigneeChip(assignees: task.assignees, compact: false)
                }

                Spacer()
            }
            .padding(.top, 8)
        }
        .sheet(isPresented: $showingDatePicker) {
            DatePickerSheet(
                date: task.dueDate ?? Date(),
                onClear: {
                    store.updateDueDate(taskId: task.id, date: nil)
                    showingDatePicker = false
                },
                onSave: { newDate in
                    store.updateDueDate(taskId: task.id, date: newDate)
                    showingDatePicker = false
                }
            )
            .presentationDetents([.medium])
        }
    }

    private func commitNewSubtask() {
        let trimmed = newSubtaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation(.snappy(duration: 0.3)) {
            store.addSubtask(taskId: taskId, title: trimmed)
        }
        newSubtaskTitle = ""
        newSubtaskFocused = true
    }
}
