//
//  rezhimkaApp.swift
//  rezhimka
//
//  Created by User on 31.08.2025.
//

import SwiftUI

@main
struct rezhimkaApp: App {
    private let storageService = StorageService.shared
    @State private var baby: Baby?
    
    init() {
        // Запрашиваем разрешение на уведомления при запуске
        Task {
            let granted = await NotificationService.shared.requestPermission()
            print("Разрешение на уведомления: \(granted)")
        }
        // Загружаем малыша при старте
        _baby = State(initialValue: StorageService.shared.loadBaby())
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if let _ = baby {
                    MainView()
                        .transition(.opacity) // плавный переход
                } else {
                    SetupBabyView { newBaby in
                        storageService.saveBaby(newBaby)
                        withAnimation {
                            baby = newBaby
                        }
                    }
                    .transition(.move(edge: .bottom)) // красивый слайд
                }
            }
        }
    }
}
