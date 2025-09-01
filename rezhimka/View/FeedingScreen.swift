//
//  FeedingScreen.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


import SwiftUI

struct FeedingView: View {
    @ObservedObject var sleepProvider: SleepProvider
    @State private var amount: String = ""
    @State private var notes: String = ""
    @State private var isBottleFeedingSheetPresented: Bool = false
    @State private var feedingRecords: [FeedingRecord] = []
    private let storageService = StorageService.shared
    @State private var activeFeeding: FeedingRecord? = nil   // Active feeding
    @State private var now: Date = Date()

    var body: some View {
            VStack {
                // Statistics Section
                VStack {
                    Text("Статистика")
                        .font(.title2)
                        .foregroundColor(.green)
                    HStack {
                        VStack {
                            HStack {
                                Spacer()
                                Text("Длительность предыдущего кормления")
                                    .multilineTextAlignment(.center)
                                Spacer()
                            }
                                .font(.body)
                            Text(formatDuration(durationOfLastFeeding()))
                                .font(.headline)
                        }
                        VStack {
                            Text("Кормлений сегодня")
                                .font(.body)
                            Text("\(feedingRecords.count)")
                                .font(.headline)
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(radius: 5)

                Spacer().frame(height: 10)

                // Active Feeding Section
                if let activeFeeding = activeFeeding {
                    VStack {
                        Text("Кормление в процессе")
                            .font(.title3)
                            .bold()
                        Text("Начато в \(formatTime(activeFeeding.startTime))")
                        if let side = activeFeeding.breastSide {
                            Text("Грудь: \(side)")
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                }

                Spacer().frame(height: 20)

                // Buttons for Starting Feeding
                VStack {
                    Text("Начать кормление")
                        .font(.title2)
                        .bold()
                        .padding()

                    if activeFeeding == nil {
                        HStack {
                            Button("Левая грудь") {
                                startFeeding(side: "L")
                            }
                            .buttonStyle(FeedingButtonStyle(color: .pink))

                            Button("Правая грудь") {
                                startFeeding(side: "R")
                            }
                            .buttonStyle(FeedingButtonStyle(color: .pink))
                        }

                        Button("Бутылочка") {
                            isBottleFeedingSheetPresented = true
                        }
                        .buttonStyle(FeedingButtonStyle(color: .blue))
                    } else {
                        Button("Закончить кормление") {
                            endFeeding()
                        }
                        .buttonStyle(FeedingButtonStyle(color: .red))
                    }
                }

                Spacer().frame(height: 20)

                // Feeding History Section
                Text("Кормления сегодня")
                    .font(.title2)
                    .bold()

                List(feedingRecords) { record in
                    FeedingRecordView(record: record)
                }
                .padding(.horizontal)
            }
            .navigationTitle("Кормление")
            .onAppear {
                feedingRecords = storageService.loadFeedingRecords()
            }
            .sheet(isPresented: $isBottleFeedingSheetPresented) {
                VStack(spacing: 20) {
                    Text("Кормление из бутылочки")
                        .font(.title2)
                        .bold()
                    TextField("Количество (мл)", text: $amount)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    TextField("Заметки (необязательно)", text: $notes)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    HStack {
                        Button("Отмена") {
                            isBottleFeedingSheetPresented = false
                            amount = ""
                            notes = ""
                        }
                        .foregroundColor(.red)
                        Spacer()
                        Button("Сохранить") {
                            if let amountInt = Int(amount), amountInt > 0 {
                                addBottleFeeding(amount: amountInt, notes: notes)
                                isBottleFeedingSheetPresented = false
                                amount = ""
                                notes = ""
                            }
                        }
                        .foregroundColor(.blue)
                    }
                }
                .padding()
            }
        }
    

    // Helper methods
    func formatDuration(_ duration: Int) -> String {
        let hours = duration / 60
        let minutes = duration % 60
        return hours > 0 ? "\(hours)ч \(minutes)м" : "\(minutes)м"
    }

    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    func durationOfLastFeeding() -> Int {
        guard let last = feedingRecords.first else { return 0 }
        if let end = last.endTime {
            return Int(end.timeIntervalSince(last.startTime) / 60)
        } else {
            return Int(now.timeIntervalSince(last.startTime) / 60)
        }
    }

    func startFeeding(side: String) {
        activeFeeding = FeedingRecord(startTime: Date(), type: .breastfeeding, breastSide: side)
    }

    func endFeeding() {
        if let feeding = activeFeeding {
            let finishedFeeding = feeding.copyWith(endTime: Date())
            feedingRecords.insert(finishedFeeding, at: 0)
            storageService.saveFeedingRecords(feedingRecords)
        }
        self.activeFeeding = nil
    }

    func addBottleFeeding(amount: Int, notes: String) {
    let newFeeding = FeedingRecord(startTime: Date(), endTime: Date(), type: .bottle, amountMl: amount, notes: notes)
    feedingRecords.insert(newFeeding, at: 0)
    storageService.saveFeedingRecords(feedingRecords)
    }


}

// Feeding Button Style
struct FeedingButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(8)
            .frame(maxWidth: .infinity)
    }
}

