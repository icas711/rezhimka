//
//  SleepView.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


// MARK: - Sleep Screen (SwiftUI View)

import SwiftUI
import WatchConnectivity

struct SleepView: View {
    @EnvironmentObject private var sleepProvider: SleepProvider
    @StateObject private var phoneAudioManager = PhoneAudioManager()
    @State private var deletingRecordId: String? = nil
    var body: some View {
            ZStack {
                // Фоновый цвет
                Color.lightIndigo
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        if let baby = sleepProvider.baby {
                            // Информация о малыше
                            babyInfoCard(baby: baby)
                            
                            // Текущий статус сна
                            currentSleepStatusCard()
                            
                            // Кнопки управления сном
                            sleepControlButtons()
                            
                            // История сна за сегодня
                            todaySleepHistory()
                            
                        } else {
                            // Состояние когда нет данных о малыше
                            Text("Данные о малыше не найдены")
                                .foregroundColor(.gray)
                                .padding()
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color.primaryIndigo)
    }
    
    // MARK: - Baby Info Card
    private func babyInfoCard(baby: Baby) -> some View {
        VStack(spacing: 8) {
            Text(baby.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primaryIndigo)
            
            Text("Возраст: \(baby.ageInDays) дней (\(baby.ageInWeeks) недель)")
                .font(.body)
                .foregroundColor(.gray)
            
            Text("Окно бодрствования: \(baby.wakeWindow.durationString)")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .cardStyle()
    }
    
    // MARK: - Current Sleep Status Card
    private func currentSleepStatusCard() -> some View {
        let isAsleep = sleepProvider.activeSleep != nil
        let cardColor = isAsleep ? Color.blue.opacity(0.2) : Color.green.opacity(0.2)
        let iconColor = isAsleep ? Color.blue : Color.green
        let iconName = isAsleep ? "bed.double.fill" : "sun.max.fill"
        
        return VStack(spacing: 8) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundColor(iconColor)
            
            Text(isAsleep ? "Малыш спит" : "Малыш бодрствует")
                .font(.headline)
                .fontWeight(.bold)
            
            if let activeSleep = sleepProvider.activeSleep {
                Text("Спит с \(activeSleep.startTime.timeString)")
                    .font(.caption)
            }
            if isAsleep {
                Button(phoneAudioManager.isListening ? "Остановить" : "Послушать малыша") {
                                if phoneAudioManager.isListening {
                                    phoneAudioManager.stopListening()
                                } else {
                                    phoneAudioManager.startListening()
                                }
                            }
                            .padding()
                            .background(Color.blue.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(12)
            }
            if let timeUntilNextSleep = sleepProvider.timeUntilNextSleep{
                Text(timeUntilNextSleep.isOverdue ? "Пора спать!" : "Следующий сон через: \(timeUntilNextSleep.durationString)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(timeUntilNextSleep.isOverdue ? .red : .gray)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(cardColor)
        .cornerRadius(12)
    }
    
    // MARK: - Sleep Control Buttons
    private func sleepControlButtons() -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Дневной сон
                Button(action: {
                    Task {
                        await sleepProvider.startSleep(type: .nap)
                    }
                }) {
                    HStack {
                        Image(systemName: "moon.fill")
                        Text("Дневной сон")
                    }
                }
                .buttonStyle(backgroundColor: .orange, isDisabled: sleepProvider.activeSleep != nil)
                
                // Ночной сон
                Button(action: {
                    Task {
                        await sleepProvider.startSleep(type: .nightSleep)
                    }
                }) {
                    HStack {
                        Image(systemName: "moon.circle.fill")
                        Text("Ночной сон")
                    }
                }
                .buttonStyle(backgroundColor: .primaryIndigo, isDisabled: sleepProvider.activeSleep != nil)
            }
            
            // Проснулся
            if sleepProvider.activeSleep != nil {
                Button(action: {
                    Task {
                        await sleepProvider.endSleep()
                    }
                }) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("Проснулся")
                    }
                }
                .buttonStyle(backgroundColor: .green)
            }
        }
    }
    
    // MARK: - Today Sleep History
    private func todaySleepHistory() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Сон сегодня")
                .font(.title3)
                .fontWeight(.bold)
            
            if sleepProvider.todaySleepRecords.isEmpty {
                VStack {
                    Text("Пока нет записей о сне")
                        .foregroundColor(.gray)
                        .padding(20)
                }
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(sleepProvider.todaySleepRecords) { record in
                        sleepRecordRow(record: record)
                    }
                }
            }
        }
    }
    
    // MARK: - Sleep Record Row
    private func sleepRecordRow(record: SleepRecord) -> some View {
        HStack {
            Image(systemName: record.type == .nap ? "moon.fill" : "moon.circle.fill")
                .foregroundColor(record.type == .nap ? .orange : .primaryIndigo)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.type.displayName)
                    .fontWeight(.medium)
                
                HStack {
                    Text("\(record.startTime.timeString) - \(record.endTime?.timeString ?? "сейчас")")
                        .foregroundColor(.gray)
                        .font(.caption)
                    
                    Spacer()
                    
                    if let duration = record.duration {
                        Text("Длительность: \(duration.durationString)")
                            .foregroundColor(.gray)
                            .font(.caption2)
                    }
                }
            }
            
            Spacer()
            
            Button(action: {
                Task { @MainActor in
                    deletingRecordId = record.id
                    await sleepProvider.deleteSleepRecord(record.id)
                    deletingRecordId = nil
                }
            }) {
                HStack {
                    if deletingRecordId == record.id {
                        ProgressView()
                            .scaleEffect(0.7)
                    } else {
                        Image(systemName: "trash")
                    }
                }
                .foregroundColor(.red)
            }
            .disabled(deletingRecordId == record.id)
//            {
//                Image(systemName: "trash")
//                    .foregroundColor(.red)
//            }
        }
        .padding(12)
        .background(Color.cardBackground)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Helper Functions - удаляем, так как теперь используем расширения
}



