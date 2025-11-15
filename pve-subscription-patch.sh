#!/bin/bash
#
# Script to patch the Proxmox VE subscription check system
# Use for testing/home lab systems ONLY!
# Run as root: sudo bash pve-subscription-patch.sh
#

set -e

# Set locale to C to avoid perl warnings
export LC_ALL=C

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# --- Language Selection ---
echo ""
echo -e "${RED}      ██████      ██████      "
echo -e "${RED}   ░░░  █████    █████  ░░░   "
echo -e "${RED}  ░░░░░░  ██████████  ░░░░░░  "
echo -e "${RED}    ░░░░░░ ████████ ░░░░░░    "
echo -e "${RED}      ░░░░░░ ████ ░░░░░░      "
echo -e "${RED}       ░░░░░░    ░░░░░░       "
echo -e "${RED}       ░░░░░░    ░░░░░░       "
echo -e "${RED}      ░░░░░░ ████ ░░░░░░      "
echo -e "${RED}    ░░░░░░ ████████ ░░░░░░                ▌       ▘  ▗ ▘          ▗   ▌ "
echo -e "${RED}  ░░░░░░  ██████████  ░░░░░░  ▛▌▌▌█▌▄▖▛▘▌▌▛▌▛▘▛▘▛▘▌▛▌▜▘▌▛▌▛▌▄▖▛▌▀▌▜▘▛▘▛▌"
echo -e "${RED}   ░░░  █████    █████  ░░░   ▙▌▚▘▙▖  ▄▌▙▌▙▌▄▌▙▖▌ ▌▙▌▐▖▌▙▌▌▌  ▙▌█▌▐▖▙▖▌▌"
echo -e "${RED}      ██████      ██████      ▌                    ▌          ▌         ${NC}"
echo ""
echo "Select language / Выберите язык:"
echo "1. English"
echo "2. Русский"
read -p "Enter your choice (1/2): " lang_choice

if [[ "$lang_choice" == "2" ]]; then
    LANG="ru"
else
    LANG="en"
fi
echo ""

# --- Text Definitions ---
if [[ "$LANG" == "ru" ]]; then
    # Russian
    TXT_ERROR_ROOT="[ERROR] Этот скрипт должен быть запущен от root"
    TXT_USE_SUDO="Используйте: sudo bash $0"
    TXT_CHECKING_FILES="Проверка файлов..."
    TXT_ERROR_FILE_NOT_FOUND="[ERROR] Файл %s не найден"
    TXT_WARN_FILE_NOT_FOUND="[WARN] Файл %s не найден"
    TXT_OK_FILES_FOUND="[OK] Файлы найдены"
    TXT_INFO_CREATING_BACKUPS="[INFO] Создание резервных копий..."
    TXT_OK_BACKUPS_CREATED="[OK] Резервные копии созданы в: %s"
    TXT_INFO_PATCHING="[INFO] Патч файла %s..."
    TXT_OK_PATCHED="[OK] %s пропатчен"
    TXT_WARN_SKIPPING="[WARN] Пропуск %s (файл не найден)"
    TXT_INFO_CREATING_FAKE_SUB="[INFO] Создание fake subscription файла..."
    TXT_OK_FAKE_SUB_CREATED="[OK] Fake subscription файл создан"
    TXT_INFO_RESTARTING_SERVICES="[INFO] Перезапуск сервисов..."
    TXT_WARN_RESTART_FAILED="[WARN] Не удалось перезапустить %s"
    TXT_OK_SERVICES_RESTARTED="[OK] Сервисы перезапущены"
    TXT_INFO_VERIFYING="[INFO] Проверка результата..."
    TXT_OK_VERIFIED_SUCCESS="[OK] %s успешно пропатчен"
    TXT_ERROR_VERIFIED_FAILED="[ERROR] Патч %s не применен"
    TXT_OK_FAKE_SUB_VERIFIED="[OK] Fake subscription файл создан"
    TXT_HEADER_PATCH_SUCCESS="=== Патч успешно применен ==="
    TXT_RESTORE_INFO="Для восстановления оригинальных файлов используйте:"
    TXT_BACKUPS_SAVED_IN="Резервные копии сохранены в: %s"
    TXT_HEADER_DISCLAIMER="=== Отказ от ответственности ==="
    TXT_DISCLAIMER_1="ВНИМАНИЕ: Этот патч предназначен только для тестовых/домашних систем!"
    TXT_DISCLAIMER_2="Использование без действительной подписки нарушает лицензию Proxmox."
    TXT_MAIN_INFO_1="Этот скрипт изменит системные файлы Proxmox VE."
    TXT_MAIN_INFO_2="Резервные копии будут созданы автоматически."
    TXT_PROMPT_CONTINUE="Продолжить? (да/нет): "
    TXT_CANCELLED="Отменено."
    TXT_FINAL_SUCCESS="[OK] Патч успешно применен. Обновите страницу веб-интерфейса Proxmox (Ctrl+F5)."
