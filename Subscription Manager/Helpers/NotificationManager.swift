import Foundation
import UserNotifications
import SwiftData

class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("🔔 Notification permission granted.")
            } else if let error = error {
                print("🚨 Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    func scheduleNotification(for item: SubscriptionItem) {
        let platformName = item.platform?.name ?? "某個平台"
        let baseIdentifier = item.persistentModelID.hashValue.description
        
        // 排程兩個通知：扣款前 3 天和前 1 天
        let notificationSchedules = [
            (daysBeforeBilling: 3, identifier: "\(baseIdentifier)-3days", message: "您的 \(platformName) - \(item.name) 訂閱即將在 3 天後扣款囉！"),
            (daysBeforeBilling: 1, identifier: "\(baseIdentifier)-1day", message: "您的 \(platformName) - \(item.name) 訂閱明天就要扣款了！")
        ]
        
        for schedule in notificationSchedules {
            let content = UNMutableNotificationContent()
            content.title = "訂閱扣款提醒"
            content.body = schedule.message
            content.sound = .default
            
            // 計算觸發日期
            guard let notificationDate = Calendar.current.date(byAdding: .day, value: -schedule.daysBeforeBilling, to: item.nextBillingDate),
                  notificationDate > Date() else {
                print("⚠️ 扣款前 \(schedule.daysBeforeBilling) 天的通知時間已過，跳過排程")
                continue
            }
            
            // 設定在上午 10:00 發送通知
            var components = Calendar.current.dateComponents([.year, .month, .day], from: notificationDate)
            components.hour = 10
            components.minute = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: schedule.identifier, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("🚨 無法加入通知請求: \(error.localizedDescription)")
                } else {
                    print("✅ 成功為 \(item.name) 排程扣款前 \(schedule.daysBeforeBilling) 天通知，將在 \(notificationDate) 10:00 觸發")
                }
            }
        }
    }

    func cancelNotification(for item: SubscriptionItem) {
        let baseIdentifier = item.persistentModelID.hashValue.description
        // 取消兩個通知：扣款前 3 天和前 1 天
        let identifiers = [
            "\(baseIdentifier)-3days",
            "\(baseIdentifier)-1day"
        ]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("🗑️ 已為 \(item.name) 取消所有排程通知")
    }

    func rescheduleAllNotifications(context: ModelContext) {
        // 先取消所有已排程的通知，避免重複
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🔄 已清除所有舊的排程通知，準備重新排程...")
        
        do {
            let items = try context.fetch(FetchDescriptor<SubscriptionItem>())
            guard !items.isEmpty else {
                print("✅ 無任何訂閱項目，不需排程。")
                return
            }
            
            print("🔍 找到 \(items.count) 個訂閱項目，開始為其排程通知...")
            for item in items {
                scheduleNotification(for: item)
            }
        } catch {
            print("🚨 無法從資料庫獲取訂閱項目進行排程: \(error.localizedDescription)")
        }
    }
}
