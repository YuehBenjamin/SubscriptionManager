//
//  Subscription_ManagerApp.swift
//  Subscription Manager
//
//  Created by YuehBenjamin on 2025/12/9.
//

import SwiftUI
import SwiftData

    @main
    struct Subscription_ManagerApp: App {
        @State private var colorSchemeManager = ColorSchemeManager()

        var body: some Scene {
            WindowGroup {
                ContentView()
                    .onAppear {
                        // 請求通知權限
                        NotificationManager.shared.requestAuthorization()
                        // 重新排程所有通知
                        NotificationManager.shared.rescheduleAllNotifications(context: SharedModelContainer.shared.mainContext)
                        
                        // 檢查是否需要載入測試資料
                        let context = SharedModelContainer.shared.mainContext
                        let descriptor = FetchDescriptor<Platform>()
                        let existingPlatforms = (try? context.fetch(descriptor)) ?? []
                        
                        print("📊 主應用當前資料庫中有 \(existingPlatforms.count) 個平台")
                        
                        if existingPlatforms.isEmpty {
                            print("🔄 資料庫為空，載入測試資料...")
                            SampleDataManager.loadSampleData(context: context)
                            
                            // 重新檢查載入後的數據
                            let reloadedPlatforms = (try? context.fetch(descriptor)) ?? []
                            print("✅ 測試資料載入完成，現在有 \(reloadedPlatforms.count) 個平台")
                            
                            // 計算總支出和即將扣款項目
                            let totalExpense = reloadedPlatforms.reduce(0) { $0 + $1.totalAmount }
                            let upcomingItems = reloadedPlatforms.flatMap { $0.items ?? [] }
                                .filter { $0.isUpcomingBilling }
                                .sorted { $0.daysUntilBilling < $1.daysUntilBilling }
                            
                            print("💰 主應用總月費: \(totalExpense)")
                            print("📅 主應用即將扣款項目數: \(upcomingItems.count)")
                            if let nextItem = upcomingItems.first {
                                print("⏰ 主應用下個扣款: \(nextItem.name) - \(nextItem.daysUntilBilling) 天後, 金額: \(nextItem.price)")
                            }
                        } else {
                            print("✅ 資料庫已有資料，跳過載入")
                            
                            // 顯示現有數據摘要
                            let totalExpense = existingPlatforms.reduce(0) { $0 + $1.totalAmount }
                            let upcomingItems = existingPlatforms.flatMap { $0.items ?? [] }
                                .filter { $0.isUpcomingBilling }
                                .sorted { $0.daysUntilBilling < $1.daysUntilBilling }
                            
                            print("💰 主應用總月費: \(totalExpense)")
                            print("📅 主應用即將扣款項目數: \(upcomingItems.count)")
                            if let nextItem = upcomingItems.first {
                                print("⏰ 主應用下個扣款: \(nextItem.name) - \(nextItem.daysUntilBilling) 天後, 金額: \(nextItem.price)")
                            }
                        }
                    }
                    .environment(colorSchemeManager)
                    .preferredColorScheme(colorSchemeManager.currentScheme.colorScheme)
            }
            .modelContainer(SharedModelContainer.shared)
        }
    }
