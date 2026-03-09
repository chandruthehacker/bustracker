# BUSTRACKER – REAL-TIME BUS LOCATION TRACKING SYSTEM

## FINAL YEAR PROJECT REPORT

---

### Submitted in partial fulfillment of the requirements for the award of the degree of

## BACHELOR OF SCIENCE IN COMPUTER SCIENCE

### Submitted by

**CHANDRU**

### Under the guidance of

**[Guide Name]**

**[Department Name]**

**[College Name]**

**[University Name]**

**[Academic Year 2025–2026]**

---

\newpage

---

## CERTIFICATE

This is to certify that the project report entitled **"BusTracker – Real-Time Bus Location Tracking System"** submitted by **CHANDRU** in partial fulfillment for the award of the degree of **Bachelor of Science in Computer Science** from **[University Name]** is a record of bonafide work carried out under my supervision and guidance.

&nbsp;

| | |
|---|---|
| **Signature of Guide** | **Signature of Head of Department** |
| Name: [Guide Name] | Name: [HOD Name] |
| Designation: [Designation] | Designation: Head of Department |
| Date: _____________ | Date: _____________ |

&nbsp;

**External Examiner**

Signature: _____________

Name: _______________

Date: _______________

---

\newpage

---

## ACKNOWLEDGEMENT

I would like to express my sincere gratitude to all those who have contributed to the successful completion of this project.

First and foremost, I express my deep sense of gratitude to my project guide **[Guide Name]**, for their invaluable guidance, constant encouragement, and constructive suggestions throughout the development of this project.

I am grateful to the **Head of the Department, [HOD Name]**, for providing the necessary infrastructure and support to carry out this project effectively.

I extend my sincere thanks to the **Principal, [Principal Name]**, for the encouragement and opportunity to undertake this project as part of the curriculum.

I also wish to thank all the **faculty members of the Department of Computer Science** who shared their knowledge and provided academic support during this project.

I am thankful to Google for providing the Flutter SDK, Firebase platform, and Google Maps APIs that formed the technological backbone of this application.

Finally, I express my heartfelt gratitude to my **family and friends** for their unwavering support and encouragement throughout this endeavor.

&nbsp;

**CHANDRU**

**[Place]**

**[Date]**

---

\newpage

---

## ABSTRACT

Public transportation systems in India face a persistent challenge: passengers have no reliable way to know where their bus currently is. This lack of information leads to long waiting times, missed connections, and general dissatisfaction with public transit.

This project presents **BusTracker**, a cross-platform mobile application built using **Flutter** and **Firebase** that provides real-time GPS tracking of buses. The system serves three user roles — **Passenger**, **Driver**, and **Administrator** — each with a dedicated interface.

Bus drivers register through the app, create routes using Google Maps, and broadcast their GPS coordinates in real time via Firebase Realtime Database during active trips. Passengers can view nearby buses on an interactive map, search for buses by multiple criteria, track individual buses with live distance and ETA information, and set proximity alerts for notifications when a bus approaches their location. Administrators manage driver approvals, user accounts, and fleet monitoring through a centralized dashboard.

The application follows a **Feature-First Clean Architecture** pattern with **Riverpod** for state management. It uses a dual-database strategy — Firebase Realtime Database for high-frequency GPS streaming and Cloud Firestore for structured data storage. The system was tested on Android devices and emulators, demonstrating reliable real-time tracking with low latency and responsive user interfaces for all roles.

**Keywords:** Real-Time Bus Tracking, Flutter, Firebase, Google Maps, GPS, Clean Architecture, Mobile Application

---

\newpage

---

## TABLE OF CONTENTS

| Chapter | Title | Page |
|---------|-------|------|
| | Certificate | ii |
| | Acknowledgement | iii |
| | Abstract | iv |
| | Table of Contents | v |
| | List of Tables | vi |
| | List of Figures | vii |
| 1 | Introduction | 1 |
| 2 | Literature Survey | 5 |
| 3 | System Analysis | 9 |
| 4 | System Requirements | 13 |
| 5 | System Architecture | 16 |
| 6 | System Design | 19 |
| 7 | Module Description | 25 |
| 8 | Database Design | 31 |
| 9 | Implementation | 36 |
| 10 | Testing | 41 |
| 11 | Results and Screenshots | 46 |
| 12 | Advantages of the System | 50 |
| 13 | Limitations | 52 |
| 14 | Future Enhancements | 54 |
| 15 | Conclusion | 56 |
| 16 | Bibliography | 58 |
| | Appendix A: Glossary | 60 |
| | Appendix B: Abbreviations | 61 |

---

\newpage

---

## LIST OF TABLES

| Table No. | Title | Page |
|-----------|-------|------|
| 2.1 | Comparison of Existing Bus Tracking Systems | 7 |
| 3.1 | Economic Feasibility Analysis | 12 |
| 4.1 | Development Hardware Requirements | 13 |
| 4.2 | End-User Device Requirements | 14 |
| 5.1 | Firestore vs. Realtime Database Comparison | 17 |
| 8.1 | Users Collection Schema | 31 |
| 8.2 | Vehicles Collection Schema | 32 |
| 8.3 | Routes Collection Schema | 33 |
| 8.4 | Trips Collection Schema | 33 |
| 8.5 | AdminQueue Collection Schema | 34 |
| 8.6 | Alerts Subcollection Schema | 35 |
| 8.7 | Firestore Composite Indexes | 35 |
| 10.1 | GeoUtils Distance Calculation Test Results | 41 |
| 10.2 | Geohash Encoding Test Results | 42 |
| 10.3 | Polyline Decoding Test Results | 42 |
| 10.4 | Authentication Integration Test Results | 43 |
| 10.5 | Trip Lifecycle Integration Test Results | 43 |
| 10.6 | Passenger Module Test Cases | 44 |
| 10.7 | Driver Module Test Cases | 45 |
| 10.8 | Admin Module Test Cases | 45 |

---

\newpage

---

## LIST OF FIGURES

| Figure No. | Title | Page |
|------------|-------|------|
| 11.1 | Smart Login Screen — Email Step | 46 |
| 11.2 | Smart Login Screen — Password Step | 46 |
| 11.3 | Role Selection Screen | 46 |
| 11.4 | Driver Registration — Step 1 | 47 |
| 11.5 | Driver Registration — Step 2 | 47 |
| 11.6 | Passenger Registration Screen | 47 |
| 11.7 | Passenger Home — Map View | 47 |
| 11.8 | Bus Search Screen | 48 |
| 11.9 | Live Bus Tracking Screen | 48 |
| 11.10 | Proximity Alerts Screen | 48 |
| 11.11 | View All Buses Screen | 48 |
| 11.12 | Driver Home — Routes Tab | 49 |
| 11.13 | Create Route Screen | 49 |
| 11.14 | Driver Tracking Screen — Active Trip | 49 |
| 11.15 | Driver Profile Screen | 49 |
| 11.16 | Admin Dashboard | 50 |
| 11.17 | Pending Approvals Screen | 50 |
| 11.18 | Admin Users Screen — Drivers Tab | 50 |
| 11.19 | Admin Users Screen — Passengers Tab | 50 |
| 11.20 | Login Success Notification | 51 |
| 11.21 | Bus Proximity Alert Notification | 51 |
| 11.22 | Trip Auto-Complete Notification | 51 |

---

\newpage

---

# CHAPTER 1: INTRODUCTION

## 1.1 Background of Public Transport Systems

Public transportation is the backbone of urban and semi-urban mobility in India. The country operates over 150,000 buses across State Road Transport Undertakings (SRTUs) including major corporations such as KSRTC, BMTC, MTC, APSRTC, and TNSTC. These systems serve billions of passenger trips annually and form the most affordable mode of public transportation for commuters, students, and workers.

Despite their importance, most Indian bus systems operate with minimal technological integration. Passengers at bus stops have no reliable way to know when the next bus will arrive, which route it follows, or whether it has already passed. This creates a basic inefficiency — people spend excessive time waiting, often in harsh weather, without any certainty about their transportation.

The rise of smartphones, GPS technology, and cloud computing has created an opportunity to address this gap. Modern smartphones come equipped with GPS receivers, internet connectivity, and powerful processors — all of which can be used to build tracking solutions that improve the passenger experience.

## 1.2 Problems in Traditional Bus Systems

The traditional bus transportation system suffers from several well-documented problems:

- **Absence of real-time information:** Passengers at bus stops have no way to determine the current location of approaching buses. Fixed timetables, when available, are frequently made inaccurate by traffic conditions, mechanical issues, or operational irregularities. This creates anxiety and uncertainty for commuters who may have time-sensitive commitments such as office hours, exams, or medical appointments.

- **Excessive and unpredictable waiting times:** Studies conducted by the Indian Institute of Technology and the Centre for Science and Environment have documented that urban bus commuters in India spend an average of 15–45 minutes waiting at bus stops. In semi-urban and rural areas, this figure can exceed one hour. When aggregated across millions of daily commuters, this wasted time carries measurable economic and productivity costs.

- **No communication channel:** There is no direct channel between bus operators and passengers. If a bus breaks down, is diverted due to road work, or is cancelled altogether, passengers at downstream stops have no way to receive this information. They simply wait until they eventually give up or find an alternative.

- **Inefficient route management:** Bus drivers navigate predefined routes based on memory and experience. There is no systematic digital mechanism for recording, sharing, or optimizing route information. New drivers must learn routes through on-the-job observation.

- **Lack of administrative oversight:** Transport administrators have limited real-time visibility into fleet operations, vehicle utilization, route adherence, and service punctuality. Monitoring relies on manual processes such as depot logbooks and periodic inspections.

- **Safety concerns:** Passengers, particularly women and elderly users, may feel unsafe waiting at isolated or poorly lit bus stops for extended periods. If passengers could know exactly when a bus is approaching, they could time their walk to the stop and minimize exposure.

- **Shift to private vehicles:** The perceived unreliability of public bus services contributes to growing private vehicle ownership, which in turn worsens urban congestion, air pollution, and infrastructure strain — creating a negative cycle.

## 1.3 Need for Real-Time Tracking

Several factors converge to make real-time bus tracking both feasible and necessary:

**Technological readiness:** India has over 750 million smartphone users as of 2025, with mobile internet penetration exceeding 60%. Cloud platforms like Firebase offer serverless infrastructure with free tiers sufficient for pilot deployments.

**User expectations:** The success of ride-hailing apps like Ola and Uber has set a baseline expectation among Indian commuters for real-time vehicle tracking and arrival estimates. Passengers now expect similar transparency from public buses.

**Government initiatives:** India's Smart Cities Mission and National Urban Transport Policy encourage the adoption of Intelligent Transport Systems (ITS) including real-time passenger information systems.

**Environmental imperative:** By making public buses more reliable through real-time tracking, the system can encourage people to choose buses over private vehicles, reducing carbon emissions and congestion.

## 1.4 Objectives of the Project

The primary objectives of this project are:

