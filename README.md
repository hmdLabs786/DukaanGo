# DukaanGo

**DukaanGo** is an Android-first fictional Pakistani grocery and daily essentials mobile commerce portfolio application built for **Sitely Digital Studio**.

## Portfolio & Simulation Disclaimer

DukaanGo is a **portfolio prototype** designed to demonstrate clean Flutter architecture, Material 3 UI/UX, and reactive state management. Please note:

- **Local Persistence Only:** All user data, cart items, saved addresses, wishlist, and order history are persisted locally on-device using `SharedPreferences`. There is no live backend server or database.
- **Simulated Checkout:** Checkout supports a simulated **Cash on Delivery (COD)** flow without real payment gateway integration.
- **Simulated Order Tracking:** Order status progression (e.g., *Placed → Confirmed → Packing → Out for Delivery → Delivered*) is driven by an in-app simulation service.
- **In-App Notifications:** All order and promotional notifications are generated locally within the in-app notification center (no live SMS gateway or Firebase Cloud Messaging / FCM push notifications).

## Architecture

The project follows a clean, layered architecture with strict separation of concerns:

```text
lib/
├── core/
│   ├── constants/        # App constants, storage keys, Pakistani cities & areas
│   ├── theme/            # Material 3 color palette, typography, component themes
│   ├── utils/            # PKR currency formatter, Pakistani phone validator, date helpers
│   └── router/           # GoRouter configuration & route names
├── domain/
│   ├── models/           # Product, Category, CartItem, Order, OrderStatus, UserProfile, Address, AppNotification
│   └── repositories/     # Abstract repository interfaces ready for future REST API swap
├── data/
│   ├── sample_data/      # Realistic fictional Pakistani grocery dataset & promo banners
│   ├── services/         # LocalStorageService (SharedPreferences), SimulationService
│   └── repositories/     # Local/mock repository implementations
└── presentation/
    ├── providers/        # AuthProvider, CatalogProvider, CartProvider, OrderProvider, NotificationProvider
    ├── widgets/          # Reusable Material 3 components (product cards, quantity steppers, badges, states)
    └── screens/
        ├── onboarding/   # Splash, Onboarding, Auth, Profile Setup
        ├── shell/        # Bottom navigation shell
        ├── home/         # Home feed & banners
        ├── catalog/      # Categories & Product Detail
        ├── cart/         # Shopping cart
        ├── checkout/     # Simulated COD checkout
        ├── orders/       # Order History & Order Tracking/Detail
        ├── profile/      # Profile, Saved Addresses, Wishlist, Preferences
        └── notifications/# In-app Notification Center
```

## Tech Stack

- **Framework:** Flutter (Android-first, Material 3)
- **State Management:** `provider`
- **Navigation:** `go_router`
- **Local Storage:** `shared_preferences`
- **Typography:** `google_fonts`
- **Formatting:** `intl` (PKR currency & date formatting)
