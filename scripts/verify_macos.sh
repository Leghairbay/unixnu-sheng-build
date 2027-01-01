#!/bin/bash
# Verify the UniXNU macOS 27.3 tuning script result.
# Usage: curl -fsSL <URL> | bash
ok=0; bad=0
chk() {
  if [ "$3" = "$2" ]; then
    echo "OK   $1 = $3"; ok=$((ok+1))
  else
    echo "NO   $1 = ${3:-<unset>} (expected $2)"; bad=$((bad+1))
  fi
}
chk "Dock auto-hide"               1     "$(defaults read com.apple.dock autohide 2>/dev/null)"
chk "Dock scale effect"            scale "$(defaults read com.apple.dock mineffect 2>/dev/null)"
chk "Reduce transparency"          1     "$(defaults read com.apple.universalaccess reduceTransparency 2>/dev/null)"
chk "Reduce motion"                1     "$(defaults read com.apple.universalaccess reduceMotion 2>/dev/null)"
chk "Window animations off"        0     "$(defaults read -g NSAutomaticWindowAnimationsEnabled 2>/dev/null)"
chk "Launch animations off"        0     "$(defaults read com.apple.dock launchanim 2>/dev/null)"
chk "Personalised ads off"         0     "$(defaults read com.apple.AdLib allowApplePersonalizedAdvertising 2>/dev/null)"
chk "Siri assistant off"           0     "$(defaults read com.apple.assistant.support 'Assistant Enabled' 2>/dev/null)"
chk "Auto-login removed"           ""    "$(defaults read /Library/Preferences/com.apple.loginwindow autoLoginUser 2>/dev/null)"
echo "--- Spotlight ---"
mdutil -s / 2>/dev/null | tail -1
echo "--- Power ---"
pmset -g 2>/dev/null | grep -E "displaysleep|^ sleep|lowpowermode|womp|powernap" | sed 's/^/  /'
echo "---"
echo "matched: $ok   unexpected: $bad"
if [ "$bad" = "0" ]; then echo "RESULT: all tuning settings are in place."; else echo "RESULT: some settings are not applied (re-run the tuning script, then log out / reboot)."; fi
