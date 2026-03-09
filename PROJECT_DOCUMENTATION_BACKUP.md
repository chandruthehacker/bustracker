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

First and foremost, I express my deep sense of gratitude to my project guide **[Guide Name]**, for providing invaluable guidance, constant encouragement, and constructive suggestions throughout the development of this project. Their expertise and insights were instrumental in shaping both the technical and conceptual aspects of this work.

I am grateful to the **Head of the Department, [HOD Name]**, for providing the necessary infrastructure and support to carry out this project effectively.

I extend my sincere thanks to the **Principal, [Principal Name]**, for the encouragement and opportunity to undertake this project as part of the curriculum.

I also wish to thank all the **faculty members of the Department of Computer Science** who have shared their knowledge and provided academic support during the course of this project.

I am thankful to Google for providing the Flutter SDK, Firebase platform, and Google Maps APIs that formed the technological backbone of this application.

Finally, I express my heartfelt gratitude to my **family and friends** for their unwavering support, patience, and encouragement throughout this endeavor.

&nbsp;

**CHANDRU**

**[Place]**

**[Date]**

---

\newpage

---

## ABSTRACT

Public transportation systems in India and across the developing world face a persistent challenge: passengers have no reliable way to know the real-time location of buses. This uncertainty leads to prolonged waiting times at bus stops, missed buses, inefficient route planning, and overall dissatisfaction with public transit services.

This project presents **BusTracker**, a cross-platform mobile application built using **Flutter** and **Firebase** that provides real-time GPS tracking of buses. The system comprises three distinct user roles — **Passenger**, **Driver**, and **Administrator** — each with dedicated interfaces tailored to their operational requirements.

Bus drivers authenticate through Firebase Authentication, create routes using Google Maps with the Directions API, and broadcast their real-time GPS coordinates via Firebase Realtime Database. The system updates the driver's location every 3 seconds during an active trip, providing near-instantaneous position data.

Passengers can view active buses on an interactive Google Map, search for buses by multiple criteria (name, number, type, city, route), set proximity alerts to be notified when a specific bus approaches their location, and track individual buses in real-time with distance, estimated time of arrival (ETA), speed, and heading analysis.

The administrative module provides a comprehensive dashboard for managing driver approval workflows, user account management (suspend, ban, unsuspend), vehicle fleet monitoring, and system-wide statistics.

The application follows a **Feature-First Clean Architecture** pattern with **Riverpod 3.x** for state management, ensuring separation of concerns, testability, and maintainability. The codebase comprises approximately **14,500 lines** of hand-written Dart code across **46 source files**, organized into four feature modules with shared core utilities and services.

The system was tested on Android devices and emulators, demonstrating reliable real-time location streaming with latency under 2 seconds, accurate proximity alert triggering, and responsive user interfaces across all three role-based modules.

**Keywords:** Real-Time Bus Tracking, Flutter, Firebase, Google Maps, GPS, Cloud Firestore, Realtime Database, Clean Architecture, Riverpod, Mobile Application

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
| | List of Tables | vii |
| | List of Figures | viii |
| 1 | Introduction | 1 |
| 1.1 | Background of Public Transport Systems | 1 |
| 1.2 | Problems in Traditional Bus Tracking | 2 |
| 1.3 | Need for Real-Time Tracking Systems | 3 |
| 1.4 | Objectives of the Project | 4 |
| 1.5 | Scope of the Project | 5 |
| 2 | Literature Survey | 6 |
| 2.1 | Existing Bus Tracking Systems | 6 |
| 2.2 | Intelligent Transport Systems | 8 |
| 2.3 | Review of Related Research Papers | 9 |
| 3 | System Analysis | 12 |
| 3.1 | Existing System | 12 |
| 3.2 | Problems in Existing System | 13 |
| 3.3 | Proposed System | 14 |
| 3.4 | Advantages of Proposed System | 15 |
| 3.5 | Feasibility Study | 16 |
| 4 | System Requirements | 19 |
| 4.1 | Hardware Requirements | 19 |
| 4.2 | Software Requirements | 20 |
| 4.3 | Development Tools | 21 |
| 4.4 | Technology Stack | 22 |
| 5 | System Architecture | 24 |
| 5.1 | Overall System Architecture | 24 |
| 5.2 | Client-Server Model | 25 |
| 5.3 | Firebase Cloud Architecture | 27 |
| 5.4 | Real-Time Data Streaming | 29 |
| 6 | System Design | 31 |
| 6.1 | Data Flow Diagram (DFD) | 31 |
| 6.2 | Use Case Diagram | 33 |
| 6.3 | Sequence Diagram | 35 |
| 6.4 | Class Diagram | 37 |
| 6.5 | Activity Diagram | 39 |
| 7 | Module Description | 41 |
| 7.1 | Authentication Module | 41 |
| 7.2 | Driver Tracking Module | 43 |
| 7.3 | Passenger Interface Module | 46 |
| 7.4 | Map Visualization Module | 49 |
| 7.5 | Administrative Module | 51 |
| 7.6 | Database Synchronization Module | 53 |
| 8 | Database Design | 55 |
| 8.1 | Firestore Collections | 55 |
| 8.2 | Data Models | 58 |
| 8.3 | Data Schema | 60 |
| 9 | Implementation | 62 |
| 9.1 | Project Structure | 62 |
| 9.2 | Authentication Implementation | 64 |
| 9.3 | Driver Module Implementation | 66 |
| 9.4 | Passenger Module Implementation | 69 |
| 9.5 | Admin Module Implementation | 71 |
| 9.6 | Real-Time Location Streaming | 73 |
| 10 | Testing | 75 |
| 10.1 | Unit Testing | 75 |
| 10.2 | Integration Testing | 76 |
| 10.3 | Test Cases Table | 77 |
| 11 | Results and Screenshots | 80 |
| 12 | Advantages of the System | 85 |
| 13 | Limitations | 87 |
| 14 | Future Enhancements | 89 |
| 15 | Conclusion | 92 |
| 16 | Bibliography | 94 |

---

\newpage

---

# CHAPTER 1: INTRODUCTION

## 1.1 Background of Public Transport Systems

Public transportation is the backbone of urban and semi-urban mobility in India and across the developing world. According to the Ministry of Road Transport and Highways, India operates over 150,000 buses across State Road Transport Undertakings (SRTUs) including major corporations such as KSRTC (Karnataka State Road Transport Corporation), BMTC (Bangalore Metropolitan Transport Corporation), MTC (Metropolitan Transport Corporation, Chennai), APSRTC (Andhra Pradesh State Road Transport Corporation), TNSTC (Tamil Nadu State Transport Corporation), and numerous others.

These bus systems collectively serve billions of passenger trips annually, forming the most affordable and widely used mode of public transportation for commuters, students, and daily wage workers. The efficiency of these systems directly impacts economic productivity, urban congestion, environmental sustainability, and the quality of life of millions of citizens.

Despite their critical importance, the majority of Indian bus systems continue to operate with minimal technological integration. Passengers at bus stops have no reliable mechanism to determine when the next bus will arrive, which route it follows, or whether it has already passed. This information asymmetry creates a fundamental inefficiency: passengers spend excessive time waiting, often in harsh weather conditions, without any certainty about their transportation.

The advent of smartphones, GPS technology, cloud computing, and mobile internet has created an unprecedented opportunity to bridge this information gap. Modern smartphones are equipped with high-precision GPS receivers, cellular and Wi-Fi connectivity, powerful processors, and large displays — all of which can be leveraged to build real-time tracking solutions that transform the passenger experience.

## 1.2 Problems in Traditional Bus Tracking

The traditional bus transportation ecosystem suffers from several critical problems:

**1. Absence of Real-Time Information:** Passengers at bus stops have no way to determine the current location of approaching buses. Fixed timetables, if available, are frequently inaccurate due to traffic conditions, mechanical issues, or driver behavior. This creates anxiety and uncertainty for commuters who may have time-critical commitments.

**2. Excessive Waiting Times:** Studies conducted by the Indian Institute of Technology (IIT) and the Centre for Science and Environment (CSE) have documented that urban bus commuters in India spend an average of 15–45 minutes waiting at bus stops. In semi-urban and rural areas, this figure can exceed one hour. This wasted time has measurable economic implications when aggregated across millions of daily commuters.

**3. No Communication Channel:** There is no direct communication channel between bus operators and passengers. If a bus breaks down, is diverted, or is cancelled, passengers at downstream stops have no way to receive this information until the bus simply fails to arrive.

**4. Inefficient Route Management:** Bus drivers navigate predefined routes based on memory and experience. There is no systematic mechanism for recording, optimizing, or dynamically adjusting routes based on demand patterns, traffic conditions, or passenger feedback.

**5. Lack of Administrative Oversight:** Transport administrators have limited visibility into the real-time operational status of their fleet. Vehicle utilization, driver behavior, route adherence, and service punctuality are difficult to monitor without dedicated tracking infrastructure.

**6. Safety Concerns:** Passengers, particularly women and elderly users, may feel unsafe waiting at isolated bus stops for extended periods. Real-time tracking can mitigate this concern by enabling passengers to time their arrival at the bus stop.

**7. Shift to Private Vehicles:** The unreliability of public bus services contributes to growing private vehicle ownership, which exacerbates urban congestion, air pollution, and infrastructure strain.

## 1.3 Need for Real-Time Tracking Systems

The need for a real-time bus tracking system is driven by multiple converging factors:

**Technological Readiness:** India has over 750 million smartphone users (as of 2025), with affordable devices available across economic segments. Mobile internet penetration exceeds 60% of the population. GPS hardware is standard in all modern smartphones. Cloud platforms like Firebase offer serverless, pay-as-you-go infrastructure that eliminates the need for physical server deployments.

**User Expectations:** The success of ride-hailing applications such as Ola and Uber has established a baseline expectation among Indian commuters for real-time vehicle tracking and estimated arrival times. Passengers now expect similar transparency from public bus services.

**Government Initiatives:** The Government of India's Smart Cities Mission and the National Urban Transport Policy actively encourage the adoption of Intelligent Transport Systems (ITS) including real-time passenger information systems. Several state governments have initiated digitization of transport services, creating a favorable policy environment.

**Environmental Imperative:** By improving the reliability and attractiveness of public bus services, real-time tracking systems can contribute to modal shift — encouraging commuters to choose buses over private vehicles, thereby reducing carbon emissions and urban air pollution.

**Operational Efficiency:** Real-time tracking provides transport administrators with data-driven insights into fleet utilization, route efficiency, punctuality metrics, and driver performance — enabling evidence-based decision-making and resource optimization.

The proposed system addresses these needs by providing a lightweight, scalable, and cost-effective mobile application that requires no specialized hardware beyond the smartphones already carried by drivers and passengers.

## 1.4 Objectives of the Project

The primary objectives of this project are:

1. **To develop a cross-platform mobile application** using Flutter that enables real-time bus location tracking across Android and iOS devices from a single codebase.

2. **To implement GPS-based live location broadcasting** from bus drivers, updating the vehicle's position every 3 seconds via Firebase Realtime Database, ensuring near-instantaneous visibility for passengers.

3. **To provide an interactive map interface** using Google Maps SDK that allows passengers to view all nearby active buses, search for specific buses, and track individual buses with distance, ETA, speed, and heading information.

4. **To design and implement a proximity alert system** that notifies passengers when a tracked bus enters a configurable radius around their location, reducing unnecessary waiting time.

5. **To build a comprehensive route management system** that enables drivers to create, edit, and manage bus routes using Google Maps Directions API with support for intermediate stops and alternative route suggestions.

6. **To implement role-based authentication** using Firebase Authentication with distinct interfaces for Passengers, Drivers, and Administrators, including a driver approval workflow.

7. **To build an administrative module** that provides fleet monitoring, driver approval management, user account management, and system-wide statistics through a unified dashboard.

8. **To follow software engineering best practices** including Clean Architecture, separation of concerns, state management with Riverpod, comprehensive error handling, and security rules for database access control.

## 1.5 Scope of the Project

The scope of this project encompasses the following:

**In Scope:**
- Real-time GPS location broadcasting by authenticated bus drivers
- Live bus tracking on an interactive Google Map for passengers
- Multi-criteria bus search (name, number, type, city, state, route)
- Configurable proximity alert notifications
- Route creation with Google Maps Directions API
- Trip lifecycle management (start, pause, resume, end, auto-complete)
- Role-based authentication and authorization
- Admin dashboard with approval workflow and user management
- Firestore security rules and Realtime Database validation rules
- Android platform deployment and testing

**Out of Scope:**
- iOS App Store deployment (code is cross-platform ready but not published)
- Web deployment
- Integration with government transport management systems
- Payment or ticketing systems
- AI-based arrival prediction (proposed as future enhancement)
- Multi-language internationalization
- Offline mode for passengers

---

\newpage

---

# CHAPTER 2: LITERATURE SURVEY

## 2.1 Existing Bus Tracking Systems

The domain of real-time vehicle tracking and public transportation management has seen significant development over the past decade. This section provides an overview of existing systems and their capabilities, establishing the context within which the proposed BusTracker system is positioned.

### 2.1.1 Google Maps Transit

Google Maps provides public transit information in many cities worldwide, including several Indian metros. The service integrates official route data, timetables, and limited real-time information from partnering transit agencies. However, coverage in India is limited to select cities and routes. The system relies on agencies to provide GTFS (General Transit Feed Specification) data feeds, which many Indian SRTUs do not support. Additionally, real-time vehicle positions are only available where transit agencies actively publish GTFS-Realtime feeds.

### 2.1.2 Chalo App

Chalo is an Indian startup that provides live bus tracking in select Indian cities. The application shows real-time bus positions, ETA at stops, and pass management. However, Chalo's coverage is limited to cities where they have commercial partnerships with transport corporations. The system requires installation of dedicated GPS hardware on buses, making it cost-prohibitive for small or private operators.

### 2.1.3 Moovit

Moovit is a global public transit application that aggregates data from over 3,400 transit agencies across 112 countries. The platform combines official timetable data with crowdsourced real-time updates. While powerful in its coverage of Western cities, Moovit's presence in Indian semi-urban and rural areas is minimal. The system's effectiveness is heavily dependent on the density of its user community for crowdsourced data.

