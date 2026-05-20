import Foundation
import Observation

struct Subtask: Identifiable, Equatable, Hashable {
    var id = UUID()
    var title: String
    var isDone: Bool = false
}

struct TodoTask: Identifiable, Equatable {
    var id = UUID()
    var title: String
    var isDone: Bool = false
    var dueDate: Date? = nil
    var subtasks: [Subtask] = []
    var assignees: [String] = []
}

@Observable
final class TaskStore {
    var tasks: [TodoTask]

    init(tasks: [TodoTask] = TaskStore.sample) {
        self.tasks = tasks
    }

    func toggleDone(_ id: TodoTask.ID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].isDone.toggle()
    }

    func toggleSubtask(taskId: TodoTask.ID, subtaskId: Subtask.ID) {
        guard let i = tasks.firstIndex(where: { $0.id == taskId }),
              let j = tasks[i].subtasks.firstIndex(where: { $0.id == subtaskId }) else { return }
        tasks[i].subtasks[j].isDone.toggle()
    }

    func addSubtask(taskId: TodoTask.ID, title: String) {
        guard let i = tasks.firstIndex(where: { $0.id == taskId }),
              !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        tasks[i].subtasks.append(Subtask(title: title))
    }

    func deleteSubtask(taskId: TodoTask.ID, subtaskId: Subtask.ID) {
        guard let i = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[i].subtasks.removeAll { $0.id == subtaskId }
    }

    func updateDueDate(taskId: TodoTask.ID, date: Date?) {
        guard let i = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[i].dueDate = date
    }

    func update(_ task: TodoTask) {
        guard let i = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[i] = task
    }
}

extension TaskStore {
    static var sample: [TodoTask] {
        let cal = Calendar.current
        let thursday = nextWeekday(5, from: Date())
        let june11 = cal.date(from: DateComponents(year: 2026, month: 6, day: 11))
        let july21 = cal.date(from: DateComponents(year: 2026, month: 7, day: 21))

        return [
            TodoTask(
                title: "Medication Management",
                dueDate: july21,
                subtasks: [
                    Subtask(title: "Verify current medications"),
                    Subtask(title: "Administer prescribed treatment"),
                    Subtask(title: "Monitor response to medication"),
                    Subtask(title: "Educate patient on correct usage (PRN vs preventive)")
                ],
                assignees: ["🧑‍⚕️", "👩‍⚕️", "🧑"]
            ),
            TodoTask(
                title: "Call Alrajhi for corporate credit credit to confirm balance",
                isDone: true,
                dueDate: thursday
            ),
            TodoTask(
                title: "Finish Financial Model 2 consolidation review",
                dueDate: june11,
                assignees: ["🧑‍💼", "👩‍💼", "🧑‍💻", "👨‍💻"]
            ),
            TodoTask(
                title: "Finish Financial Model 2 consolidation review",
                dueDate: june11,
                assignees: ["🧑‍💼", "👩‍💼", "🧑‍💻", "👨‍💻"]
            ),
            TodoTask(title: "Finish Financial Model 2", dueDate: thursday),
            TodoTask(title: "Call Alrajhi for corporate credit credit to confirm balance"),
            TodoTask(title: "Call Alrajhi for corporate credit credit to confirm balance"),
            TodoTask(title: "Call Alrajhi for corporate credit credit to confirm balance"),
            TodoTask(title: "Call Alrajhi for corporate credit credit to confirm balance")
        ]
    }
}

private func nextWeekday(_ targetWeekday: Int, from date: Date) -> Date {
    let cal = Calendar.current
    let current = cal.component(.weekday, from: date)
    let offset = (targetWeekday - current + 7) % 7
    let days = offset == 0 ? 7 : offset
    return cal.date(byAdding: .day, value: days, to: date) ?? date
}

enum DateFormat {
    static let badge: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f
    }()

    static let weekday: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    static let pill: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    static func badgeLabel(for date: Date) -> String {
        let cal = Calendar.current
        let now = Date()
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: date)).day ?? 0
        if days >= 0 && days < 7 {
            return weekday.string(from: date)
        }
        return badge.string(from: date)
    }
}
