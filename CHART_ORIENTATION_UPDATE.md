# 📊 分析頁面圖表方向更新

## 🔄 更新內容

### 修改前：垂直柱狀圖（Bar Chart）

```
     高度
      ↑
      |     ███
      |     ███
      |  ███████
      |  ███████  ███
      |  ███████  ███
      |  ███████  ███
      └──────────────────→ 平台名稱
         A   B   C   D
```

**特點**：
- 平台名稱在 X 軸（從左到右）
- 支出金額在 Y 軸（從下到上）
- 需要橫向滾動查看多個平台

### 修改後：水平柱狀圖（Horizontal Bar Chart）

```
   平台名稱
      ↓
   平台 A  ████████████████     NT$ 1,200
   平台 B  ████████               NT$ 880
   平台 C  ██████████████       NT$ 1,100
   平台 D  ██████                 NT$ 600
           └─────────────────→ 支出金額
```

**特點**：
- 平台名稱在 Y 軸（從上到下）
- 支出金額在 X 軸（從左到右）
- 需要垂直滾動查看多個平台
- 金額標註在柱狀圖右側（trailing）

## 🔧 技術實現

### 主要變更

#### 1. BarMark 的 x 和 y 軸對調

**修改前**：
```swift
BarMark(
    x: .value("平台", platform.name),      // 平台名稱在 X 軸
    y: .value("總支出", platform.totalAmount) // 金額在 Y 軸
)
```

**修改後**：
```swift
BarMark(
    x: .value("總支出", platform.totalAmount), // 金額在 X 軸
    y: .value("平台", platform.name)           // 平台名稱在 Y 軸
)
```

#### 2. ScrollView 方向改變

**修改前**：
```swift
ScrollView(.horizontal, showsIndicators: true) // 橫向滾動
```

**修改後**：
```swift
ScrollView(.vertical, showsIndicators: true)   // 垂直滾動
```

#### 3. 圖表尺寸計算

**修改前**：
```swift
.frame(
    width: max(CGFloat(platforms.count) * 80, geometry.size.width - 40), 
    height: 350
)
```
- 寬度隨平台數量增加（需要橫向滾動）
- 高度固定 350

**修改後**：
```swift
.frame(
    width: geometry.size.width - 40, 
    height: max(CGFloat(platforms.count) * 60, 300)
)
```
- 寬度固定（填滿可用空間）
- 高度隨平台數量增加（需要垂直滾動）
- 每個平台預留 60 點高度

#### 4. 金額標註位置

**修改前**：
```swift
.annotation(position: .top) // 在柱狀圖上方
```

**修改後**：
```swift
.annotation(position: .trailing) // 在柱狀圖右側
```

#### 5. X 軸設定

**修改前**：
```swift
.chartXAxis {
    AxisMarks { value in
        AxisGridLine()
        AxisValueLabel(orientation: .vertical) // 垂直顯示平台名稱
            .font(.caption2)
    }
}
```

**修改後**：
```swift
.chartXAxis {
    AxisMarks(position: .bottom) { value in
        AxisGridLine()
        AxisValueLabel() // 水平顯示金額
            .font(.caption2)
    }
}
```

#### 6. Y 軸設定

**修改前**：
```swift
.chartYAxis {
    AxisMarks(position: .leading) // 金額在左側
}
```

**修改後**：
```swift
.chartYAxis {
    AxisMarks(position: .leading) { value in
        AxisValueLabel() // 平台名稱在左側
            .font(.caption)
    }
}
```

## 📱 使用者體驗改進

### 優點

1. **更自然的閱讀順序**
   - 平台名稱從上到下排列
   - 符合一般列表的閱讀習慣

2. **更好的空間利用**
   - 平台名稱可以完整顯示，不會被截斷
   - 不需要旋轉文字（更易讀）

3. **更清楚的金額顯示**
   - 金額標註在柱狀圖右側
   - 不會與 X 軸標籤重疊

4. **更適合多平台**
   - 垂直滾動比橫向滾動更自然
   - 支援更多平台不會造成橫向過長

### 視覺效果

**15 個平台時的顯示效果**：

```
各平台支出
┌─────────────────────────────────────────┐
│ Netflix      ████████████████  NT$ 880  │
│ YouTube      ████████          NT$ 179  │
│ Spotify      ███████████████   NT$ 149  │
│ Disney+      ██████████        NT$ 270  │
│ 巴哈姆特     ████████          NT$ 150  │
│ Apple Music  ████████████████  NT$ 150  │
│ iCloud+      ██████            NT$ 90   │
│ World Gym    ████████████████████ NT$ 1,200 │
│ Adobe CC     ██████████        NT$ 326  │
│ ChatGPT Plus ████████████████  NT$ 600  │
│ ... (可以垂直滾動查看更多)              │
└─────────────────────────────────────────┘
```

## 🎨 顏色系統

圖表柱狀圖的顏色仍然根據平台的平均使用頻率決定：

- 🟢 **綠色** - 高使用頻率（超值）
- 🟡 **黃色** - 中等使用頻率
- 🔴 **紅色** - 低使用頻率（浪費）

這讓使用者可以一眼看出哪些訂閱物有所值，哪些可能在浪費錢。

## 📊 實際效果

### 當平台數量較少（<5 個）

圖表會顯示在畫面中間，不需要滾動：

```
各平台支出

Netflix    ████████████████       NT$ 880
YouTube    ████████               NT$ 179
Spotify    ██████████             NT$ 149


（有足夠空間）
```

### 當平台數量較多（>10 個）

圖表會延伸，需要垂直滾動查看：

```
各平台支出

Netflix       ████████████████  NT$ 880
YouTube       ████████          NT$ 179
Spotify       ██████████        NT$ 149
Disney+       ████████████      NT$ 270
巴哈姆特      ████████          NT$ 150
↓ 向下滾動查看更多
```

## ✅ 修改完成檢查清單

- [x] X 和 Y 軸對調
- [x] ScrollView 改為垂直方向
- [x] 圖表尺寸邏輯調整
- [x] 金額標註位置改為右側
- [x] X 軸設定更新（顯示金額）
- [x] Y 軸設定更新（顯示平台名稱）
- [x] 字體大小優化
- [x] 無編譯錯誤

## 🚀 立即測試

1. **運行 App**
   ```
   在 Xcode 按 Command + R
   ```

2. **進入分析頁面**
   ```
   點擊底部 Tab Bar 的「分析」
   ```

3. **查看效果**
   - 平台名稱應該從上到下排列
   - 柱狀圖應該從左到右延伸
   - 金額標註在柱狀圖右側
   - 可以垂直滾動查看所有平台

## 🎉 完成

分析頁面的圖表現在已經改為水平柱狀圖！

**視覺更清晰、閱讀更自然、使用更方便！** 📊✨