1. To develop a cross-platform mobile application using Flutter that provides real-time bus location tracking for Android and iOS devices from a single codebase.
2. To implement GPS-based live location broadcasting from bus drivers using Firebase Realtime Database.
3. To provide an interactive Google Maps interface that allows passengers to view nearby buses, search for specific buses, and track individual buses with distance, ETA, speed, and heading information.
4. To design a proximity alert system that notifies passengers when a tracked bus approaches their area.
5. To build a route management system enabling drivers to create and manage routes using Google Maps Directions API with support for intermediate stops.
6. To implement role-based authentication using Firebase Authentication for Passengers, Drivers, and Administrators with a driver approval workflow.
7. To build an administrative module for fleet monitoring, driver approvals, and user account management.
8. To follow software engineering best practices including Clean Architecture, state management with Riverpod, and database security rules.

## 1.5 Scope of the Project

**In Scope:**
- Real-time GPS location broadcasting by authenticated bus drivers
- Live bus tracking on an interactive Google Map for passengers
- Multi-criteria bus search (name, number, type, city, state, route)
- Configurable proximity alert notifications
- Route creation with Google Maps Directions API
- Trip lifecycle management (start, pause, resume, end, auto-complete)
- Role-based authentication and authorization
- Admin dashboard with approval workflow and user management
- Android platform deployment and testing

**Out of Scope:**
- iOS App Store deployment (code is cross-platform ready but not published)
- Web deployment
- Integration with government transport systems
- Payment or ticketing systems
- AI-based arrival prediction (proposed as future enhancement)
- Multi-language support
- Offline mode for passengers

---

\newpage

---

# CHAPTER 2: LITERATURE SURVEY

## 2.1 Existing Bus Tracking Systems

Several existing systems address real-time bus tracking to varying degrees. This section provides an overview of the major ones and compares them with the proposed BusTracker system.

**Google Maps Transit** provides public transit information in many cities worldwide, including select Indian metros. However, it relies on transit agencies providing GTFS (General Transit Feed Specification) data feeds, which many Indian SRTUs do not support. Real-time vehicle positions are only available where agencies actively publish GTFS-Realtime feeds.

**Chalo** is an Indian startup that provides live bus tracking in select Indian cities. It shows real-time bus positions, ETA at stops, and pass management. However, Chalo requires dedicated GPS hardware installed on buses, making it cost-prohibitive for smaller operators, and coverage is limited to cities with commercial partnerships.

**Moovit** is a global transit application aggregating data from over 3,400 transit agencies across 112 countries. It combines official timetable data with crowdsourced real-time updates. Its presence in Indian semi-urban and rural areas is minimal, and effectiveness depends on user community density.

**BMTC Tummoc** is a Bangalore-specific application for tracking BMTC buses using GPS devices installed on buses. While effective within its domain, it is city-specific and not generalizable to other operators without significant infrastructure investment.

### Comparison with Proposed System

| Feature | Google Maps | Chalo | Moovit | BusTracker (Proposed) |
|---------|------------|-------|--------|----------------------|
| Real-Time GPS | Limited | Yes | Crowdsourced | Yes (Driver GPS) |
| Hardware Required | GTFS Feed | Dedicated GPS | None | Smartphone only |
| Coverage Model | Agency Partnership | Commercial | Crowdsourced | Self-hosted |
| Cost to Operator | High | High | Free | Free (Firebase free tier) |
| Route Management | No | No | No | Yes (built-in) |
| Proximity Alerts | No | Limited | Yes | Yes (configurable) |
| Admin Dashboard | No | No | No | Yes |
| Multi-Role Support | No | Driver only | No | Passenger, Driver, Admin |

**Table 2.1:** Comparison of Existing Bus Tracking Systems

## 2.2 Intelligent Transport Systems

Intelligent Transport Systems (ITS) apply information and communication technologies to transportation. Two key components relevant to this project are:

**Automatic Vehicle Location (AVL)** systems use GPS to determine and transmit vehicle positions. Modern GPS receivers in smartphones provide accuracy of 3–5 meters under open-sky conditions. BusTracker implements AVL through the smartphone's GPS receiver using the Geolocator package.

**Real-Time Passenger Information Systems (RTPIS)** provide passengers with dynamic information about vehicle arrival times and delays. BusTracker implements a simplified RTPIS by computing distance using the Haversine formula and ETA based on the bus's current speed.

**Cloud-Based ITS:** Traditional ITS required significant on-premises infrastructure. Firebase and similar cloud platforms have dramatically reduced this barrier. Firebase's Realtime Database uses WebSocket-based sync with sub-second latency — ideal for live GPS streaming. Cloud Firestore provides scalable document storage with real-time listeners and offline support.

**Geohash spatial indexing** is used in BusTracker to enable efficient proximity queries in Firestore. Geohash is a hierarchical spatial data structure that encodes geographic coordinates into alphanumeric strings, allowing range queries on a single indexed field. BusTracker uses 9-character precision, providing cell dimensions of approximately 4.77m × 4.77m.

## 2.3 Review of Related Research Papers

**Singhal and Shukla (2012)** proposed an early real-time bus tracking system using GPS modules connected to microcontrollers, transmitting location data via GSM/GPRS to a central server displayed on Google Maps. While pioneering, this approach required dedicated hardware on each bus, making it expensive. BusTracker eliminates this by using the driver's smartphone, which already contains GPS and cellular connectivity.

**Sujatha and Malleswari (2019)** presented an IoT-based bus management system using Raspberry Pi with GPS and GSM modules. Their work highlighted the challenge of maintaining dedicated hardware across a fleet. BusTracker adopts a software-only approach, leveraging Firebase's WebSocket synchronization to achieve comparable performance without IoT hardware.

**Zhang, Li, and Liu (2016)** described a system using 4G-connected Android tablets on buses for GPS transmission. Their research demonstrated that consumer mobile devices could serve as effective AVL terminals — a concept that BusTracker extends using the driver's personal smartphone.

**Ferris, Watkins, and Borning (2010)** analyzed the OneBusAway system in Seattle and found that access to real-time transit information reduced perceived wait times by 30% and actual wait times by 2 minutes on average. This research provides empirical motivation for the BusTracker project.

**Chatterjee and Byun (2017)** evaluated Firebase Realtime Database's performance for mobile applications requiring real-time sync, reporting average write-to-read latency of 200–500 milliseconds. These findings validate Firebase's suitability for GPS tracking where sub-second latency is desirable.

---

\newpage

---

# CHAPTER 3: SYSTEM ANALYSIS

## 3.1 Existing System

The existing system for bus tracking in most Indian cities operates on a manual, information-scarce model. Transport corporations publish printed timetables that assume ideal conditions and quickly become inaccurate. Passengers rely on asking fellow commuters or depot staff about bus timings — a process that is unreliable at best. Some bus stops display static route maps with no real-time information, and phone-based customer service lines offer little beyond the same static timetables. On the driver side, there is no systematic tracking — fleet managers have no visibility into vehicle positions, route adherence, or operational status.

## 3.2 Problems in Existing System

The core problems can be summarized as follows:

- **No real-time visibility:** Passengers cannot see where buses are, leading to excessive wait times.
- **Inaccurate timetables:** Published schedules become unreliable due to traffic, weather, and mechanical failures.
- **No digital communication:** There is no way to inform passengers about delays, cancellations, or diversions.
- **No route management tools:** Drivers have no digital tools for recording or managing their routes.
- **No fleet monitoring:** Administrators cannot track vehicles or analyze service quality in real time.
- **No proximity notifications:** Passengers cannot be alerted when a bus is approaching their stop.
- **No driver verification:** There is no systematic approval workflow for onboarding new drivers.

## 3.3 Proposed System

The proposed BusTracker system addresses these problems through a mobile-first, cloud-native approach with three distinct user roles:

**Passenger:** Can view nearby buses on a map, search for buses by name, number, type, city, or route, track individual buses with live GPS data, set proximity alerts, and manage their profile.

**Driver:** Can create and manage bus routes using Google Maps, start and manage trips while broadcasting GPS location, and manage vehicle and profile details. A new driver must be approved by an administrator before accessing driver features.

**Administrator:** Can view system-wide statistics on a dashboard, approve or reject driver registrations, manage user accounts (suspend, ban, unsuspend, unban), and monitor the vehicle fleet.

The system uses a **dual-database strategy** where Firebase Realtime Database handles high-frequency GPS updates (optimized for real-time streaming) and Cloud Firestore handles structured data like user profiles, vehicles, routes, and trips (optimized for complex queries and offline support). Google Maps SDK provides the interactive map interface, and the Directions API enables route creation.

## 3.4 Advantages of Proposed System

The proposed system offers several key advantages over the existing manual approach:

- **Real-time tracking** with live GPS positions and low-latency updates, giving passengers accurate information about bus locations.
- **No special hardware** is needed — the driver's existing smartphone serves as the GPS transmitter, eliminating hardware procurement costs.
- **Cross-platform development** with Flutter allows a single codebase to target both Android and iOS.
- **Serverless backend** through Firebase means there is no server infrastructure to provision, maintain, or scale.
- **Proximity alerts** allow passengers to be notified when a specific bus is approaching their location, so they can time their arrival at the stop.
- **Integrated route management** with Google Maps lets drivers create detailed routes with stops, polylines, and distance/duration estimates.
- **Administrative oversight** provides a centralized dashboard with driver approval workflows and user management.
- **Security** is ensured through Firebase Authentication for identity, Firestore security rules for data access, and RTDB validation rules for data integrity.

## 3.5 Feasibility Study

### 3.5.1 Technical Feasibility

The system is technically feasible. Flutter is a production-grade framework used by major applications such as Google Pay and BMW. Firebase is a Google-backed platform with a 99.95% uptime SLA. Modern smartphone GPS receivers provide accuracy of 3–15 meters, which is more than sufficient for bus tracking. India's 4G/5G network coverage exceeds 95% of urban areas, and the data requirement is minimal (approximately 1–2 KB per GPS update). All technologies used — Flutter, Firebase, and Google Maps APIs — are well-documented with extensive community support.

### 3.5.2 Economic Feasibility

| Component | Cost | Notes |
|-----------|------|-------|
| Flutter SDK | Free | Open-source (BSD license) |
| Firebase Spark Plan | Free | 1 GB RTDB, 1 GB Firestore, 50K reads/day |
| Google Maps API | Free tier | $200/month credit covers typical usage |
| Android Studio | Free | Official IDE |
| Development Hardware | Existing | Personal laptop and smartphone |
| Google Play Store | $25 (one-time) | Developer account registration |
| **Total Initial Cost** | **$25** | Negligible for prototype deployment |

**Table 3.1:** Economic Feasibility Analysis

### 3.5.3 Operational Feasibility

The application requires no training for passengers — the interface follows Google Maps conventions that smartphone users are already familiar with. Drivers need only minimal orientation: register, wait for approval, create a route, and start/stop trips. The GPS broadcasting runs automatically in the background. Administrators use a self-explanatory dashboard. Since the system is entirely cloud-hosted on Firebase, there is no server infrastructure to manage.

