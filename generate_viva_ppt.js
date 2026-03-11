const pptxgen = require("pptxgenjs");

const pptx = new pptxgen();

// ── Theme Colors (Clean White Professional) ──
const PRIMARY    = "1E3A5F";   // Dark navy
const ACCENT     = "2563EB";   // Blue
const ACCENT2    = "0891B2";   // Teal
const GREEN      = "059669";   // Emerald
const ORANGE     = "D97706";   // Amber
const RED        = "DC2626";   // Red
const PURPLE     = "7C3AED";   // Purple
const WHITE      = "FFFFFF";
const DARK_TEXT  = "1F2937";   // Near-black
const MID_TEXT   = "4B5563";   // Gray-600
const LIGHT_TEXT = "6B7280";   // Gray-500
const LIGHT_BG   = "F8FAFC";  // Almost white
const CARD_BG    = "F1F5F9";  // Slate-100
const BORDER     = "E2E8F0";  // Slate-200

// ── Presentation Metadata ──
pptx.author  = "Chandru";
pptx.company = "BSc Computer Science";
pptx.subject = "BusTracker - Real-Time Bus Location Tracking System";
pptx.title   = "BusTracker Final Year Project - Viva Presentation";
pptx.layout  = "LAYOUT_WIDE"; // 13.33 x 7.5

// ── Helper: White clean background ──
function setCleanBg(slide) {
  slide.background = { color: WHITE };
}

// ── Helper: Top accent bar ──
function addTopBar(slide) {
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: 0, w: "100%", h: 0.08,
    fill: { type: "solid", color: ACCENT },
  });
}

// ── Helper: Footer with slide number ──
function addFooter(slide, num, total) {
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: 7.15, w: "100%", h: 0.01,
    fill: { type: "solid", color: BORDER },
  });
  slide.addText("BusTracker  |  Final Year Project  |  Chandru", {
    x: 0.5, y: 7.15, w: 6, h: 0.35,
    fontSize: 8, color: LIGHT_TEXT, align: "left",
  });
  slide.addText(`${num} / ${total}`, {
    x: 11.5, y: 7.15, w: 1.5, h: 0.35,
    fontSize: 8, color: LIGHT_TEXT, align: "right",
  });
}

// ── Helper: Slide title ──
function addTitle(slide, icon, title) {
  slide.addText(`${icon}   ${title}`, {
    x: 0.6, y: 0.3, w: 12, h: 0.7,
    fontSize: 26, color: PRIMARY, bold: true,
  });
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0.6, y: 1.05, w: 2.5, h: 0.04,
    fill: { type: "solid", color: ACCENT },
  });
}

// ── Helper: Card ──
function addCard(slide, x, y, w, h, fillColor) {
  slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h, rectRadius: 0.12,
    fill: { type: "solid", color: fillColor || CARD_BG },
    line: { color: BORDER, width: 0.5 },
  });
}

// ── Helper: Icon badge (circle with text) ──
function addIconBadge(slide, x, y, text, bgColor) {
  slide.addShape(pptx.shapes.OVAL, {
    x, y, w: 0.55, h: 0.55,
    fill: { type: "solid", color: bgColor },
  });
  slide.addText(text, {
    x, y: y + 0.02, w: 0.55, h: 0.55,
    fontSize: 18, align: "center", valign: "middle",
  });
}

const TOTAL = 12;
let slideNum = 0;

