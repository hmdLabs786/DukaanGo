<div align="center">

<img src="assets/readme/hero_banner.svg" alt="DukaanGo — Fresh Pakistani Groceries & Daily Essentials" width="100%" />

<br/><br/>

**An Android-first Pakistani grocery & daily essentials quick-commerce portfolio prototype built with Flutter, Material 3, Provider, and GoRouter.**

<p>
  <img src="https://img.shields.io/badge/Flutter-3.47.4-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.13.3-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Material_3-Emerald_UI-0B8A3A?style=for-the-badge" alt="Material 3" />
  <img src="https://img.shields.io/badge/State-Provider-7C3AED?style=for-the-badge" alt="Provider" />
  <img src="https://img.shields.io/badge/Router-GoRouter-0284C7?style=for-the-badge" alt="GoRouter" />
  <img src="https://img.shields.io/badge/Storage-SharedPreferences-D97706?style=for-the-badge" alt="SharedPreferences" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/Studio-Sitely_Digital_Studio-1A231E?style=for-the-badge" alt="Sitely Digital Studio" />
</p>

<p>
  <a href="#executive-overview">Overview</a> •
  <a href="#core-customer-experience">Features</a> •
  <a href="#app-screenshots">Screenshots</a> •
  <a href="#design-system--visual-identity">Design System</a> •
  <a href="#architecture--data-flow">Architecture</a> •
  <a href="#interactive-demo-testing-guide">Demo Guide</a> •
  <a href="#getting-started">Getting Started</a>
</p>

</div>

---

## Executive Overview

**DukaanGo** is a portfolio-grade Android quick-commerce application engineered for **Sitely Digital Studio**. Designed around the everyday Pakistani grocery shopping experience—from Sindhri mangoes and Olper's milk to Guard Basmati rice and Tapal Danedar tea—it demonstrates clean layered architecture, responsive `360dp` Material 3 UI, and full local persistence without requiring a live backend.

---

## Core Customer Experience

| Feature Area | Implementation Highlights |
| :--- | :--- |
| **Onboarding & Guest Mode** | Branded emerald splash screen, 3-slide feature walkthrough, validated demo Sign In / Sign Up, and instant **Continue as Demo Guest**. |
| **Emerald Home & Discovery** | Curved emerald header with active delivery area selector, embedded pill search bar, swipeable promo carousel, circular category strip, and horizontal product shelves. |
| **Catalog & Multi-Unit Selection** | Real-time search, category `FilterChip`s, *In Stock Only* toggle, price/rating sorting, and interactive pack-size `ChoiceChip`s (`500g`, `1 kg`, `1 Litre`). |
| **Persisted Cart & PKR Promos** | Unit-specific cart entries persisted via `SharedPreferences`, free-delivery progress bar (`Rs. 2,000`), and live promo validation (`WELCOME200`, `FRESH10`). |
| **Validated COD Checkout** | `AutovalidateMode.onUserInteraction` form validation for Pakistani mobile numbers (`03XX-XXXXXXX`), address picker sheet, and Cash on Delivery (COD) confirmation. |
| **Simulated Order Tracking** | Real-time 5-stage order timeline (*Placed → Confirmed → Packing → Out for Delivery → Delivered*) with an instant **Advance Status** demo control and cancellation guard. |
| **Account, Addresses & Wishlist** | Profile editor, multi-city Pakistani address book (Karachi, Lahore, Islamabad), persistent wishlist grid, and live Dark Mode toggle. |
| **In-App Notification Center** | Local notification feed for order updates and promo alerts with unread badge counts, *Mark all read*, and deep-linking to order details. |

---

## App Screenshots

<!-- Drop your 4–6 Android screenshots into assets/readme/screenshots/ (e.g. home.png, catalog.png, detail.png, cart.png) -->
<table>
  <tr>
    <td align="center" width="25%">
      <img src="assets/readme/screenshots/home.png" alt="Home Screen" width="180" /><br/>
      <sub><b>Home &amp; Discovery</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/readme/screenshots/catalog.png" alt="Browse Catalog" width="180" /><br/>
      <sub><b>Browse &amp; Filters</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/readme/screenshots/detail.png" alt="Product Detail" width="180" /><br/>
      <sub><b>Product Detail</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/readme/screenshots/cart.png" alt="Cart &amp; Checkout" width="180" /><br/>
      <sub><b>Basket &amp; Promos</b></sub>
    </td>
  </tr>
</table>

---

## Design System & Visual Identity