---

\newpage

---

# CHAPTER 4: SYSTEM REQUIREMENTS

## 4.1 Hardware Requirements

### 4.1.1 Development Hardware

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| Processor | Intel Core i5 / AMD Ryzen 5 | Intel Core i7 / AMD Ryzen 7 |
| RAM | 8 GB | 16 GB |
| Storage | 20 GB free (SDK + emulator) | SSD with 50 GB free |
| Display | 1366 × 768 | 1920 × 1080 |
| Internet | 5 Mbps broadband | 10+ Mbps broadband |

**Table 4.1:** Development Hardware Requirements

### 4.1.2 End-User Device Requirements

| Component | Passenger Device | Driver Device |
|-----------|-----------------|---------------|
| Platform | Android 6.0+ (API 23) | Android 6.0+ (API 23) |
| RAM | 2 GB minimum | 3 GB minimum |
| Storage | 100 MB free | 100 MB free |
| GPS | Not required | Required (location broadcasting) |
| Internet | 3G/4G/Wi-Fi | 4G (stable connection preferred) |

**Table 4.2:** End-User Device Requirements

## 4.2 Software Requirements

The project was developed using the following software:

- **Flutter SDK 3.41.2** — Cross-platform UI framework for building the mobile application
- **Dart SDK 3.11.0** — Programming language used with Flutter
- **Android Studio (Latest)** — IDE and Android SDK management
- **Android SDK API Level 36** — Target Android build tools
- **JDK 17** — Required for the Android Gradle build system
- **Git** — Version control
- **VS Code** — Alternative code editor used during development

### Key Runtime Dependencies

The application relies on the following major packages (all open-source with MIT or BSD licenses):

- **flutter_riverpod 3.2.1** — Reactive state management
- **go_router 17.1.0** — Declarative navigation and routing
- **google_maps_flutter 2.14.2** — Interactive Google Maps rendering
- **geolocator 14.0.2** — GPS position acquisition
- **firebase_core, firebase_auth, cloud_firestore, firebase_database, firebase_messaging** — Firebase platform integration
- **flutter_local_notifications 21.0.0** — Local push notification display
- **flutter_background_service 5.1.0** — Background GPS broadcasting on Android
- **freezed_annotation 3.0.0** — Immutable data class code generation

## 4.3 Development Tools

Development tools used in the project include the Firebase Console for project management and database configuration, Google Cloud Console for Maps API key management, Android Emulator for testing on virtual devices, ADB for device deployment and log capture, and the Firebase CLI for deploying security rules.

## 4.4 Technology Stack

### Flutter (Frontend)

Flutter is an open-source UI toolkit created by Google for building cross-platform applications from a single codebase. It uses the Dart programming language and renders UI through its own high-performance engine, bypassing native UI components for pixel-perfect consistency. Key advantages include a single codebase for Android and iOS, a widget-based architecture that enables composition of complex UIs, hot reload for rapid development, and native compilation for smooth 60fps performance.

### Firebase (Backend)

Firebase is a Backend-as-a-Service (BaaS) platform by Google. The project uses four Firebase services: Firebase Authentication for managing user identity with email/password sign-in, Cloud Firestore as a NoSQL document database for structured data, Firebase Realtime Database as a JSON-tree database optimized for low-latency real-time operations, and Firebase Cloud Messaging for push notification delivery.

### Google Maps Platform

The project uses the Maps SDK for rendering interactive maps with markers, polylines, and custom styling, the Directions API for computing routes with distance and duration, the Places Autocomplete API for real-time place search suggestions, and the Geocoding API for converting coordinates to human-readable addresses.

---

\newpage

---

# CHAPTER 5: SYSTEM ARCHITECTURE

## 5.1 Overall Architecture

The BusTracker system follows a **Feature-First Clean Architecture** pattern. Code is organized by business features (Auth, Driver, Passenger, Admin) rather than technical layers. Each feature module contains its own domain, data, and presentation layers, keeping related code together and reducing coupling between modules.

The architecture can be understood as four tiers:

**Tier 1 – Presentation Layer:** Contains all user-facing screens, widgets, and navigation logic. Screens are organized within feature modules and connected through GoRouter with authentication-based redirects.

**Tier 2 – State Management Layer:** Riverpod providers act as the bridge between UI and business logic. The provider system includes service singletons, real-time data streams (auth state, GPS, Firestore listeners), one-shot readers (vehicle details, route data), and interactive state notifiers (trip controls, search filters, alerts).

**Tier 3 – Domain/Data Layer:** Contains business entities (immutable data classes generated by Freezed), abstract repository interfaces, and concrete Firebase-backed implementations. The abstraction ensures the presentation layer has no direct dependency on Firebase.

**Tier 4 – Cloud Services Layer:** Comprises Firebase Authentication, Cloud Firestore, Realtime Database, and Cloud Messaging, accessed through dedicated service classes.

> **[DIAGRAM: System Architecture — 4-Tier Block Diagram]**

## 5.2 Client-Server Model

The application operates on a **client-heavy, serverless** model. All application logic resides on the client device, including UI rendering, GPS position acquisition, map rendering with polyline drawing, Haversine distance calculations, ETA computation, alert monitoring with polling, and local push notification generation. Firebase serves as a managed data store and authentication provider — there is no custom server-side code, no cloud functions, and no dedicated backend server.

This approach has important implications. On the positive side, it eliminates server maintenance, reduces operational costs, and simplifies deployment. On the other hand, it means that all computational work happens on the user's phone, and the security rules at the Firebase level become the sole enforcement mechanism for data access control.

Communication between the Flutter client and Firebase follows two distinct patterns:

1. **Request-Response (Firestore):** For structured data operations like creating users, saving routes, and managing trips, the client sends write requests to Firestore. Each request is validated against security rules before being accepted. Read operations can be one-shot (a single fetch returning a Future) or continuous (a Stream that emits updates whenever the underlying data changes).

2. **Persistent WebSocket (Realtime Database):** For live GPS streaming, the client maintains a persistent WebSocket connection to Firebase Realtime Database. When a driver writes a location update, it propagates to all connected listeners (passengers tracking that bus) within 200–500 milliseconds. This persistent connection model is key to achieving the near-real-time tracking experience.

## 5.3 Dual-Database Strategy

A key architectural decision is the use of two Firebase databases for different workloads:

| Characteristic | Cloud Firestore | Realtime Database |
|----------------|----------------|-------------------|
| Data Model | Document-collection | JSON tree |
| Query Support | Rich (compound queries, indexes) | Basic (orderBy, equalTo) |
| Write Latency | 100–300 ms | 50–150 ms |
| Pricing Model | Per operation | Per bandwidth + storage |
| **Used For** | Users, vehicles, routes, trips, admin queue | Live GPS positions |

**Table 5.1:** Firestore vs. Realtime Database Comparison

**Firestore** handles all structured, queryable data — user profiles, vehicle records, route definitions, trip histories, and administrative data. **Realtime Database** handles only live GPS positions because writes are faster and cheaper, the WebSocket sync model provides the lowest latency, and the data structure is simple (a single node per vehicle overwritten periodically).

## 5.4 Real-Time Data Streaming

The GPS streaming pipeline is the core technical component of the system. When a driver starts a trip, the app begins a GPS position stream that triggers two operations per update:

1. **RTDB Write (every update):** The vehicle's node at `/liveLocations/{vehicleId}` is overwritten with the new position data — latitude, longitude, heading, speed, timestamp, and metadata.

2. **Firestore Geohash Update (throttled):** The vehicle's geohash field is updated periodically for spatial indexing. This throttling reduces Firestore write costs while maintaining adequate spatial accuracy for nearby-bus queries.

On the passenger side, there are two consumption mechanisms. For **nearby bus discovery**, the app queries Firestore's vehicles collection for active vehicles within a geohash range, applying client-side Haversine distance filtering for accuracy. For **individual bus tracking**, the app listens directly to the vehicle's Realtime Database node, receiving the highest-frequency updates for responsive marker movement and ETA calculation.

The GPS stream also includes auto-completion logic: each update calculates the distance from the current position to the route's end location, and if the bus is within 200 meters of the destination, the trip automatically completes with a local notification to the driver.

---

\newpage

---

# CHAPTER 6: SYSTEM DESIGN

## 6.1 Data Flow Diagram (DFD)

### 6.1.1 Context Diagram (Level 0)

The context diagram shows BusTracker as a single process interacting with three external entities — Passenger, Driver, and Administrator. Passengers send location and search queries and receive bus locations. Drivers send GPS location data and receive trip confirmations. Administrators send commands and receive system reports.

> **[DIAGRAM: Level 0 DFD — Context Diagram]**

### 6.1.2 Level 1 DFD

The Level 1 DFD decomposes the system into five major processes:

**Process 1.0 — Authentication:**
This process accepts user credentials (email and password) as input and produces an authenticated session along with the user profile. It interacts with Data Store D1 (users collection) to verify existing accounts and store new registrations. For driver registrations, it also writes to D5 (vehicles collection) and D6 (adminQueue collection).

**Process 2.0 — Route Management:**
This process accepts the start location, intermediate stops, and end location from drivers. It calls the Google Directions API to compute the optimal route with encoded polyline, distance, and duration. The resulting route is stored in Data Store D2 (routes collection). Drivers can also retrieve, edit, and delete their stored routes.

**Process 3.0 — Trip Management:**
This process manages the complete trip lifecycle. It receives a route selection and GPS stream from the driver, validates the start conditions, creates trip records in D3 (trips collection), and publishes live location data to D4 (liveLocations in RTDB). It also updates vehicle status in D5. This process handles trip state transitions: starting, pausing, resuming, ending, and auto-completing.

**Process 4.0 — Passenger Services:**
This process handles all passenger-facing operations. Inputs include the user's GPS location, search criteria, and alert settings. It queries D5 for nearby active vehicles using geohash-based spatial filtering, queries D2 for route-based searches, subscribes to D4 for real-time bus tracking, and manages alerts stored in a subcollection under D1.

**Process 5.0 — Administration:**
This process handles administrative commands including approve, reject, suspend, ban, unsuspend, and unban operations. It reads from D6 for pending approval requests and updates D1 and D6 when actions are taken. It also aggregates data from D1, D3, D5, and D6 to produce dashboard statistics.

> **[DIAGRAM: Level 1 DFD]**

### 6.1.3 Level 2 DFD — Trip Management

The Trip Management process (3.0) decomposes into four sub-processes:

**Process 3.1 — Start Trip:** Accepts routeId, vehicleId, and the driver's current GPS position as input. It first verifies that no active trip exists for the driver. Then it retrieves the route from D2 and calculates the Haversine distance between the driver's position and the route's start location. If the driver is within 200 meters, a new trip document is created in D3 and the vehicle status is updated in D5.

