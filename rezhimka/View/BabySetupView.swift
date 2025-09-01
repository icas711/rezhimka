//
//  BabySetupView.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//

import SwiftUI

struct BabySetupView: View {
    @State private var name: String = ""
    @State private var selectedDate: Date = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
    @State private var baby: Baby?
    @State private var isNavigationActive = false // Флаг для активации навигации
    
    private let storageService = StorageService.shared

    var body: some View {
        VStack {
            Text("Добро пожаловать в Режимку!")
                .font(.title)
                .padding()

            TextField("Имя малыша", text: $name)
                .padding()
                .textFieldStyle(RoundedBorderTextFieldStyle())

            DatePicker("Дата рождения", selection: $selectedDate, displayedComponents: .date)
                .padding()

            Text("Возраст: \(ageInDays(from: selectedDate)) дней")
                .padding()

            Button(action: saveBabyData) {
                Text("Начать использовать приложение")
                    .font(.headline)
                    .padding()
                    .background(Color.pink)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()

            // NavigationLink для перехода после сохранения данных
            NavigationLink(
                destination: MainView(),
                isActive: $isNavigationActive,
                label: { EmptyView() }
            )
        }
        .navigationBarTitle("Настройка малыша", displayMode: .inline)
    }

    func ageInDays(from date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: date, to: Date())
        return components.day ?? 0
    }

    func saveBabyData() {
        guard !name.isEmpty else { return }
        
        let newBaby = Baby(name: name, birthDate: selectedDate)
        storageService.saveBaby(newBaby)
        
        // Активируем переход после сохранения
        isNavigationActive = true
    }
}
