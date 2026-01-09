import SwiftUI

struct TaskPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = TasksStore()

    @AppStorage(KissfocusSettings.selectedTaskIDKey) private var selectedTaskID: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        selectedTaskID = ""
                        dismiss()
                    } label: {
                        HStack {
                            Text("不选择任务")
                            Spacer()
                            if selectedTaskID.isEmpty {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .black))
                            }
                        }
                    }
                }

                Section("选择一个任务") {
                    let activeTasks = store.tasks.filter { !$0.isDone }
                    if activeTasks.isEmpty {
                        Text("还没有任务。先去任务页添加一个吧。")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(activeTasks) { t in
                            Button {
                                selectedTaskID = t.id
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: selectedTaskID == t.id ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 22, weight: .black))
                                        .foregroundStyle(selectedTaskID == t.id ? .green : .secondary)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(t.title)
                                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                                        if t.focusCount > 0 {
                                            Text("专注 \(t.focusCount) 次")
                                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("选任务")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    TaskPickerView()
}