**Process 3.2 — Publish Location:** Receives the continuous GPS position stream during an active trip. Each position is written to D4 (RTDB). Periodically (throttled to reduce costs), the vehicle's geohash field is updated in D5 for spatial queries by passengers.

**Process 3.3 — Pause/Resume Trip:** Accepts trip control commands from the driver. Pausing a trip updates the trip status in D3 and suspends the GPS stream. Resuming reverses both actions.

**Process 3.4 — End Trip:** Triggered either by the driver manually or automatically when the bus comes within 200 meters of the route's end location. It marks the trip as completed in D3, clears the vehicle's active status in D5, and removes the vehicle's location node from D4.

> **[DIAGRAM: Level 2 DFD — Trip Management]**

## 6.2 Use Case Diagram

The system has four actors: Passenger, Driver, Administrator, and System (for automatic actions).

**Passenger use cases** include: view nearby buses on map, search buses by multiple criteria, track an individual bus in real time, set proximity alerts, view route details, and manage profile.

**Driver use cases** include:
- UC8: Register with Vehicle Details
- UC9: Create Route (using Google Maps with Places search and long-press)
- UC10: Start Trip (with proximity validation)
- UC11: Pause / Resume Trip
- UC12: End Trip
- UC13: Manage Vehicle Details
- UC14: View Trip History

**Administrator use cases** include:
- UC15: View Dashboard Statistics
- UC16: Approve / Reject Driver Registration
- UC17: Suspend / Unsuspend User
- UC18: Ban / Unban User
- UC19: Monitor Fleet

**System use cases** (automatic, no human actor) include:
- UC20: Auto-Complete Trip (when bus reaches route destination)
- UC21: Fire Proximity Alert Notification (when bus enters alert radius)
- UC22: Repair Mismatched Approval Statuses (data consistency check)

Key relationships between use cases: UC10 «includes» UC11 (a trip must exist before it can be paused). UC8 «extends» UC16 (driver registration triggers the approval workflow). UC6 «includes» UC3 (route details are shown as part of the tracking screen).

> **[DIAGRAM: Use Case Diagram]**

## 6.3 Sequence Diagrams

### 6.3.1 Driver Trip Start Sequence

The trip start sequence involves the following interactions: The driver selects a route and taps "Start Trip." The TripController requests the current GPS position from the LocationService. It then calls the DriverRepository, which first checks that no active trip exists, fetches the route from Firestore, and validates that the driver's position is within 200 meters of the route's start location. If all checks pass, the repository creates a trip document and updates the vehicle status in Firestore. The TripController then initiates a GPS position stream, and for each update, writes the location to RTDB. On every update, it also checks the distance to the route's end — if within 200 meters, the trip is auto-completed with a notification to the driver.

> **[DIAGRAM: Sequence Diagram — Trip Start]**

### 6.3.2 Passenger Bus Tracking Sequence

When a passenger taps a bus marker, the app fetches vehicle details and the associated route from Firestore, draws the route polyline on the map, and subscribes to the vehicle's Realtime Database node. As GPS updates stream in, the app updates the bus marker position, calculates Haversine distance and ETA, determines the heading direction (approaching or moving away), and refreshes the display.

> **[DIAGRAM: Sequence Diagram — Bus Tracking]**

## 6.4 Class Diagram

The system uses six primary entity classes:

- **UserEntity** — Stores user identity including UID, email, role (passenger/driver/admin), display name, active status, ban status, approval status, and optional driver fields (vehicleId, licenseNumber).
- **VehicleEntity** — Stores vehicle details including bus name, number, type, seat capacity, driver ID, active status, location coordinates, geohash, and current trip/route references.
- **RouteEntity** — Stores route information including start/end locations, intermediate stops, encoded polyline, distance, and duration.
- **TripEntity** — Stores trip lifecycle data including route/vehicle/driver references, status (active/paused/completed), and timestamps.
- **AlertEntity** — Stores proximity alert settings including target vehicle, radius, and active status.
- **AdminRequest** — Stores driver registration requests with driver details, bus information, and approval status.

Each entity class is implemented using Freezed for immutability and value equality. Four repository interfaces (AuthRepository, DriverRepository, PassengerRepository, AdminRepository) define the data access contracts, with Firebase-backed implementations.

> **[DIAGRAM: Class Diagram]**

## 6.5 Activity Diagrams

### 6.5.1 Driver Registration Activity

The driver registration flow begins with the user entering their email on the login screen. The system checks whether the email exists — if yes, the user proceeds to the password step for login. If not, the user selects a role. Selecting "Passenger" leads to a simple registration form. Selecting "Driver" leads to a two-step registration: Step 1 collects personal details (name, license, password) and Step 2 collects bus details (name, number, type, capacity). Upon submission, the system creates a Firebase Auth account, a user document with pending approval status, a vehicle document, and an admin queue entry. The driver is redirected to a pending approval screen and waits for an administrator's decision.

> **[DIAGRAM: Activity Diagram — Driver Registration]**

### 6.5.2 Passenger Bus Tracking Activity

The passenger flow begins with opening the app and logging in. On the home screen, the app requests location permission, fetches the user's GPS position, queries nearby active buses from Firestore, and displays bus markers on the map. When the user taps a bus marker, the tracking screen opens — it fetches vehicle and route details, draws the route polyline, and subscribes to real-time GPS updates from RTDB. The app continuously updates the bus marker, calculates distance and ETA, displays speed and heading, and checks the proximity alert radius for notifications.

> **[DIAGRAM: Activity Diagram — Bus Tracking]**

---

\newpage

---

# CHAPTER 7: MODULE DESCRIPTION

## 7.1 Authentication Module

The Authentication Module manages user identity across the entire application. It uses Firebase Authentication for credential management (email/password sign-in, session handling) and Cloud Firestore for storing extended user profile data including role, approval status, and vehicle associations. The module supports three user roles — Passenger, Driver, and Administrator — each with a distinct registration flow and post-authentication routing.

**Smart Login Flow:** The login experience follows a modern email-first approach, similar to Google's own sign-in flow. The process works in two stages:

- **Stage 1 — Email Entry:** The user enters their email address. The system performs a two-part existence check: first, it queries Firestore's users collection for a matching email, and second, it probes Firebase Auth by attempting a sign-in with a dummy password and analyzing the resulting error code. If the email exists, the user proceeds to the password step. If not, the user is directed to role selection for registration.

- **Stage 2a — Password (Existing User):** The password screen displays the verified email and a password field. Upon successful authentication, the system reads the user's Firestore document to determine their role and redirects accordingly — passengers go to the home screen, approved drivers to the driver home, pending drivers to the approval waiting screen, and administrators to the admin dashboard.

- **Stage 2b — Role Selection (New User):** New users choose their role. Selecting "Passenger" navigates to a simple registration screen. Selecting "Driver" navigates to a two-step registration wizard.

**Driver Registration and Approval:** Driver registration collects personal details (name, license number, password) in Step 1 and bus details (bus name, license plate, type, seat capacity) in Step 2. Upon submission, the system creates three Firestore documents in sequence — a user record with pending approval status, a vehicle record, and an admin queue entry for the approval workflow. The driver is redirected to a pending approval screen where they wait for an administrator's decision.

**Security:** All password storage is managed by Firebase Authentication using bcrypt hashing. Firestore security rules validate that users can only read and write documents they are authorized to access. The sign-out method follows a defensive pattern: it disables the Firestore network connection before signing out and re-enables it afterward. This prevents "PERMISSION_DENIED" errors that would otherwise occur from active Firestore listeners during the brief window between the user signing out and the listeners being torn down.

**Demo Login:** For testing and demonstration purposes, three pre-configured accounts are available — a demo passenger, a demo driver, and a demo admin — each accessible through quick-login buttons on the login screen.

**Login Notification:** Upon successful login or registration, the system sends a local push notification confirming the login and displays a welcome message with role-specific information about available features.

## 7.2 Driver Tracking Module

The Driver Tracking Module handles route management, trip lifecycle control, and real-time GPS broadcasting.

**Route Management:** Drivers create routes through a dedicated Google Maps-based route builder screen. The route creation flow works as follows:

1. The driver sets the start location by either searching through Google Places Autocomplete or by long-pressing on the map to select a point.
2. Intermediate stops can be optionally added — up to 23 waypoints, which is the Google Directions API limit.
3. The driver sets the end location using the same selection methods.
4. The system calls the Google Directions API to compute the route.
5. Up to 3 alternative routes are displayed as colored polylines on the map. The driver selects the preferred one.
6. The route is saved to Firestore with the encoded polyline, total distance in meters, and estimated duration in seconds.

Existing routes are displayed as expandable cards in the driver's route list, showing the route name, start and end locations, any stops, distance, and duration. Each card provides edit and delete options. When editing, the system distinguishes between creating a new route and updating an existing one based on the presence of an existing routeId.

**Trip Lifecycle:** A trip progresses through several states: starting (initialization in progress), active (GPS broadcasting), paused (GPS temporarily stopped), and completed (trip ended). The transition rules are:

- **Start Trip:** The system validates two conditions — the driver must not have an existing active trip, and the driver's current GPS position must be within 200 meters of the route's start location. If both conditions are satisfied, a trip document is created in Firestore and the vehicle is marked as active.

- **During Active Trip:** The app maintains a GPS position stream running as a foreground service (required by Android for background location access). Each position update writes to the Realtime Database. The vehicle's geohash is also updated in Firestore on a throttled basis to keep spatial queries current without incurring excessive Firestore write costs.

- **Pause/Resume:** Pausing temporarily stops the GPS stream and updates the trip status. The driver can resume at any time, which restarts the GPS stream.

- **Auto-Completion:** On every GPS update, the system calculates the Haversine distance from the current position to the route's end location. If the distance falls within 200 meters, the trip automatically completes. This ensures that even if the driver forgets to end the trip manually, GPS broadcasting stops at the destination. A local notification informs the driver of the auto-completion.

**Vehicle Management:** The driver profile screen displays vehicle details (bus name, number, type, and seat capacity) along with the vehicle's current status. An edit sheet allows modifying these details. The vehicle's active status is automatically managed by trips — it becomes "Running" when a trip starts and returns to "Idle" when the trip ends.

## 7.3 Passenger Interface Module

The Passenger Interface Module provides the consumer experience for discovering, searching, and tracking buses.

**Map Home Screen:** The home screen displays an interactive Google Map showing the user's current location as a blue dot marker and nearby active buses as green markers. The search radius is configurable from 1 to 50 km using a draggable slider at the top of the screen (default: 5 km). A companion list panel at the bottom shows the nearby buses sorted by distance with their names and type badges.

The nearby bus discovery mechanism works as follows: the system queries the Firestore vehicles collection for active vehicles whose geohash values fall within the calculated geohash range for the search area. Client-side Haversine distance filtering is then applied to ensure accuracy (since geohash cells are rectangular, not circular). A cap of 100 documents prevents excessive Firestore reads.

