![logo](screenshots/logo.png)

[Инструкция на русском](./README.md) | **Instructions on english**

# Proxmox VE Subscription Patch Script

A script to patch the Proxmox VE subscription checking system, which removes the "No valid subscription" warning from the web interface.

## BEFORE USING THE SCRIPT, PLEASE READ THE [LICENSE](./LICENSE) AND THE [DISCLAIMER](#-disclaimer) BLOCK

## 📋 Description

This script automatically modifies Proxmox VE system files to emulate an active subscription:
- Patches `Subscription.pm` to return "active" status
- Patches `pveceph.pm` to bypass subscription check when working with Ceph
- Creates `/etc/subscription` file with fake active subscription
- Automatically creates backups of all modified files
- Restarts necessary Proxmox services

## ⚙️ Features

- ✅ Automatic check for required files
- ✅ Creates backups before making changes
- ✅ Colored output for better usability
- ✅ Root privileges verification
- ✅ Patch application verification
- ✅ Instructions for restoring original files

## 📦 Requirements

- Proxmox VE *(Tested on 9.0.x)*
- Root access to the system
- Bash shell

## 🚀 Usage

### Installation and Execution

```bash
# Download and run the script
curl --proto '=https' --tlsv1.2 -sSf  https://raw.githubusercontent.com/QueenDekim/PVE-Subscription-Patch/master/pve-subscription-patch.sh | sudo bash
```
> Do not curl blindly! [Audit the script before you run it](./pve-subscription-patch.sh). It's not doing anything terribly surprising, I assure you!

### Execution Process

1. The script will ask for confirmation before starting
2. Creates backups in `/root/pve_subscription_backup_[date_time]/`
3. Applies patches to system files
4. Restarts Proxmox services
5. Displays restore instructions

### After Execution

Refresh the Proxmox web interface page (press `Ctrl+F5` or `Cmd+Shift+R`)

> Screenshots can be viewed here -> [`screenshots`](./screenshots/)

## 🔄 Restoring Original Files

If you need to restore the original files:

```bash
# Find the backup directory
ls -la /root/pve_subscription_backup_*/

# Restore files (use the path from script output)
sudo cp /root/pve_subscription_backup_YYYYMMDD_HHMMSS/Subscription.pm /usr/share/perl5/PVE/API2/Subscription.pm
sudo cp /root/pve_subscription_backup_YYYYMMDD_HHMMSS/pveceph.pm /usr/share/perl5/PVE/CLI/pveceph.pm
# If you previously had an active subscription
sudo cp /root/pve_subscription_backup_YYYYMMDD_HHMMSS/subscription /etc/subscription
# If you previously did not have an active subscription
sudo rm /etc/subscription

# Restart services
sudo systemctl restart pveproxy pvedaemon pvestatd
```

## 📝 What the Script Does

### Modified Files:

1. **`/usr/share/perl5/PVE/API2/Subscription.pm`**
   - Modifies `read_etc_subscription()` function to return "active" status
   - Changes subscription messages

2. **`/usr/share/perl5/PVE/CLI/pveceph.pm`**
   - Modifies `has_valid_subscription()` function to return `true`

3. **`/etc/subscription`**
   - Creates a new file with fake active subscription

### Restarted Services:

- `pveproxy` - Proxmox web interface
- `pvedaemon` - main Proxmox daemon
- `pvestatd` - Proxmox statistics service

## ⚠️ Important Information

- Script must be run with root privileges
- Backups of all modified files are created automatically
- After Proxmox updates, you may need to reapply the patch
- It's recommended to verify system functionality after applying the patch

## 🔍 Troubleshooting

### Script Won't Run
```bash
# Check execution permissions
ls -l pve-subscription-patch.sh

# Add execution permissions
chmod +x pve-subscription-patch.sh
```

### Patch Didn't Apply
```bash
# Check logs
journalctl -u pveproxy -u pvedaemon -u pvestatd --since "5 minutes ago"

# Restart services manually
systemctl restart pveproxy pvedaemon pvestatd
```

### Patch Stopped Working After Proxmox Update

**[Simply run the script again](#-usage)**

## 📖 Useful Links

- [Official Proxmox Website](https://www.proxmox.com/)
- [Proxmox VE Documentation](https://pve.proxmox.com/pve-docs/)
- [Proxmox Forum](https://forum.proxmox.com/)

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

This script is distributed "as is" without any warranties.

---

## ⛔ DISCLAIMER

> **WARNING! IMPORTANT INFORMATION!**
>
> ### This script is intended ONLY for the following purposes:
> - 🏠 **Home labs and test environments**
> - 🧪 **Educational purposes**
> - 💻 **Personal use for non-commercial purposes**
>
> ### ⚖️ Legal Aspects:
>
> 1. **Using this script WITHOUT a valid Proxmox subscription for commercial purposes VIOLATES the Proxmox license agreement.**
>
> 2. **For production systems and commercial use, purchasing an official Proxmox subscription is MANDATORY.**
>
> 3. **The author is NOT responsible for:**
>    - Any system damage resulting from using the script
>    - Data loss
>    - Service disruption
>    - Legal consequences of using the script
>    - Any other direct or indirect damages
>
> 4. **The script modifies Proxmox system files**, which may:
>    - Lead to system instability
>    - Complicate the update process
>    - Require reapplication after updates
>
> ### 💰 Support Proxmox Developers!
>
> Proxmox VE is an excellent product created by a talented team of developers.
> If you use Proxmox in a production environment or derive commercial benefit,
> **please purchase an official subscription** at [proxmox.com](https://www.proxmox.com/en/proxmox-ve/pricing)
>
> A subscription gives you:
> - ✅ Access to enterprise repository with tested updates
> - ✅ Official technical support
> - ✅ Ability to influence product development
> - ✅ Legal protection and license compliance
> - ✅ Peace of mind and confidence in your infrastructure stability
>
> ### 📜 Terms of Use:
>
> By using this script, you:
> - Confirm that you understand all risks
> - Take full responsibility for the consequences
> - Agree to use the script only for non-commercial purposes
> - Commit to purchasing an official subscription for commercial use
>
> **USE THIS SCRIPT AT YOUR OWN RISK!**

---

## 📧 Contact

If you have questions or suggestions, please create an issue in the project repository.

**Remember: the best way to remove the subscription message is to purchase one! 😊**
