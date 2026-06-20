#!/usr/bin/env bash
set -euo pipefail

APP_ID="${1:-}"

if [ -z "$APP_ID" ]; then
    echo "Usage: $0 <app_id>"
    echo "  app_id: application ID to authorize (e.g. rustdesk, com.flatpak.Something)"
    echo "  Use empty string '' to authorize all host-native apps"
    echo
    echo "Authorized apps will skip the xdg-desktop-portal permission dialog"
    echo "for ScreenCast, RemoteDesktop, and InputCapture portals."
    exit 1
fi

echo "Authorizing '$APP_ID' for unattended remote access..."

dbus-send --session --type=method_call --print-reply \
    --dest=org.freedesktop.impl.portal.PermissionStore \
    /org/freedesktop/impl/portal/PermissionStore \
    org.freedesktop.impl.portal.PermissionStore.SetPermission \
    string:"kde-authorized" boolean:true string:"remote-desktop" \
    string:"$APP_ID" array:string:"yes"

echo "Done. '$APP_ID' is now authorized."
echo
echo "List current authorizations:"
dbus-send --session --type=method_call --print-reply \
    --dest=org.freedesktop.impl.portal.PermissionStore \
    /org/freedesktop/impl/portal/PermissionStore \
    org.freedesktop.impl.portal.PermissionStore.Lookup \
    string:"kde-authorized" string:"remote-desktop" 2>/dev/null || true

echo
echo "To revoke: $0 --revoke $APP_ID"
echo "Or: dbus-send ... DeletePermission string:kde-authorized string:remote-desktop string:$APP_ID"