// ═══════════════════════════════════════════════════════════
// SLIDE 1: TITLE SLIDE
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);

  // Top accent bar (thicker for title)
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: 0, w: "100%", h: 0.12,
    fill: { type: "solid", color: ACCENT },
  });

  // Subtle decorative circle top-right
  slide.addShape(pptx.shapes.OVAL, {
    x: 10.5, y: -1.0, w: 4, h: 4,
    fill: { type: "solid", color: ACCENT },
    opacity: 0.05,
  });

  // Bus icon
  slide.addText("🚌", {
    x: 0, y: 1.0, w: "100%", h: 1.2,
    fontSize: 60, align: "center",
  });

  // Title
  slide.addText("BUSTRACKER", {
    x: 0, y: 2.2, w: "100%", h: 0.9,
    fontSize: 48, color: PRIMARY, bold: true, align: "center",
    charSpacing: 5,
  });

  // Subtitle
  slide.addText("Real-Time Bus Location Tracking System", {
    x: 0, y: 3.1, w: "100%", h: 0.55,
    fontSize: 20, color: ACCENT2, align: "center",
  });

  // Divider
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 5.0, y: 3.9, w: 3.3, h: 0.03,
    fill: { type: "solid", color: ACCENT },
  });

  // Info
  slide.addText("Final Year Project", {
    x: 0, y: 4.2, w: "100%", h: 0.4,
    fontSize: 14, color: LIGHT_TEXT, align: "center", charSpacing: 3,
  });

  slide.addText("Bachelor of Science in Computer Science", {
    x: 0, y: 4.65, w: "100%", h: 0.4,
    fontSize: 14, color: MID_TEXT, align: "center",
  });

  slide.addText("Submitted by:  CHANDRU", {
    x: 0, y: 5.35, w: "100%", h: 0.4,
    fontSize: 16, color: PRIMARY, bold: true, align: "center",
  });

  slide.addText("Academic Year 2025 – 2026", {
    x: 0, y: 5.85, w: "100%", h: 0.35,
    fontSize: 12, color: LIGHT_TEXT, align: "center",
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 2: PROBLEM STATEMENT
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "⚠️", "PROBLEM STATEMENT");

  // Left column - Problems
  addCard(slide, 0.5, 1.4, 6.0, 5.2);
  slide.addText("Issues in Traditional Bus Systems", {
    x: 0.7, y: 1.55, w: 5.5, h: 0.4,
    fontSize: 15, color: RED, bold: true,
  });

  const problems = [
    "No real-time bus location information",
    "Average wait time: 15–45 minutes",
    "No communication between operators & passengers",
    "No digital route management for drivers",
    "No fleet monitoring for administrators",
    "Safety concerns at isolated bus stops",
  ];

  problems.forEach((p, i) => {
    slide.addText("✕", {
      x: 0.75, y: 2.15 + i * 0.65, w: 0.35, h: 0.4,
      fontSize: 14, color: RED, bold: true,
    });
    slide.addText(p, {
      x: 1.15, y: 2.15 + i * 0.65, w: 5.1, h: 0.4,
      fontSize: 13, color: DARK_TEXT,
    });
  });

  // Right column - Impact
  addCard(slide, 6.8, 1.4, 6.0, 5.2);
  slide.addText("Impact", {
    x: 7.0, y: 1.55, w: 5.5, h: 0.4,
    fontSize: 15, color: ORANGE, bold: true,
  });

  const impacts = [
    ["🕐", "Billions of hours wasted in waiting yearly"],
    ["🚗", "Shift to private vehicles → congestion"],
    ["🌫️", "Increased air pollution in cities"],
    ["😟", "Passenger frustration & unreliability"],
    ["📉", "Declining public transport usage"],
  ];

  impacts.forEach((item, i) => {
    slide.addText(item[0], {
      x: 7.05, y: 2.15 + i * 0.7, w: 0.45, h: 0.45,
      fontSize: 16, align: "center",
    });
    slide.addText(item[1], {
      x: 7.55, y: 2.15 + i * 0.7, w: 5.0, h: 0.45,
      fontSize: 13, color: DARK_TEXT, valign: "middle",
    });
  });

  // Bottom callout
  addCard(slide, 0.5, 6.0, 12.3, 0.85, "EFF6FF");
  slide.addText("💡  Need: A smartphone-based, real-time bus tracking system with zero hardware cost", {
    x: 0.7, y: 6.05, w: 11.8, h: 0.75,
    fontSize: 14, color: ACCENT, bold: true, valign: "middle",
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 3: PROJECT OBJECTIVES
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "🎯", "PROJECT OBJECTIVES");

  const objectives = [
    ["📱", "Cross-Platform Mobile App", "Flutter for Android & iOS from single codebase", ACCENT],
    ["📡", "Real-Time GPS Tracking", "Live bus location via Firebase Realtime Database", GREEN],
    ["🗺️", "Interactive Map Interface", "Google Maps with search, ETA & distance info", ACCENT2],
    ["🔔", "Proximity Alerts", "Notify passengers when bus approaches their area", ORANGE],
    ["🛣️", "Route Management", "Drivers create routes with Google Maps Directions API", PURPLE],
    ["🔐", "Role-Based Access", "Passenger, Driver & Admin roles with approval workflow", RED],
  ];

  objectives.forEach((obj, i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const xBase = col === 0 ? 0.5 : 6.8;
    const yBase = 1.35 + row * 1.85;

    addCard(slide, xBase, yBase, 6.0, 1.55);

    slide.addText(obj[0], {
      x: xBase + 0.2, y: yBase + 0.2, w: 0.65, h: 0.65,
      fontSize: 24, align: "center", valign: "middle",
    });

    slide.addText(obj[1], {
      x: xBase + 0.95, y: yBase + 0.18, w: 4.8, h: 0.4,
      fontSize: 14, color: PRIMARY, bold: true,
    });

    slide.addText(obj[2], {
      x: xBase + 0.95, y: yBase + 0.65, w: 4.8, h: 0.65,
      fontSize: 12, color: MID_TEXT, lineSpacingMultiple: 1.2,
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 4: PROPOSED SYSTEM
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "📋", "PROPOSED SYSTEM");

  // Overview text
  slide.addText(
    "A cross-platform mobile application providing real-time GPS tracking of buses with three user roles.", {
    x: 0.6, y: 1.25, w: 12, h: 0.45,
    fontSize: 13, color: MID_TEXT, italic: true,
  });

  // Three role cards
  const roles = [
    {
      icon: "👤", title: "PASSENGER", color: ACCENT,
      features: [
        "View nearby buses on map",
        "Search buses by name, route, city",
        "Track buses with live ETA & distance",
        "Set proximity alert notifications",
      ]
    },
    {
      icon: "🚌", title: "DRIVER", color: GREEN,
      features: [
        "Create & manage bus routes",
        "Start trip & broadcast GPS live",
        "Manage vehicle details & profile",
        "Trip lifecycle management",
      ]
    },
    {
      icon: "🛡️", title: "ADMIN", color: PURPLE,
      features: [
        "Dashboard with system statistics",
        "Approve / reject driver requests",
        "Manage users (suspend, ban)",
        "Monitor fleet in real time",
      ]
    },
  ];

  roles.forEach((role, i) => {
    const xBase = 0.5 + i * 4.2;

    addCard(slide, xBase, 1.9, 3.9, 4.6);

    // Color strip at top of card
    slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
      x: xBase, y: 1.9, w: 3.9, h: 0.55, rectRadius: 0.12,
      fill: { type: "solid", color: role.color },
    });
    // Cover bottom corners of strip
    slide.addShape(pptx.shapes.RECTANGLE, {
      x: xBase, y: 2.2, w: 3.9, h: 0.25,
      fill: { type: "solid", color: role.color },
    });

    slide.addText(`${role.icon}  ${role.title}`, {
      x: xBase, y: 1.9, w: 3.9, h: 0.55,
      fontSize: 15, color: WHITE, bold: true, align: "center", valign: "middle",
    });

    role.features.forEach((f, j) => {
      slide.addText("•", {
        x: xBase + 0.25, y: 2.75 + j * 0.65, w: 0.3, h: 0.4,
        fontSize: 13, color: role.color, bold: true,
      });
      slide.addText(f, {
        x: xBase + 0.55, y: 2.75 + j * 0.65, w: 3.1, h: 0.4,
        fontSize: 12.5, color: DARK_TEXT,
      });
    });
  });

  // Bottom note
  addCard(slide, 0.5, 6.15, 12.3, 0.7, "F0FDF4");
  slide.addText("✅  Zero hardware cost — uses driver's existing smartphone as GPS transmitter", {
    x: 0.7, y: 6.2, w: 11.5, h: 0.55,
    fontSize: 13, color: GREEN, bold: true, valign: "middle",
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 5: TECHNOLOGY STACK
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "⚙️", "TECHNOLOGY STACK");

  const stacks = [
    {
      title: "FRONTEND", color: ACCENT, items: [
        "Flutter 3.x (Dart 3.11)",
        "Riverpod 3.x (State Mgmt)",
        "GoRouter (Navigation)",
        "Google Maps SDK",
        "Material Design 3",
      ]
    },
    {
      title: "BACKEND", color: GREEN, items: [
        "Firebase Authentication",
        "Cloud Firestore",
        "Firebase Realtime Database",
        "Firebase Cloud Messaging",
        "Firebase Security Rules",
      ]
    },
    {
      title: "APIS & TOOLS", color: ORANGE, items: [
        "Google Directions API",
        "Places Autocomplete API",
        "GeoFlutterFire Plus",
        "Android Studio / VS Code",
        "Git & Firebase CLI",
      ]
    },
  ];

  stacks.forEach((stack, i) => {
    const xBase = 0.5 + i * 4.2;
    addCard(slide, xBase, 1.35, 3.9, 4.4);

    // Header bar
    slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
      x: xBase, y: 1.35, w: 3.9, h: 0.55, rectRadius: 0.12,
      fill: { type: "solid", color: stack.color },
    });
    slide.addShape(pptx.shapes.RECTANGLE, {
      x: xBase, y: 1.65, w: 3.9, h: 0.25,
      fill: { type: "solid", color: stack.color },
    });
    slide.addText(stack.title, {
      x: xBase, y: 1.35, w: 3.9, h: 0.55,
      fontSize: 13, color: WHITE, bold: true, align: "center", valign: "middle",
      charSpacing: 3,
    });

    stack.items.forEach((item, j) => {
      slide.addText("▸", {
        x: xBase + 0.3, y: 2.15 + j * 0.58, w: 0.3, h: 0.4,
        fontSize: 12, color: stack.color, bold: true,
      });
      slide.addText(item, {
        x: xBase + 0.6, y: 2.15 + j * 0.58, w: 3.0, h: 0.4,
        fontSize: 12.5, color: DARK_TEXT,
      });
    });
  });

  // Stats row
  const stats = [
    ["14,500+", "Lines of Code"],
    ["46", "Source Files"],
    ["4", "Feature Modules"],
    ["3", "User Roles"],
    ["15+", "Dependencies"],
  ];

  addCard(slide, 0.5, 6.0, 12.3, 0.9);
  stats.forEach((s, i) => {
    const xPos = 1.0 + i * 2.45;
    slide.addText(s[0], {
      x: xPos, y: 6.05, w: 1.5, h: 0.45,
      fontSize: 18, color: ACCENT, bold: true, align: "center",
    });
    slide.addText(s[1], {
      x: xPos - 0.2, y: 6.45, w: 1.9, h: 0.35,
      fontSize: 9, color: LIGHT_TEXT, align: "center",
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 6: SYSTEM ARCHITECTURE
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "🏗️", "SYSTEM ARCHITECTURE");

  // --- TOP ROW: Flutter Client Apps ---
  addCard(slide, 0.5, 1.35, 12.3, 1.4, "EFF6FF");
  slide.addText("FLUTTER CLIENT APPS", {
    x: 0.7, y: 1.4, w: 4, h: 0.35,
    fontSize: 11, color: ACCENT, bold: true, charSpacing: 2,
  });

  const clients = [
    ["👤  Passenger", "(Mobile)", ACCENT],
    ["🚌  Driver", "(Mobile)", GREEN],
    ["🛡️  Admin", "(Dashboard)", PURPLE],
  ];

  clients.forEach((c, i) => {
    const x = 1.2 + i * 3.8;
    addCard(slide, x, 1.85, 2.8, 0.7, WHITE);
    slide.addText(c[0], {
      x: x + 0.1, y: 1.88, w: 2.0, h: 0.35,
      fontSize: 12, color: c[2], bold: true,
    });
    slide.addText(c[1], {
      x: x + 0.1, y: 2.2, w: 2.0, h: 0.3,
      fontSize: 10, color: LIGHT_TEXT,
    });
  });

  // Down arrows
  [3.0, 6.8, 10.6].forEach(x => {
    slide.addText("▼", {
      x: x - 0.3, y: 2.75, w: 0.6, h: 0.5,
      fontSize: 18, color: ACCENT, align: "center",
    });
  });

  // --- MIDDLE ROW: Firebase Backend ---
  addCard(slide, 0.5, 3.2, 12.3, 1.7, "F0FDF4");
  slide.addText("FIREBASE BACKEND", {
    x: 0.7, y: 3.25, w: 4, h: 0.35,
    fontSize: 11, color: GREEN, bold: true, charSpacing: 2,
  });

  const services = [
    ["🔐", "Firebase\nAuth", GREEN],
    ["📄", "Cloud\nFirestore", ACCENT],
    ["⚡", "Realtime\nDatabase", ORANGE],
    ["📬", "Cloud\nMessaging", PURPLE],
    ["☁️", "Cloud\nFunctions", ACCENT2],
  ];

  services.forEach((s, i) => {
    const x = 0.8 + i * 2.4;
    addCard(slide, x, 3.7, 2.0, 1.0, WHITE);
    slide.addText(s[0], {
      x: x + 0.05, y: 3.75, w: 0.45, h: 0.45,
      fontSize: 16, align: "center",
    });
    slide.addText(s[1], {
      x: x + 0.5, y: 3.72, w: 1.4, h: 0.95,
      fontSize: 10, color: s[2], bold: true, valign: "middle",
    });
  });

  // Down arrows
  slide.addText("▼", {
    x: 6.1, y: 4.9, w: 1, h: 0.5,
    fontSize: 18, color: ACCENT, align: "center",
  });

  // --- BOTTOM ROW: Google Maps ---
  addCard(slide, 0.5, 5.3, 12.3, 1.15, "FFFBEB");
  slide.addText("GOOGLE MAPS PLATFORM", {
    x: 0.7, y: 5.35, w: 4, h: 0.35,
    fontSize: 11, color: ORANGE, bold: true, charSpacing: 2,
  });

  const maps = ["Maps SDK (Flutter)", "Directions API", "Places Autocomplete"];
  maps.forEach((m, i) => {
    const x = 1.5 + i * 3.5;
    addCard(slide, x, 5.8, 2.8, 0.5, WHITE);
    slide.addText(`🗺️  ${m}`, {
      x: x + 0.1, y: 5.8, w: 2.6, h: 0.5,
      fontSize: 11, color: DARK_TEXT, valign: "middle",
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 7: KEY MODULES
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "📦", "KEY MODULES");

  const modules = [
    {
      icon: "🔐", title: "Authentication", color: ACCENT,
      desc: "Smart login, role selection,\ndriver registration & approval"
    },
    {
      icon: "👤", title: "Passenger Module", color: GREEN,
      desc: "Map view, bus search, live tracking,\nproximity alerts, profile"
    },
    {
      icon: "🚌", title: "Driver Module", color: ORANGE,
      desc: "Route creation, trip management,\nGPS broadcasting, vehicle mgmt"
    },
    {
      icon: "🛡️", title: "Admin Module", color: PURPLE,
      desc: "Dashboard, driver approvals,\nuser management, fleet monitor"
    },
    {
      icon: "🗺️", title: "Maps & Location", color: ACCENT2,
      desc: "Google Maps integration,\ngeohash queries, live markers"
    },
    {
      icon: "🔔", title: "Notifications", color: RED,
      desc: "FCM push notifications,\nproximity alerts, trip updates"
    },
  ];

  modules.forEach((mod, i) => {
    const col = i % 3;
    const row = Math.floor(i / 3);
    const xBase = 0.5 + col * 4.2;
    const yBase = 1.35 + row * 2.8;

    addCard(slide, xBase, yBase, 3.9, 2.4);

    // Icon circle
    slide.addShape(pptx.shapes.OVAL, {
      x: xBase + 1.45, y: yBase + 0.2, w: 0.9, h: 0.9,
      fill: { type: "solid", color: mod.color },
      opacity: 0.12,
    });
    slide.addText(mod.icon, {
      x: xBase + 1.45, y: yBase + 0.22, w: 0.9, h: 0.9,
      fontSize: 26, align: "center", valign: "middle",
    });

    slide.addText(mod.title, {
      x: xBase + 0.2, y: yBase + 1.2, w: 3.5, h: 0.4,
      fontSize: 14, color: PRIMARY, bold: true, align: "center",
    });

    slide.addText(mod.desc, {
      x: xBase + 0.2, y: yBase + 1.6, w: 3.5, h: 0.7,
      fontSize: 11, color: MID_TEXT, align: "center", lineSpacingMultiple: 1.3,
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 8: DATABASE DESIGN
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "🗄️", "DATABASE DESIGN");

  // Dual database explanation
  slide.addText("Dual-Database Strategy", {
    x: 0.6, y: 1.25, w: 6, h: 0.4,
    fontSize: 13, color: MID_TEXT, italic: true,
  });

  // Firestore section
  addCard(slide, 0.5, 1.75, 7.5, 4.8);
  slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
    x: 0.5, y: 1.75, w: 7.5, h: 0.5, rectRadius: 0.12,
    fill: { type: "solid", color: ACCENT },
  });
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0.5, y: 2.0, w: 7.5, h: 0.25,
    fill: { type: "solid", color: ACCENT },
  });
  slide.addText("📄  CLOUD FIRESTORE  —  Structured Data", {
    x: 0.6, y: 1.75, w: 7.3, h: 0.5,
    fontSize: 13, color: WHITE, bold: true, valign: "middle",
  });

  const collections = [
    ["users/", "uid, email, displayName, role, status, createdAt"],
    ["vehicles/", "vehicleId, driverUid, busName, busNumber, type, geohash"],
    ["routes/", "routeId, driverUid, origin, destination, stops, polyline"],
    ["trips/", "tripId, vehicleId, routeId, status, startedAt, endedAt"],
    ["adminQueue/", "requestId, uid, status, vehicleInfo, submittedAt"],
    ["users/{uid}/alerts/", "alertId, vehicleId, radius, isActive"],
  ];

  collections.forEach((c, i) => {
    const y = 2.5 + i * 0.65;
    slide.addText(c[0], {
      x: 0.8, y, w: 2.3, h: 0.4,
      fontSize: 12, color: ACCENT, bold: true, fontFace: "Consolas",
    });
    slide.addText(c[1], {
      x: 3.1, y, w: 4.7, h: 0.4,
      fontSize: 10.5, color: MID_TEXT,
    });
    if (i < collections.length - 1) {
      slide.addShape(pptx.shapes.RECTANGLE, {
        x: 0.8, y: y + 0.42, w: 6.9, h: 0.005,
        fill: { type: "solid", color: BORDER },
      });
    }
  });

  // Realtime Database section
  addCard(slide, 8.3, 1.75, 4.5, 4.8);
  slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
    x: 8.3, y: 1.75, w: 4.5, h: 0.5, rectRadius: 0.12,
    fill: { type: "solid", color: ORANGE },
  });
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 8.3, y: 2.0, w: 4.5, h: 0.25,
    fill: { type: "solid", color: ORANGE },
  });
  slide.addText("⚡  REALTIME DB", {
    x: 8.4, y: 1.75, w: 4.3, h: 0.5,
    fontSize: 13, color: WHITE, bold: true, valign: "middle",
  });

  slide.addText("Live GPS Data", {
    x: 8.5, y: 2.45, w: 4.1, h: 0.35,
    fontSize: 12, color: ORANGE, bold: true,
  });

  const rtdbFields = [
    "liveLocations/{vehicleId}/",
    "  ├─ latitude",
    "  ├─ longitude",
    "  ├─ heading",
    "  ├─ speed",
    "  ├─ timestamp",
    "  └─ driverUid",
  ];

  rtdbFields.forEach((f, i) => {
    slide.addText(f, {
      x: 8.6, y: 2.9 + i * 0.42, w: 4.0, h: 0.35,
      fontSize: 11, color: i === 0 ? ORANGE : MID_TEXT,
      fontFace: "Consolas",
      bold: i === 0,
    });
  });

  slide.addText("Updates every 3 seconds\n< 500ms write-to-read latency", {
    x: 8.6, y: 5.9, w: 4.0, h: 0.5,
    fontSize: 10, color: LIGHT_TEXT, italic: true,
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 9: APPLICATION SCREENS
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "📱", "APPLICATION SCREENS");

  const screens = [
    { title: "Smart Login", icon: "🔐", color: ACCENT },
    { title: "Passenger Map View", icon: "🗺️", color: GREEN },
    { title: "Bus Search", icon: "🔍", color: ACCENT2 },
    { title: "Live Bus Tracking", icon: "📡", color: ORANGE },
    { title: "Driver Routes", icon: "🛣️", color: PURPLE },
    { title: "Create Route", icon: "➕", color: GREEN },
    { title: "Active Trip", icon: "🚌", color: ACCENT },
    { title: "Admin Dashboard", icon: "📊", color: RED },
  ];

  screens.forEach((scr, i) => {
    const col = i % 4;
    const row = Math.floor(i / 4);
    const x = 0.5 + col * 3.15;
    const y = 1.35 + row * 2.85;

    // Phone frame placeholder
    addCard(slide, x, y, 2.8, 2.5);

    // Screen icon area (placeholder for screenshot)
    slide.addShape(pptx.shapes.ROUNDED_RECTANGLE, {
      x: x + 0.3, y: y + 0.15, w: 2.2, h: 1.6, rectRadius: 0.08,
      fill: { type: "solid", color: "F8FAFC" },
      line: { color: BORDER, width: 0.5, dashType: "dash" },
    });

    slide.addText(scr.icon, {
      x: x + 0.3, y: y + 0.25, w: 2.2, h: 1.0,
      fontSize: 30, align: "center", valign: "middle",
    });

    slide.addText("[ Screenshot ]", {
      x: x + 0.3, y: y + 1.15, w: 2.2, h: 0.45,
      fontSize: 9, color: LIGHT_TEXT, align: "center", italic: true,
    });

    // Label
    slide.addText(scr.title, {
      x: x + 0.1, y: y + 1.9, w: 2.6, h: 0.45,
      fontSize: 11.5, color: PRIMARY, bold: true, align: "center",
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 10: TESTING & RESULTS
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "✅", "TESTING & RESULTS");

  // Testing types
  addCard(slide, 0.5, 1.35, 6.0, 3.2);
  slide.addText("Testing Approach", {
    x: 0.7, y: 1.45, w: 5.5, h: 0.4,
    fontSize: 15, color: PRIMARY, bold: true,
  });

  const tests = [
    ["🧪", "Unit Testing", "GeoUtils, Haversine formula, geohash encoding", GREEN],
    ["🔗", "Integration Testing", "Auth flows, trip lifecycle, Firestore CRUD", ACCENT],
    ["📱", "System Testing", "End-to-end on physical Android devices", ORANGE],
    ["👤", "UAT", "Verified all 3 roles with real scenarios", PURPLE],
  ];

  tests.forEach((t, i) => {
    const y = 2.0 + i * 0.62;
    slide.addText(t[0], {
      x: 0.75, y, w: 0.4, h: 0.45,
      fontSize: 14, align: "center",
    });
    slide.addText(t[1], {
      x: 1.25, y, w: 1.8, h: 0.45,
      fontSize: 12, color: t[3], bold: true, valign: "middle",
    });
    slide.addText(t[2], {
      x: 3.1, y, w: 3.2, h: 0.45,
      fontSize: 11, color: MID_TEXT, valign: "middle",
    });
  });

  // Key results
  addCard(slide, 6.8, 1.35, 6.0, 3.2);
  slide.addText("Key Results", {
    x: 7.0, y: 1.45, w: 5.5, h: 0.4,
    fontSize: 15, color: PRIMARY, bold: true,
  });

  const results = [
    ["⚡", "< 2 sec", "GPS update latency"],
    ["📍", "3–15 m", "Location accuracy"],
    ["🔄", "Every 3s", "Location broadcast interval"],
    ["✅", "100%", "Core test cases passed"],
  ];

  results.forEach((r, i) => {
    const y = 2.0 + i * 0.62;
    slide.addText(r[0], {
      x: 7.05, y, w: 0.4, h: 0.45,
      fontSize: 14, align: "center",
    });
    slide.addText(r[1], {
      x: 7.55, y, w: 1.2, h: 0.45,
      fontSize: 13, color: ACCENT, bold: true, valign: "middle",
    });
    slide.addText(r[2], {
      x: 8.85, y, w: 3.7, h: 0.45,
      fontSize: 12, color: MID_TEXT, valign: "middle",
    });
  });

  // Test summary table
  addCard(slide, 0.5, 4.8, 12.3, 1.8);
  slide.addText("Test Summary", {
    x: 0.7, y: 4.9, w: 5, h: 0.4,
    fontSize: 14, color: PRIMARY, bold: true,
  });

  // Table header
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0.7, y: 5.35, w: 11.9, h: 0.4,
    fill: { type: "solid", color: CARD_BG },
  });

  const headers = ["Module", "Test Cases", "Passed", "Status"];
  const colX = [0.8, 4.5, 7.5, 10.0];
  headers.forEach((h, i) => {
    slide.addText(h, {
      x: colX[i], y: 5.35, w: 2.5, h: 0.4,
      fontSize: 11, color: PRIMARY, bold: true,
    });
  });

  const tableRows = [
    ["Authentication & Registration", "8", "8", "✅ Pass"],
    ["Passenger Features", "10", "10", "✅ Pass"],
    ["Driver Features", "9", "9", "✅ Pass"],
    ["Admin Features", "7", "7", "✅ Pass"],
  ];

  tableRows.forEach((row, i) => {
    const y = 5.8 + i * 0.35;
    row.forEach((cell, j) => {
      slide.addText(cell, {
        x: colX[j], y, w: 2.5, h: 0.35,
        fontSize: 10.5, color: j === 3 ? GREEN : DARK_TEXT,
        bold: j === 3,
      });
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 11: ADVANTAGES & FUTURE SCOPE
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);
  addTopBar(slide);
  addTitle(slide, "🚀", "ADVANTAGES & FUTURE SCOPE");

  // Advantages
  addCard(slide, 0.5, 1.35, 6.0, 5.3);
  slide.addText("✅  Advantages", {
    x: 0.7, y: 1.45, w: 5.5, h: 0.45,
    fontSize: 16, color: GREEN, bold: true,
  });

  const advantages = [
    "Real-time tracking with < 2 sec latency",
    "Zero hardware cost — smartphone only",
    "Cross-platform (Android & iOS)",
    "Serverless — no infrastructure to manage",
    "Proximity alerts for passenger convenience",
    "Clean Architecture for maintainability",
    "Secure with Firebase security rules",
  ];

  advantages.forEach((a, i) => {
    slide.addText("✓", {
      x: 0.8, y: 2.05 + i * 0.6, w: 0.3, h: 0.4,
      fontSize: 13, color: GREEN, bold: true,
    });
    slide.addText(a, {
      x: 1.15, y: 2.05 + i * 0.6, w: 5.1, h: 0.4,
      fontSize: 12.5, color: DARK_TEXT,
    });
  });

  // Future Scope
  addCard(slide, 6.8, 1.35, 6.0, 5.3);
  slide.addText("🔮  Future Scope", {
    x: 7.0, y: 1.45, w: 5.5, h: 0.45,
    fontSize: 16, color: PURPLE, bold: true,
  });

  const future = [
    "AI-based arrival time prediction",
    "Multi-language support",
    "Offline mode for passengers",
    "Payment & ticketing integration",
    "iOS App Store deployment",
    "Government transport API integration",
    "Analytics dashboard with reports",
  ];

  future.forEach((f, i) => {
    slide.addText("→", {
      x: 7.1, y: 2.05 + i * 0.6, w: 0.3, h: 0.4,
      fontSize: 13, color: PURPLE, bold: true,
    });
    slide.addText(f, {
      x: 7.45, y: 2.05 + i * 0.6, w: 5.1, h: 0.4,
      fontSize: 12.5, color: DARK_TEXT,
    });
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SLIDE 12: CONCLUSION & THANK YOU
// ═══════════════════════════════════════════════════════════
{
  slideNum++;
  const slide = pptx.addSlide();
  setCleanBg(slide);

  // Top accent bar (thicker for closing)
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 0, y: 0, w: "100%", h: 0.12,
    fill: { type: "solid", color: ACCENT },
  });

  // Subtle decorative circles
  slide.addShape(pptx.shapes.OVAL, {
    x: -1.5, y: 5.0, w: 4, h: 4,
    fill: { type: "solid", color: ACCENT },
    opacity: 0.04,
  });
  slide.addShape(pptx.shapes.OVAL, {
    x: 11, y: -1, w: 3.5, h: 3.5,
    fill: { type: "solid", color: GREEN },
    opacity: 0.04,
  });

  slide.addText("📌  CONCLUSION", {
    x: 0, y: 0.5, w: "100%", h: 0.7,
    fontSize: 28, color: PRIMARY, bold: true, align: "center",
  });

  // Divider
  slide.addShape(pptx.shapes.RECTANGLE, {
    x: 5.2, y: 1.25, w: 2.9, h: 0.03,
    fill: { type: "solid", color: ACCENT },
  });

  // Summary points
  const conclusions = [
    "Successfully developed a real-time bus tracking system using Flutter & Firebase",
    "Three-role system — Passenger, Driver, and Admin — with dedicated interfaces",
    "Live GPS tracking with < 2 second latency using dual-database strategy",
    "Zero hardware cost — leverages driver's existing smartphone",
    "Clean Architecture with 14,500+ lines of production-quality Dart code",
  ];

  addCard(slide, 1.5, 1.6, 10.3, 3.2);
  conclusions.forEach((c, i) => {
    slide.addText("●", {
      x: 1.8, y: 1.85 + i * 0.55, w: 0.3, h: 0.4,
      fontSize: 10, color: ACCENT,
    });
    slide.addText(c, {
      x: 2.15, y: 1.85 + i * 0.55, w: 9.3, h: 0.4,
      fontSize: 13, color: DARK_TEXT,
    });
  });

  // Thank you
  slide.addText("Thank You!", {
    x: 0, y: 5.15, w: "100%", h: 0.8,
    fontSize: 36, color: ACCENT, bold: true, align: "center",
  });

  slide.addText("Questions & Discussion", {
    x: 0, y: 5.9, w: "100%", h: 0.45,
    fontSize: 16, color: LIGHT_TEXT, align: "center",
  });

  slide.addText("CHANDRU  |  BSc Computer Science  |  2025–2026", {
    x: 0, y: 6.5, w: "100%", h: 0.4,
    fontSize: 12, color: MID_TEXT, align: "center",
  });

  addFooter(slide, slideNum, TOTAL);
}

// ═══════════════════════════════════════════════════════════
// SAVE
// ═══════════════════════════════════════════════════════════
pptx.writeFile({ fileName: "BusTracker_Viva_Presentation.pptx" })
  .then(() => console.log("✅  BusTracker_Viva_Presentation.pptx created successfully!"))
  .catch(err => console.error("Error:", err));
