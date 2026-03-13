# 🏪 POSify — Modern POS & Inventory Management App

A full-featured Point of Sale and Inventory Management Flutter application with beautiful dark UI, enterprise-grade security, and full offline/online support.

---

## ✨ Features

### 🔐 Security
- **Account Lockout**: Locks after 5 failed login attempts for 30 minutes
- **Encrypted Storage**: Passwords hashed, sessions stored in secure storage (Keychain/Keystore)
- **Session Management**: Auto-expiry with configurable timeout
- **Biometric Auth**: Fingerprint/Face ID support (Touch ID, Face ID)
- **Role-based Access**: Admin, Manager, Cashier with different permissions
- **SQL Injection Protection**: Uses parameterized queries
- **Input Validation**: Email + password length validation on login

### 📊 Dashboard
- Real-time KPIs: Revenue, Profit, Orders, Customers
- 7-day Revenue & Profit line chart (fl_chart)
- Inventory alerts: Low stock, Out of stock
- Top selling products
- Payment method breakdown
- Store status indicator

### 🛒 Point of Sale (POS)
- Fast product search with barcode support
- Category filter tabs
- Grid/List product view
- Cart with swipe-to-delete, quantity controls
- Item-level and order-level discounts
- 4 payment methods: Cash, Card, GCash, Maya
- Auto change calculation
- Receipt printing support
- Real-time stock deduction on checkout

### 📦 Inventory
- Full product CRUD (Create, Read, Update, Delete)
- Grid and List view modes
- Search by name, SKU, barcode
- Category filter
- Sort by: name, price, stock, low stock first
- Stock adjustment with audit log
- Low stock alerts and visual indicators
- Profit margin display
- Summary chips: total, low stock, out-of-stock, total value

### 📴 Offline / Online
- **SQLite local database** via sqflite for 100% offline support
- Sync queue table for pending operations
- Connectivity detection via connectivity_plus
- All data persists locally; syncs when online

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry point + router
├── theme/
│   └── app_theme.dart           # Design system, colors, typography
├── models/
│   └── models.dart              # UserModel, Product, Order, CartItem, etc.
├── services/
│   └── database_service.dart    # SQLite service (CRUD, auth, stats)
├── providers/
│   ├── auth_provider.dart       # Auth state + security logic
│   └── app_providers.dart       # Inventory, Cart, Dashboard providers
└── screens/
    ├── login_screen.dart        # Login with security features
    ├── app_shell.dart           # Navigation shell (sidebar + bottom nav)
    ├── dashboard_screen.dart    # KPIs, charts, alerts
    ├── pos_screen.dart          # Point of Sale
    └── inventory_screen.dart    # Inventory management
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.19+ (Dart 3.0+)
- Android Studio or VS Code with Flutter extension
- For iOS: Xcode 15+

### Installation

```bash
# Clone / copy the project
cd pos_app

# Install dependencies
flutter pub get

# Run on device or emulator
flutter run

# Build for production
flutter build apk --release       # Android
flutter build ios --release        # iOS
flutter build web --release        # Web (limited biometric support)
```

### Default Credentials
| Role  | Email               | Password   |
|-------|---------------------|------------|
| Admin | admin@posapp.com    | Admin@123  |

---

## 📱 Responsive Design
- **Mobile**: Bottom navigation bar + modal cart sheet
- **Tablet/Desktop**: Sidebar navigation + side-by-side POS layout

---

## 🔧 Configuration

### Tax Rate
Edit `app_providers.dart` in `CartProvider`:
```dart
double get tax => taxableAmount * 0.12; // Change 0.12 for your tax rate
```

### Currency
Edit `NumberFormat.currency(symbol: '₱', ...)` throughout screens.

### Session Timeout
Edit `AuthProvider`:
```dart
int _sessionTimeout = 30; // minutes
```

### Low Stock Threshold per product
Set `lowStockThreshold` when adding a product (default: 10).

---

## 🎨 Design System

| Token              | Value           |
|--------------------|-----------------|
| Primary            | `#6C63FF`       |
| Accent             | `#00D4AA`       |
| Background         | `#0D0F14`       |
| Card               | `#1E2435`       |
| Success            | `#00D4AA`       |
| Warning            | `#FFAB40`       |
| Error              | `#FF4D6A`       |
| Font Family        | Sora            |

---

## 📦 Key Dependencies

| Package                  | Purpose                        |
|--------------------------|--------------------------------|
| `sqflite`                | Local SQLite database          |
| `flutter_secure_storage` | Secure token/session storage   |
| `local_auth`             | Biometric authentication       |
| `connectivity_plus`      | Online/offline detection       |
| `fl_chart`               | Dashboard charts               |
| `provider`               | State management               |
| `intl`                   | Currency & date formatting     |
| `uuid`                   | Unique ID generation           |
| `pdf` + `printing`       | Receipt generation & printing  |
| `mobile_scanner`         | Barcode/QR scanning            |

---

## 🛡️ Security Notes

1. **Never store raw passwords** — always hash before saving
2. **Use `flutter_secure_storage`** for sensitive data, not SharedPreferences
3. **Implement certificate pinning** for production API calls
4. **Enable ProGuard/R8** in Android release builds
5. **Disable screenshot capture** in sensitive screens
6. **Add jailbreak/root detection** for high-security deployments

---

## 📋 Roadmap

- [ ] Cloud sync (Firebase / Supabase)
- [ ] Multi-store support
- [ ] Customer loyalty program
- [ ] Advanced reporting (PDF export)
- [ ] Online ordering integration
- [ ] Staff shift management
- [ ] Supplier management
- [ ] Purchase orders

---

*Built with Flutter · Designed for real-world retail operations*
