import SwiftUI
import Combine

// MARK: - Model

struct Task: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
    }
}

// MARK: - ViewModel

final class TaskListViewModel: ObservableObject {
    
    @Published private(set) var tasks: [Task] = []
    private let storageKey = "tasks_storage"
    
    init() {
        loadTasks()
    }
    
    func addTask(title: String) {
        let task = Task(title: title)
        tasks.append(task)
        saveTasks()
    }
    
    func toggleTask(_ task: Task) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        saveTasks()
    }
    
    func removeCompletedTasks() {
        tasks.removeAll { $0.isCompleted }
        saveTasks()
    }
    
    private func saveTasks() {
        DispatchQueue.global(qos: .background).async {
            if let data = try? JSONEncoder().encode(self.tasks) {
                UserDefaults.standard.set(data, forKey: self.storageKey)
            }
        }
    }
    
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let savedTasks = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = savedTasks
        }
    }
}

// MARK: - View

struct ContentView: View {
    
    @StateObject private var viewModel = TaskListViewModel()
    @State private var newTaskTitle = ""
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    TextField("Новая задача", text: $newTaskTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Добавить") {
                        guard !newTaskTitle.isEmpty else { return }
                        viewModel.addTask(title: newTaskTitle)
                        newTaskTitle = ""
                    }
                }
                .padding()
                
                List {
                    ForEach(viewModel.tasks) { task in
                        HStack {
                            Text(task.title)
                                .strikethrough(task.isCompleted)
                            
                            Spacer()
                            
                            Image(systemName: task.isCompleted
                                  ? "checkmark.circle.fill"
                                  : "circle")
                            .onTapGesture {
                                viewModel.toggleTask(task)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Мои задачи")
            .toolbar {
                Button("Удалить выполненные") {
                    viewModel.removeCompletedTasks()
                }
            }
        }
    }
}

