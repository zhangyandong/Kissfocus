import Foundation
import Combine

struct TaskItem: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var isDone: Bool
    var awardedStar: Bool
    var focusCount: Int
    var createdAt: Date

    init(id: String, title: String, isDone: Bool, awardedStar: Bool, focusCount: Int, createdAt: Date) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.awardedStar = awardedStar
        self.focusCount = focusCount
        self.createdAt = createdAt
    }

    // Backward compatible decode (older saved tasks won't have awardedStar/focusCount).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        isDone = try c.decode(Bool.self, forKey: .isDone)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        awardedStar = (try? c.decode(Bool.self, forKey: .awardedStar)) ?? false
        focusCount = (try? c.decode(Int.self, forKey: .focusCount)) ?? 0
    }
}

@MainActor
final class TasksStore: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = []
    @Published var lastReward: RewardEvent?

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        load()
    }

    func add(title: String) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }

        tasks.insert(TaskItem(id: UUID().uuidString, title: t, isDone: false, awardedStar: false, focusCount: 0, createdAt: Date()), at: 0)
        save()
    }

    func toggleDone(id: String) {
        guard let idx = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[idx].isDone.toggle()

        if tasks[idx].isDone, tasks[idx].awardedStar == false {
            tasks[idx].awardedStar = true

            var stars = KissfocusSettings.starsTotal()
            stars += 1
            KissfocusSettings.setStarsTotal(stars)

            let settings = KissfocusSettings.current()
            let newlyUnlocked = StickerStore.unlockIfNeeded(totalStars: stars, themeID: settings.themeID)

            lastReward = RewardEvent(starsAdded: 1, newTotalStars: stars, newlyUnlockedSticker: newlyUnlocked)

            FocusHistoryStore.append(
                FocusEvent(kind: .taskDone, starsAdded: 1, taskID: tasks[idx].id)
            )

            if let s = newlyUnlocked {
                FocusHistoryStore.append(FocusEvent(kind: .stickerUnlocked, stickerID: s.id))
            }
        } else {
            lastReward = nil
        }

        save()
    }

    func delete(at offsets: IndexSet) {
        // Avoid SwiftUI-only Array extensions; keep storage layer UI-free.
        for i in offsets.sorted(by: >) {
            guard tasks.indices.contains(i) else { continue }
            tasks.remove(at: i)
        }
        save()
    }

    func clearDone() {
        tasks.removeAll(where: { $0.isDone })
        save()
    }

    private func load() {
        tasks = TasksStore.loadTasks(userDefaults: userDefaults)
    }

    private func save() {
        TasksStore.saveTasks(tasks, userDefaults: userDefaults)
    }

    // MARK: - Static helpers (for non-UI callers)

    static func loadTasks(userDefaults: UserDefaults = .standard) -> [TaskItem] {
        guard let data = userDefaults.data(forKey: KissfocusSettings.tasksKey) else {
            return []
        }
        do {
            return try JSONDecoder().decode([TaskItem].self, from: data)
        } catch {
            return []
        }
    }

    static func saveTasks(_ tasks: [TaskItem], userDefaults: UserDefaults = .standard) {
        do {
            let data = try JSONEncoder().encode(tasks)
            userDefaults.set(data, forKey: KissfocusSettings.tasksKey)
        } catch {
            // ignore
        }
    }

    /// Increment focus count for a task (used when a focus session completes).
    static func incrementFocusCount(taskID: String, userDefaults: UserDefaults = .standard) {
        guard !taskID.isEmpty else { return }
        var tasks = loadTasks(userDefaults: userDefaults)
        guard let idx = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        tasks[idx].focusCount = max(0, tasks[idx].focusCount) + 1
        saveTasks(tasks, userDefaults: userDefaults)
    }
}

struct RewardEvent: Equatable {
    var starsAdded: Int
    var newTotalStars: Int
    var newlyUnlockedSticker: Sticker?
}


