# 🫀 Health Monitoring App

Ứng dụng Flutter giám sát sức khỏe bệnh nhân theo thời gian thực, kết nối với thiết bị phần cứng (ESP32 + cảm biến) thông qua Firebase Realtime Database.

---

## 📱 Tính năng

- **Giám sát nhịp tim realtime** — Hiển thị BPM cập nhật liên tục từ thiết bị đo
- **Phát hiện té ngã** — Cảnh báo ngay khi cảm biến phát hiện bệnh nhân té ngã
- **Phân ngưỡng cảnh báo** — 4 mức: An toàn / Thấp / Cao / Nguy hiểm với màu sắc trực quan
- **Biểu đồ lịch sử** — Xem lại lịch sử nhịp tim theo thời gian
- **Định vị GPS thời gian thực** — Hiển thị vị trí bệnh nhân trên bản đồ OpenStreetMap
- **Đăng nhập / Đăng ký** — Xác thực người dùng qua Firebase Authentication

---

## 🛠️ Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Framework | Flutter 3.x (Dart) |
| Backend | Firebase Realtime Database |
| Authentication | Firebase Auth |
| State Management | Provider |
| Bản đồ | flutter_map + OpenStreetMap (miễn phí) |
| Biểu đồ | fl_chart |
| Phần cứng | ESP32 + MPU6050 + Cảm biến nhịp tim |

---

## 📁 Cấu trúc dự án

```
lib/
├── main.dart                    # Khởi động app, cấu hình Provider
├── models/
│   └── health_data.dart         # Model dữ liệu sức khỏe
├── services/
│   ├── auth_service.dart        # Xử lý đăng nhập / đăng ký / đăng xuất
│   └── firebase_service.dart    # Đọc dữ liệu từ Firebase Realtime DB
├── screens/
│   ├── login_screen.dart        # Màn hình đăng nhập
│   ├── register_screen.dart     # Màn hình đăng ký
│   └── monitoring_screen.dart   # Màn hình giám sát chính
└── widgets/
    ├── heart_rate_graph.dart    # Biểu đồ nhịp tim
    ├── map_widget.dart          # Widget bản đồ GPS
    └── custom_button.dart       # Nút tùy chỉnh
```

---

## 🔥 Cấu trúc Firebase Realtime Database

```
health-monitoring-app/
└── device_01/
    ├── realtime/
    │   ├── bpm: "82"
    │   ├── datetime: "23-05-2026 11:30:19"
    │   ├── fallState: false
    │   ├── indoor: "Unknown"
    │   ├── zone: "none"
    │   └── gps/
    │       ├── lat: 10.762622
    │       └── lng: 106.660172
    └── history/
        └── {timestamp}/
            ├── bpm: "75"
            ├── datetime: "..."
            ├── fallState: false
            └── gps/
                ├── lat: 0
                └── lng: 0
```

---

## 🚀 Hướng dẫn cài đặt

### Yêu cầu
- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android Studio / VS Code
- Tài khoản Firebase

### Các bước cài đặt

**1. Clone dự án**
```bash
git clone https://github.com/vntoanb-byte/flutter_app.git
cd flutter_app
```

**2. Cài dependencies**
```bash
flutter pub get
```

**3. Cấu hình Firebase**
```bash
# Cài FlutterFire CLI
dart pub global activate flutterfire_cli

# Kết nối với Firebase project
flutterfire configure
```

**4. Chạy app**
```bash
flutter run
```

---

## 📊 Ngưỡng cảnh báo nhịp tim

| Ngưỡng | Trạng thái | Màu |
|---|---|---|
| < 40 BPM | 🔴 Nguy hiểm — Nhịp tim quá thấp | Đỏ |
| 40 – 59 BPM | 🟠 Thấp — Cần theo dõi | Cam |
| 60 – 110 BPM | 🟢 Bình thường | Xanh lá |
| 111 – 130 BPM | 🟠 Cao — Cần theo dõi | Cam |
| > 130 BPM | 🔴 Nguy hiểm — Nhịp tim quá cao | Đỏ |

---

## 📦 Dependencies chính

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^4.x
  firebase_auth: ^6.x
  firebase_database: ^12.x
  google_sign_in: ^7.x
  provider: ^6.x
  fl_chart: ^0.68.x
  flutter_map: ^7.x
  latlong2: ^0.9.x
  intl: ^0.19.x
```

---

## 👤 Tác giả

**Võ Ngọc Toàn**
- GitHub: [@vntoanb-byte](https://github.com/vntoanb-byte)

---

## 📄 License

MIT License — Tự do sử dụng cho mục đích học tập và nghiên cứu.
