const pptxgen = require("pptxgenjs");

const pptx = new pptxgen();

// ── Theme Colors ──
const DARK_BG     = "0F172A";   // Deep navy
const ACCENT      = "3B82F6";   // Bright blue
const ACCENT2     = "06B6D4";   // Cyan
const ACCENT3     = "8B5CF6";   // Purple
const GREEN       = "10B981";   // Emerald green
const ORANGE      = "F59E0B";   // Amber
const RED         = "EF4444";   // Red
const WHITE       = "FFFFFF";
const LIGHT_GRAY  = "CBD5E1";
const MID_GRAY    = "94A3B8";
const SUBTLE_BG   = "1E293B";   // Slightly lighter navy
const CARD_BG     = "1E293B";

// ── Presentation Metadata ──
pptx.author  = "Chandru";
pptx.company = "BSc Computer Science";
pptx.subject = "BusTracker - Real-Time Bus Location Tracking System";
pptx.title   = "BusTracker Final Year Project";
pptx.layout  = "LAYOUT_WIDE"; // 13.33 x 7.5

// ── Helper: Add gradient-style background to slide ──
function setDarkBg(slide) {
  slide.background = { color: DARK_BG };
}

// ── Helper: Decorative accent line ──
function addAccentLine(slide, y = 0.05) {
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: y, w: "100%", h: 0.06,
    fill: { type: "solid", color: ACCENT },
  });
}

// ── Helper: Slide number footer ──
function addFooter(slide, num) {
  slide.addText(`${num}`, {
    x: 12.3, y: 7.0, w: 0.8, h: 0.35,
    fontSize: 10, color: MID_GRAY, align: "right",
  });
  slide.addText("BusTracker | Chandru", {
    x: 0.4, y: 7.0, w: 4, h: 0.35,
    fontSize: 9, color: MID_GRAY, align: "left",
  });
}

// ── Helper: Section Title Slide ──
function sectionSlide(num, title, subtitle) {
  const slide = pptx.addSlide();
  setDarkBg(slide);
  // Left accent bar
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: 0, w: 0.12, h: "100%",
    fill: { type: "solid", color: ACCENT },
  });
  // Number badge
  slide.addShape(pptx.shapes.OVAL, {
    x: 0.6, y: 2.6, w: 1.1, h: 1.1,
    fill: { type: "solid", color: ACCENT },
  });
  slide.addText(`${num}`, {
    x: 0.6, y: 2.65, w: 1.1, h: 1.1,
    fontSize: 36, color: WHITE, bold: true, align: "center", valign: "middle",
  });
  slide.addText(title, {
    x: 2.2, y: 2.4, w: 10, h: 0.9,
    fontSize: 38, color: WHITE, bold: true,
  });
  slide.addText(subtitle || "", {
    x: 2.2, y: 3.35, w: 10, h: 0.6,
    fontSize: 18, color: LIGHT_GRAY, italic: true,
  });
  addFooter(slide, num);
  return slide;
}

// ── Helper: Card background ──
function addCard(slide, x, y, w, h, color = CARD_BG) {
  slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h, rectRadius: 0.15,
    fill: { type: "solid", color },
    shadow: { type: "outer", blur: 6, offset: 2, color: "000000", opacity: 0.3 },
  });
}

let slideNum = 0;