**Bus Search:** The search screen provides multi-criteria searching across three dimensions:

- **Vehicle fields:** Bus name (text), bus number or license plate (text), bus type (dropdown with 7 options: government, tourist, private, school, college, staff, others)
- **Location fields:** State (dropdown with 33 Indian states/UTs), district (text), city or town (text)
- **Route fields:** Route name (text), route from (text), route to (text)

The search implementation queries the Firestore routes collection to find matching routes based on the provided criteria, extracts their associated vehicle IDs, and then fetches the corresponding vehicle documents. Results are displayed in a card list showing distance, bus type, and action buttons to track or view details.

**Live Bus Tracking:** The tracking screen is the most feature-rich passenger interface, providing a comprehensive real-time tracking experience. It displays the bus marker and user marker on the map with the route polyline drawn between the start and end locations. An information bar along the top presents four key real-time metrics: the Haversine distance between the user and the bus, the estimated time of arrival (computed as distance ÷ bus speed, with a minimum speed floor of 30 km/h to avoid division by very small numbers), the bus's current speed (converted from m/s to km/h), and the heading analysis — which compares consecutive GPS positions to determine whether the bus is "Approaching" (getting closer) or "Moving Away" (getting farther). The screen also checks whether the bus is currently on-route by testing if it is within 100 meters of any point on the route polyline. A collapsible bottom sheet displays the full route details including start location, intermediate stops, end location, distance, and duration.

**Proximity Alert System:** Passengers can set alerts for specific buses with a configurable radius (default 2 km, range 0.5–50 km). The alert monitor runs as a background polling process every 30 seconds. For each active alert, it fetches the bus's live position from RTDB, calculates the Haversine distance, and fires a local push notification if the bus is within the alert radius. A de-duplication mechanism prevents repeated notifications — the alert re-arms only when the bus moves outside the radius and re-enters.

## 7.4 Map Visualization Module

The application uses Google Maps across multiple screens — the passenger home (nearby bus markers, user location, radius circle), bus tracking (bus marker, user marker, route polyline, camera animation), route creation (start/end/stop markers, route polylines, long-press to pick locations), and the bus list (markers with distance labels).

All map instances apply a dark theme JSON style with dark grey base colors, simplified road appearance, muted water bodies, and reduced point-of-interest visibility for a clean, modern look. Bus markers are color-coded by state: green for active (on trip) and grey for idle.

## 7.5 Administrative Module

**Dashboard:** The admin dashboard displays system-wide metrics as stat cards — total users, drivers, passengers, total vehicles, pending approvals, active trips, and banned users. It also includes a preview of recent pending approval requests and quick action tiles for navigation.

**Driver Approval Workflow:** The approvals screen lists pending driver registrations with driver name, email, license number, bus details, and registration timestamp. Administrators can approve (which activates the driver account) or reject (which prompts for a rejection reason and stores it).

**User Management:** The users screen provides tabbed views for drivers and passengers, displaying user information with status badges (active, suspended, banned, pending approval). Context menus offer role-appropriate actions — suspending, unsuspending, banning, or unbanning users. For pending drivers, approval and rejection options are also available.

**Data Repair:** The admin module includes a repair mechanism that runs before loading dashboard statistics. It identifies admin queue entries whose corresponding user documents have mismatched approval statuses and synchronizes them. It also finds pending users without corresponding queue entries and recreates them.

## 7.6 Database Synchronization Module

The **FirestoreService** class provides a centralized interface for all Firestore operations — creating, reading, updating, and deleting documents, as well as real-time document and collection listeners and atomic batch writes.

The **RealtimeDbService** class manages live GPS data — writing location updates, marking vehicles as inactive, removing location nodes, and providing streams for watching individual or all vehicle locations.

Both services are injectable singletons provided through Riverpod, ensuring consistent access across the application.

---

\newpage

---

# CHAPTER 8: DATABASE DESIGN

## 8.1 Firestore Collections

### 8.1.1 Collection: `users`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| uid | String | Yes | Firebase Auth UID (document ID) |
| email | String | Yes | User email address |
| role | String | Yes | 'passenger', 'driver', or 'admin' |
| displayName | String | No | User's display name |
| isActive | Boolean | Yes | Account active status |
| isBanned | Boolean | Yes | Account ban status |
| approvalStatus | String | Yes | 'pending', 'approved', or 'rejected' |
| vehicleId | String | No | Associated vehicle ID (drivers only) |
| licenseNumber | String | No | License number (drivers only) |
| fcmToken | String | No | FCM push notification token |
| createdAt | Timestamp | Yes | Account creation time |

**Table 8.1:** Users Collection Schema

### 8.1.2 Collection: `vehicles`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| vehicleId | String | Yes | Unique vehicle ID (document ID) |
| driverId | String | Yes | Owning driver's UID |
| busName | String | Yes | Bus name or route code |
| busNumber | String | Yes | License plate number |
| busType | String | Yes | Type (government, private, etc.) |
| seatCapacity | Number | Yes | Passenger capacity |
| isActive | Boolean | Yes | Currently on an active trip |
| location | Map | No | {latitude, longitude} |
| geohash | String | No | 9-character geohash for spatial queries |
| currentTripId | String | No | Active trip ID (null when idle) |
| currentRouteId | String | No | Active route ID (null when idle) |
| state | String | No | Operating state |
| district | String | No | Operating district |
| city | String | No | Operating city/town |
| createdAt | Timestamp | Yes | Vehicle registration time |

**Table 8.2:** Vehicles Collection Schema

### 8.1.3 Collection: `routes`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| routeId | String | Yes | Unique route ID (document ID) |
| driverId | String | Yes | Creating driver's UID |
| vehicleId | String | Yes | Associated vehicle ID |
| name | String | Yes | Route display name |
| startLocation | Map | Yes | {latitude, longitude, name} |
| endLocation | Map | Yes | {latitude, longitude, name} |
| stops | Array | No | List of intermediate stop locations |
| encodedPolyline | String | Yes | Google encoded polyline string |
| distanceMeters | Number | Yes | Total route distance in meters |
| durationSeconds | Number | Yes | Estimated duration in seconds |
| createdAt | Timestamp | Yes | Route creation time |

**Table 8.3:** Routes Collection Schema

### 8.1.4 Collection: `trips`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| tripId | String | Yes | Unique trip ID (document ID) |
| routeId | String | Yes | Route being traversed |
| vehicleId | String | Yes | Vehicle on the trip |
| driverId | String | Yes | Driver operating the trip |
| status | String | Yes | 'active', 'paused', or 'completed' |
| startedAt | Timestamp | Yes | Trip start time |
| pausedAt | Timestamp | No | Last pause time |
| completedAt | Timestamp | No | Trip completion time |

**Table 8.4:** Trips Collection Schema

### 8.1.5 Collection: `adminQueue`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| requestId | String | Yes | Auto-generated document ID |
| driverId | String | Yes | Registering driver's UID |
| email | String | Yes | Driver's email address |
| driverName | String | No | Driver's display name |
| licenseNumber | String | No | License number |
| busName | String | No | Bus name |
| busNumber | String | No | License plate |
| busType | String | No | Bus type |
| seatCapacity | Number | No | Seat capacity |
| status | String | Yes | 'pending', 'approved', or 'rejected' |
| requestedAt | Timestamp | Yes | Request time |
| reviewedAt | Timestamp | No | Admin review time |
| rejectionReason | String | No | Reason for rejection |

**Table 8.5:** AdminQueue Collection Schema

### 8.1.6 Subcollection: `users/{uid}/alerts`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| alertId | String | Yes | Auto-generated document ID |
| vehicleId | String | Yes | Target bus vehicle ID |
| busName | String | Yes | Bus display name |
| radiusKm | Number | Yes | Alert trigger radius in km |
| isActive | Boolean | Yes | Alert is active/paused |
| createdAt | Timestamp | Yes | Alert creation time |

**Table 8.6:** Alerts Subcollection Schema

## 8.2 Realtime Database Schema

The Realtime Database stores live GPS data in a flat structure under `/liveLocations/{vehicleId}`. Each vehicle node contains: latitude, longitude, heading, speed, a server-generated timestamp, the driverId, the tripId, and an isActive flag. The timestamp uses Firebase's server value to avoid client clock skew issues.

## 8.3 Composite Indexes

| # | Collection | Fields | Purpose |
|---|------------|--------|---------|
| 1 | vehicles | geohash ASC, isActive ASC | Nearby active bus queries |
| 2 | vehicles | busType ASC, isActive ASC | Type-filtered bus listing |
| 3 | trips | driverId ASC, status ASC | Driver's active trip lookup |
| 4 | trips | status ASC, startedAt DESC | Trip listing by status |
| 5 | routes | driverId ASC, createdAt DESC | Driver's routes listing |
| 6 | adminQueue | status ASC, requestedAt DESC | Pending approvals listing |
| 7 | users | role ASC, approvalStatus ASC | User management queries |

**Table 8.7:** Firestore Composite Indexes

## 8.4 Entity Relationship Diagram

The database follows these relationships: A User has at most one Vehicle (one-to-one for drivers). A User creates zero or more Routes. A Vehicle is assigned to zero or more Trips. A Route is used in zero or more Trips. A User has zero or more Alerts (stored as a subcollection). A User generates at most one AdminQueue entry. A Vehicle publishes at most one live location to RTDB.

> **[DIAGRAM: Entity Relationship Diagram]**

---

\newpage

---

# CHAPTER 9: IMPLEMENTATION

## 9.1 Project Structure

The project follows a feature-first organization with shared core modules. The `lib/` directory contains the entry point (`main.dart`), Firebase configuration, and four main subdirectories:

