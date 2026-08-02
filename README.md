<div align="center">

# 🧭 Atlas

### Field Operations Platform for Merchant Acquisition

*A Flutter-based proof-of-concept that streamlines merchant discovery, routing, acquisition tracking, and merchant database migration.*

<img src="assets/icon/app_icon.png" width="120">

</div>

---

# ✨ Overview

Atlas is a mobile application built to improve the operational workflow of merchant acquisition teams.

Instead of relying on spreadsheets, handwritten notes, and personal knowledge, Atlas centralizes merchant discovery, visit history, routing, and merchant management into a single application.

Originally developed as a **one-week proof-of-concept**, Atlas demonstrates how a simple mobile application can significantly improve operational efficiency for field acquisition officers.

---

# 📱 Features

---

## 📍 Merchant Finder

Discover nearby merchants using **Google Places API**.

### Features

- Nearby merchant discovery
- Search any merchant
- View merchant details
- Direct phone call shortcut
- Direct messaging shortcut
- Edit notes
- Edit contact information
- Add merchant to route
- Mark acquisition status

### Screenshots

<p align="center">
<img src="screenshots/merchant_finder.jpg" width="220"/>
<img src="screenshots/merchant_finder_search.jpg" width="220"/>
<img src="screenshots/merchant_finder_widget_swipe_left.jpg" width="220"/>
<img src="screenshots/merchant_finder_acquired.jpg" width="220"/>
</p>

---

## ➕ Manual Merchant Registration

For newly opened merchants that are not yet available on Google Places.

Instead of manually entering coordinates, Atlas automatically captures the user's GPS location to reduce location errors.

### Required Information

- Merchant Name
- Address
- Phone Number
- Notes

### Screenshot

<p align="center">
<img src="screenshots/add_custom_merchant.jpg" width="240"/>
</p>

---

## 🗺 Route Albums

Route Albums organize merchants into logical field trips.

Merchants inside each album are automatically reordered based on the officer's latest GPS location.

Albums may also be used to divide work among multiple acquisition officers.

### Features

- Area grouping
- Automatic nearest-first sorting
- GPS recalculation
- Officer assignment
- Route optimization

### Screenshots

<p align="center">
<img src="screenshots/route.jpg" width="220"/>
<img src="screenshots/route_extend.jpg" width="220"/>
<img src="screenshots/route_widget_swipe_left.jpg" width="220"/>
<img src="screenshots/route_mark_as_irrelevant.jpg" width="220"/>
</p>

---

## 📚 Acquisition History

Every processed merchant is stored in Firebase.

History can be filtered into:

- ✅ Accepted
- ❌ Rejected
- ⏳ Approached
- 🚫 Irrelevant

Operational notes remain attached to each merchant, preventing duplicate visits while preserving valuable field knowledge.

### Screenshot

<p align="center">
<img src="screenshots/history.jpg" width="240"/>
</p>

---

## 📥 Merchant Data Import

Atlas supports migration from existing merchant databases.

Currently required Excel columns:

| Required |
|----------|
| Store Name |
| Address |

Google Places automatically enriches imported merchants before storing them inside Firebase.

Large imports include:

- Background upload
- Resume after interruption
- Offline persistence
- Upload progress notification

### Screenshot

<p align="center">
<img src="screenshots/data_configuration.jpg" width="240"/>
</p>

---

# 🧠 How Atlas Works

```text
Google Places API
        │
        │ (Only if merchant doesn't exist)
        ▼
 Merchant Discovery
        │
        ▼
 Firebase Firestore
        ▲
        │
 Excel Import
 Manual Entry
 Search
        │
        ▼
 Atlas Mobile App
```

Every merchant discovered through Google Places is cached in Firebase.

Future searches reuse Firebase instead of repeatedly calling Google Places, significantly reducing API costs.

---

# ⚙ Technology Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform mobile development |
| Dart | Programming language |
| Firebase Firestore | Cloud database & synchronization |
| Google Places API | Merchant discovery |
| Geolocator | GPS location services |
| Excel Parsing | Merchant migration |

---

# 💡 Design Decisions

### Google Places

Google maintains one of the world's largest business databases, making it ideal for merchant discovery.

Merchant registration can also be performed manually if preferred.

---

### Firebase Firestore

Firebase provides:

- Real-time synchronization
- Offline persistence
- Shared merchant database
- Automatic updates across devices

---

### Route Albums

Merchants naturally cluster geographically.

Albums allow officers to organize routes efficiently while enabling future workload distribution.

---

### Automatic GPS Capture

Automatically capturing coordinates minimizes human error compared to manual latitude/longitude entry.

---

# 🚀 Future Improvements

- User authentication
- Branch-based permissions
- Manager analytics dashboard
- Contact person import
- Phone number import
- Smarter route optimization
- Batch merchant editing

---

# 📌 Repository Notice

This repository contains a **sanitized proof-of-concept**.

No proprietary merchant data is included.


---
## 🔑 Google Maps API Key

Atlas requires a Google Maps API key to enable merchant discovery and map-related features.

Run the application with:

```bash
flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

Replace `YOUR_GOOGLE_MAPS_API_KEY` with your own API key.

> **Note**
> This repository does **not** include a Google Maps API key for security reasons.

---

## 📦 Prebuilt APK

If you simply want to explore the application without setting up a Google Maps API key, a prebuilt APK is available in the **`apk`** branch.

