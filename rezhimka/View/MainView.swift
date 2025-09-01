//
//  MainView.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//

import SwiftUI

struct MainView: View {
    @StateObject private var sleepProvider = SleepProvider()
    
    // Для навигации на SettingsView
    @State private var navigateToSettings = false
    
    var body: some View {
        TabView {
            NavigationStack {
                VStack {
                    SleepView()
                        .environmentObject(sleepProvider)
                    // Скрытый NavigationLink для перехода на Settings
                    NavigationLink(
                        destination: SettingsView(sleepProvider: sleepProvider),
                        isActive: $navigateToSettings
                    ) { EmptyView() }
                    .hidden()
                }
                .navigationTitle("Сон")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            navigateToSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                        }
                    }
                }
            }
            .tabItem {
                Image(systemName: "bed.double.fill")
                Text("Сон")
            }
            
            NavigationStack {
                VStack {
                    FeedingView(sleepProvider: sleepProvider)
                    
                    NavigationLink(
                        destination: SettingsView(sleepProvider: sleepProvider),
                        isActive: $navigateToSettings
                    ) { EmptyView() }
                    .hidden()
                }
                .navigationTitle("Кормление")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            navigateToSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                        }
                    }
                }
            }
            .tabItem {
                Image(systemName: "heart.fill")
                Text("Кормление")
            }
            
            NavigationStack {
                VStack {
                    StatisticsView(sleepProvider: sleepProvider)
                    
                    NavigationLink(
                        destination: SettingsView(sleepProvider: sleepProvider),
                        isActive: $navigateToSettings
                    ) { EmptyView() }
                    .hidden()
                }
                .navigationTitle("Статистика")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            navigateToSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                        }
                    }
                }
            }
            .tabItem {
                Image(systemName: "chart.bar.fill")
                Text("Статистика")
            }
        }
        .accentColor(Color(red: 0.26, green: 0.37, blue: 0.77))
    }
}