### 2.1.4 BMTC Tummoc

The Bangalore Metropolitan Transport Corporation (BMTC), in collaboration with Tummoc, offers a mobile application for tracking BMTC buses in Bangalore. The system uses GPS devices installed on buses to provide real-time tracking. While effective within its operational domain, the solution is city-specific and not generalizable to other transport operators without significant customization and infrastructure investment.

### 2.1.5 KSRTC SWIFT App

The Karnataka State Road Transport Corporation (KSRTC) offers its SWIFT application for booking and limited tracking of inter-city services. However, real-time tracking is inconsistent and primarily available for premium services.

### 2.1.6 Comparison with Proposed System

| Feature | Google Maps | Chalo | Moovit | BusTracker (Proposed) |
|---------|------------|-------|--------|----------------------|
| Real-Time GPS | Limited | Yes | Crowdsourced | Yes (Driver GPS) |
| Hardware Required | GTFS Feed | Dedicated GPS | None | Smartphone only |
| Coverage Model | Agency Partnership | Commercial | Crowdsourced | Self-hosted |
| Cost to Operator | High (GTFS setup) | High (hardware) | Free | Free (Firebase free tier) |
| Route Management | No | No | No | Yes (built-in) |
| Proximity Alerts | No | Limited | Yes | Yes (configurable) |
| Admin Dashboard | No | No | No | Yes |
| Open Architecture | No | No | No | Yes (Firebase + Flutter) |
| Multi-Role Support | No | Driver only | No | Passenger, Driver, Admin |

**Table 2.1:** Comparison of Existing Bus Tracking Systems

## 2.2 Intelligent Transport Systems

Intelligent Transport Systems (ITS) represent the application of information and communication technologies to transportation infrastructure and vehicles. The key components relevant to this project include:

### 2.2.1 Automatic Vehicle Location (AVL)

AVL systems use GPS, cellular triangulation, or a combination thereof to determine and transmit the geographic position of vehicles. Modern AVL implementations leverage satellite-based GPS (Global Positioning System) with an accuracy of 3–5 meters under open-sky conditions. The proposed BusTracker system implements AVL through the smartphone's GPS receiver, using the Geolocator package to access position data with configurable accuracy settings.

### 2.2.2 Real-Time Passenger Information Systems (RTPIS)

RTPIS provide passengers with dynamic information about vehicle arrival times, delays, and service disruptions. These systems typically combine AVL data with route models and historical patterns to generate ETA predictions. The BusTracker system implements a simplified RTPIS by computing Haversine distance and estimated time of arrival based on the bus's current speed and distance from the passenger's location.

### 2.2.3 Cloud-Based Architecture for ITS

Traditional ITS deployments require significant on-premises infrastructure — servers, databases, networking equipment, and dedicated operations teams. The emergence of cloud platforms such as Firebase, AWS, and Azure has dramatically reduced the barrier to entry for ITS implementations. Firebase, in particular, offers:

- **Realtime Database:** WebSocket-based synchronization with sub-second latency, ideal for live GPS streaming
- **Cloud Firestore:** Horizontally scalable document database with powerful querying, real-time listeners, and offline support
- **Firebase Authentication:** Managed identity service with email/password, phone, and social login providers
- **Firebase Cloud Messaging (FCM):** Cross-platform push notification delivery

The BusTracker system leverages this cloud-native architecture to achieve real-time performance without any server-side code or infrastructure management.

### 2.2.4 Geohash-Based Spatial Indexing

Efficient proximity queries in databases require spatial indexing. The BusTracker system uses **geohash encoding** — a hierarchical spatial data structure that subdivides geographic space into a grid of cells identified by alphanumeric strings. Geohashes enable range queries on a single indexed field, making them compatible with Firestore's limited indexing model. The system uses a precision of 9 characters, providing cell dimensions of approximately 4.77m × 4.77m — sufficient for vehicle-level positioning.

## 2.3 Review of Related Research Papers

### Paper 1

**Title:** "Real-Time Bus Tracking System Using GPS and Google Maps"
**Authors:** Manav Singhal, Anupam Shukla
**Publication:** International Conference on Computational Intelligence and Communication Networks (2012)

This seminal paper proposed a system architecture for real-time bus tracking using GPS modules connected to microcontrollers, transmitting location data via GSM/GPRS to a central server. The web-based interface displayed bus positions on Google Maps. While pioneering, this approach required dedicated hardware (GPS module + GSM modem + microcontroller) on each bus, making it cost-prohibitive for large-scale deployment. The BusTracker system improves upon this by eliminating dedicated hardware in favor of the driver's smartphone, which already contains GPS, cellular connectivity, and sufficient processing power.

### Paper 2

**Title:** "Smart Bus Management and Tracking System Using IoT"
**Authors:** K. Sujatha, P. Naga Malleswari
**Publication:** International Journal of Engineering and Advanced Technology (2019)

This paper presented an IoT-based bus management system using Raspberry Pi with GPS and GSM modules, communicating with a MySQL database backend. The system included student RFID attendance tracking and SMS-based parent notifications. The research highlighted the challenge of maintaining dedicated hardware across a fleet of vehicles. The BusTracker system adopts a software-only approach, leveraging the Firebase Realtime Database's WebSocket-based synchronization to achieve comparable real-time performance without IoT hardware.

### Paper 3

**Title:** "Development of Real-Time Bus Monitoring and Passenger Information System"
**Authors:** R. Zhang, Z. Li, Y. Liu
**Publication:** IEEE International Conference on Smart City (2016)

This paper described a system using 4G-connected Android tablets installed on buses, running a custom application that transmitted GPS data to a cloud backend. The passenger interface was a mobile web application showing bus positions on Baidu Maps. The research demonstrated that consumer mobile devices could serve as effective AVL terminals. The BusTracker system builds on this concept but targets a more cost-effective model where the driver's personal smartphone serves as the tracking device.

### Paper 4

**Title:** "An Analysis of Real-Time Transit Information Systems"
**Authors:** Brian Ferris, Kari Watkins, Alan Borning
**Publication:** Journal of Public Transportation (2010)

This influential paper from the University of Washington analyzed the OneBusAway system deployed in Seattle. The research demonstrated that access to real-time transit information reduced perceived wait times by 30% and actual wait times by 2 minutes on average. The study established empirical evidence for the value of real-time tracking systems in improving passenger satisfaction and public transit ridership — a finding that motivates the BusTracker project.

### Paper 5

**Title:** "Firebase as a Real-Time Database for Mobile Applications"
**Authors:** S. Chatterjee, N. Byun
**Publication:** International Conference on Cloud Computing and Big Data (2017)

This paper evaluated Firebase Realtime Database's performance characteristics for mobile applications requiring real-time data synchronization. The research reported average write-to-read latency of 200–500 milliseconds under typical load, with WebSocket connections providing persistent, low-overhead communication. These findings validate Firebase's suitability for real-time GPS tracking, where sub-second latency is desirable but not strictly required (3-second update intervals are sufficient for bus tracking).

---

\newpage

---

# CHAPTER 3: SYSTEM ANALYSIS

## 3.1 Existing System

The existing system for bus tracking in most Indian cities and towns operates on a manual, information-scarce model:

1. **Fixed Timetables:** Transport corporations publish printed or online timetables showing scheduled departure and arrival times for each route. These timetables assume ideal conditions and do not account for traffic, weather, mechanical failures, or other disruptions that are commonplace in daily operations.

2. **Manual Inquiry:** Passengers rely on asking fellow commuters, bus conductors, or depot staff about bus schedules and current positions. This information is inherently unreliable and limited in scope.

3. **Static Route Maps:** Some bus stops display route maps showing the sequence of stops. However, these maps provide no dynamic information about when the next bus on a given route will arrive.

4. **Phone-Based Customer Service:** Some transport corporations operate call centers where passengers can inquire about bus schedules. Response times are typically measured in minutes, and the information provided is often based on the same static timetables rather than real-time vehicle positions.

5. **No Driver Tracking:** Bus drivers operate without any systematic tracking. Fleet managers have no real-time visibility into vehicle positions, adherence to routes, or operational status. Driver accountability relies on manual processes such as logbooks and depot departure records.

## 3.2 Problems in Existing System

The existing manual system suffers from the following critical problems:

| Problem ID | Description | Impact |
|------------|-------------|--------|
| P1 | No real-time bus position visibility | Excessive passenger wait times |
| P2 | Static timetables become inaccurate | Missed buses and uncertainty |
| P3 | No digital communication channel | Passengers uninformed of delays |
| P4 | No route management tools for drivers | Inefficient route planning |
| P5 | No administrative fleet monitoring | Poor resource utilization |
| P6 | No proximity-based notifications | Passengers cannot time arrivals |
| P7 | No driver approval workflow | Security and accountability gap |
| P8 | No historical trip tracking | Cannot analyze service quality |

**Table 3.1:** Problems in the Existing System

These problems collectively result in a public bus system that is perceived as unreliable, time-wasting, and inconvenient — driving commuters toward private vehicles and ride-hailing services, which are more expensive and environmentally unsustainable.

## 3.3 Proposed System

The proposed BusTracker system addresses the identified problems through a mobile-first, cloud-native architecture:

**Role-Based Access:** The system supports three distinct user roles:

1. **Passenger:** Can view nearby buses on a map, search for specific buses, track individual buses in real-time, set proximity alerts, and manage their profile. No vehicle ownership or approval required.

2. **Driver:** Can create and manage bus routes, start and manage trips (broadcasting GPS location), and manage their vehicle and profile. Requires admin approval before accessing driver features.

3. **Administrator:** Can view system-wide statistics, approve or reject driver registrations, manage user accounts (suspend, ban, unsuspend, unban), and monitor the vehicle fleet.

**Real-Time Architecture:** The system uses a dual-database strategy:
- **Firebase Realtime Database** for high-frequency GPS updates (every 3 seconds) — optimized for write-heavy, real-time streaming workloads
- **Cloud Firestore** for structured data (users, vehicles, routes, trips, admin queue) — optimized for complex queries, data validation, and offline support

**Map Integration:** Google Maps SDK provides the interactive map interface, with the Directions API enabling route creation with polyline rendering, distance calculation, and duration estimation.

## 3.4 Advantages of Proposed System

| Advantage | Description |
|-----------|-------------|
| Real-time tracking | Live GPS positions with ≤2 second latency |
| No special hardware | Uses existing smartphones as GPS transmitters |
| Cross-platform | Single Flutter codebase for Android and iOS |
| Serverless backend | Firebase manages all infrastructure |
| Proximity alerts | Configurable radius-based bus approach notifications |
| Route management | Integrated route creation with Google Maps |
| Admin oversight | Comprehensive dashboard with approval workflows |
| Secure access | Firebase Auth + Firestore security rules |
| Scalable | Firebase auto-scales with demand |
| Cost-effective | Firebase free tier supports up to 100 simultaneous connections |

**Table 3.2:** Advantages of the Proposed System

## 3.5 Feasibility Study

### 3.5.1 Technical Feasibility

The proposed system is technically feasible based on the following assessment:

**Client-Side Technology:** Flutter 3.41.2 is a production-grade framework used by major applications (Google Pay, BMW, Alibaba). The framework provides:
- Hot reload for rapid development
- Native compilation for high performance
- Rich widget library for material design
- Extensive package ecosystem (pub.dev)

**Backend Technology:** Firebase is a Google-backed Backend-as-a-Service (BaaS) platform with:
- 99.95% uptime SLA for Blaze plan
- Global CDN with edge servers in Asia
- Real-time data synchronization via WebSocket
- Managed authentication with multiple providers
- Comprehensive security rules engine

**GPS Accuracy:** Modern smartphone GPS receivers provide accuracy of 3–15 meters, which is more than sufficient for bus tracking where precision at the bus-stop level (50–100 meters) is the primary requirement.

**Network Requirements:** The system requires mobile internet connectivity for both drivers (GPS upload) and passengers (map and data download). India's 4G/5G network coverage exceeds 95% of urban and 80% of semi-urban areas, and the data requirements are minimal (approximately 1–2 KB per GPS update).

**Development Expertise:** Flutter/Dart, Firebase, and Google Maps APIs are well-documented technologies with extensive community support, tutorials, and Stack Overflow presence — making them accessible for academic project development.

### 3.5.2 Economic Feasibility

| Component | Cost | Notes |
|-----------|------|-------|
| Flutter SDK | Free | Open-source (BSD license) |
| Firebase Spark Plan | Free | 1GB RTDB, 1GB Firestore storage, 50K reads/day |
| Google Maps API | Free tier | $200/month credit (covers ~28,500 map loads) |
| Android Studio | Free | Official IDE |
| Development Hardware | Existing | Personal laptop and smartphone |
| Google Play Store | $25 (one-time) | Developer account registration |
| Total Initial Cost | **$25** | Negligible for prototype deployment |

**Table 3.3:** Economic Feasibility Analysis

For production deployment serving up to 100 concurrent users, the Firebase Spark (free) plan is sufficient. The Google Maps Platform provides $200 in free monthly credits, covering approximately 28,500 map loads, 40,000 Directions API calls, or 28,500 Places API calls — more than adequate for a pilot deployment.

### 3.5.3 Operational Feasibility

**End Users (Passengers):** The application requires no training. The interface follows Google Maps conventions (pinch-to-zoom, tap markers for info, swipe for panels) that smartphone users are already familiar with. The search and alert features use standard UI patterns.

**End Users (Drivers):** Drivers require minimal orientation:
1. Register an account with vehicle details
2. Wait for admin approval
3. Create routes (one-time setup)
4. Start trip when departing, end trip when arriving

The GPS broadcasting runs automatically in the background during an active trip — the driver does not need to interact with the phone while driving.

**Administrators:** The admin dashboard is self-explanatory with labeled stat cards, action buttons with icons, and standard approval/rejection workflows. No specialized training is required.

**Infrastructure:** The system is entirely cloud-hosted on Firebase. There is no server infrastructure to provision, maintain, patch, or scale. Firebase handles all operational concerns including backups, scaling, security updates, and monitoring.

---

\newpage

---

