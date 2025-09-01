import SwiftUI

struct SettingsView: View {
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    @ObservedObject var sleepProvider: SleepProvider
    @Environment(\.dismiss) private var dismiss
    @State private var bedtimeDate = Date()
    
    // Состояния для редактирования данных малыша
    @State private var isEditingBabyInfo = false
    @State private var editingName = ""
    @State private var editingBirthDate = Date()
    @State private var isSavingBabyInfo = false
    
    // Вычисляемое свойство для отслеживания изменений baby
        private var babyChangeTracker: String {
            guard let baby = sleepProvider.baby else { return "no-baby" }
            return "\(baby.id)-\(baby.name)-\(baby.birthDate.timeIntervalSince1970)"
        }
        
        // Вычисляемое свойство для отслеживания изменений bedtime
        private var bedtimeChangeTracker: String {
            return "\(sleepProvider.bedtime.hour)-\(sleepProvider.bedtime.minute)"
        }
    
    var body: some View {
        Form {
            Section("Напоминания") {
                Toggle("Напоминания о дневном сне", isOn: Binding(
                    get: { sleepProvider.napReminderEnabled },
                    set: { newValue in
                        Task { @MainActor in
                            await sleepProvider.setNapReminderEnabled(newValue)
                        }
                    }
                ))
                .disabled(sleepProvider.isLoading)
                
                Toggle("Напоминания о ночном сне", isOn: Binding(
                    get: { sleepProvider.nightReminderEnabled },
                    set: { newValue in
                        Task { @MainActor in
                            await sleepProvider.setNightReminderEnabled(newValue)
                        }
                    }
                ))
                .disabled(sleepProvider.isLoading)
                
                Toggle("Уведомления на часах", isOn: Binding(
                    get: { sleepProvider.wearableAlertsEnabled },
                    set: { sleepProvider.setWearableAlertsEnabled($0) }
                ))
                .disabled(sleepProvider.isLoading)
            }
            
            Section("Время сна") {
                DatePicker(
                    "Время отхода ко сну",
                    selection: $bedtimeDate,
                    displayedComponents: .hourAndMinute
                )
                .disabled(sleepProvider.isLoading)
                .onChange(of: bedtimeDate) { _, newValue in
                    let calendar = Calendar.current
                    let components = calendar.dateComponents([.hour, .minute], from: newValue)
                    Task { @MainActor in
                        await sleepProvider.setBedtime(
                            hour: components.hour ?? 20,
                            minute: components.minute ?? 0
                        )
                    }
                }
            }
            
            Section("О малыше") {
                if sleepProvider.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Загружаем данные...")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
                } else if let baby = sleepProvider.baby {
                    if isEditingBabyInfo {
                        // Режим редактирования
                        VStack(alignment: .leading, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Имя")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                TextField("Введите имя", text: $editingName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .disabled(isSavingBabyInfo)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Дата рождения")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                DatePicker(
                                    "",
                                    selection: $editingBirthDate,
                                    in: ...Date(),
                                    displayedComponents: .date
                                )
                                .labelsHidden()
                                .disabled(isSavingBabyInfo)
                            }
                            
                            HStack {
                                Button("Отменить") {
                                    // Возвращаем исходные значения
                                    resetEditingValues()
                                    isEditingBabyInfo = false
                                }
                                .buttonStyle(.borderless)
                                .foregroundColor(.secondary)
                                .disabled(isSavingBabyInfo)
                                
                                Spacer()
                                
                                Button(action: {
                                    Task { @MainActor in
                                        await saveBabyInfo()
                                    }
                                }) {
                                    HStack {
                                        if isSavingBabyInfo {
                                            ProgressView()
                                                .scaleEffect(0.8)
                                        }
                                        Text("Сохранить")
                                    }
                                }
                                .disabled(editingName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSavingBabyInfo)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.vertical, 4)
                        
                    } else {
                        // Режим просмотра
                        VStack(spacing: 8) {
                            HStack {
                                Text("Имя")
                                Spacer()
                                Text(baby.name)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack {
                                Text("Дата рождения")
                                Spacer()
                                Text(formatDate(baby.birthDate))
                                    .foregroundColor(.gray)
                            }
                            
                            HStack {
                                Text("Возраст")
                                Spacer()
                                Text("\(baby.ageInDays) дней")
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Button("Редактировать") {
                            resetEditingValues()
                            isEditingBabyInfo = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                        .disabled(sleepProvider.isSaving)
                    }
                } else {
                    // Если данных о малыше нет, показываем форму создания
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Добавьте информацию о малыше")
                            .font(.headline)
                            .padding(.bottom, 4)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Имя")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            TextField("Введите имя", text: $editingName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .disabled(isSavingBabyInfo)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Дата рождения")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            DatePicker(
                                "",
                                selection: $editingBirthDate,
                                in: ...Date(),
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .disabled(isSavingBabyInfo)
                        }
                        
                        Button(action: {
                            Task { @MainActor in
                                await createBaby()
                            }
                        }) {
                            HStack {
                                if isSavingBabyInfo {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                }
                                Text("Сохранить")
                            }
                        }
                        .disabled(editingName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSavingBabyInfo)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Настройки")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    initializeDatePicker()
                    initializeEditingFields()
                }
                .onChange(of: babyChangeTracker) { _, _ in
                    // Обновляем поля редактирования при изменении данных о малыше
                    initializeEditingFields()
                }
                .onChange(of: bedtimeChangeTracker) { _, _ in
                    // Обновляем DatePicker при изменении времени сна
                    initializeDatePicker()
                }
    }
    
    // MARK: - Helper Methods
    
    private func initializeDatePicker() {
        let calendar = Calendar.current
        let bedtime = sleepProvider.bedtime
        bedtimeDate = calendar.date(bySettingHour: bedtime.hour, minute: bedtime.minute, second: 0, of: Date()) ?? Date()
    }
    
    private func initializeEditingFields() {
        if let baby = sleepProvider.baby {
            editingName = baby.name
            editingBirthDate = baby.birthDate
        } else {
            editingName = ""
            editingBirthDate = Date()
        }
    }
    
    private func resetEditingValues() {
        if let baby = sleepProvider.baby {
            editingName = baby.name
            editingBirthDate = baby.birthDate
        }
    }
    
    private func saveBabyInfo() async {
        guard !editingName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        isSavingBabyInfo = true
        
        do {
            let trimmedName = editingName.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Выполняем операции последовательно для корректного обновления
            await sleepProvider.updateBabyName(trimmedName)
            await sleepProvider.updateBabyBirthDate(editingBirthDate)
            
            // После успешного сохранения выходим из режима редактирования
            isEditingBabyInfo = false
            
            print("DEBUG: Baby info saved successfully")
            
        } catch {
            print("DEBUG: Error saving baby info: \(error)")
            // В случае ошибки возвращаем исходные значения
            resetEditingValues()
        }
        
        isSavingBabyInfo = false
    }
    
    private func createBaby() async {
        guard !editingName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        isSavingBabyInfo = true
        
        do {
            let trimmedName = editingName.trimmingCharacters(in: .whitespacesAndNewlines)
            
            let newBaby = Baby(
                id: UUID().uuidString,
                name: trimmedName,
                birthDate: editingBirthDate,
                photoPath: nil
            )
            
            await sleepProvider.setBaby(newBaby)
            
            print("DEBUG: New baby created successfully")
            
        } catch {
            print("DEBUG: Error creating baby: \(error)")
        }
        
        isSavingBabyInfo = false
    }
}
