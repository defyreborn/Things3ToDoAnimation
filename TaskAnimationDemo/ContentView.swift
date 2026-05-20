import SwiftUI

struct ContentView: View {
    @State private var store = TaskStore()
    @State private var expandedId: TodoTask.ID? = nil
    @State private var tappedId: TodoTask.ID? = nil
    @State private var collapsingId: TodoTask.ID? = nil
    @State private var moreTask: TodoTask? = nil
    @Namespace private var taskNamespace

    var body: some View {
        NavigationStack {
            ScrollView {
                SwipeViewGroup {
                    LazyVStack(spacing: 4) {
                        ForEach(store.tasks) { task in
                            taskRow(for: task)
                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: addTask) {
                        Image(systemName: "plus")
                    }
                }
            }
            .confirmationDialog(
                moreTask?.title ?? "",
                isPresented: moreTaskBinding,
                titleVisibility: .visible
            ) {
                dialogButtons
            }
        }
    }

    @ViewBuilder
    private func taskRow(for task: TodoTask) -> some View {
        ZStack(alignment: .top) {
            if expandedId != nil && expandedId != task.id {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { collapse() }
            }
            swipeWrapped(task: task)
        }
        .padding(.horizontal, 8)
    }

    private func swipeWrapped(task: TodoTask) -> some View {
        SwipeView {
            TaskRowView(
                store: store,
                taskId: task.id,
                expandedId: $expandedId,
                tappedId: $tappedId,
                collapsingId: $collapsingId,
                namespace: taskNamespace,
                onTap: { handleTap(task.id) },
                onCollapse: collapse
            )
        } leadingActions: { _ in
            moreAction(for: task)
        } trailingActions: { _ in
            deleteAction(for: task)
        }
        .swipeActionWidth(84)
        .swipeSpacing(6)
        .swipeActionsMaskCornerRadius(12)
        .swipeActionCornerRadius(12)
        .swipeMinimumDistance(10)
    }

    private func moreAction(for task: TodoTask) -> some View {
        SwipeAction(
            "More",
            systemImage: "ellipsis",
            backgroundColor: .blue
        ) {
            moreTask = task
        }
        .foregroundStyle(.white)
    }

    private func deleteAction(for task: TodoTask) -> some View {
        SwipeAction(
            "Delete",
            systemImage: "trash",
            backgroundColor: .red
        ) {
            delete(task.id)
        }
        .allowSwipeToTrigger()
        .foregroundStyle(.white)
    }

    @ViewBuilder
    private var dialogButtons: some View {
        if let task = moreTask {
            Button(task.isDone ? "Mark as Incomplete" : "Mark as Complete") {
                toggleDone(task.id)
            }
            Button("Duplicate") {
                duplicate(task)
            }
            if task.dueDate != nil {
                Button("Clear Due Date") {
                    clearDueDate(task.id)
                }
            }
            Button("Delete", role: .destructive) {
                delete(task.id)
            }
        }
    }

    private var moreTaskBinding: Binding<Bool> {
        Binding(
            get: { moreTask != nil },
            set: { if !$0 { moreTask = nil } }
        )
    }

    private func handleTap(_ id: TodoTask.ID) {
        guard expandedId == nil else { return }
        withAnimation(.snappy(duration: 0.1)) {
            tappedId = id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                tappedId = nil
                expandedId = id
            }
        }
    }

    private func collapse() {
        guard let id = expandedId else { return }
        withAnimation(.snappy(duration: 0.1)) {
            collapsingId = id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                collapsingId = nil
                expandedId = nil
            }
        }
    }

    private func addTask() {
        let new = TodoTask(title: "New task")
        withAnimation(.snappy(duration: 0.3)) {
            store.tasks.insert(new, at: 0)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.snappy(duration: 0.4)) {
                expandedId = new.id
            }
        }
    }

    private func delete(_ id: TodoTask.ID) {
        withAnimation(.snappy(duration: 0.35)) {
            if expandedId == id { expandedId = nil }
            store.tasks.removeAll { $0.id == id }
        }
    }

    private func toggleDone(_ id: TodoTask.ID) {
        withAnimation(.snappy(duration: 0.25)) {
            store.toggleDone(id)
        }
    }

    private func clearDueDate(_ id: TodoTask.ID) {
        withAnimation(.snappy(duration: 0.3)) {
            store.updateDueDate(taskId: id, date: nil)
        }
    }

    private func duplicate(_ task: TodoTask) {
        guard let i = store.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        var copy = task
        copy.id = UUID()
        copy.subtasks = task.subtasks.map { Subtask(title: $0.title, isDone: $0.isDone) }
        withAnimation(.snappy(duration: 0.35)) {
            store.tasks.insert(copy, at: i + 1)
        }
    }
}

//#Preview {
//    ContentView()
//}