# CHAPTER 4: SYSTEM REQUIREMENTS

## 4.1 Hardware Requirements

### 4.1.1 Development Hardware

| Component | Minimum Requirement | Recommended |
|-----------|-------------------|-------------|
| Processor | Intel Core i5 / AMD Ryzen 5 | Intel Core i7 / AMD Ryzen 7 |
| RAM | 8 GB | 16 GB |
| Storage | 20 GB free (SDK + emulator) | SSD with 50 GB free |
| Display | 1366 × 768 | 1920 × 1080 |
| Internet | 5 Mbps broadband | 10+ Mbps broadband |

**Table 4.1:** Development Hardware Requirements

### 4.1.2 Deployment Hardware (End-User Devices)

| Component | Passenger Device | Driver Device |
|-----------|-----------------|---------------|
| Platform | Android 6.0+ (API 23) | Android 6.0+ (API 23) |
| RAM | 2 GB minimum | 3 GB minimum |
| Storage | 100 MB free | 100 MB free |
| GPS | Not required (map viewing only) | Required (location broadcasting) |
| Internet | 3G/4G/Wi-Fi | 4G (stable for GPS streaming) |
| Sensors | — | GPS, Magnetometer (heading) |

**Table 4.2:** End-User Device Requirements

## 4.2 Software Requirements

### 4.2.1 Development Software

| Software | Version | Purpose |
|----------|---------|---------|
| Flutter SDK | 3.41.2 | Cross-platform UI framework |
| Dart SDK | 3.11.0 | Programming language |
| Android Studio | Latest | IDE and Android SDK management |
| Android SDK | API Level 36 (target) | Android build tools |
| Java Development Kit | 17 | Android Gradle build system |
| Kotlin | 2.3.10 | Android Gradle DSL |
| Gradle | 8.14 | Build automation |
| Android Gradle Plugin | 8.11.1 | Android build integration |
| Git | Latest | Version control |
| VS Code | Latest | Alternative code editor |

**Table 4.3:** Development Software Requirements

### 4.2.2 Runtime Dependencies

| Package | Version | License |
|---------|---------|---------|
| flutter_riverpod | 3.2.1 | MIT |
| go_router | 17.1.0 | BSD-3 |
| google_maps_flutter | 2.14.2 | BSD-3 |
| geolocator | 14.0.2 | MIT |
| firebase_core | 4.5.0 | BSD-3 |
| firebase_auth | 6.2.0 | BSD-3 |
| cloud_firestore | 6.1.3 | BSD-3 |
| firebase_database | 12.1.4 | BSD-3 |
| firebase_messaging | 16.1.2 | BSD-3 |
| flutter_local_notifications | 21.0.0 | BSD-3 |
| flutter_background_service | 5.1.0 | MIT |
| geoflutterfire_plus | 0.0.34 | MIT |
| freezed_annotation | 3.0.0 | MIT |
| json_annotation | 4.11.0 | BSD-3 |
| http | 1.4.0 | BSD-3 |

**Table 4.4:** Runtime Dependencies

## 4.3 Development Tools

| Tool | Purpose |
|------|---------|
| Firebase Console | Project management, Firestore, Auth, RTDB, Messaging |
| Google Cloud Console | Maps API key management, billing, quota monitoring |
| Android Emulator | Testing on virtual devices |
| Chrome DevTools | Network debugging, performance profiling |
| ADB (Android Debug Bridge) | Device deployment, log capture |
| Postman | Google Maps API endpoint testing |
| Firebase CLI | Firestore rules deployment, emulator suite |

**Table 4.5:** Development Tools

## 4.4 Technology Stack

### 4.4.1 Frontend: Flutter

Flutter is an open-source UI software development kit created by Google. It is used to develop cross-platform applications for Android, iOS, Linux, macOS, Windows, and web from a single codebase. Flutter uses the Dart programming language and renders UI through its own high-performance rendering engine (Skia/Impeller), bypassing platform-native UI components for pixel-perfect consistency.

**Key advantages for this project:**
- **Single codebase** for Android and iOS reduces development time by approximately 40%
- **Widget-based architecture** enables composition of complex UIs from simple building blocks
- **Hot reload** provides sub-second iteration during development
- **Native compilation** ensures smooth 60fps animations and map interactions
- **Rich ecosystem** with packages for maps, GPS, Firebase, and notifications

### 4.4.2 Backend: Firebase

Firebase is a comprehensive app development platform by Google that provides a suite of cloud services:

- **Firebase Authentication:** Manages user identity with email/password sign-in, handles account creation, deletion, and session management
- **Cloud Firestore:** NoSQL document database with real-time listeners, offline persistence, and powerful querying
- **Firebase Realtime Database:** JSON-tree database optimized for low-latency, high-frequency read/write operations via persistent WebSocket connections
- **Firebase Cloud Messaging (FCM):** Cross-platform push notification delivery service

### 4.4.3 Google Maps Platform

The Google Maps Platform provides the following APIs used in this project:

- **Maps SDK for Android:** Renders interactive maps with markers, polylines, and custom styling
- **Directions API:** Computes routes between locations with distance, duration, and encoded polylines
- **Places Autocomplete API:** Provides real-time place predictions as the user types
- **Place Details API:** Resolves place identifiers to geographic coordinates
- **Geocoding API:** Converts coordinates to human-readable addresses (reverse geocoding)

### 4.4.4 Technology Architecture Diagram

> **[DIAGRAM SUGGESTION: Technology Stack Diagram]**
> Create a layered diagram showing:
> - **Top Layer:** Flutter UI (Material Design widgets, Google Maps widget)
> - **Middle Layer:** Riverpod State Management (Providers, Notifiers)
> - **Logic Layer:** Clean Architecture (Entities, Repositories, Use Cases)
> - **Service Layer:** Firebase SDK, Location Service, Notification Service
> - **Cloud Layer:** Firebase Auth, Firestore, Realtime Database, FCM
> - **External APIs:** Google Maps SDK, Directions API, Places API

---

\newpage

---

# CHAPTER 5: SYSTEM ARCHITECTURE

## 5.1 Overall System Architecture

The BusTracker system follows a **Feature-First Clean Architecture** pattern, organizing code by business features rather than technical layers. Each feature module (Auth, Driver, Passenger, Admin) contains its own domain, data, and presentation layers, ensuring high cohesion and low coupling between modules.

The overall architecture comprises four primary tiers:

**Tier 1 – Presentation Layer (Flutter UI):**
This tier contains all user-facing widgets, screens, and navigation logic. It uses Flutter's widget tree model for declarative UI construction. Screens are organized within feature modules and connected through GoRouter's declarative routing system with authentication-based redirects.

**Tier 2 – State Management Layer (Riverpod 3.x):**
This tier mediates between the UI and business logic. Riverpod providers expose reactive data streams that the UI can watch for changes. The provider hierarchy includes:
- `Provider` for service singletons (repositories, services)
- `StreamProvider` for real-time data (auth state, GPS, Firestore listeners)
- `FutureProvider` for one-shot reads (vehicle details, route details)
- `NotifierProvider` for complex interactive state (trip controls, search, alerts)

**Tier 3 – Domain/Data Layer:**
This tier contains business entities (immutable data classes generated by Freezed), abstract repository contracts (pure Dart interfaces), and concrete repository implementations (Firebase-backed). The abstraction ensures that the presentation layer has no direct dependency on Firebase — facilitating testing and potential backend migration.

**Tier 4 – Cloud Services Layer (Firebase):**
This tier comprises the Firebase services that provide authentication, data storage, real-time synchronization, and push notifications. All communication with Firebase is mediated through the service layer (`FirestoreService`, `RealtimeDbService`, `LocationService`, `NotificationService`).

> **[DIAGRAM SUGGESTION: Overall System Architecture]**
> Create a 4-tier block diagram:
> ```
> ┌──────────────────────────────────────┐
> │     PRESENTATION (Flutter Screens)    │
> │   Login │ Passenger │ Driver │ Admin  │
> ├──────────────────────────────────────┤
> │      STATE MANAGEMENT (Riverpod)      │
> │  Providers │ Notifiers │ Streams      │
> ├──────────────────────────────────────┤
> │    DOMAIN / DATA (Clean Architecture) │
> │  Entities │ Repositories │ Services   │
> ├──────────────────────────────────────┤
> │         FIREBASE CLOUD SERVICES       │
> │  Auth │ Firestore │ RTDB │ FCM       │
> └──────────────────────────────────────┘
> ```

## 5.2 Client-Server Model

The BusTracker application operates on a **client-heavy, serverless** model where all application logic resides on the client device, and the server (Firebase) serves as a managed data store and authentication provider.

### 5.2.1 Client Responsibilities

| Responsibility | Implementation |
|---------------|---------------|
| User interface rendering | Flutter widget tree |
| Authentication flow management | AuthController + FirebaseAuth SDK |
| GPS position acquisition | Geolocator package + LocationService |
| Location data publishing | RealtimeDbService (RTDB writes) |
| Map rendering and interaction | Google Maps Flutter plugin |
| Route computation | Google Directions API (HTTP) |
| Place search | Google Places Autocomplete API (HTTP) |
| Proximity calculation | GeoUtils (Haversine formula) |
| Alert monitoring | BusAlertMonitor (30-second poll) |
| Push notification display | flutter_local_notifications |
| Offline data persistence | Firestore SDK built-in offline cache |

**Table 5.1:** Client-Side Responsibilities

### 5.2.2 Server Responsibilities (Firebase)

| Responsibility | Firebase Service |
|---------------|-----------------|
| User identity management | Firebase Authentication |
| Structured data storage | Cloud Firestore |
| Real-time GPS streaming | Firebase Realtime Database |
| Push notification delivery | Firebase Cloud Messaging |
| Data validation | Firestore Security Rules + RTDB Validation Rules |
| Access control | Security rules with role-based checks |
| Automatic scaling | Firebase infrastructure |
| Data backup | Automatic daily Firestore backups |

**Table 5.2:** Server-Side (Firebase) Responsibilities

### 5.2.3 Client-Server Communication

All communication between the Flutter client and Firebase follows two patterns:

1. **Request-Response (Firestore):** For CRUD operations, the client sends write requests to Firestore, which validates them against security rules and returns success/failure responses. Read operations can be one-shot (Future) or continuous (Stream).

2. **Persistent WebSocket (Realtime Database):** For GPS streaming, the client maintains a WebSocket connection to Firebase Realtime Database. Writes propagate to all connected listeners within 200–500 milliseconds, achieving near-real-time synchronization.

## 5.3 Firebase Cloud Architecture

### 5.3.1 Dual-Database Strategy

A critical architectural decision in this project is the use of **two Firebase database products** for different workloads:

| Characteristic | Cloud Firestore | Realtime Database |
|----------------|----------------|-------------------|
| Data Model | Document-collection | JSON tree |
| Query Support | Rich (compound queries, indexes) | Basic (orderBy, equalTo) |
| Offline Support | Full (write queue + cache) | Limited |
| Write Latency | 100–300ms | 50–150ms |
| Real-time Sync | Snapshot listeners | WebSocket (always-on) |
| Pricing Model | Per operation | Per bandwidth + storage |
| **Used For** | Users, vehicles, routes, trips, admin queue | Live GPS positions |

**Table 5.3:** Firestore vs. Realtime Database Comparison

**Firestore** is used for all structured, queryable data that requires complex access patterns — user profiles, vehicle records, route definitions, trip histories, and administrative data. Its rich query engine supports compound queries with multiple conditions, ordering, and pagination.

**Realtime Database** is used exclusively for live GPS positions because:
1. Writes are cheaper and faster (latency-optimized for high-frequency updates)
2. The WebSocket-based sync model provides the lowest possible latency
3. The data structure is simple (single node per vehicle, overwritten every 3 seconds)
4. The pricing model (bandwidth-based) is more favorable for frequent small writes

### 5.3.2 Firebase Project Configuration

| Parameter | Value |
|-----------|-------|
| Firebase Project ID | bustracker-chandru |
| RTDB Region | asia-southeast1 (Singapore) |
| Firestore Region | Default (nam5/us-central) |
| Android Package | com.chandru.bustracker |
| Auth Providers Enabled | Email/Password |
| FCM Channels | bus_alerts, trip_updates, login_alerts |

**Table 5.4:** Firebase Project Configuration

## 5.4 Real-Time Data Streaming

The real-time GPS streaming pipeline is the core technical component of the system. The data flow is as follows:

### 5.4.1 Driver → Firebase (GPS Publishing)

When a driver starts a trip, the system initiates a GPS position stream with the following configuration:

| Parameter | Value |
|-----------|-------|
| Update Interval | 3,000 milliseconds |
| Distance Filter | 5 meters |
| Accuracy | High (GPS + network) |
| Background Mode | Enabled (foreground service notification) |

**Table 5.5:** GPS Stream Configuration

Each GPS position update triggers two operations:

1. **RTDB Write (every update):** The vehicle's node at `/liveLocations/{vehicleId}` is overwritten with the new position data including latitude, longitude, heading, speed, timestamp, and metadata.

2. **Firestore Geohash Update (throttled to 30 seconds):** The vehicle document's `geohash` field is updated for spatial indexing. This throttling reduces Firestore write costs while maintaining adequate spatial accuracy for nearby-bus queries.

### 5.4.2 Firebase → Passenger (GPS Consumption)

Passengers consume GPS data through two mechanisms:

1. **Nearby Bus Discovery:** Firestore query on the `vehicles` collection, filtered by `isActive == true` and geohash range (proximity filter applied client-side using Haversine distance calculation). This stream is established when the passenger views the map.

2. **Individual Bus Tracking:** Direct Realtime Database listener on `/liveLocations/{vehicleId}`. This provides the highest-frequency updates for the specific bus being tracked, enabling responsive marker movement, distance calculation, and ETA estimation.

### 5.4.3 Trip Auto-Completion

The GPS stream includes logic to automatically detect when the bus reaches the end of its route:

1. Each GPS update calculates the Haversine distance from the current position to the route's end location
2. If the distance is within 200 meters, the trip is automatically completed
3. A local notification informs the driver: "Trip auto-completed — you've reached the destination"
4. The GPS stream is terminated and the vehicle's RTDB node is cleaned up

