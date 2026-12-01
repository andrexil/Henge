#!/bin/sh
# Makes macOS lighter on an emulated Mac: turns off background work and animation that cost
# far more under Henge than on a real Mac. Run it in the Mac's Terminal. It asks for your
# password once (sudo). tools/lighten-macos-undo.sh puts everything back.
#
# Not done here, because macOS only lets you do them by hand in System Settings:
#   Accessibility > Display: Reduce motion, Reduce transparency (if the lines below say so)
#   General > Login Items: remove what you don't use
#   Siri, Apple Intelligence, iCloud: off, or never signed in
#   Wallpaper: a still picture; Screen Saver: never

echo "Spotlight indexing off (the heaviest background job on a new install)..."
sudo mdutil -a -i off

echo "Automatic update checks and downloads off..."
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false

echo "Time Machine's automatic backups and Power Nap off..."
sudo tmutil disable
sudo pmset -a powernap 0

echo "Window, Dialog, Quick Look and WindowServer animation speedups..."
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
defaults write NSGlobalDomain NSScrollAnimationEnabled -bool false
defaults write NSGlobalDomain QLPanelAnimationDuration -float 0
defaults write NSGlobalDomain NSWindowDocumentVersionsFileProviderSpringLoadingDelay -float 0
defaults write NSGlobalDomain NSToolbarTitleViewRolloverDelay -float 0
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
defaults write NSGlobalDomain CGDisableCursorLocationMagnification -bool true

echo "Keyboard responsiveness, zero key delay and disabled auto-substitutions..."
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 30
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain AppleEnableSwipeNavigateWithScrolls -bool false
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false

echo "Dock, Spaces and Mission Control speedups and zero autohide delays..."
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock expose-animation-duration -float 0.05
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock workspaces-swoosh-animation-off -bool true
defaults write com.apple.dock workspaces-auto-swoosh -bool false
defaults write com.apple.dock appswitcher-all-displays -bool true
defaults write com.apple.dock mru-spaces -bool false
defaults write com.apple.dock expose-group-apps -bool false

echo "Finder animations off..."
defaults write com.apple.finder DisableAllAnimations -bool true
defaults write com.apple.finder AnimateWindowZoom -bool false
defaults write com.apple.finder AnimateInfoPanes -bool false
defaults write com.apple.finder AnimateSnapToGrid -bool false

echo "Reduce motion and transparency..."
if defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null &&
   defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null; then
    echo "  done (user preferences)"
else
    echo "  macOS refused user domain: turn both on in System Settings > Accessibility > Display"
fi
sudo defaults write /Library/Preferences/com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
sudo defaults write /Library/Preferences/com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || true

echo "Photos and media background analysis off..."
launchctl disable "gui/$(id -u)/com.apple.photoanalysisd" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.mediaanalysisd" 2>/dev/null
killall photoanalysisd mediaanalysisd 2>/dev/null

echo "Intelligence and suggestions background indexing off..."
launchctl disable "gui/$(id -u)/com.apple.intelligenceplatformd" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.suggestd" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.triald" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.knowledgeconstructiond" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.biometrickitd" 2>/dev/null
killall intelligenceplatformd suggestd triald 2>/dev/null

echo "Diagnostic and spin hang profiling off..."
sudo launchctl disable system/com.apple.spindump 2>/dev/null
sudo launchctl disable system/com.apple.tailspind 2>/dev/null
sudo launchctl disable system/com.apple.analyticsd 2>/dev/null
sudo launchctl disable system/com.apple.diagnosticd 2>/dev/null

echo "App launches: no window restore, no reopening apps at login, no Dock recents..."
# An app that restores its last windows rebuilds and redraws all of them before it is usable: on an emulated
# Mac that is often most of its launch. The same for login reopening every app that was open.
defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool false
defaults write com.apple.loginwindow TALLogoutSavesState -bool false
defaults write com.apple.loginwindow LoginwindowLaunchesRelaunchApps -bool false
defaults write com.apple.dock show-recents -bool false

echo "Desktop widgets and their background refresh off..."
# Widgets on the desktop are live views redrawn and refreshed in the background (chronod).
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
launchctl disable "gui/$(id -u)/com.apple.chronod" 2>/dev/null
killall chronod 2>/dev/null

echo "More background agents that compete with launching apps off..."
# Crash reports are symbolicated in the background (heavy, and emulated apps crash more often than real ones);
# Game Center, Screen Time usage tracking and Spotlight/Safari suggestions all wake at login and on app launch.
launchctl disable "gui/$(id -u)/com.apple.ReportCrash" 2>/dev/null
sudo launchctl disable system/com.apple.ReportCrash.Root 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.gamed" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.UsageTrackingAgent" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.ScreenTimeAgent" 2>/dev/null
launchctl disable "gui/$(id -u)/com.apple.parsecd" 2>/dev/null
killall gamed UsageTrackingAgent ScreenTimeAgent parsecd 2>/dev/null

echo "Siri, Tips, ads, Home, Wallet and Family agents off (memory for apps on a small Mac)..."
# Each is a resident process macOS starts at login whether or not it is used; on a 4 GB Mac the memory they hold
# is what apps would otherwise get before macOS starts compressing (slow under emulation).
defaults write com.apple.assistant.support "Assistant Enabled" -bool false
defaults write com.apple.Siri StatusMenuVisible -bool false
for a in com.apple.Siri.agent com.apple.assistantd com.apple.siriknowledged com.apple.tipsd \
         com.apple.ap.promotedcontentd com.apple.ap.adprivacyd com.apple.homed com.apple.financed \
         com.apple.familycircled; do
    launchctl disable "gui/$(id -u)/$a" 2>/dev/null
done
killall Siri assistantd siriknowledged tipsd promotedcontentd adprivacyd homed financed familycircled 2>/dev/null

killall Dock Finder 2>/dev/null
echo "Done. Log out and in again (or restart the Mac) for all of it to take effect."
