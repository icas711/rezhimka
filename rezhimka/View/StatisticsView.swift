//
//  StatisticsView.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//

import SwiftUI

struct StatisticsView: View {
    @ObservedObject var sleepProvider: SleepProvider
    @State private var feedingRecords: [FeedingRecord] = []
    @State private var sleepRecords: [SleepRecord] = []
    private let storageService = StorageService.shared
    
    var body: some View {
            ScrollView {
                VStack(spacing: 24) {
                    feedingSummarySection
                    sleepSummarySection
                    feedingChartSection
                    sleepChartSection
                }
                .padding()
            }
            .navigationTitle("Статистика")
            .onAppear {
                feedingRecords = storageService.loadFeedingRecords()
                sleepRecords = storageService.loadSleepRecords()
            }
        }
    
    
    // MARK: - Feeding Summary
    var feedingSummarySection: some View {
        let today = Calendar.current.startOfDay(for: Date())
        let todayFeedings = feedingRecords.filter { $0.startTime >= today }
        let totalToday = todayFeedings.count
        let totalMl = todayFeedings.compactMap { $0.amountMl }.reduce(0, +)
        let lastFeeding = todayFeedings.sorted { $0.startTime > $1.startTime }.first
        let lastTime = lastFeeding != nil ? formatTime(lastFeeding!.startTime) : "—"
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("Кормления сегодня")
                .font(.title2).bold()
            HStack {
                VStack(alignment: .leading) {
                    Text("Кормлений: ")
                        .font(.headline)
                    Text("\(totalToday)")
                        .font(.title)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Всего мл:")
                        .font(.headline)
                    Text("\(totalMl)")
                        .font(.title)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Последнее:")
                        .font(.headline)
                    Text(lastTime)
                        .font(.title)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Sleep Summary
    var sleepSummarySection: some View {
        let today = Calendar.current.startOfDay(for: Date())
        let todaySleeps = sleepRecords.filter { $0.startTime >= today }
        let totalToday = todaySleeps.count
        let totalDuration = todaySleeps.compactMap { $0.endTime != nil ? $0.endTime!.timeIntervalSince($0.startTime) : nil }.reduce(0, +)
        let lastSleep = todaySleeps.sorted { $0.startTime > $1.startTime }.first
        let lastTime = lastSleep != nil ? formatTime(lastSleep!.startTime) : "—"
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("Сон сегодня")
                .font(.title2).bold()
            HStack {
                VStack(alignment: .leading) {
                    Text("Периодов сна: ")
                        .font(.headline)
                    Text("\(totalToday)")
                        .font(.title)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Общая длительность:")
                        .font(.headline)
                    Text(formatDuration(Int(totalDuration/60)))
                        .font(.title)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Последний сон:")
                        .font(.headline)
                    Text(lastTime)
                        .font(.title)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Feeding Chart
    var feedingChartSection: some View {
        let grouped = Dictionary(grouping: feedingRecords) { record in
            Calendar.current.startOfDay(for: record.startTime)
        }
        let sortedDays = grouped.keys.sorted(by: >)
        let data = sortedDays.prefix(7).map { day in
            (day, grouped[day]?.count ?? 0)
        }.reversed()
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("Кормлений за последние 7 дней")
                .font(.headline)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(data), id: \.0) { (day, count) in
                    VStack {
                        Text("\(count)")
                            .font(.caption)
                        Rectangle()
                            .fill(Color.green)
                            .frame(width: 18, height: CGFloat(count) * 18)
                        Text(shortDate(day))
                            .font(.caption2)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Sleep Chart
    var sleepChartSection: some View {
        let grouped = Dictionary(grouping: sleepRecords) { record in
            Calendar.current.startOfDay(for: record.startTime)
        }
        let sortedDays = grouped.keys.sorted(by: >)
        let data = sortedDays.prefix(7).map { day in
            let durations = grouped[day]?.compactMap { $0.endTime != nil ? $0.endTime!.timeIntervalSince($0.startTime) : nil } ?? []
            let totalMinutes = Int(durations.reduce(0, +) / 60)
            return (day, totalMinutes)
        }.reversed()
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("Сон за последние 7 дней (мин)")
                .font(.headline)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(data), id: \.0) { (day, minutes) in
                    VStack {
                        Text("\(minutes)")
                            .font(.caption)
                        Rectangle()
                            .fill(Color.blue)
                            .frame(width: 18, height: CGFloat(minutes) * 0.5)
                        Text(shortDate(day))
                            .font(.caption2)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Helpers
    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        return formatter.string(from: date)
    }
    
    func formatDuration(_ duration: Int) -> String {
        let hours = duration / 60
        let minutes = duration % 60
        return hours > 0 ? "\(hours)ч \(minutes)м" : "\(minutes)м"
    }
}