> **[DIAGRAM SUGGESTION: Real-Time Data Flow Diagram]**
> Create a flow diagram showing:
> ```
> Driver Phone (GPS) → Geolocator → TripController
>          ↓                              ↓
>   RTDB Write (3s)              Firestore Geohash (30s)
>          ↓                              ↓
>   /liveLocations/{vehicleId}    vehicles/{vehicleId}.geohash
>          ↓                              ↓
>   Passenger Tracking Screen    Passenger Map (nearby query)
>          ↓                              ↓
>   Live Marker + ETA + Speed    Bus Markers on Map
> ```

---

\newpage

---

# CHAPTER 6: SYSTEM DESIGN

## 6.1 Data Flow Diagram (DFD)

### 6.1.1 Context Diagram (Level 0)

The context diagram shows the BusTracker system as a single process with three external entities:

> **[DIAGRAM SUGGESTION: Level 0 DFD]**
> ```
> ┌──────────┐                         ┌──────────┐
> │ PASSENGER │◄──── Bus Locations ────│          │
> │           │──── Location/Search ──►│          │
> └──────────┘                         │          │
>                                      │ BUSTRACKER│
> ┌──────────┐                         │  SYSTEM   │
> │  DRIVER   │──── GPS Location ─────►│          │
> │           │◄── Trip Confirmation ──│          │
> └──────────┘                         │          │
>                                      │          │
> ┌──────────┐                         │          │
> │  ADMIN    │◄── System Reports ────│          │
> │           │──── Commands ─────────►│          │
> └──────────┘                         └──────────┘
> ```

### 6.1.2 Level 1 DFD

The Level 1 DFD decomposes the system into five major processes:

> **[DIAGRAM SUGGESTION: Level 1 DFD]**
>
> **Process 1.0 — Authentication:**
> - Input: User credentials (email, password, role)
> - Output: Authenticated session, user profile
> - Data Store: D1 (users collection)
>
> **Process 2.0 — Route Management:**
> - Input: Start location, stops, end location
> - Output: Encoded route with polyline
> - Data Store: D2 (routes collection)
>
> **Process 3.0 — Trip Management:**
> - Input: Route selection, GPS stream
> - Output: Live location updates
> - Data Stores: D3 (trips collection), D4 (liveLocations RTDB)
>
> **Process 4.0 — Passenger Services:**
> - Input: User location, search criteria, alert settings
> - Output: Nearby buses, search results, proximity alerts
> - Data Stores: D1, D2, D3, D4, D5 (vehicles collection)
>
> **Process 5.0 — Administration:**
> - Input: Admin commands (approve, reject, suspend, ban)
> - Output: Updated user/driver status, statistics
> - Data Stores: D1, D5, D6 (adminQueue collection)

### 6.1.3 Level 2 DFD — Trip Management

> **[DIAGRAM SUGGESTION: Level 2 DFD — Trip Management]**
>
> **Process 3.1 — Start Trip:**
> Input: routeId, vehicleId, current GPS position
> Validation: Check no active trip exists, verify proximity to route start (≤200m)
> Output: New trip document in D3, vehicle updated in D5
>
> **Process 3.2 — Publish Location:**
> Input: GPS position stream (every 3 seconds)
> Output: RTDB update (D4), Firestore geohash update (D5, throttled 30s)
>
> **Process 3.3 — Pause/Resume Trip:**
> Input: Trip control command
> Output: Trip status update in D3, GPS stream pause/resume
>
> **Process 3.4 — End Trip:**
> Input: Driver command or auto-completion trigger (within 200m of route end)
> Output: Trip marked completed in D3, vehicle cleared in D5, RTDB node removed from D4

## 6.2 Use Case Diagram

> **[DIAGRAM SUGGESTION: Use Case Diagram]**
>
> **Actors:** Passenger, Driver, Administrator, System (for auto-actions)
>
> **Passenger Use Cases:**
> - UC1: View Nearby Buses on Map
> - UC2: Search Buses (by name, number, type, city, route)
> - UC3: Track Individual Bus (live GPS, distance, ETA, speed)
> - UC4: Set Proximity Alert
> - UC5: Manage Profile
> - UC6: View Route Details
> - UC7: Login / Register
>
> **Driver Use Cases:**
> - UC8: Register with Vehicle Details
> - UC9: Create Route (with Google Maps)
> - UC10: Start Trip
> - UC11: Pause / Resume Trip
> - UC12: End Trip
> - UC13: Manage Vehicle Details
> - UC14: View Trip History
> - UC15: Manage Profile
>
> **Administrator Use Cases:**
> - UC16: View Dashboard Statistics
> - UC17: Approve / Reject Driver Registration
> - UC18: Suspend / Unsuspend User
> - UC19: Ban / Unban User
> - UC20: Monitor Fleet
>
> **System Use Cases:**
> - UC21: Auto-Complete Trip (proximity to route end)
> - UC22: Fire Proximity Alert Notification
> - UC23: Repair Mismatched Approval Statuses
>
> **Relationships:**
> - UC10 «includes» UC11 (trip must exist to pause)
> - UC8 «extends» UC17 (triggers approval workflow)
> - UC3 «includes» UC6 (route displayed on tracking screen)

## 6.3 Sequence Diagram

### 6.3.1 Driver Trip Start Sequence

> **[DIAGRAM SUGGESTION: Sequence Diagram — Trip Start]**
>
> Participants: Driver, DriverUI, TripController, DriverRepository, Firestore, RTDB, LocationService
>
> ```
> Driver → DriverUI: Select route, tap "Start Trip"
> DriverUI → TripController: startTrip(routeId, vehicleId, driverId)
> TripController → LocationService: getCurrentPosition()
> LocationService → TripController: Position(lat, lng)
> TripController → DriverRepository: startTrip(routeId, vehicleId, driverId, lat, lng)
> DriverRepository → DriverRepository: getActiveTrip(driverId) → null ✓
> DriverRepository → Firestore: getDocument(routes, routeId)
> Firestore → DriverRepository: Route document
> DriverRepository → DriverRepository: haversineDistance(current, routeStart) ≤ 200m ✓
> DriverRepository → Firestore: setDocument(trips, tripData)
> DriverRepository → Firestore: updateDocument(vehicles, {currentTripId, isActive: true})
> Firestore → DriverRepository: Success
> DriverRepository → TripController: TripEntity
> TripController → LocationService: getPositionStream(interval: 3000ms)
> LocationService → TripController: Stream<Position> (continuous)
> loop [Every 3 seconds]
>   TripController → RTDB: updateLiveLocation(vehicleId, lat, lng, heading, speed)
>   TripController → TripController: Check distance to route end
>   alt [distance ≤ 200m]
>     TripController → DriverRepository: endTrip(tripId, vehicleId)
>     TripController → NotificationService: showTripNotification("Trip auto-completed")
>   end
> end
> ```

### 6.3.2 Passenger Bus Tracking Sequence

> **[DIAGRAM SUGGESTION: Sequence Diagram — Bus Tracking]**
>
> Participants: Passenger, PassengerUI, RTDB, Firestore, MapWidget
>
> ```
> Passenger → PassengerUI: Tap bus marker / Select bus
> PassengerUI → Firestore: getVehicle(vehicleId)
> Firestore → PassengerUI: VehicleEntity
> PassengerUI → Firestore: getRoute(routeId)
> Firestore → PassengerUI: Route with polyline
> PassengerUI → MapWidget: Draw polyline, zoom to bus
> PassengerUI → RTDB: watchVehicleLocation(vehicleId)
> loop [Real-time stream]
>   RTDB → PassengerUI: {lat, lng, heading, speed, timestamp}
>   PassengerUI → PassengerUI: Calculate distance (Haversine)
>   PassengerUI → PassengerUI: Calculate ETA (distance / speed)
>   PassengerUI → PassengerUI: Determine heading (approaching/retreating)
>   PassengerUI → MapWidget: Update bus marker position
>   PassengerUI → UI: Update distance, ETA, speed display
> end
> ```

## 6.4 Class Diagram

> **[DIAGRAM SUGGESTION: Class Diagram]**
>
> **Entity Classes:**
> ```
> ┌─────────────────────────┐
> │      UserEntity          │
> ├─────────────────────────┤
> │ + uid: String            │
> │ + email: String          │
> │ + role: UserRole         │
> │ + displayName: String?   │
> │ + isActive: bool         │
> │ + isBanned: bool         │
> │ + approvalStatus: String │
> │ + vehicleId: String?     │
> │ + licenseNumber: String? │
> │ + createdAt: DateTime    │
> └─────────────────────────┘
>
> ┌─────────────────────────┐
> │     VehicleEntity        │
> ├─────────────────────────┤
> │ + vehicleId: String      │
> │ + busName: String        │
> │ + busNumber: String      │
> │ + busType: String        │
> │ + seatCapacity: int      │
> │ + driverId: String       │
> │ + isActive: bool         │
> │ + geohash: String?       │
> │ + currentTripId: String? │
> │ + currentRouteId: String?│
> │ + location: LocationPoint│
> └─────────────────────────┘
>
> ┌─────────────────────────┐
> │      RouteEntity         │
> ├─────────────────────────┤
> │ + routeId: String        │
> │ + vehicleId: String      │
> │ + driverId: String       │
> │ + name: String           │
> │ + startLocation: LocPt   │
> │ + endLocation: LocPt     │
> │ + stops: List<LocPt>     │
> │ + encodedPolyline: String│
> │ + distanceMeters: int    │
> │ + durationSeconds: int   │
> └─────────────────────────┘
>
> ┌─────────────────────────┐
> │       TripEntity         │
> ├─────────────────────────┤
> │ + tripId: String         │
> │ + routeId: String        │
> │ + vehicleId: String      │
> │ + driverId: String       │
> │ + status: String         │
> │ + startedAt: DateTime    │
> │ + pausedAt: DateTime?    │
> │ + completedAt: DateTime? │
> └─────────────────────────┘
>
> ┌─────────────────────────┐
> │      AlertEntity         │
> ├─────────────────────────┤
> │ + alertId: String        │
> │ + vehicleId: String      │
> │ + busName: String        │
> │ + radiusKm: double       │
> │ + isActive: bool         │
> │ + createdAt: DateTime    │
> └─────────────────────────┘
>
> ┌─────────────────────────┐
> │     AdminRequest         │
> ├─────────────────────────┤
> │ + requestId: String      │
> │ + driverUid: String      │
> │ + driverEmail: String    │
> │ + driverName: String?    │
> │ + status: String         │
> │ + requestedAt: DateTime  │
> │ + reviewedAt: DateTime?  │
> │ + rejectionReason: String│
> └─────────────────────────┘
> ```
>
> **Repository Interfaces:**
> ```
> «interface» AuthRepository
>   + authStateChanges: Stream<UserEntity?>
>   + login(email, password): Future<UserEntity?>
>   + registerPassenger(email, password): Future<UserEntity?>
>   + registerDriver({...}): Future<UserEntity?>
>   + signOut(): Future<void>
>
> «interface» DriverRepository
>   + getVehicle(vehicleId): Future<VehicleEntity?>
>   + createRoute(route): Future<void>
>   + startTrip({...}): Future<TripEntity>
>   + endTrip(tripId, vehicleId): Future<void>
>   + publishLocation({...}): Future<void>
>
> «interface» PassengerRepository
>   + watchNearbyVehicles({lat, lng, radius}): Stream
>   + searchVehicles({...}): Future<List<VehicleEntity>>
>   + watchVehicleLocation(vehicleId): Stream
>   + createAlert(alert): Future<void>
>
> «interface» AdminRepository
>   + watchPendingRequests(): Stream
>   + approveDriver(reqId, uid, reviewer): Future<void>
>   + rejectDriver(reqId, uid, reviewer, reason): Future<void>
>   + getDashboardStats(): Future<Map>
> ```

## 6.5 Activity Diagram

### 6.5.1 Driver Registration Activity

> **[DIAGRAM SUGGESTION: Activity Diagram — Driver Registration]**
> ```
> [Start]
>    ↓
> Enter Email on Login Screen
>    ↓
> ◇ Email exists in system?
> │ Yes → Show Password Screen → Login
> │ No  ↓
> Show Role Selection
>    ↓
> ◇ Select Role
> │ Passenger → Passenger Registration → [End: Passenger Home]
> │ Driver   ↓
> Driver Registration Step 1
> (Name, License, Password)
>    ↓
> ◇ Validation passes?
> │ No  → Show Error → [Loop back]
> │ Yes ↓
> Driver Registration Step 2
> (Bus Name, Number, Type, Capacity)
>    ↓
> ◇ Validation passes?
> │ No  → Show Error → [Loop back]
> │ Yes ↓
> Create Firebase Auth Account
>    ↓
> Create User Document (approvalStatus: pending)
>    ↓
> Create Vehicle Document
>    ↓
> Create AdminQueue Entry (status: pending)
>    ↓
> Redirect to Pending Approval Screen
>    ↓
> ◇ Admin approves?
> │ Yes → Redirect to Driver Home → [End]
> │ No  → Show Rejection Message → [End]
> ```

### 6.5.2 Passenger Bus Tracking Activity

> **[DIAGRAM SUGGESTION: Activity Diagram — Bus Tracking]**
> ```
> [Start]
>    ↓
> Open App → Login / Auto-login
>    ↓
> Passenger Home (Map View)
>    ↓
> ◇ Location permission granted?
> │ No  → Request Permission → ◇ Granted? → No → Show message
> │ Yes ↓
> Fetch User GPS Position
>    ↓
> Query Nearby Active Buses (Firestore)
>    ↓
> Display Bus Markers on Map
>    ↓
> ◇ User taps a bus marker?
> │ No  → [Idle: Wait for interaction]
> │ Yes ↓
> Open Bus Tracking Screen
>    ↓
> Fetch Vehicle + Route Details
>    ↓
> Draw Route Polyline on Map
>    ↓
> Subscribe to RTDB /liveLocations/{vehicleId}
>    ↓
> [Loop]
> │ Receive GPS Update
> │ Update Bus Marker
> │ Calculate Distance + ETA
> │ Display Speed + Heading
> │ ◇ Bus within alert radius? → Fire Notification
> │ ◇ User exits? → Unsubscribe → [End]
> [Continue Loop]
> ```

