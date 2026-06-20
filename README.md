# xdg-desktop-portal-kde-nodialog

A patched version of [xdg-desktop-portal-kde](https://github.com/KDE/xdg-desktop-portal-kde) that **skips the permission dialog** for ScreenCast and InputCapture portals when an application is pre-authorized via D-Bus PermissionStore.

## Why

On Wayland + KDE Plasma, remote desktop / screen sharing apps (rustdesk, deskflow, input-leap, etc.) trigger an approval dialog **every time**. You must physically click "Allow" — defeating the purpose of remote access.

This patch extends KDE's existing "mega-authorization" mechanism (already present for RemoteDesktop) to **also cover ScreenCast and InputCapture**, so the dialog never appears for authorized apps.

## How it works

1. A D-Bus call writes your app's ID into the PermissionStore
2. The patched portal checks the PermissionStore before showing any dialog
3. If authorized → session starts immediately. No popup.

Empty `app_id` (typical for host-native apps like rustdesk) is handled via wildcard: **if ANY app is authorized, all host apps are allowed**.

## Install

### Dependencies (Ubuntu/Kubuntu)
```bash
sudo apt build-dep xdg-desktop-portal-kde
```

### Build & replace
```bash
git clone https://github.com/YOUR_USER/xdp-kde-nodialog.git
cd xdp-kde-nodialog
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j$(nproc)

sudo systemctl stop plasma-xdg-desktop-portal-kde.service
sudo cp /usr/lib/x86_64-linux-gnu/libexec/xdg-desktop-portal-kde{,.bak}
sudo cp build/bin/xdg-desktop-portal-kde /usr/lib/x86_64-linux-gnu/libexec/
sudo apt-mark hold xdg-desktop-portal-kde
sudo systemctl start plasma-xdg-desktop-portal-kde.service
```

## Authorize your app

```bash
# Replace "rustdesk" with your app's ID (or leave as-is for any host app)
./scripts/authorize.sh rustdesk
```

Or manually:

```bash
dbus-send --session --type=method_call --print-reply \
  --dest=org.freedesktop.impl.portal.PermissionStore \
  /org/freedesktop/impl/portal/PermissionStore \
  org.freedesktop.impl.portal.PermissionStore.SetPermission \
  string:"kde-authorized" boolean:true string:"remote-desktop" \
  string:"YOUR_APP" array:string:"yes"
```

## Revoke

```bash
dbus-send --session --type=method_call --print-reply \
  --dest=org.freedesktop.impl.portal.PermissionStore \
  /org/freedesktop/impl/portal/PermissionStore \
  org.freedesktop.impl.portal.PermissionStore.DeletePermission \
  string:"kde-authorized" string:"remote-desktop" string:"YOUR_APP"
```

## Uninstall

```bash
sudo apt-mark unhold xdg-desktop-portal-kde
sudo cp /usr/lib/x86_64-linux-gnu/libexec/xdg-desktop-portal-kde.bak /usr/lib/x86_64-linux-gnu/libexec/xdg-desktop-portal-kde
sudo systemctl restart plasma-xdg-desktop-portal-kde.service
```

## License

LGPL-2.0-or-later (same as upstream)