- **core/** — Contains shared constants (GPS intervals, collection names), a typed exception hierarchy, Material 3 theme definitions, dark map styling, the GoRouter configuration with auth-based redirects, utility functions (Haversine distance, geohash encoding, polyline decoding), and reusable UI widgets.
- **di/** — Contains Riverpod provider declarations for service singletons.
- **services/** — Contains four service classes: FirestoreService (Firestore CRUD), RealtimeDbService (live GPS operations), LocationService (GPS permission and streams), and NotificationService (FCM and local notifications).
- **features/** — Contains four feature modules (auth, driver, passenger, admin), each following the domain/data/presentation structure with entities, repository interfaces, repository implementations, providers, and screens.

## 9.2 Authentication Implementation

### Auth State Stream

The auth state stream uses a deduplication pattern to prevent unnecessary navigation rebuilds. The approach can be described as follows:

```
PROCEDURE authStateChanges:
    Create a broadcast stream controller
    Listen to Firebase Auth state changes
    When a user signs in:
        Listen to the user's Firestore document for role/status changes
        If the user UID has changed since the last emission:
            Emit the updated user entity to the stream
    When a user signs out:
        Emit null to the stream
    Return the stream
```

This prevents Firestore document updates (such as profile changes) from triggering unnecessary rebuilds of the navigation tree.

### Secure Sign-Out

The sign-out process follows a defensive pattern:

```
PROCEDURE signOut:
    Disable Firestore network connection
    Sign out from Firebase Auth
    Re-enable Firestore network connection
    If any step fails:
        Force sign out regardless
        Ensure network is re-enabled
```

This prevents "PERMISSION_DENIED" errors from active Firestore listeners during the brief window between signing out and the listeners being cleaned up.

## 9.3 Driver Module Implementation

### Trip Start with Proximity Validation

```
PROCEDURE startTrip(routeId, vehicleId, driverId, currentLat, currentLng):
    1. Check if the driver already has an active trip
       → If yes, throw "already active" error
    2. Fetch the route document from Firestore
       → If not found, throw "no route" error
    3. Calculate Haversine distance from current position to route's start location
       → If distance > 200 meters, throw "too far from start" error
    4. Create a new trip document in Firestore with status = 'active'
    5. Update the vehicle document: set currentTripId, isActive = true
    6. Begin GPS position stream
    7. Return the new trip entity
```

### GPS Broadcasting with Throttled Geohash

```
PROCEDURE startGpsStream(vehicleId, tripId, route):
    Initialize lastGeohashTime = 0
    Start GPS position stream (interval: 3 seconds, distance filter: 5 meters)

    FOR EACH position update:
        Write to RTDB: latitude, longitude, heading, speed, timestamp, driverId, tripId
        
        IF (current time - lastGeohashTime) > 30 seconds:
            Encode current position as a 9-character geohash
            Update vehicle's geohash and location in Firestore
            Set lastGeohashTime = current time

        Calculate Haversine distance from current position to route end
        IF distance ≤ 200 meters:
            End trip automatically
            Show notification: "Trip auto-completed — you've reached the destination"
            Stop GPS stream
```

## 9.4 Passenger Module Implementation

### Haversine Distance Calculation

The Haversine formula calculates the great-circle distance between two points on a sphere:

```
FUNCTION haversineDistanceKm(lat1, lon1, lat2, lon2):
    R = 6371.0 (Earth radius in km)
    Convert latitude/longitude differences to radians
    a = sin²(Δlat/2) + cos(lat1) × cos(lat2) × sin²(Δlon/2)
    c = 2 × atan2(√a, √(1−a))
    RETURN R × c
```

### Proximity Alert Monitor

```
PROCEDURE startAlertMonitor:
    Run every 30 seconds:
        Fetch all active alerts for the current user
        Get the user's current GPS position

        FOR EACH active alert:
            Fetch the bus's live position from RTDB
            Calculate Haversine distance from user to bus

            IF distance ≤ alert radius AND bus not already notified:
                Add bus to notified set
                Show notification: "[Bus Name] is nearby! [distance] away"
            
            IF distance > alert radius AND bus was previously notified:
                Remove bus from notified set (re-arm the alert)
```

## 9.5 Admin Module Implementation

### Approval Status Repair

```
PROCEDURE repairApprovalStatuses:
    Phase 1 — Sync from admin queue decisions:
        Fetch all adminQueue entries with status 'approved' or 'rejected'
        For each entry:
            Fetch the corresponding user document
            If the user's approvalStatus differs from the queue status:
                Update the user document to match
    
    Phase 2 — Recover orphaned pending users:
        Fetch all driver users with approvalStatus = 'pending'
        Fetch all adminQueue entries with status = 'pending'
        For each pending user without a matching queue entry:
            Recreate the adminQueue entry from user and vehicle data
```

## 9.6 Database Security Rules

Security is enforced at the database level through declarative rules, ensuring that data access is properly controlled regardless of what happens on the client side.

**Realtime Database Rules:** The RTDB rules enforce three constraints on live location data:
- **Read access:** Any authenticated user can read any vehicle's live location. This allows all passengers to view bus positions.
- **Write access:** Only the driver who owns a location entry can write to it. The rules verify that the `driverId` field in the data being written matches the authenticated user's UID. A user can also delete their own location node (for cleanup when a trip ends).
- **Data validation:** Each location entry must contain latitude (between −90 and 90), longitude (between −180 and 180), a server timestamp, a driverId, and an isActive flag. Entries missing required fields or containing out-of-range values are rejected.

**Firestore Security Rules:** Firestore rules enforce role-based access control across all collections:
- Users can only read and update their own user documents.
- Drivers can only create and modify their own vehicles, routes, and trips.
- Only the assigned driver can update a vehicle's live status fields.
- Admin queue entries can be created during registration but only modified by administrators.
- Alert subcollections are scoped to the owning user — passengers can only read and write their own alerts.

This dual-layer security approach ensures that even if a malicious client were to bypass the application's UI, the database itself would reject unauthorized operations.

---

\newpage

---

# CHAPTER 10: TESTING

## 10.1 Unit Testing

Unit testing was conducted on core utility functions to verify correctness in isolation.

### Haversine Distance Testing

| Test Case | Point A | Point B | Expected | Result |
|-----------|---------|---------|----------|--------|
| Same point | (12.97, 77.59) | (12.97, 77.59) | 0.0 km | Pass |
| Short distance | (12.97, 77.59) | (12.98, 77.60) | ~1.4 km | Pass |
| City distance | (12.97, 77.59) | (13.08, 77.57) | ~12.3 km | Pass |
| Intercity | (12.97, 77.59) | (11.02, 76.95) | ~225 km | Pass |
| Cross-hemisphere | (12.97, 77.59) | (-33.87, 151.21) | ~9,290 km | Pass |

**Table 10.1:** GeoUtils Distance Calculation Test Results

### Geohash Encoding Testing

| Test Case | Input | Expected Prefix | Result |
|-----------|-------|----------------|--------|
| Bangalore | (12.9716, 77.5946) | "tdr1yfrw" | Pass |
| Mumbai | (19.0760, 72.8777) | "te7ud" | Pass |
| Delhi | (28.6139, 77.2090) | "ttnfv" | Pass |
| Equator | (0.0, 0.0) | "s00000" | Pass |

**Table 10.2:** Geohash Encoding Test Results

### Polyline Decoding Testing

| Test Case | Description | Result |
|-----------|-------------|--------|
| Empty string | "" input | Empty list (Pass) |
| Single point | Encoded single coordinate | Correct coordinates (Pass) |
| Multi-point | 10-point route | All coordinates match (Pass) |
| Complex route | Long inter-city polyline | All waypoints correct (Pass) |

**Table 10.3:** Polyline Decoding Test Results

## 10.2 Integration Testing

### Authentication Flow Testing

| Test | Steps | Expected Outcome | Result |
|------|-------|-------------------|--------|
| New passenger registration | Enter new email → Select Passenger → Set password | Account created, redirected to home | Pass |
| New driver registration | Enter new email → Select Driver → Fill 2 steps | Auth + user + vehicle + queue created | Pass |
| Existing user login | Enter existing email → Enter password | Redirected to role-appropriate home | Pass |
| Wrong password | Enter existing email → Wrong password | Error: "Incorrect email or password" | Pass |
| Demo login | Tap Demo Passenger button | Logged in as demo account | Pass |
| Sign out | Tap sign out | Redirected to login, listeners cleaned up | Pass |

**Table 10.4:** Authentication Integration Test Results

### Trip Lifecycle Testing

| Test | Steps | Expected Outcome | Result |
|------|-------|-------------------|--------|
| Start trip (valid) | Select route, position within 200 m | Trip created, GPS streaming starts | Pass |
| Start trip (too far) | Position > 200 m from start | Error: "You're too far from the route start" | Pass |
| Start trip (duplicate) | Start trip while one is active | Error: "You already have an active trip" | Pass |
| Pause trip | Tap pause during active trip | Status = paused, GPS stops | Pass |
| Resume trip | Tap resume during paused trip | Status = active, GPS resumes | Pass |
| End trip manually | Tap end trip button | Trip completed, data cleaned up | Pass |
| Auto-complete | Drive within 200 m of route end | Trip auto-completes, notification fired | Pass |

**Table 10.5:** Trip Lifecycle Integration Test Results

## 10.3 Module Test Cases

### 10.3.1 Passenger Module

| TC ID | Test Case Description | Expected Output | Status |
|-------|----------------------|-----------------|--------|
| TC-P01 | View nearby buses on map | Bus markers displayed on map | Pass |
| TC-P02 | Adjust search radius slider | More/fewer buses appear accordingly | Pass |
| TC-P03 | Search by bus name | Matching buses listed | Pass |
| TC-P04 | Search by bus type | Filtered buses listed | Pass |
| TC-P05 | Search by city | Location-filtered buses listed | Pass |
| TC-P06 | Track a specific bus | Tracking screen opens with live GPS | Pass |
| TC-P07 | View route on tracking screen | Route polyline drawn on map | Pass |
| TC-P08 | Distance and ETA display | Correct values shown | Pass |
| TC-P09 | Create proximity alert | Alert saved, notification fires when bus enters radius | Pass |
| TC-P10 | Delete alert | Alert removed from list | Pass |
| TC-P11 | Alert triggers notification | Push notification displayed | Pass |
| TC-P12 | No duplicate notifications | Only one notification per entry | Pass |
| TC-P13 | Alert re-arms after bus leaves | New notification on re-entry | Pass |

**Table 10.6:** Passenger Module Test Cases

### 10.3.2 Driver Module

| TC ID | Test Case Description | Expected Output | Status |
|-------|----------------------|-----------------|--------|
| TC-D01 | Create route with Places search | Route created with polyline | Pass |
| TC-D02 | Create route with map long-press | Route created with geocoded names | Pass |
| TC-D03 | Add intermediate stops | Route includes all waypoints | Pass |
| TC-D04 | View alternative routes | Up to 3 alternatives shown | Pass |
| TC-D05 | Edit existing route | Route updated (not duplicated) | Pass |
| TC-D06 | Delete route | Route removed from list | Pass |
| TC-D07 | Start trip successfully | Trip starts, GPS broadcasting begins | Pass |
| TC-D08 | Pause and resume trip | GPS stops and restarts correctly | Pass |
| TC-D09 | End trip manually | Trip completed, all data cleaned up | Pass |
| TC-D10 | Edit vehicle details | Vehicle updated in Firestore | Pass |

**Table 10.7:** Driver Module Test Cases

### 10.3.3 Admin Module

| TC ID | Test Case Description | Expected Output | Status |
|-------|----------------------|-----------------|--------|
| TC-A01 | View dashboard statistics | All stat cards correctly populated | Pass |
| TC-A02 | View pending approvals | Pending registrations listed | Pass |
| TC-A03 | Approve driver | Driver activated, can login | Pass |
| TC-A04 | Reject driver with reason | Driver rejected, reason stored | Pass |
| TC-A05 | Suspend user | User marked inactive | Pass |
| TC-A06 | Unsuspend user | User reactivated | Pass |
| TC-A07 | Ban user | User banned, live location removed | Pass |
| TC-A08 | Unban user | User unbanned and reactivated | Pass |
| TC-A09 | Approve from users list | Driver approved via workflow | Pass |
| TC-A10 | Dashboard reflects changes | Counts update after actions | Pass |

**Table 10.8:** Admin Module Test Cases

---

\newpage

---

# CHAPTER 11: RESULTS AND SCREENSHOTS

This chapter presents the output screens and results of the BusTracker application across all three user roles.

## 11.1 Authentication Screens

**Figure 11.1: Smart Login Screen — Email Step**
The login screen features a glassmorphic card design with BusTracker branding. An email input field is displayed with a "Continue" button. Below the main card, three demo login buttons provide quick access for testing.

**Figure 11.2: Smart Login Screen — Password Step**
After entering an existing email, the password step shows the verified email with a back button, a password field with visibility toggle, and the "Login" button.

**Figure 11.3: Role Selection Screen**
For new emails, two options are presented — "I'm a Passenger" and "I'm a Driver" — each with descriptive text and distinct icons.

**Figure 11.4: Driver Registration — Step 1 (Personal Details)**
The first step of the driver registration wizard shows fields for Full Name, License Number, Create Password, and Confirm Password.

**Figure 11.5: Driver Registration — Step 2 (Bus Details)**
The second step shows Bus Name, Bus License Plate Number, Seat Capacity, and Bus Type dropdown, with Back and Register buttons.

**Figure 11.6: Passenger Registration Screen**
A simple registration form showing the email (read-only), Create Password, and Confirm Password fields.

## 11.2 Passenger Screens

**Figure 11.7: Passenger Home — Map View**
The main passenger screen shows a dark-themed Google Map centered on the user's current location (represented by a blue dot marker). Nearby active buses appear as green markers distributed across the map. At the top of the screen, a draggable radius slider allows the passenger to adjust the search area from 1 km to 50 km. At the bottom, a companion list panel displays the nearby buses sorted by distance, showing each bus's name, type, and distance from the user. The map can be panned and zoomed freely while maintaining the bus markers and radius circle.

**Figure 11.8: Bus Search Screen**
The search screen provides a comprehensive multi-criteria search interface. Vehicle search fields include bus name (text input), bus number/license plate (text input), and bus type (dropdown with options: government, tourist, private, school, college, staff, others). Location search fields include state (dropdown with Indian states), district (text), and city (text). Route search fields include route name, "from" location, and "to" location. Tapping the Search button queries Firestore and displays matching results as cards with bus details, distance, and action buttons.

**Figure 11.9: Live Bus Tracking Screen**
The tracking screen is the most feature-rich passenger interface. It displays a Google Map with the bus marker (a green bus icon), the user's marker (blue dot), and the route polyline drawn between the start and end locations. An information bar along the top provides four key metrics: the live distance between the user and the bus (calculated using the Haversine formula), the estimated time of arrival, the bus's current speed in km/h, and the heading direction — shown as a green "Approaching" indicator when the bus is getting closer or a red "Moving Away" indicator when the bus is receding. A collapsible bottom sheet provides route details including the start location, any intermediate stops, the end location, total distance, and estimated duration.

**Figure 11.10: Proximity Alerts Screen**
The alerts screen shows a list of the user's configured proximity alerts. Each alert card displays the target bus name, the configured alert radius (e.g., "2 km"), the creation date, and a toggle switch for enabling or disabling the alert. A floating action button ("+") at the bottom right opens a dialog for creating a new alert, where the user selects a bus and adjusts the notification radius using a slider control.

**Figure 11.11: View All Buses Screen**
A full-page scrollable list showing all nearby active buses sorted by distance from the user. Each list item includes the bus name, license plate number, a colored type badge (e.g., "Government" in blue, "Private" in orange), the distance from the user, and a "Track" button that navigates directly to the live tracking screen for that bus.

## 11.3 Driver Screens

**Figure 11.12: Driver Home — Routes Tab**
The routes tab shows expandable route cards. When expanded, each card displays the start location, intermediate stops, end location, total distance, duration, and Edit/Delete buttons.

**Figure 11.13: Create Route Screen**
The route creation screen features a Google Map with markers for start (green), stops (blue), and end (red) locations. Search bars allow Places Autocomplete input. Alternative routes are displayed as colored polylines for selection.

**Figure 11.14: Driver Tracking Screen — Active Trip**
The tracking screen shows a GPS status indicator ("GPS Active" with green dot), trip information, and control buttons (Pause, End Trip). When paused, Resume and End Trip buttons appear.

**Figure 11.15: Driver Profile Screen**
The profile screen displays user information (name, email, role), a vehicle details card (bus name, number, type, capacity, status: Running/Idle) with an edit button, and a Sign Out button.

## 11.4 Admin Screens

**Figure 11.16: Admin Dashboard**
The dashboard shows stat cards in a 2-column grid: Total Users, Drivers, Passengers, Total Vehicles, Pending Approvals, Active Trips, and Banned Users. Below, a "Pending Approvals" section previews recent requests, followed by quick action tiles.

**Figure 11.17: Pending Approvals Screen**
A list of pending driver registrations showing driver name, email, license number, bus details, and Approve/Reject buttons. The reject button opens a dialog for entering a rejection reason.

**Figure 11.18: Admin Users Screen — Drivers Tab**
A list of all drivers with name, email, status badges (Active/Suspended/Pending/Banned), approval status badge, and a context menu with appropriate actions.

**Figure 11.19: Admin Users Screen — Passengers Tab**
Similar to the drivers tab, showing passenger accounts with name, email, status, and management actions.

## 11.5 Notification Results

**Figure 11.20: Login Success Notification**
A push notification displaying "Login Successful — You have successfully logged in to your account."

**Figure 11.21: Bus Proximity Alert Notification**
A push notification displaying the bus name and distance, e.g., "Express 505 is nearby! — 1.2 km away."

**Figure 11.22: Trip Auto-Complete Notification**
A push notification displaying "Trip Auto-Completed — You've reached the destination."

---

\newpage

---

# CHAPTER 12: ADVANTAGES OF THE SYSTEM

The BusTracker system provides several practical advantages over traditional bus tracking methods:

**Real-Time Location Visibility:**
Passengers receive live GPS positions of buses, eliminating the information gap that characterizes traditional systems where there is simply no way to know if a bus is 1 minute or 30 minutes away. Firebase Realtime Database uses WebSocket connections to propagate location updates to all watching passengers within a fraction of a second, providing a near-instantaneous tracking experience.

**Zero Hardware Investment:**
Unlike commercial tracking solutions that require dedicated GPS modules, SIM cards, or OBD (On-Board Diagnostics) devices installed on each bus, BusTracker uses the driver's existing smartphone as the GPS transmitter. This eliminates hardware procurement, installation, and maintenance costs — making the solution immediately deployable at negligible per-vehicle cost. For transport operators managing hundreds of vehicles, this represents a substantial cost saving.

**Cross-Platform Compatibility:**
The Flutter framework enables a single codebase to produce both Android and iOS applications, reducing development and maintenance effort by roughly 40% compared to building and maintaining separate native applications. The Material 3 design system ensures a consistent, modern user experience across both platforms.

**Serverless Architecture:**
Firebase handles all backend infrastructure concerns — server provisioning, maintenance, scaling, security patching, and monitoring. This allows the development effort to focus entirely on application features. The free tier (Spark plan) supports up to 100 simultaneous Realtime Database connections and 50,000 daily Firestore reads, which is sufficient for pilot deployments without any operational cost.

**Reduced Passenger Waiting Time:**
Research on the OneBusAway real-time transit system (Ferris et al., 2010) demonstrated that access to real-time arrival information reduces actual wait times by approximately 2 minutes per trip and perceived wait times by about 30%. For a daily commuter making two bus trips per day across 250 working days, this translates to roughly 16 hours of saved waiting time per year.

**Proximity Alert System:**
The configurable proximity alert feature allows passengers to set notification triggers for specific buses. This means passengers do not need to continuously watch the map — they can set an alert and go about their activities, receiving a push notification when their bus approaches. The alert system includes de-duplication to prevent repeated notifications and automatic re-arming when the bus moves out of range and re-enters.

**Comprehensive Route Management:**
The integration with Google Maps Directions API enables drivers to create properly documented routes with start/end points, intermediate stops, alternative path selection, distance estimates, and duration estimates. Routes are accompanied by encoded polylines that render as smooth curves on passenger tracking screens. This provides a standardized digital record of all routes operated.

**Administrative Oversight:**
The admin module gives transport administrators centralized visibility into fleet operations — pending driver approvals, active trips, user management, and system-wide statistics. The driver approval workflow ensures that only verified drivers can broadcast their location, maintaining system integrity. The data repair mechanism ensures consistency between admin queue records and user documents.

---

\newpage

---

# CHAPTER 13: LIMITATIONS

Despite its advantages, the system has certain limitations that should be acknowledged:

**GPS Dependency:**
The system's core functionality depends on GPS availability and accuracy. In areas with poor satellite visibility — such as underground tunnels, dense urban canyons between tall buildings, or covered bus depots — GPS accuracy may degrade significantly (from the typical 3–5 meters to 30–50 meters or total signal loss). This can cause temporary tracking gaps where the bus marker appears to freeze on the map.

**Internet Connectivity Requirement:**
Both the driver's device (for uploading GPS data) and the passenger's device (for downloading map tiles and location data) require an active internet connection. In areas with poor cellular coverage, location updates may be delayed or fail entirely. While Firestore provides offline caching for structured data like user profiles and route details, the core real-time GPS tracking feature requires a live internet connection. This can be a limitation in rural or hilly areas with spotty network coverage.

**Battery Consumption:**
Continuous GPS acquisition and network data transmission consume noticeable battery power on the driver's device. During a typical 6–8 hour driving shift, the GPS stream and associated data uploads may consume 15–25% of battery life, depending on the device model and screen state. Drivers may need to keep their phone plugged into a vehicle charger during trips to prevent the battery from draining.

**Driver Cooperation Required:**
The system relies on bus drivers voluntarily starting trips and keeping the application running in the foreground. Unlike hardware-based tracking solutions where a GPS device is permanently installed and powered by the vehicle's electrical system, a smartphone-based solution can be disabled, forgotten at home, or run out of battery. Driver compliance is a behavioral requirement that cannot be technically enforced by the system.

**Free Tier Scalability Limits:**
The Firebase Spark (free) plan has usage limits — 100 simultaneous Realtime Database connections, 50,000 Firestore reads per day, and 1 GB of storage. For small-scale or pilot deployments, these limits are adequate. However, for larger operations serving hundreds of concurrent passengers and dozens of active drivers, the Blaze (pay-as-you-go) plan would be required, introducing ongoing operational costs.

**Simplified ETA Calculation:**
The current estimated time of arrival uses a straightforward formula: distance ÷ current speed, with a minimum speed floor of 30 km/h to avoid unreasonable estimates when the bus is stationary. This approach does not account for traffic conditions, traffic signals, stops for passenger boarding and alighting, road curves, or other real-world factors. Actual arrival times may therefore differ from estimates, particularly in congested urban areas during peak hours.

**Smartphone Requirement:**
The application requires a smartphone running Android 6.0+ or iOS 11+ to function. Passengers who use basic feature phones or do not have smartphones cannot access the tracking service. While smartphone penetration in India is growing rapidly, this remains a limitation for some segments of the bus-riding population.

**English-Only Interface:**
The current implementation provides all user-facing text, labels, error messages, and instructions in English only. Given India's considerable linguistic diversity with 22 officially recognized languages, this limits accessibility for users who are more comfortable in their regional language.

---

\newpage

---

# CHAPTER 14: FUTURE ENHANCEMENTS

## 14.1 AI-Based Arrival Prediction

The current ETA calculation is a simple distance-speed ratio. A more sophisticated approach would use machine learning to predict arrival times based on multiple factors: historical trip data for the same route (learning typical travel times by time-of-day and day-of-week), real-time traffic information from traffic APIs, and average dwell times at stops derived from past GPS patterns. A recurrent neural network or gradient-boosted regression model trained on route-specific data could achieve prediction accuracy within ±2 minutes for most urban routes.

## 14.2 Traffic-Aware Routing

Integrating real-time traffic data from Google Maps Platform's Traffic Layer or HERE Maps would bring several benefits: route polylines could be color-coded by congestion level (green, yellow, red) to give passengers visual feedback on road conditions. Speed predictions could factor in current congestion. Drivers could receive alerts about traffic incidents or heavy congestion ahead. And the system could suggest alternative paths to help drivers avoid delays.

## 14.3 Smart Route Optimization

By analyzing passenger search patterns and tracking data, the system could identify high-demand stops and underserved areas. Routes could be scored by passenger utilization, average travel time, and overlap with other routes. The system could then recommend route modifications to improve coverage and reduce redundancy. Multi-modal integration could suggest connections with metro, train, or other bus services for passengers seeking the fastest overall journey.

## 14.4 Enhanced Notifications

The notification system could be significantly expanded. Delay alerts could inform passengers when a tracked bus is running behind its expected schedule. Service disruption notifications could push messages about cancellations, diversions, or breakdowns to affected passengers. Crowdedness indicators (based on boarding patterns or driver-reported capacity) could help passengers decide whether to wait for a less crowded bus. Weather-triggered alerts could warn about service impacts during heavy rainfall or flooding.

## 14.5 Passenger Feedback and Rating System

A feedback module would allow passengers to rate their trip experience on a 1–5 star scale and report specific issues such as vehicle cleanliness, overcrowding, driver behavior, or schedule adherence. Aggregate ratings displayed per route and per driver would provide accountability and help administrators identify areas for improvement. Passengers could also submit route suggestions for new or modified services.

## 14.6 Advanced Analytics Dashboard

The admin module could be enhanced with analytical tools: route heat maps showing geographic demand patterns, punctuality reports analyzing on-time performance by route, driver, and time period, fleet utilization metrics tracking vehicle active hours and idle time, and passenger statistics showing daily active users, peak usage times, and popular routes. Report generation in PDF or CSV format would support management review and decision-making.

## 14.7 Offline Mode and Multi-Language Support

Offline support would allow passengers to view previously cached routes and schedules when internet connectivity is unavailable, and to view downloaded map tiles for frequently accessed areas. Internationalization using Flutter's built-in localization framework would support major Indian languages including Hindi, Tamil, Telugu, Kannada, Malayalam, Bengali, Marathi, and Gujarati, with automatic language detection based on the device's language setting.

## 14.8 Payment Integration

Future versions could integrate digital payment capabilities for purchasing tickets within the app, managing digital bus passes with automatic renewal, UPI-based fare payment at boarding, and cashless boarding verification using QR codes scanned by a conductor's device.

---

\newpage

---

# CHAPTER 15: CONCLUSION

The BusTracker project demonstrates the feasibility of building a comprehensive, real-time bus tracking system using modern mobile and cloud technologies. It addresses a genuine and widespread problem faced by millions of public transit users in India — the complete absence of real-time bus location information — through a solution that requires no specialized hardware and minimal infrastructure investment.

The system's three-role architecture provides a complete operational framework that serves all stakeholders in the bus transit ecosystem. Passengers gain real-time visibility into bus positions, live distance and arrival estimates, and proximity alerts through an intuitive map-based interface. Drivers can digitally manage their routes, control their trip lifecycle, and automatically broadcast their location with minimal manual interaction. Administrators can oversee fleets, verify new drivers through an approval workflow, manage user accounts, and monitor system health through a centralized dashboard.

Several key design decisions contribute to the system's effectiveness:

- **Dual-database architecture:** Using Firebase Realtime Database for high-frequency GPS streaming alongside Cloud Firestore for structured queries achieves an effective balance between real-time responsiveness and powerful data querying.
- **Feature-First Clean Architecture:** Organizing code by business features (auth, driver, passenger, admin) rather than by technical layers ensures that related code stays together, improving maintainability as the codebase grows.
- **Riverpod state management:** The reactive provider pattern enables efficient data flow from the Firebase backend to the UI with minimal boilerplate and automatic lifecycle management.
- **Database-level security:** Comprehensive Firestore security rules and RTDB validation rules ensure proper access control independently of client-side checks, providing protection even against modified or malicious clients.
- **Proximity alert with de-duplication:** The polling-based alert mechanism with automatic re-arming provides reliable bus approach notifications without requiring any server-side infrastructure.

The system was tested across multiple scenarios covering authentication, trip management, passenger tracking, proximity alerts, and administrative workflows. All test cases passed successfully, demonstrating the reliability of the implementation.

While the system has acknowledged limitations around GPS accuracy, battery consumption, internet dependency, and reliance on driver cooperation, these represent inherent trade-offs of a smartphone-based tracking approach and are acceptable given the zero-hardware-cost deployment model.

The future enhancements outlined in Chapter 14 — including AI-based arrival prediction, traffic-aware routing, multi-language support, and payment integration — provide a clear roadmap for evolving BusTracker into a more comprehensive Intelligent Transport System.

In conclusion, BusTracker demonstrates that a lightweight, smartphone-based real-time bus tracking system is not only technically feasible but also practical and deployable using freely available cloud services. It has the potential to meaningfully improve the daily commuting experience for millions of bus passengers by giving them the real-time information they need to plan their journeys with confidence.

---

\newpage

---

# CHAPTER 16: BIBLIOGRAPHY

## 16.1 Books and Standards

1. Ericsson, H.E. and Penker, M. (2000) *Business Modeling with UML: Business Patterns at Work*. New York: John Wiley & Sons.

2. Fowler, M. (2002) *Patterns of Enterprise Application Architecture*. Boston: Addison-Wesley Professional.

3. Martin, R.C. (2017) *Clean Architecture: A Craftsman's Guide to Software Structure and Design*. London: Prentice Hall.

4. Sommerville, I. (2015) *Software Engineering*. 10th edn. London: Pearson Education.

## 16.2 Research Papers

5. Ferris, B., Watkins, K. and Borning, A. (2010) 'OneBusAway: Results from providing real-time arrival information for public transit', *Proceedings of the SIGCHI Conference on Human Factors in Computing Systems*. ACM, pp. 1807–1816.

6. Singhal, M. and Shukla, A. (2012) 'Implementation of Location based Services in Android using GPS and Web Services', *International Journal of Computer Science Issues*, 9(1), pp. 237–242.

7. Sujatha, K. and Malleswari, P.N. (2019) 'Smart Bus Management and Tracking System Using IoT', *International Journal of Engineering and Advanced Technology*, 8(6), pp. 3052–3056.

8. Zhang, R., Li, Z. and Liu, Y. (2016) 'Development of Real-Time Bus Monitoring and Passenger Information System', *IEEE International Conference on Smart City*, pp. 208–215.

9. Chatterjee, S. and Byun, N. (2017) 'Firebase as a Real-Time Database for Mobile Applications', *International Conference on Cloud Computing and Big Data*, pp. 312–318.

## 16.3 Online Documentation

10. Google LLC (2025) *Flutter Documentation*. Available at: https://docs.flutter.dev/ (Accessed: March 2025).

11. Google LLC (2025) *Firebase Documentation*. Available at: https://firebase.google.com/docs (Accessed: March 2025).

12. Google LLC (2025) *Cloud Firestore Documentation*. Available at: https://firebase.google.com/docs/firestore (Accessed: March 2025).

13. Google LLC (2025) *Firebase Realtime Database Documentation*. Available at: https://firebase.google.com/docs/database (Accessed: March 2025).

14. Google LLC (2025) *Google Maps Platform Documentation*. Available at: https://developers.google.com/maps (Accessed: March 2025).

15. Google LLC (2025) *Dart Programming Language Documentation*. Available at: https://dart.dev/guides (Accessed: March 2025).

16. Riverpod (2025) *Riverpod Documentation*. Available at: https://riverpod.dev/ (Accessed: March 2025).

17. pub.dev (2025) *Geolocator Package*. Available at: https://pub.dev/packages/geolocator (Accessed: March 2025).

18. pub.dev (2025) *google_maps_flutter Package*. Available at: https://pub.dev/packages/google_maps_flutter (Accessed: March 2025).

## 16.4 Standards

19. W3C (2018) *Geolocation API Specification*. Available at: https://www.w3.org/TR/geolocation/ (Accessed: March 2025).

20. Google LLC (2025) *General Transit Feed Specification (GTFS)*. Available at: https://gtfs.org/ (Accessed: March 2025).

---

\newpage

---

## APPENDIX A: GLOSSARY OF TERMS

| Term | Definition |
|------|-----------|
| API | Application Programming Interface |
| AVL | Automatic Vehicle Location |
| BaaS | Backend-as-a-Service |
| CRUD | Create, Read, Update, Delete |
| DFD | Data Flow Diagram |
| ETA | Estimated Time of Arrival |
| FCM | Firebase Cloud Messaging |
| GPS | Global Positioning System |
| GTFS | General Transit Feed Specification |
| ITS | Intelligent Transport Systems |
| JSON | JavaScript Object Notation |
| NoSQL | Non-relational database |
| RTDB | Realtime Database |
| RTPIS | Real-Time Passenger Information System |
| SDK | Software Development Kit |
| SRTU | State Road Transport Undertaking |
| UI/UX | User Interface / User Experience |
| UID | Unique Identifier |
| WebSocket | Full-duplex communication protocol over TCP |

---

## APPENDIX B: LIST OF ABBREVIATIONS

- APSRTC — Andhra Pradesh State Road Transport Corporation
- BMTC — Bangalore Metropolitan Transport Corporation
- KSRTC — Karnataka State Road Transport Corporation
- MTC — Metropolitan Transport Corporation (Chennai)
- TNSTC — Tamil Nadu State Transport Corporation

---

**— END OF DOCUMENT —**