---

\newpage

---

# CHAPTER 7: MODULE DESCRIPTION

## 7.1 Authentication Module

### 7.1.1 Overview

The Authentication Module manages user identity across the entire application. It is implemented using Firebase Authentication for credential management and Cloud Firestore for storing extended user profile data. The module supports three user roles — Passenger, Driver, and Administrator — with distinct registration flows and post-authentication routing.

### 7.1.2 Smart Login Flow

The login experience follows a modern email-first approach inspired by Google's sign-in flow:

**Step 1 — Email Entry:** The user enters their email address. The system performs a two-stage existence check:
1. Queries Firestore's `users` collection for a document where the email matches
2. Probes Firebase Auth by attempting to sign in with a dummy password and analyzing the error code

If the email exists, the user proceeds to the password step. If not, the user is directed to role selection for registration.

**Step 2a — Password Entry (Existing User):** The password screen displays the verified email and provides a password field. Upon successful authentication, the system reads the user's Firestore document to determine their role and redirects accordingly:
- Passenger → `/home`
- Driver (approved) → `/driver-home`
- Driver (pending) → `/pending-approval`
- Admin → `/admin-home`

**Step 2b — Role Selection (New User):** New users choose their role:
- Selecting "Passenger" navigates to the Passenger Registration Screen
- Selecting "Driver" navigates to the Driver Registration Screen

### 7.1.3 Driver Registration and Approval

Driver registration is a multi-step process:

1. **Step 1 (Personal Details):** Name, license number, password, confirm password
2. **Step 2 (Bus Details):** Bus name, license plate number, bus type (dropdown with 7 options), seat capacity

Upon submission, the system performs three Firestore writes in sequence:
1. Creates the `users/{uid}` document with `approvalStatus: 'pending'` and `isActive: false`
2. Creates the `vehicles/{vehicleId}` document with vehicle details
3. Creates an `adminQueue/{requestId}` document for the admin approval workflow

The driver is then redirected to a Pending Approval Screen where they wait until an administrator approves their registration.

### 7.1.4 Demo Login System

For testing and demonstration purposes, the system provides three quick-login buttons:
- **Demo Passenger:** `passenger@bustracker.com` / `demo123!`
- **Demo Driver:** `driver@bustracker.com` / `demo123!`
- **Demo Admin:** `admin@bustracker.com` / `demo123!`

These accounts are pre-configured in Firebase with appropriate roles and approval statuses.

### 7.1.5 Security Implementation

- All password storage is managed by Firebase Authentication (bcrypt hashing)
- Firestore security rules validate that users can only read/write documents they are authorized to access
- The `signOut()` method follows a defensive pattern: `disableNetwork()` → `signOut()` → `enableNetwork()` to prevent Firestore permission errors during the brief window where listeners are active but the user is no longer authenticated

### 7.1.6 Login Notification

Upon successful login or registration, the system sends a local push notification ("Login Successful") and displays a welcome SnackBar with role-specific information:
- Passenger: "You can now search buses, view routes, track buses live, and receive bus alerts."
- Driver: "You can now create routes, start trips, and share your location with passengers."
- Admin: "You can now manage drivers, approve registrations, and monitor the fleet."

## 7.2 Driver Tracking Module

### 7.2.1 Overview

The Driver Tracking Module is the most complex feature module in the system, comprising route management, trip lifecycle control, and real-time GPS broadcasting. It contains approximately 5,275 lines of Dart code across 7 files.

### 7.2.2 Route Management

Drivers create routes through the `CreateRouteScreen` — a comprehensive Google Maps-based route builder with the following capabilities:

**Route Creation Flow:**
1. Set the start location (search via Google Places Autocomplete or long-press on map)
2. Optionally add intermediate stops (up to 23 waypoints — Google Directions API limit)
3. Set the end location
4. The system calls the Google Directions API to compute the route
5. Up to 3 alternative routes are displayed; the driver selects the preferred one
6. The route is saved to Firestore with the encoded polyline, distance, and duration

**Route Editing:** Existing routes can be edited by modifying stops, start, or end locations. The system distinguishes between creating a new route and updating an existing one based on the presence of an `existingRoute.routeId`.

**Route Display:** The driver's route list shows expandable cards with route name, start/end locations, stops, distance, and duration. Each card has edit and delete options.

### 7.2.3 Trip Lifecycle

The trip lifecycle is managed by the `TripController` notifier with the following states:

| State | Description | GPS Active |
|-------|-------------|-----------|
| No Active Trip | Driver is on the home screen | No |
| Starting | Trip initialization in progress | No |
| Active | Trip is running, GPS broadcasting | Yes |
| Paused | Trip temporarily paused | No |
| Auto-Completing | Trip ending due to proximity to route end | Stopping |
| Completed | Trip has ended | No |

**Table 7.1:** Trip States

**Start Trip Validation:**
1. No existing active trip for the driver
2. Selected route exists in Firestore
3. Driver's current GPS position is within 200 meters of the route's start location

**GPS Broadcasting:** During an active trip, the GPS stream maintains a foreground service notification (Android requirement for background location access). Each position update:
1. Writes to RTDB: `latitude, longitude, heading, speed, timestamp, driverId, tripId, isActive`
2. Every 30 seconds: updates the vehicle's `geohash` field in Firestore for spatial queries

**Auto-Completion:** If the driver's position comes within 200 meters of the route's end location, the trip automatically completes. This ensures that even if the driver forgets to end the trip, the GPS broadcasting stops at the destination.

### 7.2.4 Vehicle Management

The driver profile screen displays vehicle details (bus name, number, type, capacity) and provides an edit sheet for modifying these details. The vehicle's active status is automatically managed by trips — it becomes "Running" when a trip starts and "Idle" when the trip ends.

## 7.3 Passenger Interface Module

### 7.3.1 Overview

The Passenger Interface Module provides the primary consumer experience — discovering, searching, and tracking buses. The module is designed for simplicity and usability, presenting complex real-time data through an intuitive map-centric interface.

### 7.3.2 Map Home Screen

The passenger home screen displays an interactive Google Map showing:
- The user's current location (blue dot marker)
- Nearby active buses within a configurable search radius (default: 5 km, range: 1–50 km)
- A draggable radius slider for adjusting the search area
- A companion list panel showing nearby buses sorted by distance

**Nearby Bus Discovery:** The system queries the Firestore `vehicles` collection for active vehicles with geohash values within the search radius. Client-side Haversine distance filtering ensures accuracy, and a cap of 100 documents prevents excessive reads.

### 7.3.3 Bus Search

The search screen provides multi-criteria searching across two dimensions:

**Vehicle Search Fields:**
- Bus Name (text)
- Bus Number (license plate)
- Bus Type (dropdown: government, tourist, private, school, college, staff, others)

**Location Search Fields:**
- State (dropdown: 33 Indian states/UTs)
- District (text)
- City/Town (text)

**Route Search Fields:**
- Route Name (text)
- Route From (text)
- Route To (text)

The search implementation queries the Firestore `routes` collection to find matching routes, extracts their vehicle IDs, then fetches the corresponding vehicle documents. Results are displayed in a card list with distance, bus type, and action buttons to track or view details.

### 7.3.4 Live Bus Tracking

The BusTrackingScreen provides a comprehensive real-time tracking interface:

| Feature | Implementation |
|---------|---------------|
| Live Bus Position | RTDB stream → bus marker updated on map |
| User Position | GPS stream → user marker displayed |
| Route Visualization | Encoded polyline decoded and drawn on map |
| Distance | Haversine distance from user to bus |
| ETA | Distance ÷ bus speed (with minimum 30 km/h floor) |
| Speed Display | From RTDB speed field (m/s → km/h conversion) |
| Heading Analysis | Compares consecutive positions → "Approaching" or "Moving Away" |
| On-Route Detection | Checks if bus is within 100m of any point on the route polyline |
| Route Details Panel | Collapsible bottom sheet with start, stops, end, distance, duration |

**Table 7.2:** Bus Tracking Screen Features

### 7.3.5 Proximity Alert System

The alert system allows passengers to be notified when a specific bus approaches their location:

**Alert Creation:**
1. Passenger selects a bus (from map, search, or tracking screen)
2. Specifies alert radius (default: 2 km, range: 0.5–50 km)
3. Alert is stored in Firestore subcollection: `users/{uid}/alerts/{alertId}`

**Alert Monitoring (BusAlertMonitor):**
1. Runs as a Riverpod Notifier, polling every 30 seconds
2. Reads all active alerts for the current user
3. For each alert, fetches the bus's live position from RTDB
4. Calculates Haversine distance from user position to bus position
5. If distance ≤ alert radius and bus hasn't been notified yet → fires local push notification
6. Maintains a `_notifiedVehicleIds` set to prevent duplicate notifications
7. If bus later moves outside the radius, it is removed from the set (re-arming the notification)

## 7.4 Map Visualization Module

### 7.4.1 Google Maps Integration

The application uses the `google_maps_flutter` package to render interactive Google Maps across multiple screens:

| Screen | Map Features Used |
|--------|------------------|
| Passenger Home | Markers (nearby buses, user location), radius circle |
| Bus Tracking | Bus marker, user marker, route polyline, camera animation |
| Create Route | Start/end markers, stop markers, route polyline, long-press to pick |
| View All Buses | Bus markers with distance labels |

**Table 7.3:** Map Usage Across Screens

### 7.4.2 Dark Theme Map Styling

The application applies a comprehensive dark mode JSON style to all map instances, featuring:
- Dark grey base map color
- Simplified road colors (dark grey with light grey labels)
- Muted water bodies (dark blue)
- Reduced POI visibility
- High-contrast markers for bus and user positions

The dark map style is defined as a 163-line JSON constant and applied through the `GoogleMap` widget's `style` parameter.

### 7.4.3 Custom Markers

Bus markers are differentiated by state:
- **Active bus (on trip):** Green bus icon
- **Idle bus:** Grey bus icon
- **Selected bus:** Highlighted with blue border
- **User position:** Blue circle dot

## 7.5 Administrative Module

### 7.5.1 Dashboard

The admin dashboard provides at-a-glance system metrics through stat cards:

| Metric | Source |
|--------|--------|
| Total Users | Firestore `users` collection count |
| Drivers | Users where role = 'driver' |
| Passengers | Users where role = 'passenger' |
| Total Vehicles | Firestore `vehicles` collection count |
| Pending Approvals | Firestore `adminQueue` where status = 'pending' |
| Active Trips | Firestore `trips` where status = 'active' |
| Banned Users | Users where isBanned = true |

**Table 7.4:** Dashboard Statistics

The dashboard also includes:
- A pending approvals preview showing up to 3 recent requests
- Quick action tiles for navigating to Approvals and Users tabs

### 7.5.2 Driver Approval Workflow

The approvals screen lists all pending driver registrations from the `adminQueue` collection. Each card displays:
- Driver name and email
- License number
- Bus details (name, number, type, capacity)
- Registration timestamp
- Approve and Reject action buttons

**Approve Action:** Updates the `adminQueue` document status to 'approved', then updates the `users` document with `approvalStatus: 'approved'` and `isActive: true`.

**Reject Action:** Prompts for a rejection reason via a dialog, then updates both the `adminQueue` and `users` documents with the rejection status and reason.

### 7.5.3 User Management

The users screen provides tabbed views for Drivers and Passengers, each displaying a list with:
- User name and email
- Status badges: ACTIVE (green), SUSPENDED (orange), BANNED (red), PENDING APPROVAL (blue)
- For drivers: additional approval status badge (APPROVED/PENDING/REJECTED)
- Context menu with role-appropriate actions:
  - For pending-approval drivers: Approve Driver, Reject Driver
  - For active users: Suspend, Ban
  - For suspended users: Unsuspend, Ban
  - For banned users: Unban

### 7.5.4 Data Repair

The admin module includes a `repairApprovalStatuses()` method that runs before loading dashboard statistics. This method performs two-phase repair:

1. **Sync Phase:** Finds `adminQueue` entries marked 'approved' or 'rejected' whose corresponding user document has a different `approvalStatus`, and syncs them.

2. **Orphan Recovery Phase:** Finds users with `approvalStatus == 'pending'` that have no corresponding pending `adminQueue` entry, and recreates the queue entry from user and vehicle data.

## 7.6 Database Synchronization Module

### 7.6.1 Firestore Service

The `FirestoreService` class provides a centralized interface for all Firestore operations:

| Method | Description |
|--------|-------------|
| `setDocument(collection, docId, data)` | Create/overwrite a document |
| `updateDocument(collection, docId, data)` | Update specific fields |
| `getDocument(collection, docId)` | Read a single document |
| `deleteDocument(collection, docId)` | Delete a document |
| `documentStream(collection, docId)` | Real-time single document listener |
| `collectionStream(collection, {filters, orderBy})` | Real-time collection query |
| `runBatch(callback)` | Atomic batch write (up to 500 ops) |
| `generateId(collection)` | Generate a unique document ID |

**Table 7.5:** FirestoreService Methods

### 7.6.2 Realtime Database Service

The `RealtimeDbService` class manages live GPS data:

| Method | Description |
|--------|-------------|
| `updateLiveLocation({vehicleId, ...})` | Write GPS data to RTDB |
| `setInactive(vehicleId)` | Mark vehicle as inactive |
| `removeLiveLocation(vehicleId)` | Delete vehicle's RTDB node |
| `watchVehicleLocation(vehicleId)` | Stream a single vehicle's GPS |
| `watchAllLocations()` | Stream all vehicle GPS data |
| `getVehicleLocation(vehicleId)` | One-shot read of vehicle GPS |

