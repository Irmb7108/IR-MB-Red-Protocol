<div align="center">

<img src="sddm/IRMB-Red-Protocol/images/arch-red.svg" width="110" alt="RED PROTOCOL">

# IR-MB // RED PROTOCOL

### Your desktop. Your protocol.

[![KDE Plasma](https://img.shields.io/badge/KDE_Plasma-6-1D99F3?style=for-the-badge&logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org/)
![QML](https://img.shields.io/badge/QML-41CD52?style=for-the-badge&logo=qt&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Version](https://img.shields.io/badge/Version-2.0.0-FF3344?style=for-the-badge)

**Cyber Minimal • Adaptive Glass • Dark Aesthetics**

[English](README.md) | [فارسی](README.fa.md)

</div>

---

## معرفی

رد پروتکل مجموعه‌ای اختصاصی برای شخصی‌سازی KDE Plasma 6 با طراحی تاریک، مینیمال، ترکیب رنگ قرمز و فیروزه‌ای و جلوه‌های شیشه‌ای است.

هدف پروژه ایجاد محیط کاری یکپارچه، زیبا و کاربردی با پرهیز از پیچیدگی‌های بصری غیرضروری است.

## پیش‌نمایش

![desktop](screenshots/desktop.png)

![sddm](screenshots/sddm.png)

## امکانات

- تم کلی اختصاصی KDE Plasma 6
- استایل پلاسما مبتنی بر Breeze
- طرح رنگ اختصاصی IRMBFSociety
- صفحه اسپلش اختصاصی
- تم اختیاری صفحه ورود SDDM
- سه پروفایل اختصاصی پنل
- نصب‌کننده تعاملی
- پشتیبان‌گیری و بازیابی فایل‌های تم
- بررسی صحت فایل‌ها
- محافظت در برابر بازنویسی فایل‌های موجود

## پروفایل‌های پنل

### IR-MB Anonymous

![IR-MB Anonymous](panel-colorizer/IR-MB%20Anonymous/preview.png)

### IR-MB Blackout Islands

![IR-MB Blackout Islands](panel-colorizer/IR-MB%20Blackout%20Islands/preview.png)

### IR-MB Stealth Carbon

![IR-MB Stealth Carbon](panel-colorizer/IR-MB%20Stealth%20Carbon/preview.png)

## پیش‌نیازها

- KDE Plasma 6
- Python 3
- Bash
- Breeze Plasma Style

### وابستگی‌های ظاهری

- آیکون La Capitaine
- استایل Darkly
- افزونه Panel Colorizer برای پروفایل‌های پنل
- SDDM برای صفحه ورود اختیاری

## محیط آزمایش‌شده

- Arch Linux
- KDE Plasma 6.8.4
- Python 3.14.10
- KWin

## نصب

### روش اول — دانلود نسخه انتشار

از بخش [انتشارها](https://github.com/Irmb7108/IR-MB-Red-Protocol/releases) سورس پروژه را دانلود و استخراج کنید.

```bash
bash install.sh
```

### روش دوم — نصب از سورس

```bash
git clone https://github.com/Irmb7108/IR-MB-Red-Protocol.git
cd IR-MB-Red-Protocol
bash install.sh
```

نصب‌کننده اصلی را با دسترسی Root اجرا نکنید.

## بررسی وابستگی‌ها

```bash
python3 scripts/installer.py check
```

## پیش‌نمایش نصب

```bash
python3 scripts/installer.py install --dry-run
```

## فعال‌سازی تم

از تنظیمات سیستم وارد بخش زیر شوید:

System Settings → Colors & Themes → Global Theme

تم RED PROTOCOL را انتخاب کنید. پیش از اعمال تغییرات، گزینه‌های مربوط به چیدمان دسکتاپ را بررسی کنید.

## پشتیبان‌گیری و بازیابی

ساخت نسخه پشتیبان:

```bash
python3 scripts/installer.py backup
```

نمایش نسخه‌های پشتیبان:

```bash
python3 scripts/restore.py list
```

بازیابی تعاملی:

```bash
python3 scripts/restore.py restore
```

مدیریت بازیابی فقط کامپوننت‌های پشتیبانی‌شده و ناموجود را بازیابی می‌کند و فایل‌های موجود را بازنویسی نمی‌کند.

این قابلیت جایگزین پشتیبان‌گیری کامل از تنظیمات دسکتاپ نیست.

## ساخت و آزمایش

```bash
python3 scripts/installer.py build
python3 scripts/installer.py test
python3 scripts/restore.py test
```

## محدودیت‌ها

- ظاهر نهایی به وابستگی‌های نصب‌شده بستگی دارد.
- پروفایل‌های پنل به Panel Colorizer نیاز دارند.
- فایل‌های موجود تم به‌صورت خودکار بازنویسی نمی‌شوند.
- نصب SDDM اختیاری است.
- محیط اصلی آزمایش پروژه Arch Linux است.

## پروژه‌های مرتبط

- [IR-MB Network Hub](https://github.com/Irmb7108/IR-MB-Network-Hub)

## مجوز

مجوزهای اعلام‌شده هر کامپوننت در فایل متادیتای مربوط به آن قرار دارند. دارایی‌های شخص ثالث تابع مجوز اصلی خود هستند.


---

<div align="center">

### IR-MB // RED PROTOCOL

**Hello, friend.**

Designed by [IR-MB](https://github.com/Irmb7108)

</div>
