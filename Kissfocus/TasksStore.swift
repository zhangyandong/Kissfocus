import Foundation
import Combine

struct TaskItem: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var isDone: Bool
    var awardedStar: Bool
    var createdAt: Date

    init(id: String, title: String, isDone: Bool, awardedStar: Bool, createdAt: Date) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.awardedStar = awardedStar
        self.createdAt = createdAt
    }

    // Backward compatible decode (older saved tasks won't have awardedStar).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        isDone = try c.decode(Bool.self, forKey: .isDone)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        awardedStar = (try? c.decode(Bool.self, forKey: .awardedStar)) ?? false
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

        tasks.insert(TaskItem(id: UUID().uuidString, title: t, isDone: false, awardedStar: false, createdAt: Date()), at: 0)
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
        guard let data = userDefaults.data(forKey: KissfocusSettings.tasksKey) else {
            tasks = []
            return
        }
        do {
            tasks = try JSONDecoder().decode([TaskItem].self, from: data)
        } catch {
            tasks = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(tasks)
            userDefaults.set(data, forKey: KissfocusSettings.tasksKey)
        } catch {
            // ignore
        }
    }
}

struct RewardEvent: Equatable {
    var starsAdded: Int
    var newTotalStars: Int
    var newlyUnlockedSticker: Sticker?
}