**Table 7.6:** RealtimeDbService Methods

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
| photoUrl | String | No | Profile photo URL |
| isActive | Boolean | Yes | Account active status |
| isBanned | Boolean | Yes | Account ban status |
| approvalStatus | String | Yes | 'pending', 'approved', or 'rejected' |
| vehicleId | String | No | Associated vehicle ID (drivers) |
| licenseNumber | String | No | Driving license number (drivers) |
| mobileNumber | String | No | Contact number |
| age | Number | No | User age |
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
| location | Map | No | {latitude: Number, longitude: Number} |
| geohash | String | No | 9-character geohash for spatial queries |
| currentTripId | String | No | Active trip ID (null when idle) |
| currentRouteId | String | No | Active route ID (null when idle) |
| state | String | No | Operating state (e.g., Karnataka) |
| district | String | No | Operating district |
| city | String | No | Operating city/town |
| busSerialNumber | String | No | Vehicle serial number |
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
| stops | Array<Map> | No | [{latitude, longitude, name}, ...] |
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
| startLocation | Map | No | {latitude, longitude} at start |
| pausedAt | Timestamp | No | Last pause time |
| resumedAt | Timestamp | No | Last resume time |
| completedAt | Timestamp | No | Trip completion time |

**Table 8.4:** Trips Collection Schema

### 8.1.5 Collection: `adminQueue`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| requestId | String | Yes | Auto-generated document ID |
| driverId | String | Yes | Registering driver's UID |
| driverName | String | No | Driver's display name |
| email | String | Yes | Driver's email address |
| licenseNumber | String | No | Driving license number |
| vehicleId | String | No | Associated vehicle ID |
| busName | String | No | Bus name |
| busNumber | String | No | Bus license plate |
| busType | String | No | Bus type |
| seatCapacity | Number | No | Seat capacity |
| status | String | Yes | 'pending', 'approved', or 'rejected' |
| requestedAt | Timestamp | Yes | Registration request time |
| reviewedAt | Timestamp | No | Admin review time |
| reviewedBy | String | No | Reviewing admin's UID |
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
| lastTriggeredAt | Timestamp | No | Last notification time |

**Table 8.6:** Alerts Subcollection Schema

## 8.2 Data Models

The application uses **Freezed** (code generation library) to create immutable, value-equality data classes for all entities. Freezed generates:
- Immutable constructors with required/optional parameters
- `copyWith()` methods for creating modified copies
- `==` operator and `hashCode` based on field values
- `toString()` for debugging

### 8.2.1 UserEntity Model

```dart
@freezed
class UserEntity with _$UserEntity {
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
    String? mobileNumber,
    int? age,
  }) = _UserEntity;
}

enum UserRole { passenger, driver, admin }
```

### 8.2.2 VehicleEntity Model

```dart
@freezed
class VehicleEntity with _$VehicleEntity {
  const factory VehicleEntity({
    required String vehicleId,
    required String busName,
    required String busNumber,
    required String busType,
    required int seatCapacity,
    required String driverId,
    @Default(true) bool isActive,
    LocationPoint? location,
    String? geohash,
    String? currentTripId,
    String? currentRouteId,
    String? state,
    String? district,
    String? city,
  }) = _VehicleEntity;
}
```

### 8.2.3 RouteEntity Model

```dart
@freezed
class RouteEntity with _$RouteEntity {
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
  }) = _RouteEntity;
}
```

## 8.3 Data Schema

### 8.3.1 Realtime Database Schema

```json
{
  "liveLocations": {
    "{vehicleId}": {
      "latitude": 12.9716,
      "longitude": 77.5946,
      "heading": 180.5,
      "speed": 12.3,
      "timestamp": 1709901234567,
      "driverId": "firebase_auth_uid",
      "tripId": "trip_document_id",
      "isActive": true
    }
  }
}
```

### 8.3.2 Composite Indexes

| # | Collection | Fields | Query Purpose |
|---|------------|--------|---------------|
| 1 | vehicles | geohash ASC, isActive ASC | Nearby active bus geo-queries |
| 2 | vehicles | busType ASC, isActive ASC | Type-filtered bus listing |
| 3 | trips | driverId ASC, status ASC | Driver's active trip lookup |
| 4 | trips | status ASC, startedAt DESC | Trip listing by status |
| 5 | routes | driverId ASC, createdAt DESC | Driver's routes listing |
| 6 | adminQueue | status ASC, requestedAt DESC | Pending approvals listing |
| 7 | users | role ASC, approvalStatus ASC | User management queries |

**Table 8.7:** Firestore Composite Indexes

### 8.3.3 Entity Relationship Diagram

> **[DIAGRAM SUGGESTION: ER Diagram]**
> ```
> USERS (1) ──── has ──── (0..1) VEHICLES
>   │                              │
>   │ creates (0..*)               │ assigned to (0..*)
>   ↓                              ↓
> ROUTES (0..*) ──── used in ──── TRIPS (0..*)
>   │
>   │ has (0..*)
>   ↓
> STOPS (embedded array)
>
> USERS (1) ──── has ──── (0..*) ALERTS
>
> USERS (1) ──── generates ──── (0..1) ADMIN_QUEUE
>
> VEHICLES (1) ──── publishes ──── (0..1) LIVE_LOCATIONS (RTDB)
> ```

---

\newpage

---

# CHAPTER 9: IMPLEMENTATION

## 9.1 Project Structure

The project follows a feature-first organization with shared core modules:

```
lib/
├── main.dart                          # App entry point
├── firebase_options.dart              # Firebase configuration
├── core/
│   ├── constants/
│   │   ├── app_constants.dart         # GPS, bus, alert constants
│   │   └── firebase_constants.dart    # Collection/field names
│   ├── errors/
│   │   └── app_exception.dart         # Typed exception hierarchy
│   ├── theme/
│   │   ├── app_theme.dart             # Light/dark Material 3 themes
│   │   └── map_style.dart             # Google Maps dark mode style
│   ├── utils/
│   │   ├── app_router.dart            # GoRouter with auth redirect
│   │   ├── geo_utils.dart             # Haversine, geohash, ETA
│   │   ├── location_point.dart        # Freezed location model
│   │   ├── polyline_utils.dart        # Google polyline decoder
│   │   ├── error_snackbar.dart        # Error/success UI helpers
│   │   └── location_permission_helper.dart  # Permission flow
│   └── widgets/
│       ├── floating_dock.dart         # iOS-style bottom nav bar
│       └── glassmorphic_container.dart # Frosted glass UI widget
├── di/
│   └── service_providers.dart         # Service singleton providers
├── services/
│   ├── firestore_service.dart         # Firestore CRUD wrapper
│   ├── realtime_db_service.dart       # RTDB live location CRUD
│   ├── location_service.dart          # GPS permission & streams
│   └── notification_service.dart      # FCM + local notifications
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/user.dart
│   │   │   └── repositories/auth_repository.dart
│   │   ├── data/
│   │   │   └── datasources/
│   │   │       ├── firebase_auth_repository_impl.dart
│   │   │       └── mock_auth_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── auth_providers.dart
│   │       │   └── auth_controller_provider.dart
│   │       └── screens/
│   │           ├── smart_login_screen.dart
│   │           ├── passenger_registration_screen.dart
│   │           ├── driver_registration_screen.dart
│   │           └── complete_profile_screen.dart
│   ├── driver/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── vehicle.dart
│   │   │   │   ├── route.dart
│   │   │   │   └── trip.dart
│   │   │   └── repositories/driver_repository.dart
│   │   ├── data/
│   │   │   └── repositories/driver_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/driver_providers.dart
│   │       └── screens/
│   │           ├── driver_main_screen.dart
│   │           ├── driver_tabs.dart
│   │           └── create_route_screen.dart
│   ├── passenger/
│   │   ├── domain/
│   │   │   ├── entities/alert.dart
│   │   │   └── repositories/passenger_repository.dart
│   │   ├── data/
│   │   │   └── repositories/passenger_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/passenger_providers.dart
│   │       └── screens/
│   │           ├── passenger_main_screen.dart
│   │           ├── passenger_tabs.dart
│   │           ├── view_all_buses_screen.dart
│   │           └── bus_tracking_screen.dart
│   └── admin/
│       ├── domain/
│       │   ├── entities/admin_request.dart
│       │   └── repositories/admin_repository.dart
│       ├── data/
│       │   └── repositories/admin_repository_impl.dart
│       └── presentation/
│           ├── providers/admin_providers.dart
│           └── screens/
│               ├── admin_main_screen.dart
│               └── admin_tabs.dart
```

**Total: 46 hand-written Dart source files, approximately 14,500 lines of code.**

## 9.2 Authentication Implementation

### 9.2.1 Auth State Stream (Deduplication Pattern)

The authentication state stream uses a manual `StreamController` with deduplication to prevent unnecessary GoRouter rebuilds:

```dart
Stream<UserEntity?> get authStateChanges {
  _authStreamController?.close();
  _authStreamController = StreamController<UserEntity?>.broadcast();
  _authSub?.cancel();

  _authSub = _auth.authStateChanges().listen((fbUser) async {
    _firestoreSub?.cancel();
    if (fbUser == null) {
      _lastEmittedUid = null;
      _authStreamController?.add(null);
      return;
    }
    // Listen to user's Firestore doc for role/status changes
    _firestoreSub = _firestore
        .collection('users').doc(fbUser.uid)
        .snapshots()
        .listen((snap) {
      if (snap.exists) {
        final user = _userFromDoc(snap);
        // Deduplicate: only emit if uid changed
        if (_lastEmittedUid != user.uid) {
          _lastEmittedUid = user.uid;
          _authStreamController?.add(user);
        }
      }
    });
  });
  return _authStreamController!.stream;
}
```

This pattern solves the problem of Firestore document updates (e.g., profile changes) triggering GoRouter redirects that rebuild the entire widget tree.

### 9.2.2 Secure Sign-Out Pattern

```dart
Future<void> signOut() async {
  try {
    // Disable Firestore network BEFORE signing out
    // Prevents PERMISSION_DENIED errors from active listeners
    await FirebaseFirestore.instance.disableNetwork();
    await _auth.signOut();
    await FirebaseFirestore.instance.enableNetwork();
  } catch (_) {
    // Fallback: sign out regardless, re-enable network
    try { await _auth.signOut(); } catch (_) {}
    try { await FirebaseFirestore.instance.enableNetwork(); } catch (_) {}
  }
}
```

## 9.3 Driver Module Implementation

### 9.3.1 Trip Start with Proximity Validation

```dart
Future<TripEntity> startTrip({
  required String routeId,
  required String vehicleId,
  required String driverId,
  required double startLat,
  required double startLng,
}) async {
  // 1. Check no active trip already exists
  final existing = await getActiveTrip(driverId);
  if (existing != null) throw TripException.alreadyActive();

  // 2. Validate driver is near route start
  final routeDoc = await _firestoreService.getDocument(
    FirebaseConstants.routesCollection, routeId);
  if (!routeDoc.exists) throw TripException.noRoute();

  final startLocation = routeDoc.data()!['startLocation'];
  final distanceMeters = GeoUtils.haversineDistanceMeters(
    startLat, startLng,
    startLocation['latitude'], startLocation['longitude']);

  if (distanceMeters > AppConstants.tripStartProximityMeters) {
    throw LocationException.tooFarFromStart();
  }

  // 3. Create trip document + update vehicle
  // ... (atomic writes to Firestore)
}
```

### 9.3.2 GPS Stream with Throttled Geohash

```dart
void _startGpsStream(String vehicleId, String tripId, RouteEntity route) {
  final locationService = ref.read(locationServiceProvider);
  int lastGeohashUpdate = 0;

  _gpsSub = locationService.getPositionStream(
    intervalMs: AppConstants.gpsUpdateIntervalMs,
    distanceFilter: 5,
  ).listen((position) async {
    // Write to RTDB every tick (3 seconds)
    await _repo.publishLocation(
      vehicleId: vehicleId,
      driverId: _driverId,
      tripId: tripId,
      latitude: position.latitude,
      longitude: position.longitude,
      heading: position.heading,
      speed: position.speed,
    );

    // Throttle Firestore geohash update to every 30 seconds
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - lastGeohashUpdate > AppConstants.geohashUpdateThrottleSec * 1000) {
      lastGeohashUpdate = now;
      final geohash = GeoUtils.encodeGeohash(position.latitude, position.longitude);
      await _repo.updateVehicle(vehicle.copyWith(
        geohash: geohash,
        location: LocationPoint(
          latitude: position.latitude,
          longitude: position.longitude),
      ));
    }

    // Check for auto-completion (within 200m of route end)
    final distToEnd = GeoUtils.haversineDistanceMeters(
      position.latitude, position.longitude,
      route.endLocation.latitude, route.endLocation.longitude);
    if (distToEnd <= AppConstants.tripEndProximityMeters) {
      await endTrip(tripId, vehicleId);
      // Notify driver
      NotificationService().showTripNotification(
        title: 'Trip Auto-Completed',
        body: "You've reached the destination.");
    }
  });
}
```

## 9.4 Passenger Module Implementation

### 9.4.1 Haversine Distance Calculation

```dart
static double haversineDistanceKm(
    double lat1, double lon1, double lat2, double lon2) {
  const R = 6371.0; // Earth radius in km
  final dLat = _toRad(lat2 - lat1);
  final dLon = _toRad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_toRad(lat1)) * cos(_toRad(lat2)) *
      sin(dLon / 2) * sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c;
}
```

### 9.4.2 Proximity Alert Monitor

```dart
class BusAlertMonitor extends Notifier<void> {
  Timer? _timer;
  final Set<String> _notifiedVehicleIds = {};

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  Future<void> _check() async {
    final alerts = await _repo.getAlerts();
    final userPos = ref.read(userPositionProvider);
    if (userPos == null) return;

    for (final alert in alerts.where((a) => a.isActive)) {
      final busLoc = await _repo.getVehicleLocation(alert.vehicleId);
      if (busLoc == null) continue;

      final distance = GeoUtils.haversineDistanceKm(
        userPos.latitude, userPos.longitude,
        busLoc['latitude'], busLoc['longitude']);

      if (distance <= alert.radiusKm) {
        if (!_notifiedVehicleIds.contains(alert.vehicleId)) {
          _notifiedVehicleIds.add(alert.vehicleId);
          NotificationService().showBusAlert(
            title: '${alert.busName} is nearby!',
            body: '${GeoUtils.formatDistance(distance)} away');
        }
      } else {
        _notifiedVehicleIds.remove(alert.vehicleId);
      }
    }
  }
}
```

