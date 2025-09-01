//
//  ContentView.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//

import SwiftUI

//struct ContentView: View {
//    @State private var isBabySetupNeeded: Bool = false
//    private let storageService = StorageService.shared
//    
//    @AppStorage("firstLaunch") private var firstLaunch: Bool = true
//    
//    var body: some View {
//        NavigationView {
//            VStack {
//                if firstLaunch || storageService.loadBaby() == nil {
//                    // Если это первый запуск или данные о малыше не сохранены
//                    SetupBabyView()
//                } else {
//                    // Если данные о малыше уже сохранены
//                    MainView() // Это основной экран приложения
//                }
//            }
//            .onAppear {
//                // Проверяем, если baby нет в хранилище, показываем настройку
//                if storageService.loadBaby() == nil {
//                    isBabySetupNeeded = true
//                } else {
//                    isBabySetupNeeded = false
//                }
//            }
//        }
//    }
//}




//struct MainView: View {
//    @StateObject private var sleepProvider = SleepProvider()
//    @State private var showingSettings = false
//    var body: some View {
//        TabView {
//            NavigationView {
//                            SleepView()
//                                .navigationBarTitle("Сон", displayMode: .inline)
//                                .toolbar {
//                                    ToolbarItem(placement: .navigationBarTrailing) {
//                                        Button(action: {
//                                            showingSettings = true
//                                        }) {
//                                            Image(systemName: "gearshape.fill")
//                                        }
//                                    }
//                                }
//                        }
//                        .tabItem {
//                            Image(systemName: "bed.double.fill")
//                            Text("Сон")
//                        }
//            NavigationView {
//                FeedingView(sleepProvider: sleepProvider)
//                    .navigationBarTitleDisplayMode(.inline)
//            }
//            .tabItem {
//                Image(systemName: "heart.fill")
//                Text("Кормление")
//            }
//            NavigationView {
//                StatisticsView(sleepProvider:sleepProvider)
//                    .navigationBarTitleDisplayMode(.inline)
//            }
//            .tabItem {
//                Image(systemName: "chart.bar.fill")
//                Text("Статистика")
//            }
//        }
//        .accentColor(Color(red: 0.26, green: 0.37, blue: 0.77))
//        .sheet(isPresented: $showingSettings) {
//                    SettingsView()
//                }
//    }
//    }



    // MARK: - Setup Baby View (First Launch)
    struct SetupBabyView: View {
        @State private var babyName = ""
        @State private var birthDate = Date()
        @State private var showingImagePicker = false
        let onComplete: (Baby) -> Void
        
        var body: some View {
            NavigationView {
                VStack(spacing: 30) {
                    Text("Добро пожаловать!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("Давайте настроим приложение для вашего малыша")
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    VStack(spacing: 20) {
                        // Фото малыша (placeholder)
                        Button(action: {
                            showingImagePicker = true
                        }) {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                )
                        }
                        
                        // Имя малыша
                        VStack(alignment: .leading) {
                            Text("Имя малыша")
                                .font(.headline)
                            
                            TextField("Введите имя", text: $babyName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        // Дата рождения
                        VStack(alignment: .leading) {
                            Text("Дата рождения")
                                .font(.headline)
                            
                            DatePicker("", selection: $birthDate, displayedComponents: .date)
                                .datePickerStyle(WheelDatePickerStyle())
                                .labelsHidden()
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Button(action: {
                        let baby = Baby(name: babyName, birthDate: birthDate)
                        onComplete(baby)
                    }) {
                        Text("Начать отслеживание")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0.26, green: 0.37, blue: 0.77))
                            .cornerRadius(12)
                    }
                    .disabled(babyName.isEmpty)
                    .padding(.horizontal)
                }
                .padding()
                .navigationBarHidden(true)
            }
            .sheet(isPresented: $showingImagePicker) {
                // Placeholder для выбора изображения
                Text("Выбор фото будет добавлен позже")
                    .padding()
            }
        }
    }
