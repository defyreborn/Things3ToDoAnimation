import SwiftUI

struct CheckboxButton: View {
    let isDone: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(isDone ? Color.accentColor : Color.secondary.opacity(0.55), lineWidth: 1.6)
                    .frame(width: 20, height: 20)
                    .background(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(isDone ? Color.accentColor : Color.clear)
                    )

                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

struct SubtaskCircle: View {
    let isDone: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.accentColor.opacity(isDone ? 1 : 0.65), lineWidth: 1.4)
                .frame(width: 18, height: 18)
            if isDone {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 10, height: 10)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

struct DateBadge: View {
    let date: Date

    var body: some View {
        Text(DateFormat.badgeLabel(for: date))
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(.tertiarySystemFill))
            )
    }
}

struct AssigneeChip: View {
    let assignees: [String]
    let compact: Bool

    private var visible: [String] { Array(assignees.prefix(compact ? 1 : 2)) }
    private var extra: Int { max(0, assignees.count - visible.count) }

    var body: some View {
        HStack(spacing: -6) {
            ForEach(Array(visible.enumerated()), id: \.offset) { _, emoji in
                Text(emoji)
                    .font(.system(size: 14))
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color(.systemBackground)))
                    .overlay(Circle().stroke(Color(.separator), lineWidth: 0.5))
            }
            if extra > 0 {
                Text("+\(extra)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(minWidth: 22, minHeight: 22)
                    .padding(.horizontal, 4)
                    .background(Capsule().fill(Color.accentColor))
                    .overlay(Capsule().stroke(Color(.systemBackground), lineWidth: 1.5))
            }
        }
        .padding(.horizontal, compact ? 4 : 6)
        .padding(.vertical, compact ? 2 : 4)
        .background(
            Capsule().stroke(Color.accentColor.opacity(compact ? 0 : 0.4), lineWidth: 1)
        )
    }
}

struct DueDatePillButton: View {
    let date: Date?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 12, weight: .medium))
                Text(date.map { DateFormat.pill.string(from: $0) } ?? "Set date")
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(Color.orange)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(Color.orange.opacity(0.15))
            )
            .overlay(
                Capsule().stroke(Color.orange.opacity(0.5), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct SubtaskRow: View {
    let subtask: Subtask
    let onToggle: () -> Void
    let onDelete: () -> Void

    @State private var isHovering: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                SubtaskCircle(isDone: subtask.isDone)
                    .padding(.top, 3)
            }
            .buttonStyle(.plain)

            Text(subtask.title)
                .foregroundStyle(subtask.isDone ? .secondary : .primary)
                .strikethrough(subtask.isDone, color: .secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
            .opacity(isHovering ? 1 : 0.0)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
    }
}

struct DatePickerSheet: View {
    @State var date: Date
    let onClear: () -> Void
    let onSave: (Date) -> Void

    var body: some View {
        NavigationStack {
            VStack {
                DatePicker(
                    "Due date",
                    selection: $date,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()

                Spacer()
            }
            .navigationTitle("Due date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear", role: .destructive, action: onClear)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { onSave(date) }
                        .bold()
                }
            }
        }
    }
}