// ═══════════════════════════════════════════════════════════
// SLIDE 1: TITLE SLIDE
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide, 0);

  // Big decorative circle
  slide.addShape(pptx.shapes.OVAL, {
    x: 9.5, y: -1.5, w: 5.5, h: 5.5,
    fill: { type: "solid", color: ACCENT },
    opacity: 0.08,
  });
  slide.addShape(pptx.shapes.OVAL, {
    x: -2, y: 4.5, w: 4, h: 4,
    fill: { type: "solid", color: ACCENT2 },
    opacity: 0.06,
  });

  // Bus emoji as visual
  slide.addText("🚌", {
    x: 5.0, y: 0.6, w: 3.3, h: 1.8,
    fontSize: 72, align: "center",
  });

  slide.addText("BUSTRACKER", {
    x: 0, y: 2.3, w: "100%", h: 1.0,
    fontSize: 52, color: WHITE, bold: true, align: "center",
    charSpacing: 6,
  });

  slide.addText("Real-Time Bus Location Tracking System", {
    x: 0, y: 3.3, w: "100%", h: 0.6,
    fontSize: 22, color: ACCENT2, align: "center", italic: true,
  });

  // Divider line
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 4.5, y: 4.15, w: 4.3, h: 0.04,
    fill: { type: "solid", color: ACCENT },
  });

  slide.addText("FINAL YEAR PROJECT", {
    x: 0, y: 4.4, w: "100%", h: 0.5,
    fontSize: 16, color: MID_GRAY, align: "center",
    charSpacing: 4,
  });

  slide.addText("Bachelor of Science in Computer Science", {
    x: 0, y: 4.9, w: "100%", h: 0.45,
    fontSize: 15, color: LIGHT_GRAY, align: "center",
  });

  slide.addText("Submitted by:  CHANDRU", {
    x: 0, y: 5.6, w: "100%", h: 0.4,
    fontSize: 16, color: WHITE, bold: true, align: "center",
  });

  slide.addText("Academic Year 2025–2026", {
    x: 0, y: 6.1, w: "100%", h: 0.35,
    fontSize: 13, color: MID_GRAY, align: "center",
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 3: INTRODUCTION & PROBLEM STATEMENT
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🔍  INTRODUCTION & PROBLEM STATEMENT", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Left: Background
  addCard(slide, 0.4, 1.2, 6.1, 2.6);
  slide.addText("Background", {
    x: 0.6, y: 1.3, w: 5, h: 0.45,
    fontSize: 18, color: ACCENT, bold: true,
  });
  slide.addText(
    "• India operates 150,000+ public buses across SRTUs\n" +
    "• 750M+ smartphone users with 60%+ mobile internet\n" +
    "• Passengers have NO real-time bus location info\n" +
    "• Average wait time: 15–45 minutes at bus stops\n" +
    "• Drives commuters to private vehicles → congestion",
    {
      x: 0.6, y: 1.8, w: 5.7, h: 1.9,
      fontSize: 13, color: LIGHT_GRAY, lineSpacingMultiple: 1.35,
    }
  );

  // Right: Problems
  addCard(slide, 6.8, 1.2, 6.1, 2.6);
  slide.addText("Key Problems", {
    x: 7.0, y: 1.3, w: 5, h: 0.45,
    fontSize: 18, color: RED, bold: true,
  });
  slide.addText(
    "❌  No real-time bus position visibility\n" +
    "❌  Static timetables become inaccurate\n" +
    "❌  No digital communication channel\n" +
    "❌  No route management tools for drivers\n" +
    "❌  No administrative fleet monitoring\n" +
    "❌  Safety concerns at isolated bus stops",
    {
      x: 7.0, y: 1.8, w: 5.7, h: 1.9,
      fontSize: 13, color: LIGHT_GRAY, lineSpacingMultiple: 1.35,
    }
  );

  // Bottom: The Solution
  addCard(slide, 0.4, 4.1, 12.5, 2.7, "162544");
  slide.addText("💡 Our Solution: BusTracker", {
    x: 0.6, y: 4.2, w: 10, h: 0.5,
    fontSize: 20, color: GREEN, bold: true,
  });
  slide.addText(
    "A cross-platform mobile application built with Flutter & Firebase that provides real-time GPS tracking of buses.\n" +
    "Three distinct user roles — Passenger, Driver, and Administrator — each with dedicated interfaces.\n" +
    "Uses existing smartphones as GPS transmitters — zero hardware cost. Updates location every 3 seconds\n" +
    "during active trips with <2 second latency. ~14,500 lines of Dart code across 46 source files.",
    {
      x: 0.6, y: 4.8, w: 12.1, h: 1.8,
      fontSize: 13.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.4,
    }
  );

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 4: OBJECTIVES
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🎯  PROJECT OBJECTIVES", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  const objectives = [
    ["🌐", "Cross-Platform App", "Build with Flutter for Android & iOS from a single codebase"],
    ["📡", "Live GPS Broadcasting", "Driver location updates every 3 seconds via Firebase RTDB"],
    ["🗺️", "Interactive Map", "Google Maps SDK with search, tracking, ETA, speed & distance"],
    ["🔔", "Proximity Alerts", "Notify passengers when tracked bus enters configurable radius"],
    ["🛣️", "Route Management", "Create & manage routes using Google Maps Directions API"],
    ["🔐", "Role-Based Auth", "Firebase Auth with Passenger, Driver & Admin roles + approval workflow"],
    ["📊", "Admin Dashboard", "Fleet monitoring, driver approval, user management & statistics"],
    ["🏗️", "Clean Architecture", "Feature-first architecture with Riverpod, error handling & security rules"],
  ];

  objectives.forEach((obj, i) => {
    const col = i < 4 ? 0 : 1;
    const row = i % 4;
    const xBase = col === 0 ? 0.4 : 6.8;
    const yBase = 1.2 + row * 1.4;

    addCard(slide, xBase, yBase, 6.1, 1.2);

    slide.addText(obj[0], {
      x: xBase + 0.15, y: yBase + 0.15, w: 0.7, h: 0.9,
      fontSize: 28, align: "center", valign: "middle",
    });
    slide.addText(obj[1], {
      x: xBase + 0.9, y: yBase + 0.12, w: 5.0, h: 0.4,
      fontSize: 15, color: WHITE, bold: true,
    });
    slide.addText(obj[2], {
      x: xBase + 0.9, y: yBase + 0.55, w: 5.0, h: 0.55,
      fontSize: 12, color: MID_GRAY, lineSpacingMultiple: 1.2,
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 5: TECHNOLOGY STACK
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("⚙️  TECHNOLOGY STACK", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Frontend Card
  addCard(slide, 0.4, 1.2, 4.0, 4.5);
  slide.addText("FRONTEND", {
    x: 0.5, y: 1.3, w: 3.8, h: 0.45,
    fontSize: 14, color: ACCENT, bold: true, align: "center",
    charSpacing: 3,
  });
  slide.addText(
    "Flutter 3.x\nDart 3.11\nRiverpod 3.x\nGoRouter 17.x\nGoogle Maps SDK\nMaterial Design 3\nFreeezed (Code Gen)\nGeolocator 14.x",
    {
      x: 0.6, y: 1.9, w: 3.6, h: 3.5,
      fontSize: 14, color: LIGHT_GRAY, lineSpacingMultiple: 1.55, align: "center",
    }
  );

  // Backend Card
  addCard(slide, 4.7, 1.2, 4.0, 4.5);
  slide.addText("BACKEND", {
    x: 4.8, y: 1.3, w: 3.8, h: 0.45,
    fontSize: 14, color: GREEN, bold: true, align: "center",
    charSpacing: 3,
  });
  slide.addText(
    "Firebase Auth\nCloud Firestore\nRealtime Database\nFirebase Messaging\nCloud Functions\nSecurity Rules\nFCM Push Notifications",
    {
      x: 4.9, y: 1.9, w: 3.6, h: 3.5,
      fontSize: 14, color: LIGHT_GRAY, lineSpacingMultiple: 1.55, align: "center",
    }
  );

  // APIs & Tools Card
  addCard(slide, 9.0, 1.2, 4.0, 4.5);
  slide.addText("APIS & TOOLS", {
    x: 9.1, y: 1.3, w: 3.8, h: 0.45,
    fontSize: 14, color: ORANGE, bold: true, align: "center",
    charSpacing: 3,
  });
  slide.addText(
    "Google Directions API\nPlaces Autocomplete\nGeocoding API\nGeoFlutterFire Plus\nAndroid Studio\nVS Code\nGit & Firebase CLI",
    {
      x: 9.2, y: 1.9, w: 3.6, h: 3.5,
      fontSize: 14, color: LIGHT_GRAY, lineSpacingMultiple: 1.55, align: "center",
    }
  );

  // Bottom stats
  addCard(slide, 0.4, 6.0, 12.5, 1.0, "162544");
  const stats = [
    ["14,500+", "Lines of Code"],
    ["46", "Source Files"],
    ["4", "Feature Modules"],
    ["15+", "Dependencies"],
    ["3", "User Roles"],
  ];
  stats.forEach((s, i) => {
    const xPos = 0.8 + i * 2.5;
    slide.addText(s[0], {
      x: xPos, y: 6.05, w: 2, h: 0.5,
      fontSize: 20, color: ACCENT, bold: true, align: "center",
    });
    slide.addText(s[1], {
      x: xPos, y: 6.5, w: 2, h: 0.35,
      fontSize: 11, color: MID_GRAY, align: "center",
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 6: SYSTEM ARCHITECTURE
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🏗️  SYSTEM ARCHITECTURE", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  slide.addText("Feature-First Clean Architecture  •  4-Tier Design", {
    x: 0.6, y: 0.9, w: 12, h: 0.4,
    fontSize: 14, color: MID_GRAY, italic: true,
  });

  // Tier boxes (stacked)
  const tiers = [
    { label: "PRESENTATION LAYER", desc: "Flutter Screens  |  Login  |  Passenger  |  Driver  |  Admin", color: ACCENT, y: 1.6 },
    { label: "STATE MANAGEMENT", desc: "Riverpod 3.x  |  StreamProvider  |  NotifierProvider  |  FutureProvider", color: ACCENT2, y: 2.8 },
    { label: "DOMAIN / DATA LAYER", desc: "Entities (Freezed)  |  Repository Contracts  |  Implementations", color: ACCENT3, y: 4.0 },
    { label: "FIREBASE CLOUD SERVICES", desc: "Auth  |  Cloud Firestore  |  Realtime Database  |  FCM  |  Security Rules", color: GREEN, y: 5.2 },
  ];

  tiers.forEach((t) => {
    addCard(slide, 0.6, t.y, 8.0, 1.0);
    slide.addShape(pptx.shapes.RECTANGLE, {
      x: 0.6, y: t.y, w: 0.12, h: 1.0,
      fill: { type: "solid", color: t.color },
    });
    slide.addText(t.label, {
      x: 1.0, y: t.y + 0.05, w: 7.4, h: 0.4,
      fontSize: 14, color: t.color, bold: true,
    });
    slide.addText(t.desc, {
      x: 1.0, y: t.y + 0.48, w: 7.4, h: 0.4,
      fontSize: 12, color: LIGHT_GRAY,
    });
  });

  // Arrows between tiers
  for (let i = 0; i < 3; i++) {
    slide.addText("▼", {
      x: 4.2, y: tiers[i].y + 1.0, w: 0.8, h: 0.5,
      fontSize: 18, color: MID_GRAY, align: "center",
    });
  }

  // Right side: Feature modules
  addCard(slide, 9.0, 1.6, 3.8, 4.6);
  slide.addText("FEATURE MODULES", {
    x: 9.1, y: 1.7, w: 3.6, h: 0.4,
    fontSize: 13, color: ACCENT, bold: true, align: "center",
    charSpacing: 2,
  });

  const modules = [
    ["🔐", "auth/", "Login, Registration\nRole Selection"],
    ["🚗", "driver/", "Route Creation, Trips\nGPS Broadcasting"],
    ["👤", "passenger/", "Map View, Search\nTracking, Alerts"],
    ["⚙️", "admin/", "Dashboard, Approvals\nUser Management"],
  ];

  modules.forEach((m, i) => {
    const yPos = 2.3 + i * 0.95;
    slide.addText(m[0], {
      x: 9.2, y: yPos, w: 0.55, h: 0.8,
      fontSize: 20, valign: "top",
    });
    slide.addText(m[1], {
      x: 9.8, y: yPos, w: 1.5, h: 0.35,
      fontSize: 13, color: WHITE, bold: true,
    });
    slide.addText(m[2], {
      x: 9.8, y: yPos + 0.32, w: 2.8, h: 0.5,
      fontSize: 10.5, color: MID_GRAY, lineSpacingMultiple: 1.2,
    });
  });

  // External APIs box
  addCard(slide, 0.6, 6.4, 12.2, 0.65, "162544");
  slide.addText("EXTERNAL       Google Maps SDK  •  Directions API  •  Places Autocomplete  •  Geocoding API", {
    x: 0.8, y: 6.45, w: 11.8, h: 0.5,
    fontSize: 12, color: ORANGE, valign: "middle",
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 6: KEY FEATURES — ALL ROLES COMBINED
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🌟  KEY FEATURES", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  slide.addText("Three Role-Based Modules — Passenger  •  Driver  •  Administrator", {
    x: 0.6, y: 0.9, w: 12, h: 0.35,
    fontSize: 13, color: MID_GRAY, italic: true,
  });

  // ── PASSENGER COLUMN ──
  addCard(slide, 0.3, 1.5, 4.15, 5.3);
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0.3, y: 1.5, w: 4.15, h: 0.48,
    fill: { type: "solid", color: ACCENT },
  });
  slide.addText("👤  PASSENGER", {
    x: 0.4, y: 1.5, w: 3.9, h: 0.48,
    fontSize: 14, color: WHITE, bold: true, align: "center", valign: "middle",
  });

  const passengerFeats = [
    ["🗺️", "Interactive Map View", "View all nearby active buses with custom markers on Google Maps"],
    ["🔍", "Multi-Criteria Search", "Search by name, number, type, city, state, or route"],
    ["📍", "Real-Time Tracking", "Live GPS every 3s — distance, ETA, speed, heading & route polyline"],
    ["🔔", "Proximity Alerts", "Configurable radius alerts with 30s polling & smart de-duplication"],
  ];

  passengerFeats.forEach((f, i) => {
    const yPos = 2.15 + i * 1.1;
    slide.addText(f[0], {
      x: 0.45, y: yPos, w: 0.5, h: 0.45,
      fontSize: 18,
    });
    slide.addText(f[1], {
      x: 1.0, y: yPos, w: 3.3, h: 0.35,
      fontSize: 12, color: ACCENT, bold: true,
    });
    slide.addText(f[2], {
      x: 1.0, y: yPos + 0.35, w: 3.3, h: 0.6,
      fontSize: 10, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    });
  });

  // ── DRIVER COLUMN ──
  addCard(slide, 4.6, 1.5, 4.15, 5.3);
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 4.6, y: 1.5, w: 4.15, h: 0.48,
    fill: { type: "solid", color: GREEN },
  });
  slide.addText("🚗  DRIVER", {
    x: 4.7, y: 1.5, w: 3.9, h: 0.48,
    fontSize: 14, color: WHITE, bold: true, align: "center", valign: "middle",
  });

  const driverFeats = [
    ["🛣️", "Route Creation", "Google Maps Directions API — start/end, stops, polyline & preview"],
    ["▶️", "Trip Lifecycle", "Start → Pause → Resume → End with GPS validation (200m proximity)"],
    ["📡", "GPS Broadcasting", "Auto location stream every 3s to Firebase RTDB with background service"],
    ["🚌", "Vehicle Management", "Register with name, number, type, capacity. 7 bus types supported"],
  ];

  driverFeats.forEach((f, i) => {
    const yPos = 2.15 + i * 1.1;
    slide.addText(f[0], {
      x: 4.75, y: yPos, w: 0.5, h: 0.45,
      fontSize: 18,
    });
    slide.addText(f[1], {
      x: 5.3, y: yPos, w: 3.3, h: 0.35,
      fontSize: 12, color: GREEN, bold: true,
    });
    slide.addText(f[2], {
      x: 5.3, y: yPos + 0.35, w: 3.3, h: 0.6,
      fontSize: 10, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    });
  });

  // ── ADMIN COLUMN ──
  addCard(slide, 8.9, 1.5, 4.15, 5.3);
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 8.9, y: 1.5, w: 4.15, h: 0.48,
    fill: { type: "solid", color: ORANGE },
  });
  slide.addText("⚙️  ADMINISTRATOR", {
    x: 9.0, y: 1.5, w: 3.9, h: 0.48,
    fontSize: 14, color: WHITE, bold: true, align: "center", valign: "middle",
  });

  const adminFeats = [
    ["📊", "Dashboard Stats", "Total users, active drivers, pending approvals, vehicles, trips, bans"],
    ["✅", "Approval Workflow", "Review, approve or reject driver registrations with real-time status"],
    ["👤", "User Management", "Suspend, unsuspend, ban, unban accounts with role-based filters"],
    ["🚌", "Fleet Monitoring", "View all vehicles, driver assignments, active trip status & bus types"],
  ];

  adminFeats.forEach((f, i) => {
    const yPos = 2.15 + i * 1.1;
    slide.addText(f[0], {
      x: 9.05, y: yPos, w: 0.5, h: 0.45,
      fontSize: 18,
    });
    slide.addText(f[1], {
      x: 9.6, y: yPos, w: 3.3, h: 0.35,
      fontSize: 12, color: ORANGE, bold: true,
    });
    slide.addText(f[2], {
      x: 9.6, y: yPos + 0.35, w: 3.3, h: 0.6,
      fontSize: 10, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    });
  });

  // Bottom highlight
  addCard(slide, 0.3, 7.0, 12.75, 0.4, "162544");
  slide.addText("12 Core Features  •  3 Role-Based Interfaces  •  Clean Architecture  •  ~14,500 Lines of Dart Code", {
    x: 0.5, y: 7.0, w: 12.3, h: 0.4,
    fontSize: 11, color: ACCENT2, align: "center", valign: "middle",
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 10: DATABASE DESIGN
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🗄️  DATABASE DESIGN", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  slide.addText("Dual-Database Strategy: Firestore + Realtime Database", {
    x: 0.6, y: 0.9, w: 12, h: 0.35,
    fontSize: 14, color: MID_GRAY, italic: true,
  });

  // Firestore Collections
  addCard(slide, 0.4, 1.5, 8.0, 4.7);
  slide.addText("☁️  Cloud Firestore (Structured Data)", {
    x: 0.6, y: 1.6, w: 7.5, h: 0.45,
    fontSize: 16, color: ACCENT, bold: true,
  });

  const collections = [
    ["users/{uid}", "Profile, role, approval status, FCM token, alerts subcollection"],
    ["vehicles/{vehicleId}", "Bus info, geohash, location, active trip linkage"],
    ["routes/{routeId}", "Start/end, stops, encoded polyline, distance, duration"],
    ["trips/{tripId}", "Trip status, timestamps, route & vehicle linkage"],
    ["adminQueue/{requestId}", "Pending driver approvals with review metadata"],
  ];

  collections.forEach((c, i) => {
    const yPos = 2.2 + i * 0.7;
    slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
      x: 0.7, y: yPos, w: 7.4, h: 0.55,
      rectRadius: 0.08,
      fill: { type: "solid", color: "162544" },
    });
    slide.addText(c[0], {
      x: 0.85, y: yPos + 0.03, w: 2.8, h: 0.5,
      fontSize: 11.5, color: ACCENT2, bold: true, fontFace: "Consolas",
    });
    slide.addText(c[1], {
      x: 3.8, y: yPos + 0.03, w: 4.2, h: 0.5,
      fontSize: 10.5, color: LIGHT_GRAY,
    });
  });

  // RTDB section
  addCard(slide, 8.7, 1.5, 4.2, 2.5);
  slide.addText("⚡  Realtime Database", {
    x: 8.85, y: 1.6, w: 3.9, h: 0.45,
    fontSize: 14, color: GREEN, bold: true,
  });
  slide.addText(
    "liveLocations/\n  {vehicleId}/\n    latitude: 12.9716\n    longitude: 77.5946\n    heading: 180.5\n    speed: 35.2\n    timestamp: ...\n    isActive: true",
    {
      x: 8.95, y: 2.1, w: 3.8, h: 1.8,
      fontSize: 10, color: LIGHT_GRAY, fontFace: "Consolas",
      lineSpacingMultiple: 1.25,
    }
  );

  // Why split?
  addCard(slide, 8.7, 4.2, 4.2, 2.0);
  slide.addText("❓  Why Two Databases?", {
    x: 8.85, y: 4.3, w: 3.9, h: 0.4,
    fontSize: 13, color: ORANGE, bold: true,
  });
  slide.addText(
    "• Firestore: Complex queries\n   Rich indexing, offline cache\n" +
    "• RTDB: High-freq writes\n   WebSocket sync, <200ms latency\n" +
    "• Cost: RTDB is 100x cheaper\n   for frequent GPS updates",
    {
      x: 8.95, y: 4.75, w: 3.8, h: 1.3,
      fontSize: 10.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.25,
    }
  );

  // Bottom comparison table
  addCard(slide, 0.4, 6.4, 8.0, 0.7, "162544");
  slide.addText("Geohash Spatial Indexing: 9-char precision = ~5m accuracy  |  Enables radius queries on Firestore  |  Haversine client-side filtering", {
    x: 0.6, y: 6.45, w: 7.8, h: 0.55,
    fontSize: 10.5, color: ACCENT2, valign: "middle",
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 11: REAL-TIME TRACKING DESIGN
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("📡  REAL-TIME TRACKING DESIGN", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Driver Publishing Flow
  addCard(slide, 0.4, 1.2, 6.1, 5.0);
  slide.addText("🟢  Driver → Firebase (Publishing)", {
    x: 0.6, y: 1.3, w: 5.8, h: 0.45,
    fontSize: 16, color: GREEN, bold: true,
  });
  slide.addText(
    "1. Driver taps 'Start Trip'\n\n" +
    "2. GPS validated: within 200m of route start\n\n" +
    "3. Trip document created in Firestore\n\n" +
    "4. GPS stream starts (Geolocator)\n\n" +
    "5. Every 3 seconds:\n" +
    "    → Write to RTDB /liveLocations/{id}\n" +
    "    → Update Firestore geohash (30s throttle)\n" +
    "    → Check distance to route end\n\n" +
    "6. Auto-complete: trip ends when\n" +
    "    bus reaches within 200m of destination",
    {
      x: 0.7, y: 1.85, w: 5.6, h: 4.0,
      fontSize: 12.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    }
  );

  // Passenger Subscribing Flow
  addCard(slide, 6.8, 1.2, 6.1, 5.0);
  slide.addText("🔵  Firebase → Passenger (Subscribing)", {
    x: 7.0, y: 1.3, w: 5.8, h: 0.45,
    fontSize: 16, color: ACCENT, bold: true,
  });
  slide.addText(
    "1. Passenger opens map\n\n" +
    "2. GeoFlutterFire: nearby vehicles query\n" +
    "    (Firestore geohash range query)\n\n" +
    "3. For each active vehicle:\n" +
    "    → Listen to RTDB /liveLocations/{id}\n\n" +
    "4. On each GPS update:\n" +
    "    → Update marker on map\n" +
    "    → Calculate Haversine distance\n" +
    "    → Compute ETA = distance ÷ speed\n" +
    "    → Determine heading direction\n\n" +
    "5. Proximity alert check every 30s\n" +
    "    → Fire local notification if in range",
    {
      x: 7.1, y: 1.85, w: 5.6, h: 4.0,
      fontSize: 12.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    }
  );

  // Bottom: GPS Config
  addCard(slide, 0.4, 6.4, 12.5, 0.7, "162544");
  slide.addText(
    "GPS Config:  Interval 3s  |  Distance Filter 5m  |  High Accuracy  |  Background Mode  |  " +
    "Adaptive:  >10 km/h → 3s  |  <10 km/h → 10s  |  Paused → No updates",
    {
      x: 0.6, y: 6.43, w: 12.1, h: 0.6,
      fontSize: 11, color: ACCENT2, valign: "middle",
    }
  );

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 12: SYSTEM DESIGN (DFD, USE CASE, SEQUENCE)
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("📐  SYSTEM DESIGN DIAGRAMS", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // DFD
  addCard(slide, 0.4, 1.1, 4.0, 3.0);
  slide.addText("Data Flow Diagram", {
    x: 0.5, y: 1.2, w: 3.8, h: 0.4,
    fontSize: 14, color: ACCENT, bold: true, align: "center",
  });
  slide.addText(
    "Level 0: Context Diagram\n" +
    "  → 3 actors: Passenger,\n" +
    "     Driver, Admin\n\n" +
    "Level 1: 5 Processes\n" +
    "  1. Authentication\n" +
    "  2. Route Management\n" +
    "  3. Trip Management\n" +
    "  4. Passenger Services\n" +
    "  5. Administration",
    {
      x: 0.6, y: 1.65, w: 3.6, h: 2.3,
      fontSize: 11, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    }
  );

  // Use Case Diagram
  addCard(slide, 4.65, 1.1, 4.0, 3.0);
  slide.addText("Use Case Diagram", {
    x: 4.75, y: 1.2, w: 3.8, h: 0.4,
    fontSize: 14, color: GREEN, bold: true, align: "center",
  });
  slide.addText(
    "Passenger: 7 use cases\n" +
    "  View map, Search, Track,\n" +
    "  Set alerts, View route...\n\n" +
    "Driver: 8 use cases\n" +
    "  Register, Create route,\n" +
    "  Start/Pause/End trip...\n\n" +
    "Admin: 5 use cases\n" +
    "  Dashboard, Approve,\n" +
    "  Suspend/Ban, Monitor...",
    {
      x: 4.85, y: 1.65, w: 3.6, h: 2.3,
      fontSize: 11, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    }
  );

  // Sequence Diagram
  addCard(slide, 8.9, 1.1, 4.0, 3.0);
  slide.addText("Sequence Diagrams", {
    x: 9.0, y: 1.2, w: 3.8, h: 0.4,
    fontSize: 14, color: ORANGE, bold: true, align: "center",
  });
  slide.addText(
    "Trip Start Sequence:\n" +
    "  Driver → UI → Controller\n" +
    "  → LocationService → GPS\n" +
    "  → Repository → Firestore\n" +
    "  → RTDB (loop every 3s)\n\n" +
    "Bus Tracking Sequence:\n" +
    "  Passenger → Map → RTDB\n" +
    "  → Haversine → ETA\n" +
    "  → Marker update (loop)",
    {
      x: 9.1, y: 1.65, w: 3.6, h: 2.3,
      fontSize: 11, color: LIGHT_GRAY, lineSpacingMultiple: 1.2,
    }
  );

  // Class Diagram
  addCard(slide, 0.4, 4.35, 6.1, 2.7);
  slide.addText("📋  Entity Class Diagram", {
    x: 0.6, y: 4.45, w: 5, h: 0.4,
    fontSize: 14, color: ACCENT3, bold: true,
  });
  slide.addText(
    "6 Core Entities (Freezed immutable data classes):\n\n" +
    "  UserEntity        — uid, email, role, approval, status\n" +
    "  VehicleEntity      — busName, number, type, geohash, location\n" +
    "  RouteEntity        — start/end, stops, polyline, distance\n" +
    "  TripEntity         — status, timestamps, route/vehicle links\n" +
    "  AlertEntity        — vehicleId, radius, active, lastTriggered\n" +
    "  AdminRequestEntity — driverInfo, status, reviewedAt",
    {
      x: 0.6, y: 4.9, w: 5.8, h: 2.0,
      fontSize: 11, color: LIGHT_GRAY, lineSpacingMultiple: 1.3, fontFace: "Consolas",
    }
  );

  // Activity Diagram
  addCard(slide, 6.8, 4.35, 6.1, 2.7);
  slide.addText("🔄  Activity Diagrams", {
    x: 7.0, y: 4.45, w: 5, h: 0.4,
    fontSize: 14, color: ACCENT2, bold: true,
  });
  slide.addText(
    "Driver Registration Flow:\n" +
    "  Enter Email → [New?] → Role Selection → Driver\n" +
    "  → Step 1 (Personal) → Step 2 (Vehicle)\n" +
    "  → Create Account → Pending Approval\n" +
    "  → Admin Approves → Driver Home\n\n" +
    "Trip Lifecycle Flow:\n" +
    "  Select Route → Start Trip → GPS Validation\n" +
    "  → Broadcasting → [Pause/Resume]\n" +
    "  → End Trip / Auto-Complete → Cleanup",
    {
      x: 7.1, y: 4.9, w: 5.6, h: 2.0,
      fontSize: 11, color: LIGHT_GRAY, lineSpacingMultiple: 1.3,
    }
  );

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 13: TESTING & RESULTS
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("✅  TESTING & RESULTS", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Test Results Table
  const tableRows = [
    [
      { text: "Test Case", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 12 }},
      { text: "Description", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 12 }},
      { text: "Expected", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 12 }},
      { text: "Result", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 12 }},
    ],
    [
      { text: "User Registration", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Passenger & Driver signup", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Account created, role assigned", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Login Flow", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Email-based smart login", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Correct role dashboard shown", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Route Creation", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Google Directions API route", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Polyline, distance, stops saved", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Trip Start/End", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "GPS validation & broadcasting", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Location updates every 3s", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Live Tracking", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Passenger bus tracking", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Real-time marker, ETA, distance", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Proximity Alert", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Bus enters alert radius", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Local notification fired", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Admin Approval", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Approve/Reject driver", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Driver status updated", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
    [
      { text: "Auto-Complete", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Bus reaches destination", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "Trip auto-ended at ≤200m", options: { fontSize: 11, color: LIGHT_GRAY }},
      { text: "✅ Pass", options: { fontSize: 11, color: GREEN, bold: true }},
    ],
  ];

  slide.addTable(tableRows, {
    x: 0.4, y: 1.1, w: 12.5,
    border: { type: "solid", pt: 0.5, color: "334155" },
    rowH: [0.45, 0.42, 0.42, 0.42, 0.42, 0.42, 0.42, 0.42, 0.42],
    fill: { color: SUBTLE_BG },
    colW: [2.5, 3.5, 3.5, 3.0],
  });

  // Key Metrics
  addCard(slide, 0.4, 5.5, 12.5, 1.5, "162544");
  slide.addText("📊  Key Performance Metrics", {
    x: 0.6, y: 5.6, w: 5, h: 0.4,
    fontSize: 15, color: ACCENT, bold: true,
  });

  const metrics = [
    ["<2s", "Location\nLatency"],
    ["3s", "GPS Update\nInterval"],
    ["3-5m", "GPS\nAccuracy"],
    ["100%", "Test Case\nPass Rate"],
    ["46", "Source\nFiles"],
  ];
  metrics.forEach((m, i) => {
    const xPos = 0.8 + i * 2.5;
    slide.addText(m[0], {
      x: xPos, y: 6.0, w: 2, h: 0.4,
      fontSize: 20, color: GREEN, bold: true, align: "center",
    });
    slide.addText(m[1], {
      x: xPos, y: 6.4, w: 2, h: 0.45,
      fontSize: 10, color: MID_GRAY, align: "center", lineSpacingMultiple: 1.15,
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 14: COMPARISON WITH EXISTING SYSTEMS
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("📊  ADVANTAGES & COMPARISON", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Comparison Table
  const compRows = [
    [
      { text: "Feature", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 11 }},
      { text: "Google Maps", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 11 }},
      { text: "Chalo", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 11 }},
      { text: "Moovit", options: { bold: true, color: WHITE, fill: { color: ACCENT }, fontSize: 11 }},
      { text: "BusTracker ★", options: { bold: true, color: WHITE, fill: { color: GREEN }, fontSize: 11 }},
    ],
    [
      { text: "Real-Time GPS", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "Limited", options: { fontSize: 10.5, color: ORANGE }},
      { text: "Yes", options: { fontSize: 10.5, color: GREEN }},
      { text: "Crowdsourced", options: { fontSize: 10.5, color: ORANGE }},
      { text: "Yes ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Hardware Required", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "GTFS Feed", options: { fontSize: 10.5, color: RED }},
      { text: "Dedicated GPS", options: { fontSize: 10.5, color: RED }},
      { text: "None", options: { fontSize: 10.5, color: GREEN }},
      { text: "Smartphone ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Cost to Operator", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "High", options: { fontSize: 10.5, color: RED }},
      { text: "High", options: { fontSize: 10.5, color: RED }},
      { text: "Free", options: { fontSize: 10.5, color: GREEN }},
      { text: "Free ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Route Management", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "Yes ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Proximity Alerts", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "Limited", options: { fontSize: 10.5, color: ORANGE }},
      { text: "Yes", options: { fontSize: 10.5, color: GREEN }},
      { text: "Yes ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Admin Dashboard", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "Yes ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
    [
      { text: "Multi-Role Support", options: { fontSize: 10.5, color: LIGHT_GRAY }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "Driver only", options: { fontSize: 10.5, color: ORANGE }},
      { text: "No", options: { fontSize: 10.5, color: RED }},
      { text: "3 Roles ✅", options: { fontSize: 10.5, color: GREEN, bold: true }},
    ],
  ];

  slide.addTable(compRows, {
    x: 0.4, y: 1.1, w: 12.5,
    border: { type: "solid", pt: 0.5, color: "334155" },
    rowH: [0.42, 0.38, 0.38, 0.38, 0.38, 0.38, 0.38, 0.38],
    fill: { color: SUBTLE_BG },
    colW: [2.5, 2.5, 2.5, 2.5, 2.5],
  });

  // Key Advantages
  addCard(slide, 0.4, 4.7, 12.5, 2.4);
  slide.addText("🌟  Key Advantages of BusTracker", {
    x: 0.6, y: 4.8, w: 10, h: 0.45,
    fontSize: 16, color: ACCENT, bold: true,
  });

  const advantages = [
    ["Zero Hardware Cost", "Uses existing smartphones as GPS transmitters"],
    ["Real-Time (<2s)", "Near-instantaneous location updates via WebSocket"],
    ["Serverless", "Firebase manages all infrastructure, auto-scales"],
    ["Cross-Platform", "Single Flutter codebase for Android & iOS"],
    ["Open Architecture", "Firebase + Flutter — no vendor lock-in"],
    ["Complete Solution", "End-to-end: tracking + routes + alerts + admin"],
  ];

  advantages.forEach((a, i) => {
    const col = i % 3;
    const row = Math.floor(i / 3);
    const xPos = 0.7 + col * 4.1;
    const yPos = 5.35 + row * 0.8;

    slide.addText("✓", {
      x: xPos, y: yPos, w: 0.35, h: 0.35,
      fontSize: 14, color: GREEN, bold: true,
    });
    slide.addText(a[0], {
      x: xPos + 0.35, y: yPos, w: 1.8, h: 0.35,
      fontSize: 12, color: WHITE, bold: true,
    });
    slide.addText(a[1], {
      x: xPos + 0.35, y: yPos + 0.3, w: 3.5, h: 0.35,
      fontSize: 10, color: MID_GRAY,
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 15: LIMITATIONS & FUTURE ENHANCEMENTS
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("🔮  LIMITATIONS & FUTURE ENHANCEMENTS", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  // Limitations
  addCard(slide, 0.4, 1.1, 6.1, 3.4);
  slide.addText("⚠️  Current Limitations", {
    x: 0.6, y: 1.2, w: 5.5, h: 0.45,
    fontSize: 16, color: ORANGE, bold: true,
  });
  slide.addText(
    "• GPS accuracy degrades in tunnels/urban canyons\n\n" +
    "• Requires active internet for both driver & passenger\n\n" +
    "• Battery consumption during continuous GPS (15-25%)\n\n" +
    "• Relies on driver cooperation to start/run app\n\n" +
    "• Firebase free tier: 100 simultaneous connections\n\n" +
    "• Simple ETA: distance ÷ speed (no traffic awareness)\n\n" +
    "• English-only interface (no i18n)",
    {
      x: 0.6, y: 1.75, w: 5.7, h: 2.6,
      fontSize: 12, color: LIGHT_GRAY, lineSpacingMultiple: 1.05,
    }
  );

  // Future Enhancements
  addCard(slide, 6.8, 1.1, 6.1, 3.4);
  slide.addText("🚀  Future Enhancements", {
    x: 7.0, y: 1.2, w: 5.5, h: 0.45,
    fontSize: 16, color: GREEN, bold: true,
  });
  slide.addText(
    "• AI-based arrival prediction (LSTM model)\n\n" +
    "• Traffic-aware speed & route optimization\n\n" +
    "• Smart route optimization with demand analysis\n\n" +
    "• Delay & service disruption notifications\n\n" +
    "• Passenger feedback & rating system\n\n" +
    "• Multi-language support (8+ Indian languages)\n\n" +
    "• UPI payment & digital bus pass integration",
    {
      x: 7.1, y: 1.75, w: 5.7, h: 2.6,
      fontSize: 12, color: LIGHT_GRAY, lineSpacingMultiple: 1.05,
    }
  );

  // Roadmap
  addCard(slide, 0.4, 4.75, 12.5, 2.3, "162544");
  slide.addText("📈  Enhancement Roadmap", {
    x: 0.6, y: 4.85, w: 10, h: 0.4,
    fontSize: 15, color: ACCENT, bold: true,
  });

  const phases = [
    { phase: "Phase 1", items: "Offline mode\nAdvanced analytics\nCSV/PDF reports", color: ACCENT },
    { phase: "Phase 2", items: "AI-based ETA\nTraffic integration\nCrowdedness data", color: ACCENT2 },
    { phase: "Phase 3", items: "Multi-language\nPayment system\nGovernment API", color: GREEN },
    { phase: "Phase 4", items: "IoT integration\niOS deployment\nWeb dashboard", color: ORANGE },
  ];

  phases.forEach((p, i) => {
    const xPos = 0.7 + i * 3.1;
    slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
      x: xPos, y: 5.35, w: 2.8, h: 1.5,
      rectRadius: 0.1,
      fill: { type: "solid", color: SUBTLE_BG },
      line: { color: p.color, width: 1.5 },
    });
    slide.addText(p.phase, {
      x: xPos, y: 5.4, w: 2.8, h: 0.35,
      fontSize: 12, color: p.color, bold: true, align: "center",
    });
    slide.addText(p.items, {
      x: xPos + 0.15, y: 5.8, w: 2.5, h: 0.95,
      fontSize: 10.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.3, align: "center",
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 16: CONCLUSION
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);
  addAccentLine(slide);

  slide.addText("📝  CONCLUSION", {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 28, color: WHITE, bold: true,
  });

  addCard(slide, 0.4, 1.1, 12.5, 3.2);
  slide.addText(
    "BusTracker successfully demonstrates the feasibility of building a comprehensive, real-time " +
    "bus tracking system using modern mobile and cloud technologies. The application addresses a genuine " +
    "and widespread problem — the lack of real-time bus location information in Indian public " +
    "transportation systems — through a solution that requires minimal infrastructure investment.",
    {
      x: 0.7, y: 1.2, w: 11.9, h: 1.1,
      fontSize: 14, color: LIGHT_GRAY, lineSpacingMultiple: 1.4,
    }
  );

  // Key Achievements
  slide.addText("Key Technical Achievements:", {
    x: 0.7, y: 2.3, w: 11, h: 0.4,
    fontSize: 15, color: ACCENT, bold: true,
  });
  slide.addText(
    "✓  Dual-database architecture — RTDB for GPS streaming + Firestore for structured queries\n" +
    "✓  Feature-first Clean Architecture with Riverpod state management\n" +
    "✓  Comprehensive security rules at database level\n" +
    "✓  Novel polling-based proximity alert system with de-duplication\n" +
    "✓  14,500+ lines of production-quality Dart code across 46 files",
    {
      x: 0.7, y: 2.75, w: 11.9, h: 1.4,
      fontSize: 12.5, color: LIGHT_GRAY, lineSpacingMultiple: 1.4,
    }
  );

  // Impact statement
  addCard(slide, 0.4, 4.6, 12.5, 1.5, "162544");
  slide.addText(
    "\"BusTracker demonstrates that a lightweight, smartphone-based real-time bus tracking system " +
    "is not only technically feasible but also practical and deployable using freely available cloud " +
    "services. The project has the potential to meaningfully improve the public transportation experience " +
    "for millions of bus commuters.\"",
    {
      x: 0.8, y: 4.7, w: 11.9, h: 1.3,
      fontSize: 14, color: ACCENT2, italic: true, lineSpacingMultiple: 1.4,
    }
  );

  // Bottom: Users served
  const impactStats = [
    ["🚌", "3 Role System", "Passenger + Driver + Admin"],
    ["📡", "<2s Latency", "Near real-time GPS tracking"],
    ["💰", "Zero Hardware", "Smartphone-only solution"],
    ["☁️", "Serverless", "Firebase auto-scaling backend"],
    ["🔐", "Secure", "Role-based access + DB rules"],
  ];

  impactStats.forEach((s, i) => {
    const xPos = 0.5 + i * 2.55;
    addCard(slide, xPos, 6.3, 2.3, 0.85);
    slide.addText(s[0], {
      x: xPos + 0.05, y: 6.33, w: 0.5, h: 0.4,
      fontSize: 18,
    });
    slide.addText(s[1], {
      x: xPos + 0.5, y: 6.33, w: 1.7, h: 0.35,
      fontSize: 11, color: WHITE, bold: true,
    });
    slide.addText(s[2], {
      x: xPos + 0.5, y: 6.68, w: 1.7, h: 0.35,
      fontSize: 9, color: MID_GRAY,
    });
  });

  addFooter(slide, slideNum);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 17: THANK YOU
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setDarkBg(slide);

  // Decorative circles
  slide.addShape(pptx.shapes.OVAL, {
    x: -1.5, y: -1.5, w: 5, h: 5,
    fill: { type: "solid", color: ACCENT },
    opacity: 0.06,
  });
  slide.addShape(pptx.shapes.OVAL, {
    x: 10, y: 4, w: 5, h: 5,
    fill: { type: "solid", color: ACCENT2 },
    opacity: 0.06,
  });

  slide.addText("🚌", {
    x: 5.0, y: 0.8, w: 3.3, h: 1.5,
    fontSize: 60, align: "center",
  });

  slide.addText("THANK YOU!", {
    x: 0, y: 2.3, w: "100%", h: 1.2,
    fontSize: 56, color: WHITE, bold: true, align: "center",
    charSpacing: 4,
  });

  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 5.0, y: 3.6, w: 3.3, h: 0.04,
    fill: { type: "solid", color: ACCENT },
  });

  slide.addText("BUSTRACKER", {
    x: 0, y: 3.9, w: "100%", h: 0.5,
    fontSize: 18, color: ACCENT, align: "center", bold: true,
    charSpacing: 5,
  });

  slide.addText("Real-Time Bus Location Tracking System", {
    x: 0, y: 4.4, w: "100%", h: 0.4,
    fontSize: 15, color: LIGHT_GRAY, align: "center", italic: true,
  });

  slide.addText("Developed by: CHANDRU", {
    x: 0, y: 5.2, w: "100%", h: 0.4,
    fontSize: 16, color: WHITE, align: "center",
  });

  slide.addText("BSc Computer Science  •  Academic Year 2025–2026", {
    x: 0, y: 5.65, w: "100%", h: 0.35,
    fontSize: 13, color: MID_GRAY, align: "center",
  });

  slide.addText("Questions & Discussion", {
    x: 0, y: 6.4, w: "100%", h: 0.4,
    fontSize: 16, color: ACCENT2, align: "center",
    bold: true,
  });

  addFooter(slide, slideNum);
}

// ── Save ──
const outputPath = "BusTracker_Presentation.pptx";
pptx.writeFile({ fileName: outputPath })
  .then(() => console.log(`\n✅ Presentation saved: ${outputPath}`))
  .catch(err => console.error("Error:", err));