else
    # English
    TXT_ERROR_ROOT="[ERROR] This script must be run as root"
    TXT_USE_SUDO="Use: sudo bash $0"
    TXT_CHECKING_FILES="Checking files..."
    TXT_ERROR_FILE_NOT_FOUND="[ERROR] File %s not found"
    TXT_WARN_FILE_NOT_FOUND="[WARN] File %s not found"
    TXT_OK_FILES_FOUND="[OK] Files found"
    TXT_INFO_CREATING_BACKUPS="[INFO] Creating backups..."
    TXT_OK_BACKUPS_CREATED="[OK] Backups created in: %s"
    TXT_INFO_PATCHING="[INFO] Patching file %s..."
    TXT_OK_PATCHED="[OK] %s patched"
    TXT_WARN_SKIPPING="[WARN] Skipping %s (file not found)"
    TXT_INFO_CREATING_FAKE_SUB="[INFO] Creating fake subscription file..."
    TXT_OK_FAKE_SUB_CREATED="[OK] Fake subscription file created"
    TXT_INFO_RESTARTING_SERVICES="[INFO] Restarting services..."
    TXT_WARN_RESTART_FAILED="[WARN] Failed to restart %s"
    TXT_OK_SERVICES_RESTARTED="[OK] Services restarted"
    TXT_INFO_VERIFYING="[INFO] Verifying result..."
    TXT_OK_VERIFIED_SUCCESS="[OK] %s successfully patched"
    TXT_ERROR_VERIFIED_FAILED="[ERROR] Patch for %s not applied"
    TXT_OK_FAKE_SUB_VERIFIED="[OK] Fake subscription file created"
    TXT_HEADER_PATCH_SUCCESS="=== Patch applied successfully ==="
    TXT_RESTORE_INFO="To restore original files, use:"
    TXT_BACKUPS_SAVED_IN="Backups are saved in: %s"
    TXT_HEADER_DISCLAIMER="=== Disclaimer ==="
    TXT_DISCLAIMER_1="WARNING: This patch is for testing/home lab systems ONLY!"
    TXT_DISCLAIMER_2="Using this without a valid subscription violates the Proxmox license."
    TXT_MAIN_INFO_1="This script will modify Proxmox VE system files."
    TXT_MAIN_INFO_2="Backups will be created automatically."
    TXT_PROMPT_CONTINUE="Continue? (yes/no): "
    TXT_CANCELLED="Cancelled."
    TXT_FINAL_SUCCESS="[OK] Patch applied successfully. Please refresh the Proxmox web interface (Ctrl+F5)."
fi

# Check for root privileges
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}$TXT_ERROR_ROOT${NC}" 
   echo "$TXT_USE_SUDO"
   exit 1
fi

echo -e "${GREEN}=== Proxmox VE Subscription Patch Script ===${NC}"
echo ""

# File paths
SUBSCRIPTION_PM="/usr/share/perl5/PVE/API2/Subscription.pm"
PVECEPH_PM="/usr/share/perl5/PVE/CLI/pveceph.pm"
BACKUP_DIR="/root/pve_subscription_backup_$(date +%Y%m%d_%H%M%S)"

