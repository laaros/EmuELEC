#!/bin/bash
echo "[>] Przywracanie zablokowanych usług z kopii zapasowej..."

ROOTFS_DIR="build.EmuELEC-Amlogic-ng.aarch64-4/image/system"
BACKUP_DIR="backup_deadlock_services"

if [ -d "$ROOTFS_DIR" ] && [ -d "$BACKUP_DIR" ]; then
    echo "[!] Wrzucam pliki .service z powrotem na miejsce..."
    
    # Odtwarzanie bl301
    if [ -f "$BACKUP_DIR/update-bl301.service" ]; then
        cp "$BACKUP_DIR/update-bl301.service" "$ROOTFS_DIR/usr/lib/systemd/system/"
        ln -sf "../update-bl301.service" "$ROOTFS_DIR/usr/lib/systemd/system/multi-user.target.wants/update-bl301.service"
    fi
    
    # Odtwarzanie unbind-console
    if [ -f "$BACKUP_DIR/unbind-console.service" ]; then
        cp "$BACKUP_DIR/unbind-console.service" "$ROOTFS_DIR/usr/lib/systemd/system/"
        ln -sf "../unbind-console.service" "$ROOTFS_DIR/usr/lib/systemd/system/multi-user.target.wants/unbind-console.service"
    fi
    
    echo "[OK] Usługi przywrócone i włączone w systemd."
else
    echo "[BŁĄD] Brak folderu docelowego lub folderu backupu."
fi