## 9.5 Admin Module Implementation

### 9.5.1 Approval Status Repair

The administrative module includes a data repair mechanism that runs before dashboard statistics are loaded:

```dart
Future<int> repairApprovalStatuses() async {
  int repaired = 0;
  final db = FirebaseFirestore.instance;

  // Phase 1: Sync user docs from adminQueue decisions
  final queueSnap = await db.collection('adminQueue')
      .where('status', whereIn: ['approved', 'rejected']).get();

  for (final qDoc in queueSnap.docs) {
    final driverUid = qDoc.data()['driverId'];
    final queueStatus = qDoc.data()['status'];
    final userDoc = await db.collection('users').doc(driverUid).get();
    if (userDoc.exists && userDoc.data()!['approvalStatus'] != queueStatus) {
      await db.collection('users').doc(driverUid)
          .update({'approvalStatus': queueStatus});
      repaired++;
    }
  }

  // Phase 2: Recreate missing adminQueue entries
  final pendingUsers = await db.collection('users')
      .where('role', isEqualTo: 'driver')
      .where('approvalStatus', isEqualTo: 'pending').get();

  final pendingQueue = await db.collection('adminQueue')
      .where('status', isEqualTo: 'pending').get();
  final queuedIds = pendingQueue.docs
      .map((d) => d.data()['driverId']).toSet();

  for (final userDoc in pendingUsers.docs) {
    if (!queuedIds.contains(userDoc.id)) {
      // Recreate adminQueue entry from user + vehicle data
      await db.collection('adminQueue').add({...});
      repaired++;
    }
  }
  return repaired;
}
```

## 9.6 Real-Time Location Streaming

### 9.6.1 RTDB Write Structure

Each GPS update writes the following JSON structure to `/liveLocations/{vehicleId}`:

```json
{
  "latitude": 12.9716,
  "longitude": 77.5946,
  "heading": 180.5,
  "speed": 12.3,
  "timestamp": { ".sv": "timestamp" },
  "driverId": "uid_abc123",
  "tripId": "trip_xyz789",
  "isActive": true
}
```

The `timestamp` uses Firebase's `ServerValue.timestamp` to ensure consistent time values regardless of client clock skew.

### 9.6.2 RTDB Validation Rules

```json
{
  "rules": {
    "liveLocations": {
      "$vehicleId": {
        ".read": "auth != null",
        ".write": "auth != null && (
          newData.child('driverId').val() === auth.uid ||
          !newData.exists()
        )",
        ".validate": "newData.hasChildren(['latitude','longitude','timestamp','driverId','isActive']) &&
          newData.child('latitude').isNumber() &&
          newData.child('latitude').val() >= -90 &&
          newData.child('latitude').val() <= 90 &&
          newData.child('longitude').isNumber() &&
          newData.child('longitude').val() >= -180 &&
          newData.child('longitude').val() <= 180"
      }
    }
  }
}
```

---

\newpage

---

# CHAPTER 10: TESTING

## 10.1 Unit Testing

Unit testing was conducted on the core utility functions and business logic components to verify correctness of individual units in isolation.

### 10.1.1 GeoUtils Testing

The Haversine distance calculation was tested against known reference values:

| Test Case | Point A | Point B | Expected | Result |
|-----------|---------|---------|----------|--------|
| Same point | (12.97, 77.59) | (12.97, 77.59) | 0.0 km | Pass |
| Short distance | (12.97, 77.59) | (12.98, 77.60) | ~1.4 km | Pass |
| City distance | (12.97, 77.59) | (13.08, 77.57) | ~12.3 km | Pass |
| Intercity | (12.97, 77.59) | (11.02, 76.95) | ~225 km | Pass |
| Cross-hemisphere | (12.97, 77.59) | (-33.87, 151.21) | ~9,290 km | Pass |

**Table 10.1:** GeoUtils Distance Calculation Test Results

### 10.1.2 Geohash Encoding Testing

| Test Case | Input | Expected Prefix | Result |
|-----------|-------|----------------|--------|
| Bangalore | (12.9716, 77.5946) | "tdr1yfrw" | Pass |
| Mumbai | (19.0760, 72.8777) | "te7ud" | Pass |
| Delhi | (28.6139, 77.2090) | "ttnfv" | Pass |
| Equator | (0.0, 0.0) | "s00000" | Pass |

**Table 10.2:** Geohash Encoding Test Results

### 10.1.3 Polyline Decoding Testing

The Google encoded polyline decoder was tested against known polyline strings:

| Test Case | Description | Result |
|-----------|-------------|--------|
| Empty string | "" | Empty list (Pass) |
| Single point | Encoded single LatLng | Correct coordinates (Pass) |
| Multi-point | 10-point route | All coordinates match (Pass) |
| Complex route | Long inter-city polyline | All waypoints correct (Pass) |

**Table 10.3:** Polyline Decoding Test Results

## 10.2 Integration Testing

Integration testing verified the end-to-end operation of major workflows across the Firebase backend.

### 10.2.1 Authentication Flow Testing

| Test | Steps | Expected Outcome | Result |
|------|-------|-------------------|--------|
| New passenger registration | Enter new email → Select Passenger → Create password | Account created, user doc exists, redirected to home | Pass |
| New driver registration | Enter new email → Select Driver → Fill 2 steps | Auth + user + vehicle + adminQueue created | Pass |
| Existing user login | Enter existing email → Enter password | Authenticated, redirected to role-appropriate home | Pass |
| Wrong password | Enter existing email → Enter wrong password | Error message: "Incorrect email or password" | Pass |
| Demo login | Tap Demo Passenger button | Logged in as passenger@bustracker.com | Pass |
| Sign out | Tap sign out in profile | Redirected to login screen, listeners cleaned up | Pass |

**Table 10.4:** Authentication Integration Test Results

### 10.2.2 Trip Lifecycle Testing

| Test | Steps | Expected Outcome | Result |
|------|-------|-------------------|--------|
| Start trip (valid) | Select route, position within 200m | Trip created, GPS streaming starts | Pass |
| Start trip (too far) | Select route, position >200m from start | Error: "You're too far from the route start" | Pass |
| Start trip (duplicate) | Start trip while one is already active | Error: "You already have an active trip" | Pass |
| Pause trip | Tap pause during active trip | Trip status = paused, GPS stops | Pass |
| Resume trip | Tap resume during paused trip | Trip status = active, GPS resumes | Pass |
| End trip | Tap end trip | Trip completed, vehicle cleared, RTDB removed | Pass |
| Auto-complete | Drive within 200m of route end | Trip auto-completes, notification fired | Pass |

**Table 10.5:** Trip Lifecycle Integration Test Results

## 10.3 Test Cases Table

### 10.3.1 Passenger Module Test Cases

| TC ID | Test Case Description | Input | Expected Output | Status |
|-------|----------------------|-------|-----------------|--------|
| TC-P01 | View nearby buses on map | User location + 5km radius | Bus markers displayed on map | Pass |
| TC-P02 | Adjust search radius | Drag slider to 10km | More buses appear, radius circle expands | Pass |
| TC-P03 | Search by bus name | Enter "Express" | Matching buses listed | Pass |
| TC-P04 | Search by bus type | Select "Government" | Government buses listed | Pass |
| TC-P05 | Search by city | Enter "Bangalore" | Buses in Bangalore listed | Pass |
| TC-P06 | Track a specific bus | Tap bus marker | Tracking screen opens with live GPS | Pass |
| TC-P07 | View route on tracking | Open tracking screen | Route polyline drawn on map | Pass |
| TC-P08 | Distance and ETA display | Bus at known distance | Correct distance and ETA shown | Pass |
| TC-P09 | Create proximity alert | Set alert for bus, 2km radius | Alert saved, notification when bus enters | Pass |
| TC-P10 | Delete alert | Swipe delete on alert | Alert removed from list | Pass |
| TC-P11 | Alert triggers notification | Bus enters alert radius | Push notification displayed | Pass |
| TC-P12 | No duplicate alert notification | Bus stays within radius | Only one notification (not repeated) | Pass |
| TC-P13 | Alert re-arms when bus leaves | Bus exits and re-enters radius | New notification on re-entry | Pass |

**Table 10.6:** Passenger Module Test Cases

### 10.3.2 Driver Module Test Cases

| TC ID | Test Case Description | Input | Expected Output | Status |
|-------|----------------------|-------|-----------------|--------|
| TC-D01 | Create route with Places search | Search start and end locations | Route created with polyline | Pass |
| TC-D02 | Create route with map long-press | Long-press on map for locations | Route created with reverse geocoded names | Pass |
| TC-D03 | Add intermediate stops | Add 3 stops between start and end | Route includes all waypoints | Pass |
| TC-D04 | View alternative routes | Create route | Up to 3 alternatives shown | Pass |
| TC-D05 | Edit existing route | Modify stops and save | Route updated (not duplicated) | Pass |
| TC-D06 | Delete route | Tap delete on route card | Route removed from list | Pass |
| TC-D07 | Start trip successfully | Near route start + no active trip | Trip starts, GPS broadcasting begins | Pass |
| TC-D08 | Pause and resume trip | Tap pause then resume | GPS stops and restarts correctly | Pass |
| TC-D09 | End trip manually | Tap end trip button | Trip completed, all data cleaned up | Pass |
| TC-D10 | Edit vehicle details | Change bus name and capacity | Vehicle updated in Firestore | Pass |

**Table 10.7:** Driver Module Test Cases

### 10.3.3 Admin Module Test Cases

| TC ID | Test Case Description | Input | Expected Output | Status |
|-------|----------------------|-------|-----------------|--------|
| TC-A01 | View dashboard statistics | Open admin dashboard | All stat cards populated correctly | Pass |
| TC-A02 | View pending approvals | Open approvals tab | Pending driver registrations listed | Pass |
| TC-A03 | Approve driver | Tap approve on pending request | Driver status = approved, can login as driver | Pass |
| TC-A04 | Reject driver | Tap reject, enter reason | Driver status = rejected, reason stored | Pass |
| TC-A05 | Suspend user | Tap suspend on active user | User marked inactive | Pass |
| TC-A06 | Unsuspend user | Tap unsuspend on suspended user | User reactivated | Pass |
| TC-A07 | Ban user | Tap ban on user | User banned, live location removed | Pass |
| TC-A08 | Unban user | Tap unban on banned user | User unbanned, reactivated | Pass |
| TC-A09 | Approve from users list | Tap approve on pending driver in users tab | Driver approved via proper workflow | Pass |
| TC-A10 | Dashboard reflects changes | Approve a driver | Pending count decreases | Pass |

**Table 10.8:** Admin Module Test Cases

---

\newpage

---

# CHAPTER 11: RESULTS AND SCREENSHOTS

This chapter presents the output screens and results of the BusTracker application across all three user roles.

> **[SCREENSHOT SUGGESTION: Include actual screenshots of each screen described below]**

## 11.1 Authentication Screens

### Screen 1: Smart Login Screen — Email Step
The login screen features a glassmorphic card design with the BusTracker branding. The email input field is displayed with a "Continue" button. Below the main card, three demo login buttons (Passenger, Driver, Admin) provide quick access for testing.

### Screen 2: Smart Login Screen — Password Step
After entering an existing email, the password step shows the verified email with a back button, a "Register instead" link, the password field with visibility toggle, and the "Login" button.

### Screen 3: Smart Login Screen — Role Selection
For new emails, the role selection step presents two options: "I'm a Passenger" and "I'm a Driver", each with descriptive text and distinct icons.

### Screen 4: Driver Registration — Step 1
The driver registration wizard (Step 1/2) shows fields for Full Name, License Number, Create Password, and Confirm Password, with a "Next: Bus Details" button.

### Screen 5: Driver Registration — Step 2
Step 2/2 shows Bus Name, Bus License Plate Number, Seat Capacity, and Bus Type dropdown fields, with Back and Register buttons.

### Screen 6: Passenger Registration
The simpler passenger registration shows Email (read-only), Create Password, and Confirm Password fields.

## 11.2 Passenger Screens

### Screen 7: Passenger Home — Map View
The main passenger screen shows a dark-themed Google Map with the user's location (blue dot), nearby active buses (green markers), a search radius slider at the top, and a bus list panel at the bottom showing bus names with distances.

### Screen 8: Passenger Search Screen
The search screen displays input fields for Bus Name, Bus Number, Bus Type dropdown, State dropdown, District, City, and Route search fields, with a Search button and results below.

### Screen 9: Bus Tracking Screen
The tracking screen shows a Google Map with the bus marker, user marker, and route polyline. Above the map, an information bar displays: Distance (e.g., "2.3 km"), ETA (e.g., "5 min"), Speed (e.g., "35 km/h"), and Direction ("Approaching" with green indicator or "Moving Away" with red indicator). A collapsible bottom sheet shows route details.

### Screen 10: Proximity Alerts Screen
The alerts screen lists active alerts with bus name, alert radius, creation date, and a toggle for enabling/disabling. A "+" button allows creating new alerts with a radius slider.

### Screen 11: View All Buses
The full-page bus list shows all nearby buses sorted by distance, with bus name, number, type badge, distance, and "Track" action button.

## 11.3 Driver Screens

### Screen 12: Driver Home — Routes Tab
The routes tab shows expandable route cards with route name header, and expanded view showing start location, stops (if any), end location, distance, duration, and Edit/Delete buttons.

### Screen 13: Create Route Screen
The route creation screen features a Google Map with markers for start (green), stops (blue), and end (red) locations. A bottom dock shows the current selections with search bars for Places Autocomplete. Alternative routes are displayed as colored polylines.

### Screen 14: Driver Tracking Screen — Active Trip
The tracking screen shows a GPS status indicator ("GPS Active" with green dot), trip information (Trip ID, Started time), and control buttons (Pause, End Trip). When paused, Resume and End Trip buttons are shown.

### Screen 15: Driver Profile Screen
The profile screen displays user information (name, email, role), vehicle details card (Bus Name, Bus Number, Type, Capacity, Status: Running/Idle) with an edit button, and a Sign Out button.

## 11.4 Admin Screens

