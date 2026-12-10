// LibreWolf — Personal Configuration

// Appearance
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Sidebar
user_pref("sidebar.verticalTabs", false);
user_pref("sidebar.position_start", false);
user_pref("sidebar.visibility", "hide-launcher");
user_pref("sidebar.revamp.round-content-area", false);

// Keyboard
user_pref("ui.key.menuAccessKey", 0);
user_pref("ui.key.menuAccessKeyFocuses", false);

// Privacy — FPP with keyboard compatibility
user_pref("privacy.resistFingerprinting", false);
user_pref("privacy.fingerprintingProtection", true);
user_pref("privacy.fingerprintingProtection.overrides", "+AllTargets,-KeyboardEvents");

// Session restoration
user_pref("browser.startup.page", 3);
user_pref("browser.sessionstore.resume_from_crash", true);
