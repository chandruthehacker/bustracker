# 🚌 Real-Time Smart Bus Tracking System — Complete Architecture Document

> **Project:** Final Year BSc CS — Production-Quality Flutter + Firebase App  
> **Roles:** Passenger | Driver | Admin  
> **Stack:** Flutter 3.x · Firebase · Google Maps Platform · Riverpod  
> **Author:** Chandru  

---

## Table of Contents

1. [High-Level System Architecture](#1-high-level-system-architecture)
2. [Flutter App Architecture](#2-flutter-app-architecture)
3. [Firebase Architecture](#3-firebase-architecture)
4. [Geo-Location Strategy](#4-geo-location-strategy)
5. [Real-Time Tracking Design](#5-real-time-tracking-design)
6. [Background Alerts System](#6-background-alerts-system)
7. [Authentication Architecture](#7-authentication-architecture)
8. [Map Rendering Strategy](#8-map-rendering-strategy)
9. [API Usage](#9-api-usage)
10. [Security Rules](#10-security-rules)
11. [Cost Optimization Strategies](#11-cost-optimization-strategies)
12. [Performance Optimizations](#12-performance-optimizations)
13. [Scalability Strategy](#13-scalability-strategy)
14. [Suggested Flutter Packages](#14-suggested-flutter-packages)
15. [Suggested Firebase Services](#15-suggested-firebase-services)
16. [CI/CD and Deployment Strategy](#16-cicd-and-deployment-strategy)
17. [Complete Data Models](#17-complete-data-models)
18. [Event Flow Diagrams](#18-event-flow-diagrams)
19. [Recommended Project Folder Structure](#19-recommended-project-folder-structure)
20. [Future Expansion Ideas](#20-future-expansion-ideas)

---

## 1. High-Level System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        FLUTTER CLIENT APPS                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────────┐  │
│  │  Passenger    │  │   Driver     │  │     Admin (Web)          │  │
│  │  (Mobile)     │  │   (Mobile)   │  │   (Flutter Web)          │  │
│  └──────┬───────┘  └──────┬───────┘  └────────────┬─────────────┘  │
│         │                  │                        │                │
└─────────┼──────────────────┼────────────────────────┼───────────────┘
          │                  │                        │
          ▼                  ▼                        ▼
┌─────────────────────────────────────────────────────────────────────┐
│                       FIREBASE BACKEND                              │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌────────────────────┐        │
│  │  Firebase     │  │  Cloud       │  │  Realtime           │       │
│  │  Auth         │  │  Firestore   │  │  Database            │      │
│  │              │  │  (Static)    │  │  (Live GPS)          │       │
│  └──────────────┘  └──────────────┘  └────────────────────┘        │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌────────────────────┐        │
│  │  Cloud        │  │  Firebase    │  │  Firebase           │       │
│  │  Functions    │  │  Messaging   │  │  Storage (future)   │       │
│  │  (Triggers)   │  │  (FCM Push)  │  │                    │       │
│  └──────────────┘  └──────────────┘  └────────────────────┘        │
│                                                                     │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    GOOGLE MAPS PLATFORM                             │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌────────────────────┐        │
│  │  Maps SDK     │  │  Directions  │  │  Places API         │       │
│  │  (Flutter)    │  │  API         │  │  (Autocomplete)     │       │
│  └──────────────┘  └──────────────┘  └────────────────────┘        │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Data Flow Summary

| Flow | Path |
|------|------|
| **Driver GPS → Passengers** | Driver App → RTDB `/liveLocations/{vehicleId}` → Passenger App (listener) |
| **Driver creates route** | Driver App → Directions API → Firestore `routes/` |
| **Passenger searches bus** | Passenger App → Firestore `vehicles/` (geohash query) |
| **Proximity alert fires** | Cloud Function watches RTDB → computes distance → FCM push to passenger |
| **Admin approves driver** | Admin App → Firestore `adminQueue/` → Cloud Function sets custom claims |

---

## 2. Flutter App Architecture

### Architecture Pattern: Feature-First Clean Architecture

```
lib/
├── main.dart                          # App entry point
├── firebase_options.dart              # FlutterFire CLI generated
│
├── core/                              # Shared across all features
│   ├── constants/                     # App-wide & Firebase constants
│   │   ├── app_constants.dart         # Radius defaults, intervals
│   │   └── firebase_constants.dart    # Collection names, RTDB paths
│   ├── errors/                        # Custom exceptions
│   │   └── app_exception.dart         # Typed exception hierarchy
│   ├── theme/                         # Theming
│   │   ├── app_theme.dart             # Material 3 light/dark theme
│   │   └── map_style.dart             # Dark Google Maps style JSON
│   ├── utils/                         # Utilities
│   │   ├── app_router.dart            # GoRouter config + auth redirect
│   │   ├── geo_utils.dart             # Geohash encoding, distance calc
│   │   └── location_point.dart        # Freezed lat/lng model
│   └── widgets/                       # Reusable UI
│       ├── glassmorphic_container.dart # Frosted glass container
│       └── floating_dock.dart         # iOS-style bottom dock nav
│
├── di/                                # Dependency injection
│   └── service_providers.dart         # Riverpod providers for services
│
├── services/                          # Thin wrappers around Firebase SDKs
│   ├── location_service.dart          # Geolocator wrapper + background
│   ├── firestore_service.dart         # Firestore CRUD abstraction
│   ├── realtime_db_service.dart       # RTDB live location pub/sub
│   └── notification_service.dart      # FCM + local notifications
│
└── features/                          # Feature modules (Clean Arch)
    ├── auth/
    │   ├── data/
    │   │   └── datasources/
    │   │       ├── firebase_auth_repository_impl.dart
    │   │       └── mock_auth_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── user.dart          # UserEntity (Freezed)
    │   │   └── repositories/
    │   │       └── auth_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   ├── auth_providers.dart
    │       │   └── auth_controller_provider.dart
    │       └── screens/
    │           ├── smart_login_screen.dart
    │           ├── passenger_registration_screen.dart
    │           └── driver_registration_screen.dart
    │
    ├── driver/
    │   ├── data/
    │   │   └── repositories/
    │   │       └── driver_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── vehicle.dart       # VehicleEntity
    │   │   │   ├── route.dart         # RouteEntity
    │   │   │   └── trip.dart          # TripEntity
    │   │   └── repositories/
    │   │       └── driver_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── driver_providers.dart
    │       └── screens/
    │           ├── driver_main_screen.dart
    │           └── driver_tabs.dart
    │
    ├── passenger/
    │   ├── data/
    │   │   └── repositories/
    │   │       └── passenger_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── alert.dart         # AlertEntity
    │   │   └── repositories/
    │   │       └── passenger_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── passenger_providers.dart
    │       └── screens/
    │           ├── passenger_main_screen.dart
    │           └── passenger_tabs.dart
    │
    └── admin/
        ├── data/
        │   └── repositories/
        │       └── admin_repository_impl.dart
        ├── domain/
        │   ├── entities/
        │   │   └── admin_request.dart # AdminRequestEntity
        │   └── repositories/
        │       └── admin_repository.dart
        └── presentation/
            ├── providers/
            │   └── admin_providers.dart
            └── screens/
                ├── admin_main_screen.dart
                └── admin_tabs.dart
```

### State Management: Riverpod 3.x

| Provider Type | Usage |
|---------------|-------|
| `StreamProvider` | Auth state, live bus locations, Firestore listeners |
| `FutureProvider` | One-shot reads (user profile, route details) |
| `NotifierProvider` | Complex UI state (login flow, trip controls) |
| `Provider` | Service singletons (repos, services) |
| `StateProvider` | Simple UI state (selected tab, search radius) |

### Why Riverpod over BLoC/GetX:

1. **Compile-safe** — no runtime string lookups
2. **Auto-disposal** — providers clean up when no longer watched
3. **Granular rebuilds** — `select()` prevents unnecessary widget rebuilds
4. **Testable** — `ProviderContainer` overrides for unit tests
5. **No BuildContext needed** — services can read providers via `Ref`

---

## 3. Firebase Architecture

### 3.1 Cloud Firestore Schema

Firestore stores **static/semi-static data** — user profiles, vehicle registrations, routes, trip history, alerts.

#### Collection: `users/{uid}`

```
users/
  └── {uid}/
      ├── uid: string
      ├── email: string
      ├── role: "passenger" | "driver" | "admin"
      ├── displayName: string?
      ├── photoUrl: string?
      ├── isActive: boolean (default: true)
      ├── isBanned: boolean (default: false)
      ├── createdAt: timestamp
      ├── updatedAt: timestamp
      │
      │   // Driver-specific
      ├── vehicleId: string?
      ├── licenseNumber: string?
      ├── approvalStatus: "pending" | "approved" | "rejected"
      │
      │   // FCM token for push notifications
      ├── fcmToken: string?
      │
      └── alerts/ (subcollection)
          └── {alertId}/
              ├── alertId: string
              ├── vehicleId: string
              ├── busName: string
              ├── radiusKm: number
              ├── isActive: boolean
              ├── createdAt: timestamp
              └── lastTriggeredAt: timestamp?
```

#### Collection: `vehicles/{vehicleId}`

```
vehicles/
  └── {vehicleId}/
      ├── vehicleId: string
      ├── driverId: string
      ├── busName: string
      ├── busNumber: string (plate number)
      ├── busType: "government" | "tourist" | "private" | "school" | "college" | "staff" | "others"
      ├── busSerialNumber: string?
      ├── seatCapacity: number
      ├── isActive: boolean
      ├── createdAt: timestamp
      │
      │   // Geo-indexed fields (for nearby queries via GeoFlutterFire)
      ├── location: geopoint { latitude, longitude }
      ├── geohash: string (9-char geohash for geo-queries)
      │
      │   // Trip linkage
      ├── currentTripId: string?
      └── currentRouteId: string?
```

#### Collection: `routes/{routeId}`

```
routes/
  └── {routeId}/
      ├── routeId: string
      ├── driverId: string
      ├── vehicleId: string
      ├── name: string ("Home → College" etc.)
      ├── startLocation: { latitude, longitude, address }
      ├── endLocation: { latitude, longitude, address }
      ├── stops: [{ latitude, longitude, address, order }]
      ├── encodedPolyline: string (Google Directions API encoded)
      ├── distanceMeters: number
      ├── durationSeconds: number
      ├── createdAt: timestamp
      └── updatedAt: timestamp
```

#### Collection: `trips/{tripId}`

```
trips/
  └── {tripId}/
      ├── tripId: string
      ├── routeId: string
      ├── vehicleId: string
      ├── driverId: string
      ├── status: "active" | "paused" | "completed"
      ├── startedAt: timestamp
      ├── pausedAt: timestamp?
      ├── resumedAt: timestamp?
      ├── completedAt: timestamp?
      ├── startLocation: { latitude, longitude }
      └── passengerCount: number (optional future metric)
```

#### Collection: `adminQueue/{requestId}`

```
adminQueue/
  └── {requestId}/
      ├── driverId: string
      ├── driverName: string
      ├── email: string
      ├── licenseNumber: string
      ├── vehicleId: string
      ├── status: "pending" | "approved" | "rejected"
      ├── requestedAt: timestamp
      ├── processedAt: timestamp?
      └── processedBy: string? (admin uid)
```

### 3.2 Realtime Database Schema

RTDB handles **high-frequency GPS data** — up to 1 write/second per driver during active trips.

```
{
  "liveLocations": {
    "{vehicleId}": {
      "latitude": 12.9716,
      "longitude": 77.5946,
      "heading": 180.5,
      "speed": 35.2,
      "timestamp": 1709712000000,
      "driverId": "uid_xxx",
      "tripId": "trip_xxx",
      "isActive": true
    }
  }
}
```

### Why split Firestore + RTDB?

| Criteria | Firestore | Realtime DB |
|----------|-----------|-------------|
| **Read pattern** | Complex queries (geo, filters) | Simple key-value reads |
| **Write frequency** | Low (user actions) | High (GPS every 3-5 sec) |
| **Cost** | Per document read/write | Per bandwidth (GB) |
| **Offline** | Full offline cache | Limited offline |
| **Best for** | User profiles, routes, trips | Live GPS coordinates |

For 100 active drivers writing GPS every 5 seconds:
- **Firestore cost:** 100 × 720 writes/hour = 72,000 writes/hour = **$$$**
- **RTDB cost:** ~50KB/hour bandwidth = **pennies**

### 3.3 Cloud Functions (Recommended for Production)

| Function | Trigger | Purpose |
|----------|---------|---------|
| `onDriverApproved` | Firestore `adminQueue/{id}` update | Set custom claims `{role: driver}` on Firebase Auth token |
| `onUserCreated` | Firestore `users/{uid}` create | Set custom claims `{role: xxx}` on the Auth token |
| `proximityAlertCheck` | RTDB `/liveLocations/{vehicleId}` write | Check if bus is within passenger's alert radius → send FCM |
| `cleanupOldTrips` | Scheduled (daily) | Archive completed trips older than 30 days |
| `sendTripNotification` | Firestore `trips/{id}` create | Notify subscribed passengers that a trip started |

> **Note:** For your final-year project, the app can work without Cloud Functions by checking proximity client-side. Cloud Functions are the production-grade approach.

---

## 4. Geo-Location Strategy

### Geohash Design (GeoFlutterFire Plus)

GeoFlutterFire uses **geohash encoding** to enable radius-based queries on Firestore:

```
Latitude:  12.9716
Longitude: 77.5946
   ↓
Geohash: "tdr1wk3e7" (precision 9 = ~5m accuracy)
```

#### How nearby bus queries work:

```
1. Passenger's location → compute geohash
2. GeoFlutterFire generates neighbor geohashes covering the radius
3. Firestore query: WHERE geohash >= "tdr1w" AND geohash <= "tdr1x"
4. Client-side filter: exact Haversine distance check
```

#### Firestore document structure for geo-queries:

```json
{
  "vehicleId": "vehicle_xxx",
  "location": { "latitude": 12.9716, "longitude": 77.5946 },
  "geohash": "tdr1wk3e7",
  "isActive": true
}
```

#### Required composite index:

```
Collection: vehicles
Fields: geohash (ASC), isActive (ASC)
```

### Distance Calculation

For client-side distance filtering, use the Haversine formula:

```dart
double haversineDistance(double lat1, double lon1, double lat2, double lon2) {
  const R = 6371.0; // Earth's radius in km
  final dLat = _toRad(lat2 - lat1);
  final dLon = _toRad(lon2 - lon1);
  final a = sin(dLat/2) * sin(dLat/2) +
            cos(_toRad(lat1)) * cos(_toRad(lat2)) *
            sin(dLon/2) * sin(dLon/2);
  return R * 2 * atan2(sqrt(a), sqrt(1 - a));
}
```

---

## 5. Real-Time Tracking Design

### Driver Side (Publishing)

```
┌─────────────────────────────────────────────────────────┐
│  Driver presses "Start Trip"                             │
│       ↓                                                  │
│  Validate: GPS within 200m of route start                │
│       ↓                                                  │
│  Create trip doc in Firestore (status: "active")         │
│       ↓                                                  │
│  Start GPS stream (Geolocator.getPositionStream)         │
│       ↓                                                  │
│  Every 3-5 seconds:                                      │
│    1. Get position (lat, lng, heading, speed)             │
│    2. Write to RTDB: liveLocations/{vehicleId}           │
│    3. Update Firestore vehicle geohash (throttled 30s)   │
│       ↓                                                  │
│  On "Pause": Stop GPS stream, update trip status         │
│  On "End": Stop stream, complete trip, clear RTDB        │
└─────────────────────────────────────────────────────────┘
```

### Passenger Side (Subscribing)

```
┌─────────────────────────────────────────────────────────┐
│  Passenger opens app → Map screen                        │
│       ↓                                                  │
│  GeoFlutterFire query: vehicles within radius            │
│  (Firestore geohash query for discovery)                 │
│       ↓                                                  │
│  For each nearby active vehicle:                         │
│    Listen to RTDB: liveLocations/{vehicleId}             │
│       ↓                                                  │
│  On RTDB value change:                                   │
│    1. Update marker position on map                      │
│    2. Animate marker movement (interpolation)            │
│    3. Update ETA in bottom panel                         │
│       ↓                                                  │
│  When passenger taps a bus:                               │
│    Show live tracking page with polyline route            │
└─────────────────────────────────────────────────────────┘
```

### GPS Update Frequency Strategy

| Scenario | Interval | Accuracy |
|----------|----------|----------|
| Active driving (speed > 10 km/h) | 3 seconds | High |
| Slow/stopped (speed < 10 km/h) | 10 seconds | Medium |
| Paused trip | No updates | — |
| Background (minimize app) | 15 seconds | Balanced |

### Marker Animation

Instead of teleporting markers, interpolate between positions:

```dart
// Smooth marker movement over 1 second
final startLat = currentMarker.latitude;
final startLng = currentMarker.longitude;
final endLat = newPosition.latitude;
final endLng = newPosition.longitude;

// Linear interpolation per animation frame
lat = startLat + (endLat - startLat) * t;
lng = startLng + (endLng - startLng) * t;
```

---

## 6. Background Alerts System

### Architecture

```
Passenger sets alert:
  "Notify me when Bus X is within 2km"
       ↓
Write to Firestore: users/{uid}/alerts/{alertId}
  { vehicleId, radiusKm: 2, isActive: true }
       ↓
Two approaches:

A) CLIENT-SIDE (for final-year project):
   - Passenger app listens to RTDB liveLocations/{vehicleId}
   - On each update, compute Haversine distance
   - If distance <= radiusKm → show local notification
   - Works only when app is in foreground/background

B) SERVER-SIDE (production):
   - Cloud Function triggers on RTDB write
   - Reads all active alerts for that vehicleId
   - Computes distances
   - Sends FCM push to matching passengers
   - Works even when app is killed
```

### Client-Side Implementation (Recommended for Your Project)

```dart
// In background service:
void checkProximityAlerts(Position driverPos, List<Alert> alerts) {
  for (final alert in alerts) {
    final distance = haversineDistance(
      userLat, userLng,
      driverPos.latitude, driverPos.longitude,
    );
    if (distance <= alert.radiusKm && !alert.alreadyTriggered) {
      showLocalNotification(
        title: '${alert.busName} is nearby!',
        body: 'Bus is ${distance.toStringAsFixed(1)}km away',
      );
      markAlertTriggered(alert.alertId);
    }
  }
}
```

---

## 7. Authentication Architecture

### Smart Login Flow

```
┌──────────────────────────────────────────────────────┐
│                   SMART LOGIN PAGE                    │
│                                                      │
│  ┌─────────────────────────────────┐                 │
│  │  Enter Email                    │                 │
│  │  [________________________]     │                 │
│  │  [    Continue →    ]           │                 │
│  └─────────────┬───────────────────┘                 │
│                │                                     │
│        ┌───────┴───────┐                             │
│        ▼               ▼                             │
│   Email EXISTS    Email NEW                          │
│        │               │                             │
│        ▼               ▼                             │
│  ┌───────────┐  ┌──────────────────┐                 │
│  │ Password   │  │ Choose Role:     │                │
│  │ [_______]  │  │ ○ Passenger      │                │
│  │ [Login →]  │  │ ○ Driver         │                │
│  └───────────┘  └────────┬─────────┘                 │
│                          │                           │
│               ┌──────────┴──────────┐                │
│               ▼                     ▼                │
│    ┌──────────────┐    ┌────────────────────┐        │
│    │  Passenger    │    │  Driver Multi-Step  │       │
│    │  Registration │    │  Registration       │       │
│    │  (1 step)     │    │  (2 steps)          │       │
│    └──────────────┘    └────────────────────┘        │
│                                                      │
│  ─ ─ ─ ─ ─ ─ QUICK DEMO ─ ─ ─ ─ ─ ─                │
│  [👤 Passenger] [🚌 Driver] [⚙️ Admin]              │
└──────────────────────────────────────────────────────┘
```

### Custom Claims Strategy

Firebase Auth **custom claims** enable role-based access in security rules:

```
// Set by Cloud Function when user is created/approved:
auth.token.role = "passenger" | "driver" | "admin"

// Used in Firestore rules:
request.auth.token.role == 'admin'

// Fallback: read role from Firestore document
// (for before custom claims propagate — takes up to 1 hour)
```

### Role-Based Routing

```dart
// After auth, GoRouter redirects based on role:
if (user.role == UserRole.driver) → '/driver-home'
if (user.role == UserRole.admin)  → '/admin-home'
else                               → '/home' (passenger)

// Driver with pending approval → '/pending-approval' screen
if (user.role == UserRole.driver && user.approvalStatus != 'approved')
  → '/pending-approval'
```

---

## 8. Map Rendering Strategy

### Google Maps Flutter Configuration

```dart
GoogleMap(
  mapType: MapType.normal,
  initialCameraPosition: userLocation,
  myLocationEnabled: true,
  myLocationButtonEnabled: false,  // Custom FAB instead
  zoomControlsEnabled: false,      // Clean UI
  compassEnabled: false,
  mapToolbarEnabled: false,
  markers: busMarkers,             // Dynamic from RTDB
  polylines: routePolylines,      // From Directions API
  style: isDark ? darkMapStyle : null,
  onMapCreated: (controller) {
    _mapController = controller;
  },
)
```

### Custom Bus Markers

```dart
// Generate custom marker from Canvas (no asset images needed):
Future<BitmapDescriptor> createBusMarker(Color color, String label) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  // Draw bus icon shape + label
  // Convert to BitmapDescriptor
}
```

### Map Performance Rules

1. **Limit visible markers** — max 50 markers on screen
2. **Cluster markers** at low zoom levels
3. **Throttle camera moves** — debounce 300ms
4. **Use lite mode** for list view map previews
5. **Dispose controller** in `dispose()` method

---

## 9. API Usage

### Google Maps SDK for Flutter
- **Purpose:** Render interactive map
- **Cost:** Free (mobile SDK)

### Google Directions API
- **Purpose:** Get route polyline between stops
- **Usage:** Driver creates route → API returns encoded polyline + distance + duration
- **Endpoint:** `https://maps.googleapis.com/maps/api/directions/json`
- **Cost:** $5 per 1,000 requests

```dart
// Example API call:
final url = 'https://maps.googleapis.com/maps/api/directions/json'
    '?origin=${start.lat},${start.lng}'
    '&destination=${end.lat},${end.lng}'
    '&waypoints=optimize:true|${stops.join('|')}'
    '&key=$API_KEY';
```

### Google Places API
- **Purpose:** Autocomplete for route builder (search locations)
- **Usage:** Driver types "Bangalore Central" → suggestions
- **Endpoint:** `https://maps.googleapis.com/maps/api/place/autocomplete/json`
- **Cost:** $2.83 per 1,000 requests

### Cost Control

| API | Free Tier | Strategy |
|-----|-----------|----------|
| Maps SDK | Free | All mobile usage free |
| Directions | $200/mo credit | Cache routes, don't re-fetch |
| Places | $200/mo credit | Debounce autocomplete (500ms) |

---

## 10. Security Rules

### Firestore Rules (Production-Grade)

```
// Key principles:
1. Default deny-all
2. Role-based access via custom claims + Firestore fallback
3. Drivers can only modify their own data
4. Passengers can only read + manage their own alerts
5. Only admins can approve/ban/delete
6. Data validation on writes (required fields, types)
```

See `firestore.rules` for the complete implementation.

### Realtime Database Rules

```json
{
  "liveLocations": {
    "$vehicleId": {
      ".read": "auth !== null",
      ".write": "auth !== null && auth.uid === newData.child('driverId').val()",
      ".validate": "newData.hasChildren(['latitude','longitude','timestamp','driverId'])"
    }
  }
}
```

Key constraints:
- Only authenticated users can read live locations
- Only the driver who owns the vehicle can write GPS data
- Validation ensures required fields are present

---

## 11. Cost Optimization Strategies

### Firebase Cost Breakdown (Free Tier = Spark Plan)

| Service | Free Limit | Strategy |
|---------|-----------|----------|
| Auth | 10K verifications/mo | More than enough |
| Firestore Reads | 50K/day | Cache aggressively, paginate |
| Firestore Writes | 20K/day | Batch writes, throttle geohash updates |
| RTDB Storage | 1GB | Only store latest location (overwrite) |
| RTDB Bandwidth | 10GB/mo | 3-5 sec intervals, not 1 sec |
| Cloud Functions | 2M invocations/mo | Efficient triggers |
| FCM | Unlimited | Free |

### Optimization Tactics

1. **GPS throttling:** 3-5 sec intervals during active trips (not 1 sec)
2. **Geohash batching:** Update Firestore vehicle geohash every 30 sec (not every GPS tick)
3. **RTDB overwrite:** Write to same key `/liveLocations/{vehicleId}` — no history accumulation
4. **Firestore caching:** Enable offline persistence (default in Flutter SDK)
5. **Listener management:** Remove RTDB listeners when user leaves map screen
6. **Pagination:** Load trips/routes in pages of 20
7. **Index optimization:** Composite indexes for common query patterns
8. **Image-free markers:** Generate bus markers from Canvas, no storage needed

---

## 12. Performance Optimizations

### Flutter Performance

| Area | Optimization |
|------|-------------|
| **Widget rebuilds** | Use `ref.watch().select()` to rebuild only on specific field changes |
| **Map rendering** | `RepaintBoundary` around non-map overlays |
| **List views** | `ListView.builder` with `const` constructors |
| **Animation** | Use `AnimatedContainer` over raw `AnimationController` where possible |
| **Image caching** | `CachedNetworkImage` for any user photos |
| **Memory** | Dispose controllers, cancel streams in `dispose()` |
| **Startup** | Lazy-load features with `autoDispose` providers |

### Firebase Performance

| Area | Optimization |
|------|-------------|
| **Reads** | Use `source: Source.cache` for offline-first |
| **Writes** | `WriteBatch` for multi-doc operations |
| **Listeners** | `snapshots(includeMetadataChanges: false)` |
| **Queries** | Always use indexed fields + `limit()` |
| **RTDB** | Use `onValue` (not `onChildChanged`) for single location nodes |

---

## 13. Scalability Strategy

### Scaling Tiers

| Users | Architecture |
|-------|-------------|
| **1-100** | Current setup (Spark plan, client-side alerts) |
| **100-1,000** | Blaze plan, add Cloud Functions for alerts |
| **1,000-10,000** | Shard RTDB by region, add Cloud Functions cron |
| **10,000+** | Consider backend API (Cloud Run) + RTDB regional sharding |

### RTDB Sharding Strategy (Future)

```
liveLocations_south/   → Vehicles in South India
liveLocations_north/   → Vehicles in North India
liveLocations_west/    → Vehicles in West India
```

### Firestore Collection Group Queries (Future)

For cross-user alert queries in Cloud Functions, use collection group indexes.

---

## 14. Suggested Flutter Packages

| Package | Purpose | Version |
|---------|---------|---------|
| `flutter_riverpod` | State management | ^3.2.1 |
| `go_router` | Declarative routing | ^17.1.0 |
| `google_maps_flutter` | Map widget | ^2.14.2 |
| `geoflutterfire_plus` | Firestore geo-queries | ^0.0.34 |
| `geolocator` | GPS location | ^14.0.2 |
| `firebase_core` | Firebase init | ^4.5.0 |
| `firebase_auth` | Authentication | ^6.2.0 |
| `cloud_firestore` | Database | ^6.1.3 |
| `firebase_database` | Realtime DB | ^12.1.4 |
| `firebase_messaging` | Push notifications | ^16.1.2 |
| `flutter_local_notifications` | Local alerts | ^21.0.0 |
| `flutter_background_service` | Background GPS | ^5.1.0 |
| `freezed_annotation` | Immutable models | ^3.0.0 |
| `json_annotation` | JSON serialization | ^4.11.0 |
| `geocoding` | Address ↔ coordinates | ^3.0.0 (add) |
| `flutter_polyline_points` | Decode polylines | ^2.1.0 (add) |
| `http` | HTTP for APIs | ^1.2.0 (add) |
| `intl` | Date formatting | ^0.19.0 (add) |

---

## 15. Suggested Firebase Services

| Service | Usage |
|---------|-------|
| **Firebase Auth** | Email/password authentication, custom claims |
| **Cloud Firestore** | User profiles, vehicles, routes, trips, alerts, admin queue |
| **Realtime Database** | Live GPS coordinates (high-frequency writes) |
| **Firebase Cloud Messaging** | Push notifications for proximity alerts |
| **Cloud Functions** *(future)* | Triggers for approval, proximity checks, cleanup |
| **Firebase Hosting** *(future)* | Deploy admin web dashboard |
| **Firebase Crashlytics** *(future)* | Crash reporting |
| **Firebase Analytics** *(future)* | Usage analytics |

---

## 16. CI/CD and Deployment Strategy

### Development Workflow

```
main (production)
  └── develop (staging)
       ├── feature/auth-flow
       ├── feature/driver-tracking
       ├── feature/passenger-alerts
       └── feature/admin-dashboard
```

### Build Commands

```bash
# Generate Freezed/JSON models:
dart run build_runner build --delete-conflicting-outputs

# Build APK:
flutter build apk --release

# Build Web (admin dashboard):
flutter build web --release

# Deploy Firebase rules:
firebase deploy --only firestore:rules
firebase deploy --only database

# Deploy Cloud Functions:
firebase deploy --only functions
```

### Testing Strategy

| Level | Tool | Coverage |
|-------|------|----------|
| Unit tests | `flutter_test` | Data models, repositories, services |
| Widget tests | `flutter_test` | Individual screens |
| Integration | `integration_test` | Full flows (login → track → alert) |
| Firebase rules | `@firebase/rules-unit-testing` | Security rules |

---

## 17. Complete Data Models

### UserEntity
```dart
@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String uid,
    required String email,
    required UserRole role,
    String? displayName,
    String? photoUrl,
    @Default(true) bool isActive,
    @Default(false) bool isBanned,
    required DateTime createdAt,
    String? vehicleId,
    String? licenseNumber,
    @Default('pending') String approvalStatus,
    String? fcmToken,
  }) = _UserEntity;
}
```

### VehicleEntity
```dart
@freezed
abstract class VehicleEntity with _$VehicleEntity {
  const factory VehicleEntity({
    required String vehicleId,
    required String busName,
    required String busNumber,
    required String busType,
    required int seatCapacity,
    required String driverId,
    String? busSerialNumber,
    @Default(false) bool isActive,
    LocationPoint? location,
    String? geohash,
    String? currentTripId,
    String? currentRouteId,
    DateTime? createdAt,
  }) = _VehicleEntity;
}
```

### RouteEntity
```dart
@freezed
abstract class RouteEntity with _$RouteEntity {
  const factory RouteEntity({
    required String routeId,
    required String vehicleId,
    required String driverId,
    required String name,
    required LocationPoint startLocation,
    required List<LocationPoint> stops,
    required LocationPoint endLocation,
    required String encodedPolyline,
    required int distanceMeters,
    required int durationSeconds,
    String? startAddress,
    String? endAddress,
    DateTime? createdAt,
  }) = _RouteEntity;
}
```

### TripEntity
```dart
@freezed
abstract class TripEntity with _$TripEntity {
  const factory TripEntity({
    required String tripId,
    required String routeId,
    required String vehicleId,
    required String driverId,
    required String status,       // "active" | "paused" | "completed"
    required DateTime startedAt,
    DateTime? pausedAt,
    DateTime? resumedAt,
    DateTime? completedAt,
    LocationPoint? startLocation,
  }) = _TripEntity;
}
```

### AlertEntity
```dart
@freezed
abstract class AlertEntity with _$AlertEntity {
  const factory AlertEntity({
    required String alertId,
    required String vehicleId,
    required String busName,
    required double radiusKm,
    @Default(true) bool isActive,
    required DateTime createdAt,
    DateTime? lastTriggeredAt,
  }) = _AlertEntity;
}
```

### AdminRequestEntity
```dart
@freezed
abstract class AdminRequestEntity with _$AdminRequestEntity {
  const factory AdminRequestEntity({
    required String requestId,
    required String driverId,
    required String driverName,
    required String email,
    required String licenseNumber,
    required String vehicleId,
    required String status,
    required DateTime requestedAt,
    DateTime? processedAt,
    String? processedBy,
  }) = _AdminRequestEntity;
}
```

---

## 18. Event Flow Diagrams

### Flow 1: Driver Starts Trip

```
Driver App                 Firestore              RTDB              Passenger App
    │                         │                     │                    │
    │─── Create trip doc ────►│                     │                    │
    │    (status: active)     │                     │                    │
    │                         │                     │                    │
    │─── Update vehicle ─────►│                     │                    │
    │    (currentTripId)      │                     │                    │
    │                         │                     │                    │
    │─── GPS tick (3s) ───────┼────────────────────►│                    │
    │    write liveLocation   │                     │                    │
    │                         │                     │───── onValue ─────►│
    │                         │                     │    update marker   │
    │                         │                     │                    │
    │─── GPS tick (30s) ─────►│                     │                    │
    │    update geohash       │                     │                    │
    │                         │  ◄── geo-query ─────┼────────────────────│
    │                         │  return nearby      │                    │
    │                         │                     │                    │
```

### Flow 2: Passenger Sets Proximity Alert

```
Passenger App              Firestore              RTDB              Notification
    │                         │                     │                    │
    │─── Create alert ───────►│                     │                    │
    │    users/{uid}/alerts   │                     │                    │
    │                         │                     │                    │
    │─── Listen RTDB ─────────┼────────────────────►│                    │
    │    liveLocations/{vid}  │                     │                    │
    │                         │                     │                    │
    │    ◄── GPS update ──────┼─────────────────────│                    │
    │    compute distance     │                     │                    │
    │                         │                     │                    │
    │── distance <= radius ───┼─────────────────────┼───────────────────►│
    │   show notification     │                     │   "Bus is nearby!" │
    │                         │                     │                    │
```

### Flow 3: Admin Approves Driver

```
Driver App               Firestore             Admin App
    │                       │                      │
    │── Register ──────────►│                      │
    │   users/ + vehicles/  │                      │
    │   + adminQueue/       │                      │
    │                       │                      │
    │                       │◄──── Read queue ─────│
    │                       │                      │
    │                       │◄─── Approve ─────────│
    │                       │  adminQueue.status    │
    │                       │  = "approved"         │
    │                       │                      │
    │                       │── Update user ────►  │
    │                       │  approvalStatus      │
    │                       │  = "approved"        │
    │                       │  isActive = true     │
    │                       │                      │
    │◄── Auth refresh ──────│                      │
    │   role recognized     │                      │
    │   redirect to driver  │                      │
```

---

## 19. Recommended Project Folder Structure

The complete structure is shown in Section 2 above. Key principles:

1. **Feature-first:** Each role (auth, driver, passenger, admin) is a self-contained module
2. **Clean architecture layers:** `data/` → `domain/` → `presentation/` in each feature
3. **Shared core:** Theme, widgets, utils, constants are feature-agnostic
4. **Services layer:** Thin wrappers isolate Firebase SDK details from features
5. **DI layer:** All providers in one place for easy testing/swapping

---

## 20. Future Expansion Ideas

| Feature | Complexity | Description |
|---------|-----------|-------------|
| **Parcel Tracking** | Medium | Attach parcel IDs to trips, track delivery |
| **Route Optimization** | Medium | Multi-stop optimization using Directions API |
| **Payment Integration** | High | Razorpay/Stripe for ticket purchase |
| **Chat System** | Medium | Driver ↔ Passenger messaging (Firestore subcollections) |
| **Analytics Dashboard** | Medium | Trip history, route heatmaps, usage stats |
| **Multi-language (i18n)** | Low | `flutter_localizations` + ARB files |
| **Accessibility** | Low | Semantic labels, screen reader support |
| **Offline Mode** | Medium | Firestore offline persistence + cached routes |
| **Rating System** | Low | Passengers rate drivers (Firestore subcollection) |
| **ETA Engine** | High | ML-based ETA prediction using historical trip data |
| **Logistics Mode** | High | Fleet management for delivery companies |
| **Voice Alerts** | Low | Text-to-speech for arrival announcements |
| **Dark/Light Auto** | Done ✅ | Already implemented with system theme |

---

## Step-by-Step Mentoring Guide

### If you're building this from scratch, here's the order:

**Phase 1: Foundation (Week 1-2)**
1. Create Flutter project + Firebase project
2. Run `flutterfire configure`
3. Set up folder structure (features/, core/, services/)
4. Implement `AppTheme` (colors, dark mode)
5. Add Riverpod + GoRouter
6. Build the `GlassmorphicContainer` and `FloatingDock` widgets

**Phase 2: Authentication (Week 3)**
7. Create `UserEntity` with Freezed
8. Implement `AuthRepository` interface
9. Build `FirebaseAuthRepositoryImpl`
10. Write Firestore security rules for `users/`
11. Build the Smart Login Screen
12. Build registration screens (passenger + driver multi-step)
13. Implement role-based routing in GoRouter
14. Test with demo accounts

**Phase 3: Driver Features (Week 4-5)**
15. Build route builder UI (Google Places autocomplete)
16. Integrate Directions API for polyline
17. Save routes to Firestore
18. Implement "Start Trip" flow with GPS validation
19. Build GPS streaming to RTDB
20. Implement trip controls (pause/resume/end)

**Phase 4: Passenger Features (Week 5-6)**
21. Implement Google Maps with user location
22. GeoFlutterFire nearby bus query
23. Listen to RTDB for live bus positions
24. Animate bus markers on map
25. Build search feature (bus name, type, number)
26. Build alert system (proximity notifications)
27. Build profile screen

**Phase 5: Admin Features (Week 7)**
28. Build admin dashboard (Flutter Web)
29. Driver approval queue
30. Live map with all buses
31. Suspend/ban functionality

**Phase 6: Polish (Week 8)**
32. Error handling + loading states everywhere
33. Deploy Firestore + RTDB rules
34. Test on real devices
35. Performance profiling
36. Write README + documentation

---

*This architecture is designed to be a solid final-year project while being genuinely production-scalable. Focus on getting the core flows working first (auth + driver tracking + passenger viewing), then layer on extras.*