# Check if files exist
check_files() {
    echo -e "${YELLOW}$TXT_CHECKING_FILES${NC}"
    
    if [[ ! -f "$SUBSCRIPTION_PM" ]]; then
        printf "${RED}$TXT_ERROR_FILE_NOT_FOUND${NC}\n" "$SUBSCRIPTION_PM"
        exit 1
    fi
    
    if [[ ! -f "$PVECEPH_PM" ]]; then
        printf "${YELLOW}$TXT_WARN_FILE_NOT_FOUND${NC}\n" "$PVECEPH_PM"
    fi
    
    echo -e "${GREEN}$TXT_OK_FILES_FOUND${NC}"
}

# Create backups
create_backups() {
    echo -e "${NC}$TXT_INFO_CREATING_BACKUPS${NC}"
    
    mkdir -p "$BACKUP_DIR"
    
    cp -v "$SUBSCRIPTION_PM" "$BACKUP_DIR/"
    
    if [[ -f "$PVECEPH_PM" ]]; then
        cp -v "$PVECEPH_PM" "$BACKUP_DIR/"
    fi
    
    if [[ -f "/etc/subscription" ]]; then
        cp -v "/etc/subscription" "$BACKUP_DIR/"
    fi
    
    printf "${GREEN}$TXT_OK_BACKUPS_CREATED${NC}\n" "$BACKUP_DIR"
}

# Patch read_etc_subscription function in Subscription.pm
patch_subscription_pm() {
    printf "${NC}$TXT_INFO_PATCHING${NC}\n" "$SUBSCRIPTION_PM"
    
    # Create a temporary file with the new function
    cat > /tmp/read_etc_subscription_new.txt << 'EOF'
sub read_etc_subscription {
    my $req_sockets = get_sockets();
    my $server_id = PVE::API2Tools::get_hwaddress();

    # PATCHED: Always return active subscription
    my $info = {
        status => 'active',
        level => 'c',
        checktime => time(),
        key => 'pve1c-0000000000',
        serverid => $server_id,
        sockets => $req_sockets,
        productname => 'Proxmox VE',
        regdate => '2020-01-01 00:00:00',
        message => 'Subscription is active (patched)',
    };

    return $info;
}
EOF

    # Use perl to replace the function
    perl -i.bak -pe '
        BEGIN { undef $/; $new = do { local @ARGV = "/tmp/read_etc_subscription_new.txt"; <> }; }
        s/sub read_etc_subscription \{.*?\n\}\n/$new\n/s;
    ' "$SUBSCRIPTION_PM"
    
    # Also patch the get() method to always return active if there is no subscription
    sed -i.bak2 's/status => "Active"/status => "active"/g' "$SUBSCRIPTION_PM"
    sed -i 's/message => "There is no subscription key"/message => "Subscription is active"/g' "$SUBSCRIPTION_PM"
    
    # Remove temporary backup files
    rm -f "$SUBSCRIPTION_PM.bak" "$SUBSCRIPTION_PM.bak2"
    
    printf "${GREEN}$TXT_OK_PATCHED${NC}\n" "Subscription.pm"
}

# Patch has_valid_subscription function in pveceph.pm
patch_pveceph_pm() {
    if [[ ! -f "$PVECEPH_PM" ]]; then
        printf "${YELLOW}$TXT_WARN_SKIPPING${NC}\n" "pveceph.pm"
        return
    fi
    
    printf "${NC}$TXT_INFO_PATCHING${NC}\n" "pveceph.pm"
    
    # Replace the has_valid_subscription function
    perl -i.bak -pe '
        s/my sub has_valid_subscription \{[^}]*\}/my sub has_valid_subscription {\n    # PATCHED: Always return true\n    return 1;\n}/s;
    ' "$PVECEPH_PM"
    
    rm -f "$PVECEPH_PM.bak"
    
    printf "${GREEN}$TXT_OK_PATCHED${NC}\n" "pveceph.pm"
}

# Create a fake subscription file
create_fake_subscription() {
    echo -e "${NC}$TXT_INFO_CREATING_FAKE_SUB${NC}"
    
    cat > /etc/subscription << 'EOF'
{
    "status": "active",
    "key": "pve1c-0000000000",
    "serverid": "fake-server-id",
    "checktime": 9999999999,
    "level": "c",
    "productname": "Proxmox VE",
    "regdate": "2020-01-01 00:00:00",
    "nextduedate": "2099-12-31 00:00:00"
}
EOF
    
    chmod 600 /etc/subscription
    
    echo -e "${GREEN}$TXT_OK_FAKE_SUB_CREATED${NC}"
}

