# Remote User Restriction Deployment

## 🚀 Quick Start

### Option A: GitHub (Recommended)

1. **Upload `Apply-Restrictions.ps1` to a GitHub repository**
2. **Get the raw URL** (click "Raw" button on GitHub)
3. **Run on any computer:**

```powershell
# Apply restrictions
irm https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/Apply-Restrictions.ps1 | iex

# Revert restrictions
irm https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/Apply-Restrictions.ps1 | iex -Revert
```

### Option B: Internal Web Server

1. **Host `Apply-Restrictions.ps1` on your internal web server**
2. **Run on any computer:**

```powershell
# Apply restrictions
irm http://your-internal-server/Apply-Restrictions.ps1 | iex

# Revert restrictions
irm http://your-internal-server/Apply-Restrictions.ps1 | iex -Revert
```

### Option C: Network Share (UNC Path)

```powershell
# Apply restrictions
powershell -ExecutionPolicy Bypass -File "\\server\share\Apply-Restrictions.ps1"

# Revert restrictions
powershell -ExecutionPolicy Bypass -File "\\server\share\Apply-Restrictions.ps1" -Revert
```

---

## 📋 What It Does

**Apply Mode:**
- ✓ Disables Control Panel
- ✓ Disables Internet Options
- ✓ Locks proxy settings
- ✓ Configures proxy (192.168.0.1:3128)
- ✓ Updates group policy

**Revert Mode:**
- ✓ Enables Control Panel
- ✓ Enables Internet Options
- ✓ Unlocks proxy settings
- ✓ Removes proxy configuration
- ✓ Updates group policy

---

## 🔐 Security Notes

- **Automatic admin elevation** - Script will request UAC if needed
- **Execution policy bypass** - Uses `-ExecutionPolicy Bypass` to run without manual configuration
- **Network requirements** - Target computers need internet/network access to download script

---

## 💡 Pro Tips

### Create Short Aliases

Add to your PowerShell profile for even faster execution:

```powershell
# Add these to: C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1

function Lock-User {
    irm https://your-url/Apply-Restrictions.ps1 | iex
}

function Unlock-User {
    irm https://your-url/Apply-Restrictions.ps1 | iex -Revert
}
```

Then just run:
```powershell
Lock-User
Unlock-User
```

### Remote Execution via PSRemoting

Execute on remote computers without RDP:

```powershell
# Apply to remote computer
Invoke-Command -ComputerName PC-NAME -ScriptBlock {
    irm https://your-url/Apply-Restrictions.ps1 | iex
}

# Revert on remote computer
Invoke-Command -ComputerName PC-NAME -ScriptBlock {
    irm https://your-url/Apply-Restrictions.ps1 | iex -Revert
}
```

### Batch Deployment

Apply to multiple computers at once:

```powershell
$computers = @("PC-001", "PC-002", "PC-003")

foreach ($pc in $computers) {
    Write-Host "Processing $pc..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $pc -ScriptBlock {
        irm https://your-url/Apply-Restrictions.ps1 | iex
    }
}
```

---

## 🛠️ Customization

### Change Proxy Server

Edit line 59 in `Apply-Restrictions.ps1`:

```powershell
Set-ItemProperty -Path $regPath -Name ProxyServer -Type String -Value "YOUR-PROXY-IP:PORT"
```

### Add More Restrictions

Add new registry modifications in the `Apply-Restrictions` function.

---

## 📞 Troubleshooting

**"Execution policy" error:**
- Use `irm` method (automatically bypasses)
- Or manually run: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`

**"Access denied" error:**
- Ensure running as Administrator
- Script auto-elevates, but some corporate environments may block

**Script not downloading:**
- Check firewall/proxy settings
- Ensure URL is accessible from target computer
- Try `Test-NetConnection` to verify connectivity

**Changes not taking effect:**
- Log off and log back in
- Or restart the computer
- Group Policy updates may require a reboot

---

## ⚡ One-Liner for CMD (Windows Command Prompt)

If you need to run from CMD instead of PowerShell:

```cmd
powershell -ExecutionPolicy Bypass -Command "irm https://your-url/Apply-Restrictions.ps1 | iex"
```

---

## 📦 Distribution Methods Comparison

| Method | Pros | Cons |
|--------|------|------|
| **GitHub Raw** | Free, reliable, version control | Requires internet access |
| **Internal Server** | Full control, no external dependencies | Requires server maintenance |
| **Network Share** | Simple, works offline | Requires network access, slower |
| **GPO Startup Script** | Automatic deployment | Requires domain admin |

---

## 🎯 Recommended Workflow

1. **Upload to GitHub** (private repo if sensitive)
2. **Create short URL** using git.io or your own shortener
3. **Share command** with IT team
4. **Deploy remotely** using PSRemoting for bulk operations

Example:
```powershell
# Instead of long URL, use:
irm https://bit.ly/company-lock | iex
irm https://bit.ly/company-unlock | iex
```
