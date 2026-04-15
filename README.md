# Mote - MySQL XAMPP Auto Backup Script

This project provides a simple Windows batch script that allows you to:

- Select your XAMPP installation folder via GUI
- Select a backup destination folder via GUI
- Automatically export all MySQL databases
- Organize backups into date-based folders
- Skip system databases

---

## 🚀 Features

- ✅ GUI-based folder selection (no manual path typing)
- ✅ Automatic database discovery
- ✅ Skips system databases:
  - `information_schema`
  - `performance_schema`
  - `mysql`
  - `phpmyadmin`
  - `sys`
- ✅ Organized backups (`YYYY-MM-DD` format)
- ✅ Works with default XAMPP MySQL setup

---

## 🧩 Requirements

- Windows OS
- XAMPP installed
- MySQL running
- `mysqldump` available (included in XAMPP)

---

## ⚙️ Configuration

Inside the script, modify if needed:

```bat
set USER=root
set PASSWORD=