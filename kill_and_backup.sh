#!/bin/bash
echo "[>] Rozpoczynam chirurgiczne usuwanie deadlocków (z kopią zapasową)..."

ROOTFS_DIR="build.EmuELEC-Amlogic-ng.aarch64-4/image/system"
BACKUP_DIR="backup_deadlock_services"

if [ -d "$ROOTFS_DIR" ]; then
    # Tworzymy folder na backup na dysku komputera
    mkdir -p "$BACKUP_DIR"
    
    echo "[!] Przenoszę usługi do folderu $BACKUP_DIR..."
    
    # Kopia i usunięcie bl301
    if [ -f "$ROOTFS_DIR/usr/lib/systemd/system/update-bl301.service" ]; then
        mv "$ROOTFS_DIR/usr/lib/systemd/system/update-bl301.service" "$BACKUP_DIR/"
    fi
    rm -f "$ROOTFS_DIR/usr/lib/systemd/system/multi-user.target.wants/update-bl301.service"
    
    # Kopia i usunięcie unbind-console
    if [ -f "$ROOTFS_DIR/usr/lib/systemd/system/unbind-console.service" ]; then
        mv "$ROOTFS_DIR/usr/lib/systemd/system/unbind-console.service" "$BACKUP_DIR/"
    fi
    rm -f "$ROOTFS_DIR/usr/lib/systemd/system/multi-user.target.wants/unbind-console.service"
    
    echo "[OK] System wyczyszczony. Pliki bezpieczne w: $BACKUP_DIR"
    echo "Możesz teraz uruchomić: make image"
else
    echo "[BŁĄD] Nie znaleziono folderu $ROOTFS_DIR. Upewnij się, że system został rozpakowany przed pakowaniem."
fi