### Screen 16: Admin Dashboard
The dashboard shows stat cards in a 2-column grid: Total Users, Drivers, Passengers, Total Vehicles, Pending Approvals, Active Trips, Banned Users. Below, a "Pending Approvals" section previews recent requests, followed by Quick Actions tiles.

### Screen 17: Pending Approvals Screen
The approvals screen lists pending driver registrations with driver name, email, license, bus details, and Approve/Reject buttons. The reject button opens a dialog for entering a rejection reason.

### Screen 18: Admin Users Screen — Drivers Tab
The drivers tab shows a list of all drivers with name, email, status badges (ACTIVE/SUSPENDED/PENDING APPROVAL/BANNED), approval status badge (APPROVED/PENDING/REJECTED), and a context menu (⋮) with appropriate actions.

### Screen 19: Admin Users Screen — Passengers Tab
Similar to the drivers tab but for passenger accounts, showing name, email, active/suspended/banned status, and management actions.

## 11.5 Notification Results

### Screen 20: Login Success Notification
A push notification in the system tray showing "Login Successful — You have successfully logged in to your account."

### Screen 21: Bus Proximity Alert
A push notification showing "Express 505 is nearby! — 1.2 km away"

### Screen 22: Trip Auto-Complete Notification
A push notification showing "Trip Auto-Completed — You've reached the destination."

---

\newpage

---

# CHAPTER 12: ADVANTAGES OF THE SYSTEM

The BusTracker system offers numerous advantages over traditional bus tracking approaches:

## 12.1 Real-Time Location Visibility

The system provides live GPS position updates every 3 seconds, giving passengers near-real-time visibility into bus locations. This reduces the information asymmetry that plagues traditional bus systems, where passengers have no way to determine whether a bus is 1 minute or 30 minutes away. The WebSocket-based Firebase Realtime Database ensures that location updates propagate to all watching passengers within 200–500 milliseconds.

## 12.2 Zero Hardware Investment

Unlike commercial tracking solutions that require dedicated GPS modules, SIM cards, or OBD (On-Board Diagnostics) devices installed on each bus, BusTracker uses the driver's existing smartphone as the GPS transmitter. This eliminates hardware procurement, installation, and maintenance costs — making the solution immediately deployable at zero marginal cost per vehicle.

## 12.3 Cross-Platform Compatibility

The Flutter framework enables a single codebase to target both Android and iOS platforms, reducing development effort by approximately 40% compared to maintaining separate native applications. The Material 3 design system ensures consistent UI/UX across platforms.

## 12.4 Serverless Architecture

By using Firebase's Backend-as-a-Service, the system eliminates the need for server provisioning, maintenance, patching, scaling, and monitoring. Firebase handles all operational concerns automatically, allowing the development team to focus on application features. The free tier supports up to 100 simultaneous connections — sufficient for pilot deployments.

## 12.5 Reduced Passenger Wait Time

Based on findings from the OneBusAway research (Ferris et al., 2010), access to real-time transit information reduces actual wait times by approximately 2 minutes per trip and perceived wait times by 30%. For a daily commuter making 2 trips per day across 250 working days, this translates to approximately 16 hours of saved time per year.

## 12.6 Proximity Alert System

The configurable proximity alert system allows passengers to set notification triggers for specific buses. This eliminates the need to continuously monitor the map — passengers can set an alert and be notified when their bus is approaching, allowing them to time their arrival at the bus stop optimally.

## 12.7 Comprehensive Route Management

The integration with Google Maps Directions API enables drivers to create detailed routes with intermediate stops, alternative path selection, distance/duration estimates, and encoded polyline visualization. This provides a standardized digital record of all routes, facilitating better route planning and management.

## 12.8 Administrative Oversight

The admin module provides centralized visibility into fleet operations — pending approvals, active trips, user management, and system-wide statistics. This enables transport administrators to make data-driven decisions about resource allocation, service quality, and driver accountability.

## 12.9 Scalable Architecture

The Clean Architecture pattern with Riverpod state management ensures that the codebase remains maintainable and extensible as features grow. The modular structure allows new features (e.g., payment, analytics, AI predictions) to be added without modifying existing modules.

## 12.10 Security

Multi-layered security through Firebase Authentication (identity), Firestore Security Rules (data access control), and RTDB Validation Rules (data integrity) ensures that only authorized users can access or modify data.

---

\newpage

---

# CHAPTER 13: LIMITATIONS

Despite its advantages, the BusTracker system has certain limitations that should be acknowledged:

## 13.1 GPS Dependency

The system's core functionality depends on GPS availability and accuracy. In areas with poor satellite visibility — such as underground tunnels, dense urban canyons, or covered bus depots — GPS accuracy may degrade significantly (from 3–5m to 30–50m or total loss). This can cause momentary tracking gaps or inaccurate position reports.

## 13.2 Internet Connectivity Requirement

Both the driver (for GPS upload) and passenger (for map and data download) require active internet connectivity. In areas with poor cellular coverage, the system may experience delayed or failed location updates. While Firestore provides offline caching for structured data, the Realtime Database live location feature requires an active connection.

## 13.3 Battery Consumption

Continuous GPS tracking and network transmission consume significant battery power on the driver's device. During a typical 6–8 hour driving shift, the GPS stream may consume 15–25% of battery life (depending on device model and screen state). Drivers may need to keep their device plugged into a charger during trips.

## 13.4 Driver Cooperation Required

The system relies on bus drivers voluntarily starting trips and keeping the application running. Unlike hardware-based tracking solutions where the GPS device is permanently installed and powered by the vehicle's electrical system, a smartphone-based solution can be disabled, lost, or run out of battery. Driver compliance cannot be technically enforced.

## 13.5 Scalability Limits of Free Tier

The Firebase Spark (free) plan imposes limits: 100 simultaneous connections for Realtime Database, 50,000 Firestore reads per day, and 1 GB of storage. For large-scale deployments serving thousands of concurrent users, the Blaze (pay-as-you-go) plan would be required, introducing ongoing operational costs.

## 13.6 No Offline Mode for Passengers

Passengers cannot view bus positions without an internet connection. Route information and map tiles are not cached for offline access. This is a limitation in areas with intermittent connectivity.

## 13.7 Accuracy of ETA Calculation

The current ETA calculation uses a simple formula: `distance ÷ current speed` (with a minimum speed floor of 30 km/h). This approach does not account for traffic conditions, traffic signals, stops for passenger boarding/alighting, or road geometry. Actual arrival times may differ significantly from estimates, particularly in congested urban areas.

## 13.8 Limited to Smartphone Users

The application is only accessible to users with smartphones capable of running Flutter applications (Android 6.0+ or iOS 11+). Passengers using feature phones or without smartphones cannot access the tracking service.

## 13.9 Single-Language Interface

The current implementation is in English only. India's linguistic diversity means that a significant portion of bus commuters may prefer interfaces in their regional language. Internationalization support is not implemented.

---

\newpage

---

# CHAPTER 14: FUTURE ENHANCEMENTS

## 14.1 AI-Based Arrival Prediction

The current ETA calculation is a simple distance-speed ratio. A future enhancement would implement machine learning–based arrival prediction using:

- **Historical trip data:** Analyze past trips on the same route to learn typical travel times by time-of-day, day-of-week, and season
- **Traffic patterns:** Integrate with traffic APIs (Google Roads API or HERE Traffic API) to factor real-time congestion into predictions
- **Stop dwell times:** Learn average boarding/alighting times at each stop from historical GPS patterns
- **Model architecture:** A recurrent neural network (LSTM) or gradient-boosted regression model trained on route-specific features

Expected outcome: ±2 minute prediction accuracy for trips under 30 km.

## 14.2 Traffic-Aware Speed Prediction

Integrate real-time traffic data from Google Maps Platform's Traffic Layer or HERE Maps to:
- Color-code route polylines by congestion level (green/yellow/red)
- Adjust speed predictions based on current road conditions
- Alert drivers to traffic incidents or heavy congestion on their route
- Suggest alternative paths to avoid delays

## 14.3 Smart Route Optimization

Implement dynamic route optimization using:
- **Demand analysis:** Identify high-demand stops and underserved areas from passenger search patterns
- **Route efficiency scoring:** Score routes by passenger utilization, travel time, and overlap with other routes
- **AI suggestions:** Recommend route modifications to improve coverage and reduce redundancy
- **Multi-modal integration:** Suggest connections with metro, train, or other bus services for optimal passenger journeys

## 14.4 Enhanced Passenger Notifications

Expand the notification system to include:
- **Delay alerts:** Notify passengers if their tracked bus is running more than 5 minutes behind schedule
- **Service disruptions:** Push notifications for route cancellations, diversions, or breakdowns
- **Crowdedness indicators:** Estimate bus occupancy based on boarding patterns (using Wi-Fi probe counts or driver input) and share with waiting passengers
- **Weather-triggered alerts:** Notify passengers of service impacts during heavy rain, flooding, or other weather events

## 14.5 Passenger Feedback and Rating System

Implement a feedback system allowing passengers to:
- Rate their trip experience (1–5 stars)
- Report issues (cleanliness, overcrowding, driver behavior, timing)
- Submit route suggestions
- View aggregate ratings for routes and drivers

## 14.6 Advanced Analytics Dashboard

Enhance the admin module with:
- **Route heat maps:** Visualize demand patterns geographically
- **Punctuality reports:** Analyze on-time performance by route, driver, and time period
- **Fleet utilization metrics:** Track vehicle active hours, idle time, and maintenance schedules
- **Passenger statistics:** Track daily active users, peak usage times, and popular routes
- **Export capabilities:** Generate PDF or CSV reports for management review

## 14.7 Offline Mode

Implement offline support for passengers:
- Cache recently viewed routes and schedules for offline access
- Store map tiles for offline map viewing in frequently accessed areas
- Queue proximity alerts for processing when connectivity is restored

## 14.8 Multi-Language Support

Implement internationalization (i18n) using Flutter's built-in localization framework:
- Support for major Indian languages (Hindi, Tamil, Telugu, Kannada, Malayalam, Bengali, Marathi, Gujarati)
- Language auto-detection based on device settings
- Translation of all user-facing strings, labels, and error messages

## 14.9 Payment Integration

Integrate digital payment systems for:
- Ticket purchasing within the app
- Digital bus pass management
- UPI-based fare payment
- Cashless boarding verification QR codes

---

\newpage

---

# CHAPTER 15: CONCLUSION

The BusTracker project successfully demonstrates the feasibility of building a comprehensive, real-time bus tracking system using modern mobile and cloud technologies. The application addresses a genuine and widespread problem — the lack of real-time information about bus locations in Indian public transportation systems — through a solution that requires minimal infrastructure investment.

The system's three-role architecture (Passenger, Driver, Administrator) provides a complete operational framework. Passengers gain real-time visibility into bus positions, distances, and estimated arrival times through an intuitive map-centric interface. Drivers can manage their routes, control trips, and broadcast their location with minimal interaction. Administrators can oversee the fleet, manage user accounts, and maintain service quality through a unified dashboard.

The technical implementation showcases several notable engineering accomplishments:

1. **Dual-Database Architecture:** The strategic use of Firebase Realtime Database for high-frequency GPS streaming and Cloud Firestore for structured queries achieves an optimal balance between update latency and query capability.

2. **Feature-First Clean Architecture:** The separation of domain, data, and presentation layers within each feature module ensures maintainability and testability as the codebase scales.

3. **Riverpod State Management:** The reactive provider pattern enables efficient data flow from Firebase backend to UI widgets with minimal boilerplate and automatic resource cleanup.

4. **Security Implementation:** The comprehensive Firestore security rules and RTDB validation rules ensure that data access is properly controlled at the database level, independent of client-side enforcement.

5. **Proximity Alert System:** The novel polling-based alert mechanism with de-duplication provides reliable bus approach notifications without requiring server-side infrastructure.

The project comprises approximately **14,500 lines** of hand-written Dart code across **46 source files**, implementing a production-quality application with comprehensive error handling, defensive programming patterns, and user-friendly error messages.

While the system has limitations — particularly around GPS accuracy, battery consumption, and the reliance on driver cooperation — these are inherent to smartphone-based tracking solutions and represent acceptable trade-offs given the zero-hardware-cost deployment model.

The future enhancements outlined in Chapter 14 provide a clear roadmap for evolving the system into a more sophisticated ITS platform, with AI-based predictions, traffic integration, multi-language support, and payment capabilities.

In conclusion, BusTracker demonstrates that a lightweight, smartphone-based real-time bus tracking system is not only technically feasible but also practical and deployable using freely available cloud services. The project has the potential to meaningfully improve the public transportation experience for millions of bus commuters by providing the real-time information they need to plan their journeys efficiently.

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

## 16.3 Online Documentation and Resources

10. Google LLC (2025) *Flutter Documentation*. Available at: https://docs.flutter.dev/ (Accessed: March 2026).

11. Google LLC (2025) *Firebase Documentation*. Available at: https://firebase.google.com/docs (Accessed: March 2026).

12. Google LLC (2025) *Cloud Firestore Documentation*. Available at: https://firebase.google.com/docs/firestore (Accessed: March 2026).

13. Google LLC (2025) *Firebase Realtime Database Documentation*. Available at: https://firebase.google.com/docs/database (Accessed: March 2026).

14. Google LLC (2025) *Google Maps Platform Documentation*. Available at: https://developers.google.com/maps (Accessed: March 2026).

15. Google LLC (2025) *Dart Programming Language Documentation*. Available at: https://dart.dev/guides (Accessed: March 2026).

16. Riverpod (2025) *Riverpod Documentation*. Available at: https://riverpod.dev/ (Accessed: March 2026).

17. pub.dev (2025) *Geolocator Package*. Available at: https://pub.dev/packages/geolocator (Accessed: March 2026).

18. pub.dev (2025) *google_maps_flutter Package*. Available at: https://pub.dev/packages/google_maps_flutter (Accessed: March 2026).

## 16.4 Standards and Specifications

19. W3C (2018) *Geolocation API Specification*. Available at: https://www.w3.org/TR/geolocation/ (Accessed: March 2026).

20. Google LLC (2025) *General Transit Feed Specification (GTFS)*. Available at: https://gtfs.org/ (Accessed: March 2026).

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