| Token / Principle | Specification |
| :--- | :--- |
| **Primary Emerald** | `#0B8A3A` (Deep Vibrant Emerald) & `#07682B` (Dark Emerald) |
| **Soft Mint & Sage** | `#E6F3EB` (Product Image Well) & `#DCECE2` (Detail Header Stage) |
| **Canvas & Inputs** | `#FFFFFF` (Pure White Canvas) & `#F4F6F5` (Soft Off-White Input Fill) |
| **Typography & Accents** | `Plus Jakarta Sans` (Headings), `Inter` (Body), `#F59E0B` (Warm Gold Ratings) |
| **360dp Responsive Engineering** | Calibrated `childAspectRatio` (`0.74`), `RepaintBoundary` cards, `cacheWidth: 320` image decoding, and `PopScope` tab-first Android back navigation. |

---

## Architecture & Data Flow

DukaanGo follows a strict **Presentation → Domain → Data** separation of concerns. Abstract repository contracts in `domain/repositories/` allow swapping `SharedPreferences` for a live REST API without touching UI or state providers.

```mermaid
flowchart LR
    P["Presentation Layer\n(Screens, Widgets, Providers)"] --> D["Domain Layer\n(Immutable Models & Repository Contracts)"]
    D --> L["Data Layer\n(Local Repositories & Sample Pakistani Dataset)"]
    L --> S["Local Services\n(LocalStorageService / SharedPreferences & OrderSimulationService)"]
```

<details>
<summary><b>View Annotated <code>lib/</code> Folder Structure</b></summary>

```text
lib/
├── main.dart                               # App bootstrap, SharedPreferences init, MultiProvider & MaterialApp.router
├── core/
│   ├── constants/                          # AppConstants (PKR rules, promos, PK cities) & StorageKeys
│   ├── router/                             # AppRoutes & AppRouter (StatefulShellRoute + smooth transitions)
│   ├── theme/                              # AppColors & AppTheme (Material 3 light/dark themes)
│   └── utils/                              # CurrencyFormatter (PKR), DateFormatter & Pakistani phone Validators
├── domain/
│   ├── models/                             # Product, Category, CartItem, Order, Address, UserProfile, AppNotification, PromoBanner
│   └── repositories/                       # Abstract Catalog, Cart, Order, User & Notification repository interfaces
├── data/
│   ├── repositories/                       # SharedPreferences-backed local repository implementations
│   ├── sample_data/                        # 8 categories, 29 Pakistani grocery products, 3 promo banners
│   └── services/                           # LocalStorageService & OrderSimulationService
└── presentation/
    ├── providers/                          # AuthProvider, CatalogProvider, CartProvider, OrderProvider, NotificationProvider
    ├── widgets/                            # DukaanGoLogo, GreenCurvedHeader, ProductCard, ProductImage, QuantityStepper, StateViews
    └── screens/                            # Onboarding, Auth, Home, Browse, Product Detail, Cart, Checkout, Orders, Profile, Notifications
```

</details>

---

## Interactive Demo Testing Guide

| Test Scenario | How to Test in App |
| :--- | :--- |
| **Demo Promo: `WELCOME200`** | Add items totaling **Rs. 1,200+** to your basket, tap `WELCOME200` in Cart → **Rs. 200 off**. |
| **Demo Promo: `FRESH10`** | Add items totaling **Rs. 500+** to your basket, tap `FRESH10` in Cart → **10% off (up to Rs. 300)**. |
| **Free Delivery Threshold** | Reach **Rs. 2,000** subtotal in Cart to automatically waive the **Rs. 149** standard delivery fee. |
| **Pakistani Phone Validation** | Enter `0300-1234567`, `03001234567`, or `+923001234567` in Auth, Checkout, or Address forms. |
| **Simulated Order Tracking** | Place a COD order → tap **Track Order** → tap **Advance Status** to step through all 5 stages instantly. |

---

## Getting Started

```bash
# 1. Clone the repository
git clone https://github.com/hmdLabs786/DukaanGo.git
cd DukaanGo

# 2. Install dependencies
flutter pub get

# 3. Verify static analysis
flutter analyze

# 4. Run on an Android device or emulator
flutter run
```

---

## Portfolio & Simulation Boundaries

> [!NOTE]
> **DukaanGo is a portfolio prototype.** All user accounts, guest sessions, Cash on Delivery (COD) checkout, order status progression, and in-app notifications are simulated locally on-device using `SharedPreferences`. There is no live backend server, payment gateway, SMS gateway, or Firebase Cloud Messaging (FCM) integration.

---

<div align="center">

Built with ❤️ for <a href="https://sitely-studio.netlify.app/html/index.html"><b>Sitely Digital Studio</b></a> by <a href="https://github.com/hmdLabs786"><b>Muhammad Habban Madani (@hmdLabs786)</b></a>

</div>
