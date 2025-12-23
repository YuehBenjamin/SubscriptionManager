#!/bin/bash
# Widget 資料同步快速診斷腳本

echo "========================================="
echo "🔍 Widget 資料同步診斷工具"
echo "========================================="
echo ""

echo "📋 請按照以下步驟操作並回答問題："
echo ""

echo "步驟 1: 檢查主 App"
echo "-------------------"
echo "1. 打開主 App"
echo "2. 查看主頁的「每月總支出」金額"
echo ""
read -p "主 App 顯示的總支出金額（只輸入數字）: NT$ " main_app_total
echo "✅ 主 App 總支出: NT$ $main_app_total"
echo ""

echo "步驟 2: 檢查 Widget"
echo "-------------------"
echo "1. 回到主畫面"
echo "2. 查看 Widget 的「本月總支出」金額"
echo ""
read -p "Widget 顯示的總支出金額（只輸入數字）: NT$ " widget_total
echo "✅ Widget 總支出: NT$ $widget_total"
echo ""

echo "步驟 3: 比較結果"
echo "-------------------"
if [ "$main_app_total" = "$widget_total" ]; then
    echo "✅ 數據一致！主 App 和 Widget 顯示相同金額"
    echo ""
    echo "如果視覺上看起來不同，可能是："
    echo "  • Widget 尚未更新（等待 10-30 秒）"
    echo "  • 顯示格式不同（例如有無逗號）"
    echo ""
    echo "建議動作："
    echo "  1. 在主 App 中新增一個測試訂閱"
    echo "  2. 儲存後查看 Console 是否顯示：🔄 已通知 Widget 重新整理"
    echo "  3. 回到主畫面等待 Widget 更新"
else
    echo "❌ 數據不一致！"
    echo ""
    echo "主 App: NT$ $main_app_total"
    echo "Widget:  NT$ $widget_total"
    echo "差異:    NT$ $((main_app_total - widget_total))"
    echo ""
    echo "🔧 請執行以下診斷："
    echo ""
fi

echo "步驟 4: 檢查 Xcode Console"
echo "-------------------"
echo "1. 打開 Xcode"
echo "2. 按 Command+Shift+Y 打開 Debug Area"
echo "3. 查看 Console 輸出"
echo ""
read -p "Console 中主 App 顯示的平台數量: " main_platforms
read -p "Console 中 Widget 顯示的平台數量: " widget_platforms
echo ""

if [ "$main_platforms" = "$widget_platforms" ]; then
    echo "✅ 平台數量一致: $main_platforms 個"
else
    echo "❌ 平台數量不一致！"
    echo "   主 App: $main_platforms 個"
    echo "   Widget: $widget_platforms 個"
    echo ""
    echo "這表示 Widget 訪問了不同的資料庫或資料未同步"
fi

echo ""
echo "步驟 5: 檢查資料庫路徑"
echo "-------------------"
echo "在 Console 中搜尋包含 'SubscriptionManager.sqlite' 的行"
echo ""
read -p "主 App 的資料庫路徑是否包含 'group.com.Yueh.SubscriptionManager'? (y/n): " main_path
read -p "Widget 的資料庫路徑是否包含 'group.com.Yueh.SubscriptionManager'? (y/n): " widget_path

echo ""
if [ "$main_path" = "y" ] && [ "$widget_path" = "y" ]; then
    echo "✅ 兩者都使用 App Group 共享容器"
elif [ "$main_path" = "n" ] && [ "$widget_path" = "n" ]; then
    echo "⚠️  兩者都使用臨時共享目錄（模擬器環境）"
    echo "   這在開發時是正常的"
else
    echo "❌ 路徑不一致！這是問題的根源"
    echo "   主 App 和 Widget 訪問不同的資料庫"
fi

echo ""
echo "========================================="
echo "📊 診斷結果摘要"
echo "========================================="
echo ""
echo "數據對比："
echo "  主 App 總支出:    NT$ $main_app_total"
echo "  Widget 總支出:    NT$ $widget_total"
echo "  主 App 平台數:    $main_platforms 個"
echo "  Widget 平台數:    $widget_platforms 個"
echo "  App Group (主):   $main_path"
echo "  App Group (Widget): $widget_path"
echo ""

# 判斷問題類型
problem_found=false

if [ "$main_app_total" != "$widget_total" ]; then
    echo "⚠️  發現問題：數據金額不一致"
    problem_found=true
fi

if [ "$main_platforms" != "$widget_platforms" ]; then
    echo "⚠️  發現問題：平台數量不一致"
    problem_found=true
fi

if [ "$main_path" != "$widget_path" ]; then
    echo "⚠️  發現問題：資料庫路徑不一致"
    problem_found=true
fi

if [ "$problem_found" = false ]; then
    echo "✅ 未發現明顯問題"
    echo ""
    echo "可能的原因："
    echo "  • Widget 更新延遲（iOS 系統控制）"
    echo "  • 視覺顯示差異"
    echo ""
    echo "建議："
    echo "  1. 移除 Widget 後重新添加"
    echo "  2. 等待 30-60 秒讓 Widget 更新"
else
    echo ""
    echo "========================================="
    echo "🔧 建議的修復步驟"
    echo "========================================="
    echo ""
    
    if [ "$main_path" != "$widget_path" ] || [ "$main_platforms" != "$widget_platforms" ]; then
        echo "問題類型：資料庫配置問題"
        echo ""
        echo "修復步驟："
        echo ""
        echo "1. 檢查 App Group 配置"
        echo "   a. 在 Xcode 中選擇 'Subscription Manager' Target"
        echo "   b. 點擊 'Signing & Capabilities' 標籤"
        echo "   c. 確認有 'App Groups' capability"
        echo "   d. 確認 App Group ID: group.com.Yueh.SubscriptionManager"
        echo ""
        echo "2. 檢查 Widget Target"
        echo "   a. 在 Xcode 中選擇 'SubscriptionWidgetExtension' Target"
        echo "   b. 點擊 'Signing & Capabilities' 標籤"
        echo "   c. 確認有 'App Groups' capability"
        echo "   d. 確認 App Group ID 與主 App 完全相同"
        echo ""
        echo "3. 完全重置"
        echo "   a. 刪除模擬器上的 App"
        echo "   b. 在 Xcode 按 Command+Shift+K (Clean Build Folder)"
        echo "   c. 重新運行 App (Command+R)"
        echo "   d. 重新添加 Widget"
        echo ""
    elif [ "$main_app_total" != "$widget_total" ]; then
        echo "問題類型：資料同步延遲"
        echo ""
        echo "快速修復："
        echo ""
        echo "1. 在主 App 中編輯任一訂閱項目"
        echo "2. 修改金額（隨便改）"
        echo "3. 儲存"
        echo "4. 確認 Console 顯示：🔄 已通知 Widget 重新整理"
        echo "5. 回到主畫面"
        echo "6. 長按 Widget → 移除 Widget"
        echo "7. 重新添加 Widget"
        echo ""
        echo "或者："
        echo ""
        echo "等待 1-2 分鐘，iOS 會自動同步"
        echo ""
    fi
fi

echo ""
echo "========================================="
echo "📚 詳細文檔"
echo "========================================="
echo ""
echo "完整診斷指南請查看："
echo "  WIDGET_DATA_SYNC_DEBUG.md"
echo ""
echo "Widget 設定指南請查看："
echo "  WIDGET_SETUP_GUIDE.md"
echo ""

echo "診斷完成！"
