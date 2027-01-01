#!/bin/bash
# UniXNU macOS 27.3 tuning script for Xiaomi Pad 6S Pro (sheng, 12 GiB)
# Usage:   curl -fsSL <URL> | sudo bash
# Revert:  curl -fsSL <URL> | sudo bash -s -- --revert
set -u

if [ "$(id -u)" != "0" ]; then
  echo "Please run with sudo:  curl -fsSL <URL> | sudo bash"
  exit 1
fi

U="${SUDO_USER:-unixnu}"
H="/Users/$U"
if [ ! -d "$H" ]; then echo "user dir $H not found"; exit 1; fi

ud()      { sudo -u "$U" env HOME="$H" defaults "$@" 2>/dev/null || true; }
ud_del()  { sudo -u "$U" env HOME="$H" defaults delete "$@" 2>/dev/null || true; }
k_user()  { pkill -u "$U" -x "$1" 2>/dev/null || true; }

if [ "${1:-}" = "--revert" ]; then
  echo "[*] Reverting tuning..."
  # performance / motion
  for k in NSAutomaticWindowAnimationsEnabled NSWindowResizeTime NSKitPanelAnimationDelay; do ud_del NSGlobalDomain "$k"; done
  ud_del com.apple.finder DisableAllAnimations
  for k in expose-animation-duration launchanim mineffect autohide autohide-delay autohide-time-modifier minimize-to-application mru-spaces; do ud_del com.apple.dock "$k"; done
  for k in reduceTransparency reduceMotion; do ud_del com.apple.universalaccess "$k"; done
  ud_del com.apple.WindowManager globallowDesktopClick
  # typing
  for k in NSAutomaticCapitalizationEnabled NSAutomaticPeriodSubstitutionEnabled NSAutomaticQuoteSubstitutionEnabled NSAutomaticDashSubstitutionEnabled NSAutomaticSpellingCorrectionEnabled WebAutomaticSpellingCorrectionEnabled NSDisabledDictationMenuItem; do ud_del NSGlobalDomain "$k"; done
  # privacy
  ud_del com.apple.AdLib allowApplePersonalizedAdvertising
  ud_del com.apple.AdLib allowIdentifierForAdvertising
  ud_del com.apple.lookup.shared LookupSuggestionsDisabled
  ud_del com.apple.assistant.support "Assistant Enabled"
  ud_del com.apple.Siri StatusMenuVisible
  ud_del com.apple.Siri UserHasDeclinedEnable
  ud_del com.apple.SubmitDiagInfo AutoSubmit
  ud_del com.apple.SoftwareUpdate AutomaticCheckEnabled
  ud_del com.apple.SoftwareUpdate AutomaticDownload
  ud_del com.apple.SoftwareUpdate CriticalUpdateInstall
  defaults delete "/Library/Application Support/CrashReporter/DiagnosticMessagesHistory.plist" AutoSubmit 2>/dev/null || true
  defaults delete "/Library/Application Support/CrashReporter/DiagnosticMessagesHistory.plist" ThirdPartyDataSubmit 2>/dev/null || true
  # spotlight back on
  mdutil -a -i on 2>/dev/null || true
  # power back to defaults
  pmset -a displaysleep 10 sleep 30 womp 1 powernap 1 tcpkeepalive 1 2>/dev/null || true
  pmset -a lowpowermode 0 2>/dev/null || true
  echo "[*] Reverted. Log out and back in (or reboot) for all effects."
  exit 0
fi

echo "[1/6] Motion and transparency (smoothness)"
ud NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
ud NSGlobalDomain NSWindowResizeTime -float 0.001
ud NSGlobalDomain NSKitPanelAnimationDelay -float 0
ud com.apple.finder DisableAllAnimations -bool true
ud com.apple.dock expose-animation-duration -float 0.05
ud com.apple.dock launchanim -bool false
ud com.apple.dock mineffect -string scale
ud com.apple.dock autohide -bool true
ud com.apple.dock autohide-delay -float 0
ud com.apple.dock autohide-time-modifier -float 0.15
ud com.apple.dock minimize-to-application -bool true
ud com.apple.dock mru-spaces -bool false
ud com.apple.universalaccess reduceTransparency -bool true
ud com.apple.universalaccess reduceMotion -bool true
ud com.apple.WindowManager globallowDesktopClick -bool true

echo "[2/6] Typing (less autocorrect surprises)"
ud NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
ud NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
ud NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
ud NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
ud NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
ud NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false
ud NSGlobalDomain NSDisabledDictationMenuItem -bool true

echo "[3/6] Privacy and security"
ud com.apple.AdLib allowApplePersonalizedAdvertising -bool false
ud com.apple.AdLib allowIdentifierForAdvertising -bool false
ud com.apple.lookup.shared LookupSuggestionsDisabled -bool true
ud com.apple.assistant.support "Assistant Enabled" -bool false
ud com.apple.Siri StatusMenuVisible -bool false
ud com.apple.Siri UserHasDeclinedEnable -bool true
ud com.apple.SubmitDiagInfo AutoSubmit -bool false
CR="/Library/Application Support/CrashReporter/DiagnosticMessagesHistory.plist"
mkdir -p "$(dirname "$CR")" 2>/dev/null || true
defaults write "$CR" AutoSubmit -bool false 2>/dev/null || true
defaults write "$CR" ThirdPartyDataSubmit -bool false 2>/dev/null || true
chmod 644 "$CR" 2>/dev/null || true
chown root:wheel "$CR" 2>/dev/null || true
# disable automatic OS updates checks (updates on this port are manual anyway)
ud com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
ud com.apple.SoftwareUpdate AutomaticDownload -bool false
ud com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
# disable auto-login (security)
defaults delete /Library/Preferences/com.apple.loginwindow autoLoginUser 2>/dev/null || true

echo "[4/6] Spotlight indexing off (saves CPU/disk while idle)"
mdutil -a -i off 2>/dev/null || true

echo "[5/6] Power and sleep"
pmset -a displaysleep 5 sleep 20 womp 0 powernap 0 tcpkeepalive 0 2>/dev/null || true
pmset -a lowpowermode 1 2>/dev/null || true

echo "[6/6] Restart UI components"
k_user Dock; k_user Finder; k_user SystemUIServer; k_user Siri; k_user Assistant

echo
echo "Done. Some visual changes need a logout/reboot to fully apply."
echo "Revert anytime:  curl -fsSL <URL> | sudo bash -s -- --revert"