# Restart services
restart_services() {
    echo -e "${NC}$TXT_INFO_RESTARTING_SERVICES${NC}"
    
    systemctl try-restart pveproxy 2>/dev/null || printf "${YELLOW}$TXT_WARN_RESTART_FAILED${NC}\n" "pveproxy"
    systemctl try-restart pvedaemon 2>/dev/null || printf "${YELLOW}$TXT_WARN_RESTART_FAILED${NC}\n" "pvedaemon"
    systemctl try-restart pvestatd 2>/dev/null || printf "${YELLOW}$TXT_WARN_RESTART_FAILED${NC}\n" "pvestatd"
    
    echo -e "${GREEN}$TXT_OK_SERVICES_RESTARTED${NC}"
}

# Verify the result
verify_patch() {
    echo -e "${NC}$TXT_INFO_VERIFYING${NC}"
    
    if grep -q "PATCHED.*Always return active subscription" "$SUBSCRIPTION_PM"; then
        printf "${GREEN}$TXT_OK_VERIFIED_SUCCESS${NC}\n" "Subscription.pm"
    else
        printf "${RED}$TXT_ERROR_VERIFIED_FAILED${NC}\n" "Subscription.pm"
    fi
    
    if [[ -f "$PVECEPH_PM" ]] && grep -q "PATCHED.*Always return true" "$PVECEPH_PM"; then
        printf "${GREEN}$TXT_OK_VERIFIED_SUCCESS${NC}\n" "pveceph.pm"
    fi
    
    if [[ -f "/etc/subscription" ]] && grep -q '"status": "active"' /etc/subscription; then
        echo -e "${GREEN}$TXT_OK_FAKE_SUB_VERIFIED${NC}"
    fi
}

# Restore information
show_restore_info() {
    echo ""
    echo -e "${GREEN}$TXT_HEADER_PATCH_SUCCESS${NC}"
    echo ""
    echo -e "${YELLOW}$TXT_RESTORE_INFO${NC}"
    echo ""
    echo "  sudo cp $BACKUP_DIR/Subscription.pm $SUBSCRIPTION_PM"
    if [[ -f "$BACKUP_DIR/pveceph.pm" ]]; then
        echo "  sudo cp $BACKUP_DIR/pveceph.pm $PVECEPH_PM"
    fi
    if [[ -f "$BACKUP_DIR/subscription" ]]; then
        echo "  sudo cp $BACKUP_DIR/subscription /etc/subscription"
    else
        echo "  sudo rm /etc/subscription"
    fi
    echo "  sudo systemctl restart pveproxy pvedaemon pvestatd"
    echo ""
    printf "${YELLOW}$TXT_BACKUPS_SAVED_IN${NC}\n" "$BACKUP_DIR"
    echo ""
    echo -e "${RED}$TXT_HEADER_DISCLAIMER${NC}"
    echo ""
    echo -e "${RED}$TXT_DISCLAIMER_1${NC}"
    echo -e "${RED}$TXT_DISCLAIMER_2${NC}"
    echo ""
}

# Main function
main() {
    echo -e "${YELLOW}$TXT_MAIN_INFO_1${NC}"
    echo -e "${YELLOW}$TXT_MAIN_INFO_2${NC}"
    echo ""
    echo -e "${RED}$TXT_DISCLAIMER_1${NC}"
    echo -e "${RED}$TXT_DISCLAIMER_2${NC}"
    echo ""
    printf "%b" "${YELLOW}${TXT_PROMPT_CONTINUE}${NC}"
    read confirm
    
    if [[ "$confirm" != "yes" && "$confirm" != "да" ]]; then
        echo "$TXT_CANCELLED"
        exit 0
    fi
    
    check_files
    create_backups
    patch_subscription_pm
    patch_pveceph_pm
    create_fake_subscription
    restart_services
    verify_patch
    show_restore_info
    
    echo -e "${GREEN}$TXT_FINAL_SUCCESS${NC}"
}

# Run
main

exit 0
