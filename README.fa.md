> 🌐 [English](README.md) · **فارسی**

# TWRP Device Tree — Samsung Galaxy A14 4G (SM-A145P / `a14m`)

درخت دستگاه (device tree) اختصاصی برای ساخت **TWRP 12.1** روی
**Samsung Galaxy A14 4G — SM-A145P**، بر پایهٔ فایل ریکاوری استوک خودِ گوشی.

> **وضعیت: بیلدهای ۳۱، ۳۲، ۳۳، ۳۴ و ۳۵ روی گوشی تست شده‌اند و کار می‌کنند.**
> بوت، نمایشگر، تاچ، ذخیره‌سازی، پارتیشن‌های منطقی `super`،
> `Install Image` روی پارتیشن‌های منطقی، دیده‌شدن آن‌ها در
> **Advanced Wipe**، **Reboot → Recovery** و پایدارماندن تنظیمات TWRP
> همگی درست کار می‌کنند.
>
> بیلد ۳۱ prebuiltهای به‌روزشده را آورد (از `A145PXXUEDZJ2`)، بیلد ۳۲
> اسکریپت تشخیصی و سوییچ دستی نقش USB را اضافه کرد، و بیلد ۳۳ اولین بیلد
> مبتنی بر `A145PXXSFDZK1` است (پچ امنیتی `2026-11-05`، کرنل `6.6.118`).
> این بیلد روی گوشی فلش و تست شد؛ خروجی `twrp-diag` تأیید می‌کند که کرنل
> و هر ۱۹۸ ماژول از `SFDZK1` لود می‌شوند، تاچ HX83112F شناسایی می‌شود و
> پارتیشن‌های `super`، MicroSD، `Reboot → Recovery` و ماندگاری `.twrps`
> درست کار می‌کنند.
>
> درخت فعلی دکمهٔ **USB Role (OTG/ADB)** را به صفحهٔ Mount و دکمه‌های
> **USB Host (OTG)** و **USB Device (ADB)** را به یک زیرصفحه اضافه کرده و
> چاپ دیباگ پرتکرار `matches was ...` را از پارسر mount حذف کرده است.
> بیلد ۳۴ روی گوشی فلش شد و وجود هر دو دکمه و اجرای عملیات host تأیید شد.
>
> بیلد ۳۵ پشتیبانی حافظهٔ USB-OTG را کامل کرد و با یک فلش USB واقعی
> ۱۵.۹ گیگابایتی FAT32 فلش و تست شد: عملیات host تقویت‌کنندهٔ واقعی ۵ ولت
> شارژر را از طریق گرهٔ extcon `vbus_switch` روشن می‌کند، فلش به‌صورت
> `/dev/block/sda`/`sda1` شناسایی می‌شود، به‌صورت خواندنی/نوشتنی روی
> `/usb_otg` مانت می‌شود و در **Mount** و **Install → Select Storage** با
> نام **USB-OTG** کنار حافظهٔ داخلی و MicroSD قابل انتخاب است.
>
> بیلد ۳۶ این جابه‌جایی نقش را خودکار کرد. `usb_role_watch.sh` وضعیت
> `vbus_switch` کنترلر Type-C را دنبال می‌کند (که با
> `usb_notify_layer.usb_restrict=1` مسدود نمی‌شود): با وصل‌شدن آداپتور OTG
> مقدار `cmode=2` را می‌نویسد، یک لبهٔ تازهٔ VBUS می‌سازد و SCSI را دوباره
> اسکن می‌کند؛ با جدا‌شدن آداپتور به `cmode=3` برمی‌گردد تا adb/MTP دوباره
> کار کنند. بیلد ۳۶ روی گوشی فلش و تأیید شد: فلش OTG بدون زدن دکمهٔ
> **USB Role (OTG/ADB)** خودکار مانت شد؛ این دکمه به‌عنوان جایگزین/کنترل
> دستی باقی می‌ماند.
>
> بیلد ۳۷ watcher را مقاوم‌تر می‌کند: اسکن SCSI در یک کارگر پس‌زمینهٔ
> زمان‌دار انجام می‌شود (تا دستگاهِ کند یا خراب حلقه را بلوکه نکند و خط
> لاگش پنهان نشود)، بعد از هر سوییچ نقش دوباره بررسی می‌شود، سرویس فقط
> وقتی `usb_restrict=1` است اجرا می‌شود و اقدام‌ها در `/dev/kmsg` هم ثبت
> می‌شوند تا `twrp-diag` آن‌ها را ببیند.
> بیلد ۳۷ هم فلش و تست شد: با یک آداپتور OTG سالم فلش خودکار خوانده شد.
> آداپتور معیوب خط `device descriptor read/64, error -71` میداد و هیچ `sda`
> ساخته نمیشد؛ با تعویض آداپتور مشکل برطرف شد.
>
> تنها محدودیت باقی‌مانده **رمزگشایی `/data`** است که از پارتیشن
> `recovery` عملاً غیرممکن است (بخش ۹). این محدودیت ناشی از رفتار
> بوت‌لودر است، نه اشکال درخت.

ریپازیتوری: `https://github.com/Behrooz140/android_device_samsung_a14m`

---

## ۱) وضعیت امکانات

| امکان | وضعیت | توضیح |
|---|---|---|
| بوت TWRP از پارتیشن `recovery` | ✅ | هدر بوت دقیقاً مطابق استوک |
| نمایشگر و روشنایی | ✅ | `TW_BRIGHTNESS_PATH` روی backlight واقعی |
| تاچ (Himax HX83112) | ✅ | فریمور تاچ داخل رم‌دیسک قرار دارد |
| خواندن/نوشتن MicroSD | ✅ | `/external_sd` (exFAT/vfat) |
| حافظهٔ USB-OTG در Mount / Select Storage | ✅ | بیلد ۳۶: تشخیص خودکار با فلش ۱۵.۹ گیگابایتی FAT32 تست شد (`sda1` → `/usb_otg`)؛ بیلد ۳۵ مسیر دستی host را تأیید کرده بود. دکمهٔ گرافیکی به‌عنوان جایگزین باقی است (بخش ۸.۹) |
| حافظهٔ داخلی `/sdcard` | ⚠️ | فقط وقتی `/data` مانت شود |
| پارتیشن‌های منطقی `super` | ✅ | مانت فقط‌خواندنی + `flashimg=1` |
| `Install Image` روی `system`/`vendor`/… | ✅ | پچ ۰۰۰۸: تغییر اندازه + رمپ نوشتنی + نوشتن خام/sparse |
| دیده‌شدن پارتیشن‌های منطقی در Advanced Wipe | ✅ | پچ ۰۰۱۲ + `wipeingui` |
| پاک‌کردن فایل‌سیستم روی `super` | ✅ | پچ ۰۰۰۸: رمپ نوشتنی و سپس پاک‌کردن سوپربلاک erofs (بخش ۸.۱) |
| Backup پارتیشن‌های منطقی | ❌ (عمدی) | TWRP برای `super` بکاپ را می‌بندد؛ از ایمیج استوک استفاده کنید |
| `Reboot → Recovery` | ✅ | پچ ۰۰۱۳ + نوشتن مستقیم BCB |
| `Reboot → Fastboot` | ✅ | پچ ۰۰۱۴ + ۰۰۱۸: نوشتن BCB `--fastboot` و ریستارت به ریکاوری |
| دمای نمایش‌داده‌شده | ⚠️ | پچ ۰۰۱۶؛ کرنل ریکاوری زون CPU ندارد، دمای باتری نمایش داده می‌شود |
| ویبره (هپتیک) | ✅ | پچ ۰۰۱۷: درایو مستقیم `brightness` و ریست تریگر |
| ماندن تنظیمات بعد از ریبوت | ✅ | پچ ۰۰۲۰: فایل `.twrps` روی `/cache/recovery/` ذخیره می‌شود (بخش ۹) |
| پاک‌کردن Dalvik / ART Cache | ⚠️ | پچ ۰۰۱۵؛ `/cache` پاک می‌شود، `dalvik-cache` داخل `/data` رمزنگاری‌شده در دسترس نیست |
| `Reboot → System` | ✅ | |
| fastbootd / repacktools / lptools | ✅ | |
| رمزگشایی `/data` | ❌ | بوت‌لودر در حالت ریکاوری TEE را بالا نمی‌آورد |
| APEX | حذف‌شده | `TW_EXCLUDE_APEX := true` |

موارد `Reboot → Fastboot`، ویبره و دمای باتری در بیلد ۲۳ روی گوشی تست
شدند و در بیلدهای ۳۰ و ۳۱ هم دوباره تأیید شدند (بخش ۱۲).

---

## ۲) مشخصات دستگاه

| مورد | مقدار |
|---|---|
| مدل | Samsung Galaxy A14 4G |
| کد دستگاه | `SM-A145P` |
| کدنام | `a14m` (نام محصول سامسونگ: `a14mnnxx`) |
| چیپست | MediaTek **MT6768** (Helio G80/G85) |
| معماری | arm64-v8a + armeabi-v7a (`cortex-a55`) |
| اندروید | ۱۵ / One UI 7 |
| بیلد استوک | `A145PXXSFDZK1` / `AP3A.240905.015.A2` |
| پچ امنیتی | `2026-11-05` |
| فرگمنت | `samsung/a14mnnxx/a14m:15/AP3A.240905.015.A2/A145PXXSFDZK1:user/release-keys` |
| پارتیشن ریکاوری | `80,740,352` بایت (p40) |
| پارتیشن `super` | `9,126,805,504` بایت (p46) |

نمایشگر: پنل‌های `BOE / TXD / INX / JDI` با درایورهای `hx83112f`, `jd9522t`,
`nl9922c`, `td4375`.
تاچ: `himax HX83112`، `jadard JD9522T`، `chipone` و `focaltech`.

---

## ۳) منبع prebuiltها و هدر بوت

همهٔ فایل‌های زیر **از `recovery.img` استوک خودِ گوشی** استخراج شده‌اند
(نه از اینترنت و نه از دستگاه مشابه). بنابراین کرنل، DTB/DTBO و ماژول‌ها
دقیقاً با سخت‌افزار همین بیلد هم‌خوان هستند.

| فایل | اندازه | MD5 | توضیح |
|---|---:|---|---|
| `prebuilt/kernel` | 14,025,725 | `582898d5bc3b62156c3e58b2f12f4e26` | `Image.gz` استوک (gzip)، کرنل `6.6.118-android15-8-abA145PXXSFDZK1-4k` |
| `prebuilt/dtb.img` | 182,127 | `ab5bacb2fe7589c25026e21ab718e5ef` | DTB پایهٔ MT6768 (بدون تغییر) |
| `prebuilt/dtbo.img` | 79,837 | `08eba6a650cffcad2e8209398b135364` | DTBO برد `A14M MEA OPEN 00` (بدون تغییر) |
| `prebuilt/modules/` | 25 MB | — | ۱۹۸ فایل `.ko` + `modules.alias`, `modules.dep`, `modules.softdep`, `modules.load.recovery` |

هدر بوت خروجی باید **بایت‌به‌بایت** با استوک یکی باشد:

```
header version : 2
page size      : 4096
kernel  addr   : 0x40080000
ramdisk addr   : 0x47C80000
tags    addr   : 0x4BC80000
dtb     addr   : 0x4BC80000
cmdline        : bootopt=64S3,32N2,64N2 loop.max_part=7
board name     : SRPVJ12A015
os version     : 15.0.0 / 2026-11
ramdisk format : LZ4 (legacy frame)
```

این مقادیر در `BoardConfig.mk` صریحاً تنظیم شده‌اند
(`--board SRPVJ12A015`, `--dtb_offset 0x0bc08000`,
`--os_version 15.0.0 --os_patch_level 2026-11`, `BOARD_RAMDISK_USE_LZ4`).
تغییر هرکدام باعث می‌شود بوت‌لودر تصویر را رد کند یا کرنل ramdisk را
پیدا نکند.

> ماژول‌ها **باید** با `prebuilt/kernel` هم‌نسل باشند؛ اگر کرنل را عوض کنید
> (مثلاً کرنل کاستوم)، این ماژول‌ها دیگر لود نمی‌شوند و نمایشگر، تاچ،
> ذخیره‌سازی و USB از کار می‌افتند.

---

## ۴) ساختار درخت

```
device/samsung/a14m/
├── .github/workflows/build-twrp.yml ← ورک‌فلو ساخت روی GitHub Actions
├── .gitignore
├── Android.bp / Android.mk / AndroidProducts.mk
├── BoardConfig.mk              ← کرنل، پارتیشن‌ها، AVB و فلگ‌های TWRP
├── device.mk                   ← کپی فایل‌های رم‌دیسک و ماژول‌ها
├── twrp_a14m.mk                ← محصول twrp_a14m
├── vendorsetup.sh
├── recovery.fstab              ← fstab مخصوص TWRP (فرمت v2)
├── prebuilt/
│   ├── kernel                  ← Image.gz استوک
│   ├── dtb.img                 ← DTB پایهٔ استوک
│   ├── dtbo.img                ← DTBO استوک
│   └── modules/                ← ۱۹۸ ماژول کرنل استوک + وابستگی‌ها
├── decrypt/                    ← بخش نرم‌افزاری رمزگشایی /data
│   ├── Android.bp              ← تعریف langsdorff_decrypt و gk_verify
│   ├── langsdorff_decrypt.cpp  ← بازکردن FBE v2 + متادیتا با KeyMint
│   └── gk_verify.cpp           ← تأیید رمز با gatekeeper هیدل ۱.۰
├── patches/                    ← پچ‌های سورس TWRP (۰۰۰۱ تا ۰۰۲۳)
├── recovery/root/
│   ├── init.recovery.mt6768.rc ← USB، TEE، سرویس decrypt، diag
│   ├── init.recovery.samsung.rc← آماده‌سازی efs
│   ├── sbin/twrp-diag.sh       ← جمع‌آوری لاگ تشخیصی
│   ├── system/bin/             ← decrypt.sh، data_release.sh،
│   │                             fstab_crypto.sh، rebootrecovery.sh، …
│   ├── system/etc/init/        ← فایل‌های rc استوک (dsms, snapuserd, …)
│   ├── system/etc/twrp.flags   ← ورودی‌های اختیاری (USB-OTG)
│   └── system/tee/             ← پشتهٔ TEE سامسونگ برای تلاش رمزگشایی
└── tools/
    ├── extract_from_recovery.sh         ← استخراج مجدد prebuiltها
    ├── stock_init.recovery.mt6768.rc    ← init rc استوک برای مقایسه
    ├── stock_init.recovery.samsung.rc   ← init rc استوک برای مقایسه
    └── stock_recovery.fstab             ← fstab استوک برای مقایسه
```

فایل‌های `recovery/root/...` با `PRODUCT_COPY_FILES` به
`out/target/product/a14m/recovery/root/...` کپی می‌شوند و داخل رم‌دیسک
قرار می‌گیرند. ماژول‌ها در `recovery/root/lib/modules/` می‌نشینند؛ همان
مسیری که init در حالت ریکاوری برای `modules.load.recovery` جست‌وجو می‌کند.

پچ‌ها عمداً داخل خود ریپازیتوری هستند؛ ورک‌فلو پیش از ساخت آن‌ها را روی
سورس TWRP اعمال می‌کند و لازم نیست نسخهٔ دستی‌کاری‌شدهٔ TWRP نگه‌داری شود.

---

## ۵) ساخت با GitHub Actions (روش اصلی)

ورک‌فلو آماده در `.github/workflows/build-twrp.yml` قرار دارد و همان روشی
است که همهٔ بیلدهای تست‌شده با آن ساخته شده‌اند.

مراحل:

1. ریپازیتوری را باز کنید → تب **Actions** → workflow
   **Build TWRP (a14m)**.
2. **Run workflow** را بزنید و ورودی‌ها را انتخاب کنید:
   - `variant`: `eng` (پیش‌فرض) یا `userdebug`
   - `target`: `recoveryimage` (برای این گوشی) یا `bootimage`
3. پس از پایان (تقریباً ۱ تا ۲ ساعت، سقف ۳۵۰ دقیقه) از بخش
   **Artifacts** این فایل‌ها را دانلود کنید:
   - `recovery.img` — تصویر خام
   - `twrp_a14m.tar.md5` — بستهٔ آمادهٔ Odin (اسلات AP)
   - `MD5SUMS.txt` و `SHA256SUMS.txt`

نام Artifact به شکل `twrp-a14m-<شمارهٔ اجرا>` است؛ شمارهٔ اجرای بیلد
تست‌شده **۲۰** است.

آنچه ورک‌فلو انجام می‌دهد:

- آماده‌سازی وابستگی‌های AOSP، `repo` و فضای دیسک
- `repo init/sync` روی منیفست
  `minimal-manifest-twrp/platform_manifest_twrp_aosp` شاخهٔ `twrp-12.1`
  (نسخهٔ `--depth=1`)
- کپی درخت دستگاه به `device/samsung/a14m`
- اعمال **همهٔ** `patches/*.patch` روی `bootable/recovery`:

  ```bash
  patch -p1 --forward --fuzz=3 -d bootable/recovery < patches/0001-....patch
  ```

- ساخت با `lunch twrp_a14m-eng` و `mka recoveryimage`
- ساخت پکیج Odin (tar + MD5) و آپلود Artifact

نکات:

- کش `ccache` عمداً استفاده نمی‌شود؛ در رانر GitHub روی
  `~/.ccache/tmp` خطای `Read-only file system` می‌داد.
- هر بیلد موفق، علاوه بر Artifact، به‌صورت یک **GitHub Release** منتشر می‌شود:
  بیلدهای `workflow_dispatch` با تگ `build-<شمارهٔ اجرا>` (و به‌عنوان latest) و
  تگ‌های `v*` با تگ خودشان:
  ```bash
  git tag v1.0.0 && git push origin v1.0.0
  ```
- در صورت شکست بیلد، Artifactی به نام `build-logs-<run>` شامل
  `verbose.log.gz` و `error.log` آپلود می‌شود.
- اجرای خودکار روی هر push به‌صورت پیش‌فرض خاموش است (هر اجرا از سهمیهٔ
  Actions کم می‌کند)؛ برای فعال‌کردن، بلوک `push.branches` را در فایل
  workflow از کامنت خارج کنید.

---

## ۶) ساخت محلی (اختیاری)

```bash
mkdir -p ~/twrp && cd ~/twrp

repo init --depth=1 \
  -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
  -b twrp-12.1
repo sync -j"$(nproc)" --force-sync --no-clone-bundle --no-tags

ln -s /root/device/samsung/a14m device/samsung/a14m

# پچ‌ها را دستی اعمال کنید (ورک‌فلو این کار را خودکار انجام می‌دهد)
shopt -s nullglob
for p in device/samsung/a14m/patches/*.patch; do
  echo "--- $p"
  patch -p1 --forward --fuzz=3 -d bootable/recovery < "$p"
done

. build/envsetup.sh
lunch twrp_a14m-eng
mka recoveryimage -j"$(nproc)"
```

خروجی: `out/target/product/a14m/recovery.img`

پیش‌نیازها: لینوکس ۶۴ بیتی، حدود ۱۰۰ گیگ فضای آزاد، ۸ تا ۱۶ گیگ رم،
و `git`, `repo`, `python3`, `lz4`, `cpio`, `openjdk-11`.

---

## ۷) نصب روی گوشی

### ۷.۱ آماده‌سازی

1. حساب سامسونگ و قفل صفحه را بردارید.
2. `OEM unlocking` را در Developer options فعال کنید.
3. گوشی را به اینترنت وصل کنید تا **KG State = Checking** و
   **RMM State = Normal** شود؛ در غیر این صورت Odin فلش را بلاک می‌کند
   و ممکن است ۷ روز انتظار لازم باشد.
4. با `Volume Down + Volume Up` + کابل USB وارد **Download Mode** شوید و
   قفل بوت‌لودر را باز کنید (همهٔ داده‌ها پاک می‌شود).
5. یک بار وارد سیستم شوید و Developer options را دوباره بررسی کنید.

### ۷.۲ غیرفعال کردن AVB — اجباری

`recovery.img` استوک با کلید سامسونگ امضا شده و `vbmeta` گوشی هشِ همان
تصویر را نگه می‌دارد. تصویری که این درخت می‌سازد با **کلید تست AOSP**
امضا می‌شود؛ تا وقتی `vbmeta` استوک روی گوشی است، بوت‌لودر تصویر را رد
می‌کند و نتیجه لوگوی سامسونگ و ریبوت است.

روش مطمئن برای سامسونگ (بدون نیاز به fastboot):

1. فریمور کامل و **دقیقاً همان بیلد** گوشی را دانلود کنید
   (`AP_...tar.md5` از SamFW / SamMobile).
2. اپ **Magisk** را روی گوشی نصب کنید.
3. در Magisk: `Install` → `Select and Patch a File` → فایل
   `AP_....tar.md5` را انتخاب کنید تا `boot.img` و `vbmeta.img` پچ شوند.
4. فایل خروجی `magisk_patched-....tar` را با Odin در اسلات **AP** فلش
   کنید و `Auto Reboot` را بردارید.
5. بعد از `PASS`، بلافاصله با `Volume Up + Power` وارد ریکاوری شوید.

اگر روت نمی‌خواهید: از همان خروجی فقط `vbmeta.img` را بیرون بکشید و
تنها همان را در یک tar فلش کنید.

### ۷.۳ فلش ریکاوری

فایل `twrp_a14m.tar.md5` که Artifact تولید می‌کند مستقیماً آمادهٔ Odin است:

```
Odin → Options: Auto Reboot را بردارید
Odin → AP: twrp_a14m.tar.md5 → Start
```

اگر خودتان می‌خواهید بسازید:

```bash
tar -cf twrp_a14m.tar recovery.img
md5sum twrp_a14m.tar >> twrp_a14m.tar
mv twrp_a14m.tar twrp_a14m.tar.md5
```

> بعد از فلش، **بلافاصله** با `Volume Up + Power` (کابل جدا) وارد
> ریکاوری شوید تا سیستم استوک فرصت بازنویسی ریکاوری را پیدا نکند.
> در اولین ورود `Swipe to Allow Modifications` را بزنید.

### ۷.۴ به‌روزرسانی TWRP

برای نصب نسخهٔ بعدی لازم نیست Odin را دوباره به کار ببرید؛ فایل
`recovery.img` را روی MicroSD کپی کنید و داخل TWRP از
**Install → Install Image → Recovery** استفاده کنید. سپس
**Reboot → Recovery** را بزنید (بخش ۸.۴).

### ۷.۵ بازگشت به استوک

`recovery.img` استوک را از همان `AP_...tar.md5` بیرون بکشید (یا از بکاپ
خود TWRP) و با Odin در اسلات AP فلش کنید. فلش `boot`/`lk`/`preloader`
لازم نیست و توصیه نمی‌شود.

---

## ۸) امکانات و رفتار پارتیشن‌ها

### ۸.۱ پارتیشن‌های منطقی `super`

هشت پارتیشن منطقی در `recovery.fstab` تعریف شده‌اند:

`system`, `vendor`, `product`, `odm`, `system_ext`, `vendor_dlkm`,
`system_dlkm`, `odm_dlkm`

هر ورودی این فلگ‌ها را دارد:

```
flags=display=<name>;logical;backup=1;flashimg=1;fsflags=ro;wipeingui
```

- **`fsflags=ro` الزامی است.** سامسونگ این پارتیشن‌ها را در متادیتای
  `super` با اتریبیوت فقط‌خواندنی (`liblp attr=0x1`) علامت زده است؛
  دستگاه‌های `dm-*` فقط‌خواندنی‌اند و مانت بدون `MS_RDONLY` با
  `EACCES (Permission denied)` شکست می‌خورد.
- **`flashimg=1`** اجازه می‌دهد با `Install Image` یک ایمیج خام
  (`system.img`, `vendor.img`, …) مستقیم روی همان پارتیشن منطقی نوشته
  شود. پچ ۰۰۰۸ اندازهٔ واقعی را می‌خواند (ساده یا sparse)، اندازهٔ
  پارتیشن را در متادیتای `super` تغییر می‌دهد، آن را نوشتنی رمپ می‌کند
  (`force_writable`) و بعد ایمیج را می‌نویسد. اگر ایمیج در فضای آزاد
  `super` جا نشود، فلش با خطای «Size of image is larger than target
  device» شکست می‌خورد.
- **`wipeingui`** باعث می‌شود پارتیشن در **Advanced Wipe** دیده شود.
  TWRP هنگام پارس fstab هر پارتیشن `Is_Super` را «غیرقابل پاک‌کردن»
  می‌کند و بعدتر فلگ‌ها را اعمال می‌کند؛ پچ ۰۰۱۲ این رفتار را فقط وقتی
  تغییر می‌دهد که خود fstab صریحاً `wipeingui` خواسته باشد
  (`Wipe_Available_in_GUI`). بکاپ برای این پارتیشن‌ها همچنان بسته است
  (`Set_Can_Be_Backed_Up(false)`) و در منوی Backup ظاهر نمی‌شوند.
- **پاک‌کردن پارتیشن منطقی** کار می‌کند، با یک نکته: پچ ۰۰۰۸ قبل از
  پاک‌کردن، نود `dm` را آنمانت و نوشتنی رمپ می‌کند، چون اتریبیوت
  فقط‌خواندنی سامسونگ در غیر این صورت هر نوشتنی را با `EACCES` رد
  می‌کند. هر هشت پارتیشن منطقی **erofs** هستند و این ریکاوری
  `mkfs.erofs` ندارد، پس Wipe ساده فقط ۴ کیلوبایت سوپربلاک erofs را
  صفر می‌کند: پارتیشن خالی می‌شود و می‌توان با `Install Image` ایمیج
  جدید نوشت. برای گذاشتن فایل‌سیستم ext4/f2fs از
  **Wipe → Advanced Wipe → Repair or Change File System → Change File
  System** استفاده کنید (رمپ نوشتنی آنجا هم انجام می‌شود). Wipe فضای
  `super` را آزاد **نمی‌کند**؛ فقط مرحلهٔ تغییر اندازه در `Install Image`
  اکستنت‌های آزادشده را دوباره به کار می‌گیرد.
- **پس از Wipe، مانت‌کردن پارتیشن منطقی شکست می‌خورد (طبیعی است).** وقتی
  سوپربلاک erofs پاک شود، پارتیشن فایل‌سیستمی ندارد، پس TWRP دیگر نمی‌تواند
  آن را مانت کند و `Unable to mount '/system_root'` را در لاگ می‌نویسد؛ با
  این حال `Install Image` روی آن درست کار می‌کند. پچ ۰۰۲۱ برای پارتیشن‌های
  `super` این پیام را فقط در `recovery.log` نگه می‌دارد و دیگر خطای سرخ
  «Failed to mount» را در رابط گرافیکی نشان نمی‌دهد، چون این شکست قابل
  انتظار است و از طریق رابط گرافیکی چیزی برای درست‌کردن وجود ندارد.
- خود متادیتای `super` **قابل نوشتن است** (پارتیشن معمولی است)؛ چیزی که
  نودهای `dm` را فقط‌خواندنی می‌کند همان اتریبیوت `liblp attr=0x1` است
  و liblp هنگام رمپ می‌تواند آن را نادیده بگیرد.
- خود پارتیشن `/super` هم توسط TWRP به‌صورت یک ورودی جداگانه اضافه
  می‌شود (پچ ۰۰۰۲ اندازهٔ آن را از روی بلوک‌دستگاه می‌خواند) و برای
  dd/بکاپ خام در دسترس است.

### ۸.۲ تصاویر بوت و ریکاوری

`boot`, `recovery`, `init_boot`, `vendor_boot`, `dtbo` با `flashimg=1`
و `backup=1` تعریف شده‌اند؛ می‌توانید بکاپ ایمیج بگیرید یا ایمیج جدید
بنویسید. `misc` فقط برای نمایش/خواندن است و عمداً `backup` ندارد تا
BCB ریکاوری اشتباهی بازگردانی نشود.

### ۸.۳ Advanced Wipe و پارتیشن‌های حساس

- قابل پاک‌کردن: `/data`, `/cache`, `/metadata`, `/external_sd` و
  پارتیشن‌های منطقی (نکتهٔ Wipe در بخش ۸.۱).
- **هرگز** روی `efs`, `persist`, `nvdata` گزینهٔ wipe فعال نشده است؛
  این‌ها IMEI، کالیبراسیون رادیو و دادهٔ سنسورها را نگه می‌دارند و پس از
  پاک‌شدن قابل بازیابی نیستند. این پارتیشن‌ها فقط برای بکاپ و مانت
  فقط‌خواندنی (`fsflags=ro`) در fstab هستند.
- `/prism`, `/optics`, `/md1img`, `/spmfw`, `/scp1`, `/sspm_1` فقط
  برای نمایش/بکاپ تعریف شده‌اند.
- `/efs` در زمان تلاش رمزگشایی به‌صورت موقت `remount,rw` می‌شود، چون
  TEEGRIS و gatekeeper روی استوک هم روی همین پارتیشن‌ها می‌نویسند؛ این
  کار فقط داخل `decrypt_stack.sh` انجام می‌شود و روی رفتار منوی Wipe
  اثری ندارد.

### ۸.۴ مکانیزم `Reboot → Recovery`

در این گوشی `Reboot → Recovery` با مسیر معمول init کار **نمی‌کرد**:
TWRP فایل `/etc/recovery.fstab` را با فرمت خودش (نه `fs_mgr`) جایگزین
می‌کند، بنابراین `read/write_bootloader_message()` در init شکست می‌خورد،
init بدون ریبوت برمی‌گردد و چون سرویس `recovery` در
`init.recovery.service.rc` گزینهٔ `oneshot` ندارد، init دوباره همان TWRP
را اجرا می‌کند؛ نتیجه «ریبوت نرم» بدون لوگوی سامسونگ بود.

اصلاح (پچ ۰۰۱۳ + اسکریپت):

1. `rebootrecovery.sh` خودش BCB را در `/dev/block/by-name/misc` می‌نویسد:
   `command[32]` و `status[32]` صفر می‌شوند و رشتهٔ `boot-recovery`
   نوشته می‌شود؛ سپس با `od` بررسی و در `/tmp/rebootrecovery.log`
   ثبت می‌شود.
2. `tw_reboot(rb_recovery)` به‌جای تکیه بر init، مستقیماً
   `syscall(__NR_reboot, LINUX_REBOOT_MAGIC1, LINUX_REBOOT_MAGIC2,
   LINUX_REBOOT_CMD_RESTART2, "recovery")` را صدا می‌زند.
3. اگر syscall رد شود، به `property_set(ANDROID_RB_PROPERTY, "reboot,")`
   برمی‌گردد؛ BCB نوشته‌شده همچنان بوت‌لودر را به ریکاوری می‌فرستد.

شاهد این عملیات در نشست بعدی در
`/sdcard/twrp-diag/rebootrecovery.log` (یا `/external_sd/twrp-diag/` و
`/cache/twrp-diag/`) موجود است.

### ۸.۵ ریبوت به Fastboot، دمای CPU، ویبره و Dalvik

**`Reboot → Fastboot`** (پچ‌های ۰۰۱۴ و ۰۰۱۸): init برای هدف `fastboot`
هم باید BCB بنویسد و همان مشکل بخش ۸.۴ را دارد؛ پس دوباره «ریبوت نرم»
می‌شد. در بیلد ۲۱ تلاش شد TWRP خودش را با
`execl("/system/bin/recovery", "recovery", "--fastboot")` دوباره اجرا
کند، ولی این کار هنگ می‌کرد: باینری تازه در همان فرایند و با همان
دستگاه‌های DRM/USB و ورودی بازشده بالا می‌آمد.

از بیلد ۲۳ مسیر درست همان مسیر بوت واقعی است:

1. `rebootfastboot.sh` خودش BCB را در `/dev/block/by-name/misc` می‌نویسد
   (`command[32]` و `status[32]` صفر، سپس `boot-recovery` و
   `recovery\n--fastboot`) و شاهد آن را در
   `/tmp/rebootfastboot.log` و پوشه‌های `twrp-diag` نگه می‌دارد.
2. `tw_reboot(rb_fastboot)` با `LINUX_REBOOT_CMD_RESTART2` و دلیل
   `recovery` سیستم را ریستارت می‌کند (دقیقاً مثل Reboot→Recovery)، پس
   کرنل و همهٔ فرایندها از نو بالا می‌آیند.
3. در بوت بعدی، `args::get_args()` فیلد `recovery` را از `misc` می‌خواند،
   توکن `--fastboot` را اضافه می‌کند و fastbootd به‌صورت یک فرایند تازه
   اجرا می‌شود.
4. پچ ۰۰۱۸ لازم است چون `get_misc_blk_device()` از `ReadDefaultFstab()`
   استفاده می‌کند و fstab با فرمت TWRP را نمی‌فهمد (`failed to read
   default fstab`)؛ حالا در صورت شکست به `/dev/block/by-name/misc`
   برمی‌گردد.

**fastbootd:** خودِ fastbootd هم فایل `/etc/recovery.fstab` را با
`fs_mgr` می‌خواند و خطای
(`ReadDefaultFstab(): failed to find device default fstab`) را ثبت می‌کند.
این خطا غیرمرگبار است: ورود/خروج، `fastboot devices` و `fastboot getvar all`
کار می‌کنند و پارتیشن‌های منطقی `super` **دیده می‌شوند** — `getvar all`
`system`، `system_ext`، `product`، `vendor`، `odm`، `vendor_dlkm`،
`odm_dlkm` و `system_dlkm` را با `is-logical:…:yes` فهرست می‌کند، به‌همراه
`partition-size:super:…`، `is-userspace: yes` و `slot-count: 0`.

تنها **فلش‌کردن** آن‌ها محدود است: متادیتای `super` این پارتیشن‌ها را
read-only علامت می‌زند (همان فلَگی که `fsflags=ro` را در `recovery.fstab`
الزامی می‌کند)، پس `fastboot flash` مسیر مطمئنی نیست؛ برای فلش آن‌ها از
`Install Image` خود TWRP استفاده کنید.

**دمای CPU** (پچ ۰۰۱۶): TWRP به‌طور پیش‌فرض `/sys/class/thermal/thermal_zone0/temp`
را می‌خواند؛ در این گوشی zone0 همان `mtk-master-charger` است و همیشه ۰
برمی‌گرداند. پچ بین همهٔ `thermal_zone*` دنبال `type` برابر `mtktscpu`
(و بعد `mtkcput`/`cpu`/هر چیزی که `cpu` دارد) می‌گردد و مسیر درست را
برمی‌گرداند.

**محدودیت واقعی دما:** کرنل ریکاوریِ استوک یک بیلد کاهش‌یافته است و در
حالت ریکاوری فقط زون‌های شارژر و باتری (`thermal_zone0..7`) را ثبت
می‌کند؛ زون CPU (همان `mtktscpu`) اصلاً وجود ندارد. شاهدش `diag.txt`
بیلد ۲۱ است: فقط `mtk-master-charger`, `mtk-slave-charger`, `mtk-gauge`
و `battery` دیده می‌شوند. پس در ریکاوری دمای SoC قابل خواندن نیست. پچ
در این حالت به زون باتری (`battery`/`mtktsbattery`/`mtk-gauge`) برمی‌گردد
تا عدد ثابت ۰ نمانَد؛ عددی که می‌بینید **دمای باتری** است، نه CPU، و
همین در README صادقانه ذکر شده است.

**ویبره** (پچ ۰۰۱۷): درایور `regulator-vibrator` موتور را به‌صورت یک LED
با `brightness` تا `max_brightness` (۲۵۵) معرفی می‌کند و بعد از probe با
`brightness=255` روشن می‌ماند. تریگر `transient` هم روی این دستگاه
**برعکس** کار می‌کند: `activate=1` موتور را به مدت `duration` میلی‌ثانیه
**خاموش** می‌کند و بعد دوباره روشن می‌گذارد؛ به همین دلیل در بیلد ۲۱
ویبره همیشه روشن بود و با هر لمس یک ثانیه قطع می‌شد.

از بیلد ۲۳ تریگر و `activate` کنار گذاشته شده‌اند:

- `init.recovery.mt6768.rc` در `on fs` و `on boot` مقدار
  `trigger=none` و `brightness=0` را می‌نویسد، پس موتور از ابتدا خاموش
  است.
- `vibrate()` مستقیماً `brightness=max_brightness` می‌نویسد و پس از
  `timeout_ms` (در یک ترد جداگانه، بدون بلاک‌کردن ورودی) `brightness=0`
  را برمی‌گرداند؛ پالس‌های هم‌پوشان با یک شمارنده مدیریت می‌شوند.

**Dalvik / ART Cache** (پچ ۰۰۱۵): تابع `Wipe_Dalvik_Cache()` با شکست
مانت `/data` کل عملیات را `false` برمی‌گرداند و فقط پیام کلی
«Failed to wipe dalvik» می‌داد. حالا ابتدا مسیرهای `/cache/recovery/…`
پاک می‌شوند و اگر `/data` مانت نشود، پیام دقیق «Unable to mount /data»
نمایش داده می‌شود و بقیهٔ عملیات Wipe ادامه پیدا می‌کند. خودِ
`dalvik-cache` داخل `/data` رمزنگاری‌شده است و تا وقتی ریکاوری نمی‌تواند
`/data` را باز کند (بخش ۹) قابل پاک‌کردن نیست؛ پاک‌کردن کامل آن فقط از
داخل اندروید (با root) یا پس از فعال‌شدن رمزگشایی ممکن است.

### ۸.۶ حافظهٔ داخلی و MicroSD

- MicroSD روی `/external_sd` مانت می‌شود و با exFAT، vfat و ext4 کار
  می‌کند؛ TWRP هنگام مانت خودش فایل‌سیستم را تشخیص می‌دهد.
- `/sdcard` به `/data/media/0` نگاشت می‌شود
  (`RECOVERY_SDCARD_ON_DATA := true`) و فقط وقتی `/data` مانت شده باشد
  در دسترس است. بکاپ‌ها را روی MicroSD بگذارید.

### ۸.۷ ابزارهای همراه

`fastbootd`, `repacktools`, `lptools`, `resetprop`/`libresetprop`,
`ntfs-3g` و `TW_EXCLUDE_TWRPAPP` در `BoardConfig.mk` فعال/غیرفعال
شده‌اند. APEX loader عمداً حذف شده است، چون روی کرنل ۶.۶ این دستگاه با
خطای `Value too large for defined data type` شکست می‌خورد و
`twrp.apex.loaded=false` تولید می‌کرد؛ هیچ‌چیز در این ریکاوری به
کتابخانه‌های APEX نیاز ندارد.

### ۸.۸ لاگ تشخیصی

سرویس `twrpdiag` (oneshot، از `init.recovery.mt6768.rc`) اسکریپت
`/sbin/twrp-diag.sh` را اجرا می‌کند. حدود ۴۵ ثانیه پس از بوت، این
فایل‌ها در اولین مقصد قابل نوشتن ذخیره می‌شوند:

| مسیر | توضیح |
|---|---|
| `/sdcard/twrp-diag/` | فقط اگر `/data` مانت شده باشد |
| `/external_sd/twrp-diag/` | MicroSD (پایدارترین) |
| `/cache/twrp-diag/` | پارتیشن cache |
| `/metadata/twrp-diag/` | `md_udc`، بدون رمز و پایدار |
| `/tmp/twrp-diag/` | فقط همین نشست |

فایل‌های مهم:

- `diag.txt` — dmesg، ماژول‌های لودشده، دستگاه‌های ورودی/i2c، مانت‌ها،
  وضعیت TEE و رمزگشایی، همهٔ زون‌های حرارتی، وضعیت ویبره (تریگر فعال و
  `brightness`، `duration`/`activate`/`state` برای مقایسه)، تنظیمات
  هپتیک/دمای TWRP (شامل این‌که فایل `.twrps` از کجا لود و در کجا ذخیره
  شده)، و ۱۲۸ بایت اول `misc`/`boot_para`/`para`
- `recovery.log` — لاگ خود TWRP
- `last_kmsg.txt` — لاگ کرنل نشست قبل (برای بررسی ریبوت)
- `rebootrecovery.log` — شاهد نوشتن BCB برای Reboot→Recovery
- `rebootfastboot.log` — شاهد نوشتن BCB برای Reboot→Fastboot
- `decrypt.log`, `fstab_crypto.log` — جزئیات تلاش رمزگشایی
- `SAVED-TO.txt` — فهرست مقاصدی که فایل‌ها در آن‌ها ذخیره شده‌اند

برای ارسال، معمولاً همان `diag.txt` کافی است؛ اگر خالی نبود
`recovery.log` هم مفید است.

### ۸.۹) نقش USB و USB-OTG

ریکاوری استوک در `on fs && property:ro.debuggable=0` مقدار `cmode=2`
(host) را مینویسد. بیلد ۳۱ یک بیلد `eng` است، پس آن قانون اجرا نمیشود.
در عوض، وقتی بوتلودر پارامتر `usb_notify_layer.usb_restrict=1` را در
cmdline میآورد (روی برخی SM-A145P و همینطور SM-A145R دیده شده)،
`init.recovery.mt6768.rc` اسکریپت `usb_restrict.sh` را اجرا میکند که
`cmode=3` (اجبار حالت device) مینویسد. این همان چیزی است که adb/MTP را
روی آن دستگاهها زنده نگه میدارد، ولی حالت host و خروجی ۵ ولت VBUS را هم
خاموش میکند، بنابراین ماوس یا کیبورد USB-OTG روشن نمیشود (ایشو #۷).

**بیلد ۳۶ و بعد از آن خودکار عمل میکنند.** `usb_role_watch.sh` (که
`init.recovery.mt6768.rc` در هر بوت اجرا میکند) مقدار `vbus_switch` کنترلر
Type-C را میخواند. این گره به `usb_notify_layer.usb_restrict=1` وابسته
نیست. با گذار `0 → 1` (وصلشدن آداپتور OTG) مقدار `cmode=2` را مینویسد،
یک لبهٔ تازهٔ VBUS (`0` سپس `1`) میسازد تا دستگاهِ از قبل روشن دوباره
اتصال را اعلام کند، یک ثانیه صبر می‌کند و اسکن SCSI را شروع می‌کند. بیلد ۳۷
این اسکن را در یک کارگر پس‌زمینهٔ زمان‌دار (حداکثر ۴ تلاش، هر بار ۳ ثانیه)
انجام می‌دهد تا دستگاهِ کند یا خراب حلقهٔ پایش را بلوکه نکند یا خط لاگ را
عقب نیندازد. بعد از هر سوییچ، watcher مقدار `vbus_switch` را دوباره
می‌خواند و اگر کابل در این فاصله عوض شده باشد نقش را اصلاح می‌کند. با گذار
`1 → 0` (جدا‌شدن آداپتور) مقدار `cmode=3` را می‌نویسد، ولی فقط اگر حالت
فعلی host باشد، تا adb و MTP برگردند. چون فقط روی گذارها عمل می‌کند، با
تغییر دستی تا وقتی کابل عوض نشود مقابله نمی‌کند. سرویس فقط وقتی
`usb_restrict=1` است اجرا می‌شود؛ روی بقیهٔ دستگاه‌ها سوییچ خود کرنل دست
نخورده می‌ماند.

دکمهٔ **USB Role (OTG/ADB)** در ادامه بهعنوان کنترل دستی و جایگزین در
صورتی که تشخیص خودکار عمل نکند نگه داشته شده است.

درخت فعلی دکمهٔ **USB Role (OTG/ADB)** را به صفحهٔ **Mount** اضافه می‌کند
(در جای دکمهٔ *Mount USB Storage* که این دستگاه از آن پشتیبانی نمی‌کند).
این دکمه یک زیرصفحه باز می‌کند با:

- **USB Host (OTG)** — مقدار `cmode=2` را در درایور MUSB می‌نویسد و سپس
  تقویت‌کنندهٔ واقعی ۵ ولت را روشن می‌کند (پایین‌تر توضیح داده شده). فلش،
  ماوس، کیبورد یا آداپتور USB-OTG کار می‌کند. در این حالت adb/MTP قطع
  می‌شوند.
- **USB Device (ADB)** — تقویت‌کننده را خاموش می‌کند، `cmode=3` می‌نویسد و
  adb/MTP را برمی‌گرداند.

هر دو دکمه `/system/bin/usb_role.sh` را صدا می‌زنند، پس رفتارشان دقیقاً مثل
دستور دستی زیر است. (`usb_role.sh auto` هم وجود دارد، ولی دکمهٔ اختصاصی در
رابط گرافیکی ندارد.) این تغییر موقتی است: `usb_restrict.sh` در هر بوت دوباره
حالت device را تحمیل می‌کند.

چرا دو نوشتن لازم است: `cmode` فقط نقش MUSB را عوض می‌کند. گرهٔ MUSB روی این
برد `vbus-supply` ندارد (کرنل لاگ می‌کند
`supply vbus not found, using dummy regulator`)، بنابراین `cmode=2` کنترلر
host را روشن می‌کند ولی پورت را برق نمی‌دهد. تقویت واقعی، رگولاتور
`usb-otg-vbus` شارژر است (روی این برد UPM6910) که درایور `extcon-mtk-usb`
مالک آن است و آن را به‌صورت
`/sys/devices/platform/extcon_usb/vbus_switch` نمایش می‌دهد. این گره حتی با
`usb_notify_layer.usb_restrict=1` هم کار می‌کند؛ پس `usb_role.sh host` بعد
از تغییر نقش، مقدار `1` را در آن می‌نویسد.

حافظهٔ USB بعد از آن به‌صورت `/dev/block/sda` ظاهر می‌شود. درخت این موارد را
هم دارد:

- `system/etc/twrp.flags` با خط
  `/usb_otg auto /dev/block/sda1 /dev/block/sda`، تا فلش به‌عنوان
  **USB-OTG** در **Mount** و **Install → Select Storage** فهرست شود
  (فایل‌سیستم با blkid تشخیص داده می‌شود: vfat، exFAT، NTFS، ext4 و …).
  `sda1` حالت معمولِ پارتیشن‌بندی‌شده و `sda` جایگزین فلش بدون پارتیشن است.
- `init.recovery.mt6768.rc` تمیز شده است: خطوط استوک
  `symlink /dev/block/sda /dev/block/mmcblk0boot0` (و sdb) حذف شده‌اند. آن
  خطوط فقط نام پیوند برای `mmcblk0boot0/1` می‌ساختند، روی این eMMC با خطای
  `File exists` شکست می‌خوردند و ربطی به دیسک USB با نام `sda` ندارند.
  پیوندهای `preloader_a/b` هنوز مستقیماً به نواحی boot اشاره می‌کنند.

روش استفاده در بیلد ۳۶ به بعد: فلش را وصل کنید و منتظر شناسایی بمانید.
TWRP خودکار به حالت host می‌رود و ورودی **USB-OTG** ظاهر می‌شود؛ اگر حجم
هنوز ۰ MB بود **Refresh Sizes** را لمس کنید. سپس تیک **USB-OTG** را بزنید
تا مانت شود؛ همین حافظه در **Install → Select Storage** هم برای Install یا
Backup قابل انتخاب است. در بیلد ۳۵ و قبل‌تر، یا اگر تشخیص خودکار عمل نکرد،
اول **Mount → USB Role (OTG/ADB) → USB Host (OTG)** را بزنید. این مورد در
بیلد ۳۵ (دستی) و بیلد ۳۶ (خودکار) تأیید شد: فلش ۱۵.۹ گیگابایتی FAT32
به‌صورت `sda`/`sda1` ظاهر شد، روی `/usb_otg` با دسترسی خواندن/نوشتن مانت
شد و در **Install → Select Storage** با نام USB-OTG فهرست شد.

اگر `dmesg` خط `device descriptor read/64, error -71` یا
`unable to enumerate USB device` را نشان می‌دهد، جابه‌جایی نقش انجام شده
ولی فلش، آداپتور یا کابل شناسایی نشده است. فلش سالم و یک آداپتور/کابل OTG
دیگر را امتحان کنید؛ این مشکل مربوط به منطق نقش TWRP نیست.
در تست، تعویض آداپتور معیوب این خطوط را برطرف کرد و فلش خوانده شد.

راه‌حل‌های قبلی هم هنوز کار می‌کنند:

- از `adb shell twrp <command>` استفاده کنید — CLI مربوط به `twrp` حتی
  بدون تاچ هم کار میکند؛
- از Terminal داخل TWRP (بیلد ۳۲ به بعد) دستور
  `/system/bin/usb_role.sh host` (یا `auto`) را اجرا کنید و سپس دستگاه OTG
  را وصل کنید. با `/system/bin/usb_role.sh device` دوباره adb برمیگردد.
  در بیلدهای قدیمیتر فقط `cmode` وجود داشت و پورت برق نمی‌گرفت؛ همان کار
  را می‌شود با
  `echo 2 > /sys/class/udc/musb-hdrc/device/cmode` به‌همراه
  `echo 1 > /sys/devices/platform/extcon_usb/vbus_switch` انجام داد. بعد از
  آن `/proc/partitions` و `dmesg` را بررسی کنید.

---

## ۹) محدودیت رمزگشایی `/data`

اندروید ۱۵ سامسونگ برای `/data` هم **FBE v2** و هم **رمزنگاری متادیتا**
(`dm-default-key`) دارد: کل بلوک‌های خام `userdata` با کلیدی رمز شده‌اند
که در `/metadata` (`md_udc`, p29) نگه‌داری می‌شود. برای بازکردن آن باید
پشتهٔ امنیتی سامسونگ (TEEGRIS، KeyMint، gatekeeper) بالا بیاید.

درخت این پشته را همراه دارد و تلاش می‌کند آن را از پارتیشن `recovery`
اجرا کند:

- `decrypt/langsdorff_decrypt.cpp` — بازکردن KeyMint و ساخت
  `dm-default-key` روی `userdata`
- `decrypt/gk_verify.cpp` — تأیید رمز با gatekeeper هیدل ۱.۰
- `recovery/root/system/bin/decrypt.sh`, `decrypt_stack.sh`,
  `fstab_crypto.sh`, `data_release.sh`
- `recovery/root/system/tee/` — کتابخانه‌ها و باینری‌های TEE

اما شواهد لاگ‌ها نشان می‌دهد **بوت‌لودر در حالت ریکاوری عمداً TEE را
بالا نمی‌آورد**:

```
BOOTPROF: ... lk=6183, tfa=0, sec_os=0, gz=0
log_store: bootmode: 0x2
[rpmb] Recovery or Charging boot. Do not run TEEgris RPMB
TZDEV ERR tz_iwsock_connect(624): Failed to connect socket root_task, error=-111
```

یعنی `tfa=0` و `sec_os=0` و پیام صریح «در بوت ریکاوری TEEGRIS را اجرا
نکن». نتیجه این است که KeyMint/gatekeeper در دسترس نیستند و هیچ
تغییری در کرنل یا رم‌دیسک نمی‌تواند این را جبران کند؛ محدودیت در
پارتیشن `lk` (بوت‌لودر) است.

پیامدها:

- TWRP نمی‌تواند `/data` رمزنگاری‌شده را باز کند؛ `/sdcard` هم در
  دسترس نیست.
- برای بکاپ از **MicroSD** (`/external_sd`) یا USB-OTG استفاده کنید. روی
  دستگاه‌هایی که `usb_restrict=1` دارند، بیلد ۳۶ به بعد با وصل‌شدن آداپتور،
  پورت OTG را خودکار تغذیه می‌کند؛ دکمهٔ **Mount → USB Role (OTG/ADB) → USB Host (OTG)** جایگزین دستی است (بخش ۸.۹).
- بکاپ دیگر `/data` را از پیش انتخاب نمی‌کند (پچ ۰۰۱۹)، پس بکاپ بقیهٔ
  پارتیشن‌ها با شکست mount شدن `/data` خراب نمی‌شود (ایشو #۵).
- تنظیمات خود TWRP (منطقهٔ زمانی، هپتیک، زمان خاموشی صفحه، پوشهٔ TWRP) در
  `/cache/recovery/.twrps` نوشته می‌شوند نه `/data/recovery/`
  (پچ ۰۰۲۰)، چون `/data` اینجا هیچ‌وقت رمزگشایی نمی‌شود. `/cache` یک
  پارتیشن واقعی ext4 است و هنگام بوت با rw مانت می‌شود؛ `/metadata` را
  نمی‌توان استفاده کرد چون برای کلید رمزنگاری متادیتا فقط‌خواندنی مانت
  می‌شود.
- اگر داده‌ها مهم نیستند، `Format Data` بزنید تا `/data` با کلید تازه
  قابل استفاده شود.
- تنها مسیر فنی ممکن برای رمزگشایی، اجرای TWRP از پارتیشن `boot` در
  بوت عادی است (که TEE بالا می‌آید) یا تغییر `lk`؛ هیچ‌کدام در این
  نسخه انجام نشده و ریسک خودشان را دارند.

---

## ۱۰) عیب‌یابی

| نشانه | علت احتمالی | کار |
|---|---|---|
| لوگوی سامسونگ و ریبوت | `vbmeta` استوک | بخش ۷.۲ |
| صفحه سیاه ولی `adb devices` جواب می‌دهد | روشنایی/پنل یا ماژول | `diag.txt` و `TW_BRIGHTNESS_PATH` را بررسی کنید |
| تاچ کار نمی کند | پنل/تاچ نسخهٔ دیگر | `diag.txt` و جایگزینی ماژول‌های همان فریمور |
| پنل آفترمارکت HX83112F: `ID = 0, 0, 0` و `probe of spi2.0 failed with error -9` | ترتیب تأمین ولتاژ/ریست پنل (VCCD/VCCA/VSP/VSN یا TP_RST) با استوک فرق دارد؛ فایلهای فریمور موجودند | `diag.txt` را بگیرید؛ `regulator_summary` و نتیجهٔ rebind کردن `spi2.0` را هم جمعآوری کنید (ایشو #۷) |
| `Reboot → Recovery` بدون لوگو و سریع | BCB نوشته نشده | `misc` را در `diag.txt` ببینید؛ نسخهٔ دارای پچ ۰۰۱۳ را فلش کنید |
| `Reboot → Fastboot` باز TWRP را بالا می‌آورد یا هنگ می‌کند | init نمی‌تواند BCB بنویسد | پچ‌های ۰۰۱۴ و ۰۰۱۸؛ `rebootfastboot.log` را ببینید |
| دمای CPU همیشه ۰ | خواندن `thermal_zone0` (شارژر) | پچ ۰۰۱۶؛ `diag.txt` را ببینید |
| دمای نمایش‌داده‌شده پایین‌تر از دمای واقعی SoC است | کرنل ریکاوری زون CPU ندارد | طبیعی است؛ عدد، دمای باتری است (بخش ۸.۵) |
| ویبره همیشه روشن است یا با لمس قطع می‌شود | تریگر `transient` معکوس | پچ ۰۰۱۷؛ `trigger`/`brightness` را در `diag.txt` ببینید |
| ویبره در ریکاوری کار نمی‌کند | `brightness`/`max_brightness` | پچ ۰۰۱۷؛ مقدار `brightness` را در `diag.txt` ببینید |
| Dalvik پاک نمی‌شود یا «Failed to wipe dalvik» | `/data` مانت نمی‌شود | پچ ۰۰۱۵؛ `dalvik-cache` داخل `/data` رمزنگاری‌شده بدون رمزگشایی در دسترس نیست |
| `/data` مانت نمی‌شود | رمزنگاری متادیتا | طبیعی است؛ بخش ۹ |
| بکاپ روی `/data` شکست می‌خورد و تصاویر نوشته‌شده را پاک می‌کند | `/data` از پیش انتخاب شده بود | تیک `Data` را بردارید، یا از بیلدی با پچ ۰۰۱۹ استفاده کنید (ایشو #۵) |
| تنظیمات TWRP (منطقهٔ زمانی، هپتیک، …) هر ریبوت ریست می‌شود | فایل `.twrps` نوشته نمی‌شد: `/data` رمزگشایی نمی‌شود و `/metadata` فقط‌خواندنی مانت است | از بیلدی با پچ ۰۰۲۰ استفاده کنید؛ تنظیمات در `/cache/recovery/.twrps` ذخیره می‌شوند |
| «Unable to wipe System» یا بی‌اثر بودن Wipe روی `system` | بیلد قبل از رمپ نوشتنی پچ ۰۰۰۸؛ erofs هم `mkfs` ندارد | آخرین بیلد را فلش کنید؛ بخش ۸.۱ توضیح می‌دهد Wipe روی `super` چه می‌کند |
| خطای سرخ «Failed to mount '/system_root'» پس از Wipe یک پارتیشن `super` | Wipe سوپربلاک erofs را پاک کرده، پس پارتیشن فایل‌سیستم ندارد | طبیعی است؛ ایمیج فلش کنید، یا از بیلدی با پچ ۰۰۲۱ استفاده کنید تا فقط در لاگ بیاید (بخش ۸.۱) |
| زیپ‌ها بیلد/اثر انگشت اشتباه می‌بینند | شناسهٔ رم‌دیسک هارد‌کد شده بود | بخش ۱۲ / ایشو #۴؛ حالا TWRP آن را از سیستم می‌خواند |
| `/sec_efs` وجود ندارد | `init.recovery.samsung.rc` هیچ‌وقت import نمی‌شد | بخش ۱۲ / ایشو #۲ |
| پارتیشن منطقی در Wipe نیست | `wipeingui` یا پچ ۰۰۱۲ | نسخهٔ بیلد ۲۰ به بعد را فلش کنید |
| `E:Unhandled flag: 'inlinecrypt'` | توکن ناشناخته در fstab | `inlinecrypt` را به `/data` اضافه نکنید |
| Odin روی `FAIL` می‌ماند | KG/RMM یا `vbmeta`/مدل اشتباه | بخش ۷.۱ |
| ماوس/کیبورد USB-OTG در TWRP روشن نمی‌شود | `usb_restrict=1` باعث می‌شود `usb_restrict.sh` حالت `cmode=3` (device) را تحمیل کند و host و VBUS ۵ ولت خاموش باشد | بیلد ۳۶ به بعد با وصل‌شدن آداپتور Type-C خودکار سوییچ می‌کند؛ اگر نشد از **Mount → USB Role (OTG/ADB) → USB Host (OTG)** یا `/system/bin/usb_role.sh host` استفاده کنید (ایشو #۷، بخش ۸.۹) |

اگر TWRP بالا می‌آید ولی مشکلی هست، اول `diag.txt` را از MicroSD
بردارید؛ تقریباً همهٔ سؤال‌های «چرا» در همان یک فایل جواب دارند.

---

## ۱۱) فهرست پچ‌ها

پچ‌ها روی `bootable/recovery` (شاخهٔ `android-12.1`) اعمال می‌شوند.
شماره‌های ۰۰۰۴ و ۰۰۰۶ حذف شده‌اند؛ محتوایشان در پچ‌های بعدی ادغام شد.

| پچ | موضوع |
|---|---|
| `0001-decrypt-through-ce-unlock` | هدایت رمز به `decrypt_user.sh` و پشتهٔ TEE به‌جای keymaster 4 HIDL |
| `0002-super-partition-size` | نمایش اندازهٔ واقعی `/super` در صفحهٔ بکاپ |
| `0003-data-on-decrypted-mapper` | مانت `/data` روی `/dev/block/mapper/userdata` پس از رمزگشایی |
| `0005-format-data-raw-partition` | آزادکردن `dm-default-key` پیش از فرمت `/data` |
| `0007-storage-path-after-late-data-mount` | اصلاح `/sdcard` وقتی `/data` دیر مانت می‌شود |
| `0008-flash-image-to-logical-partitions` | تغییر اندازه و رمپ نوشتنی پارتیشن‌های منطقی، فلش ایمیج خام/sparse، Wipe روی erofs |
| `0009-wait-for-decrypt-during-splash` | صبر برای `decrypt.sh` در اسپلش و تنظیم وضعیت رمز |
| `0010-fscrypt-policies-through-decrypt-refs` | نگاشت policyهای fscrypt v2 در backup/restore |
| `0011-remount-data-under-stale-sdcard-bind` | رفع bind کهنهٔ `/sdcard` روی `/data` |
| `0012-keep-logical-wipe-flags` | احترام به `wipeingui` برای پارتیشن‌های `super` |
| `0013-direct-reboot-recovery` | `LINUX_REBOOT_CMD_RESTART2` مستقیم برای Reboot→Recovery |
| `0014-direct-fastboot-restart` | BCB `--fastboot` + `RESTART2("recovery")` برای Reboot→Fastboot |
| `0015-dalvik-without-data` | پاک‌کردن Dalvik بدون شکست وقتی `/data` مانت نیست |
| `0016-autodetect-cpu-temp-zone` | پیدا کردن زون CPU با `type` و fallback به زون باتری |
| `0017-enable-leds-vibrator-trigger` | درایو ویبره فقط با `brightness` و ریست تریگر |
| `0018-bootloader-message-misc-fallback` | fallback خواندن/نوشتن BCB به `/dev/block/by-name/misc` |
| `0019-do-not-preselect-data` | بکاپ دیگر `/data` را در دستگاه‌های dynamic partition از پیش انتخاب نمی‌کند |
| `0020-persist-settings-in-cache` | ذخیرهٔ `.twrps` در `/cache/recovery/` وقتی `/data` رمزگشایی نمی‌شود |
| `0021-quiet-super-mount-failures` | نگه‌داشتن پیام «failed to mount» پارتیشن `super` در لاگ به‌جای خطای سرخ رابط گرافیکی |
| `0022-usb-otg-gui-toggle` | دکمهٔ USB Role (OTG/ADB) در صفحهٔ Mount و زیرصفحهٔ USB Host (OTG) / USB Device (ADB)، با پشتیبانی `usb_role.sh` |
| `0023-quiet-mounts-debug` | حذف چاپ دیباگ `matches was ...` از `mtdutils/mounts.c` |

---

## ۱۲) تغییرات

### تشخیص خودکار USB-OTG (بیلد ۳۶، تست‌شده)

- اسکریپت جدید `/system/bin/usb_role_watch.sh` و سرویس init با نام
  `usb-role-watch` وضعیت `vbus_switch` کنترلر Type-C را دنبال می‌کنند. با
  اتصال، MUSB به host (`cmode=2`) می‌رود، یک لبهٔ تازهٔ VBUS ساخته می‌شود و
  SCSI دوباره اسکن می‌شود؛ با جدا شدن، اگر حالت فعلی host باشد به `cmode=3`
  برمی‌گردد. دکمهٔ **USB Role (OTG/ADB)** بدون تغییر به‌عنوان کنترل دستی و
  جایگزین باقی مانده است.
- دلیل وجود این سرویس: وقتی `usb_restrict=1` باشد، تابع
  `reserve_state_check()` در `usb_notify.c` قبل از پاک‌کردن
  `booting_delay_sec` برمی‌گردد، بنابراین کرنل خودش رویداد host را تحویل
  نمی‌دهد.
- `twrp-diag.sh` حالا `/tmp/usb_role_watch.log` را هم ذخیره می‌کند.
- بیلد ۳۶ روی گوشی فلش و تأیید شد: فلش OTG بدون زدن دکمه خودکار مانت شد؛
  در `twrp-diag` گذار `cmode 3 → 2` و `vbus_switch 0 → 1` پیش از شناسایی
  دیده می‌شود.

### مقاوم‌سازی watcher USB-OTG (بیلد ۳۷، تست‌شده)

- اسکن SCSI حالا در یک کارگر پس‌زمینه (`timeout 3`، حداکثر چهار تلاش و
  فقط یک کارگر همزمان) اجرا می‌شود تا دستگاهِ گیرکرده در شناسایی نه حلقهٔ
  پایش `vbus` را بلوکه کند و نه خط لاگ `host:` را عقب بیندازد.
- بعد از هر سوییچ، watcher مقدار `vbus_switch` را دوباره می‌خواند و اگر
  کابل در آن فاصله عوض شده باشد نقش مخالف را اعمال می‌کند، تا قطع/وصل سریع
  باعث نماندن در حالت host بدون دستگاه نشود.
- سرویس حالا فقط وقتی `usb_restrict=1` است کار می‌کند و روی بقیهٔ دستگاه‌ها
  سوییچ خود کرنل را تنها می‌گذارد.
- اقدام‌ها در `/dev/kmsg` هم نوشته می‌شوند و `twrp-diag.sh` عبارت
  `usb_role_watch` را در بخش dmesg می‌گیرد، بنابراین تغییرات نقش همیشه در
  گزارش می‌مانند.
- بیلد ۳۷ فلش و تست شد: با آداپتور سالم حافظهٔ OTG خوانده شد. آداپتور معیوب
  قبل از تعویض خط `error -71` میداد و هیچ `sda` ساخته نمیشد، که تأیید میکند
  مشکل شناسایی قبلی سمت سختافزار بوده است.

### سوییچ USB-OTG، حافظهٔ OTG و لاگ‌های تمیزتر (بیلد ۳۵، تست‌شده)

- پچ `0022-usb-otg-gui-toggle` دکمهٔ **USB Role (OTG/ADB)** را به صفحهٔ
  Mount و یک زیرصفحه با دکمه‌های **USB Host (OTG)** و **USB Device (ADB)**
  اضافه می‌کند. هر دو `/system/bin/usb_role.sh` را صدا می‌زنند، بنابراین
  برای حالت host دیگر نیازی به ترمینال یا adb نیست. این تنظیم موقتی است و
  با هر ریبوت، `usb_restrict.sh` دوباره حالت device را برمی‌گرداند.
- `usb_role.sh host` حالا مقدار `1` را در
  `/sys/devices/platform/extcon_usb/vbus_switch` هم می‌نویسد و تقویت‌کنندهٔ
  ۵ ولت UPM6910 را روشن می‌کند. `usb_role.sh device` قبل از برگشت به حالت
  peripheral پورت را خاموش می‌کند. اسکریپت مسیر انتخاب‌شده، نتیجهٔ نوشتن،
  `cmode` نهایی و پارتیشن‌های `sd*` را در لاگ ثبت می‌کند و کمی برای
  شناسایی دستگاه صبر می‌کند.
- `system/etc/twrp.flags` ورودی `/usb_otg auto /dev/block/sda1
  /dev/block/sda` را فعال می‌کند، تا فلش OTG به‌عنوان **USB-OTG** در Mount
  و Install → Select Storage دیده شود. فایل‌سیستم `auto` باعث می‌شود TWRP
  با blkid آن را تشخیص دهد (vfat، exFAT، NTFS یا ext4).
- `init.recovery.mt6768.rc` دیگر خطوط پیوند استوک UFS را ندارد؛ آن‌ها روی
  این eMMC با خطای `File exists` شکست می‌خوردند.
- `twrp-diag.sh` حالا `vbus_switch`، منابع تغذیه، `/proc/partitions`،
  `/dev/block/sd*`، دستگاه‌های SCSI و خطوط dmesg مربوط به USB/ذخیره‌سازی
  را ثبت می‌کند.
- پچ `0023-quiet-mounts-debug` چاپ دیباگ
  `matches was N on <<...>>` را از `mtdutils/mounts.c` حذف می‌کند. باز
  کردن صفحهٔ Mount قبلاً صدها خط از این پیام را به `recovery.log` اضافه
  می‌کرد؛ حالا خطوط ناقص بی‌صدا رد می‌شوند.
- هر دو پچ به‌صورت خودکار توسط workflow CI اعمال می‌شوند. بیلد ۳۴ روی گوشی
  فلش شد و وجود دو دکمهٔ USB Role و اجرای عملیات host تأیید شد؛ بیلد ۳۵
  با یک فلش USB واقعی ۱۵.۹ گیگابایتی FAT32 فلش و تست شد. خروجی `twrp-diag`
  تأیید می‌کند که `cmode=2`، `vbus_switch=1` و `otg` online هستند،
  `sda`/`sda1` شناسایی شده‌اند، vfat با دسترسی خواندن/نوشتن روی `/usb_otg`
  مانت شده و فلش در **Install → Select Storage** با نام USB-OTG فهرست
  شده است. گرهٔ `booster` مربوط به host-notify همچنان `OFF` است، یعنی
  مسیر extcon به‌تنهایی کافی است.

### به‌روزرسانی درخت — `A145PXXSFDZK1` (بیلد ۳۳)

prebuiltها از `recovery.img` استوک فریمور نوامبر ۲۰۲۶ (`A145PXXSFDZK1`،
پچ امنیتی `2026-11-05`) دوباره استخراج شدند:

- `prebuilt/kernel` اکنون `6.6.118-android15-8-abA145PXXSFDZK1-4k` است
  (قبلاً `6.6.118-android15-8-abA145PXXUEDZJ2-4k`)، با ۱۴,۰۲۵,۷۲۵ بایت و MD5
  `582898d5bc3b62156c3e58b2f12f4e26`.
- هر ۱۹۸ ماژول از رم‌دیسک جدید استخراج شدند و vermagic جدید را دارند؛
  `modules.alias`، `modules.dep`، `modules.softdep` و فهرست ماژول‌ها تغییری
  نکرده‌اند. `touch_common_o22.ko` مثل قبل با
  `tools/patch_touch_bootmode.py` دوباره پچ شد.
- `prebuilt/dtb.img` و `prebuilt/dtbo.img` بایت‌به‌بایت با بیلد قبلی یکسان‌اند
  (MD5 بدون تغییر)، و `recovery.fstab`، `init.recovery.mt6768.rc` و
  `init.recovery.samsung.rc` استوک هم تغییری نکرده‌اند؛ پس نیازی به merge
  نبود.
- هدر بوت استوک اکنون برد `SRPVJ12A015` (قبلاً `SRPVJ12A014`) و سطح پچ
  `2026-11` (قبلاً `2026-10`) دارد؛ بنابراین `BoardConfig.mk` به‌روز شد.
- فرگمنت/توضیح fallback در `twrp_a14m.mk` اکنون `A145PXXSFDZK1` است.

بیلد ۳۳ اولین بیلد از `A145PXXSFDZK1` بود؛ روی گوشی فلش و تست شد. خروجی
`twrp-diag` تأیید کرد که بنر کرنل
`6.6.118-android15-8-abA145PXXSFDZK1-4k` و هر ۱۹۸ ماژول با vermagic جدید
لود می‌شوند، خطای نسخه/نماد ماژول وجود ندارد، تاچ Himax HX83112F
(`ID = 83, 11, 2F`، فریمور و رویدادهای لمسی) کار می‌کند، هر هشت
پارتیشن منطقی `super` به‌صورت erofs مانت می‌شوند و
`Reboot → Recovery` همراه با ذخیره/بازخوانی `.twrps` در
`/cache/recovery/` موفق است. رمزگشایی `/data` مثل قبل به‌خاطر بالا نیامدن
TEE در بوت‌لودر ممکن نیست.

### مستندات، تشخیص و سوییچ نقش USB (بیلد ۳۲)

- علائم پنل آفترمارکت HX83112F و محدودیت OTG ناشی از `usb_restrict=1`
  از ایشو #۷ مستند شدند (بخشهای ۸.۹ و ۱۰).
- اسکریپت `/system/bin/usb_role.sh device|host|auto` برای حالت host موقتی
  OTG اضافه شد، بدون اینکه پیشفرض امن بوت تغییر کند.
- `twrp-diag.sh` اکنون نقش USB، مقدار `usb_restrict`، وضعیت Type-C و
  نتیجهٔ تلاش rebind تاچ Himax را هم ثبت میکند تا نیازی به رفت و برگشت
  دوباره نباشد.
- محدودهٔ پچها در بخش ۴ اصلاح شد (۰۰۰۱ تا ۰۰۲۱).

### به‌روزرسانی درخت — `A145PXXUEDZJ2` (بیلد ۳۱)

prebuiltها از `recovery.img` استوک فریمور اکتبر ۲۰۲۶ (`A145PXXUEDZJ2`،
پچ امنیتی `2026-10-05`) دوباره استخراج شدند:

- `prebuilt/kernel` اکنون `6.6.118-android15-8-abA145PXXUEDZJ2-4k` است
  (قبلاً `6.6.92-...-A145PXXSDDZH1`)، با ۱۴,۰۲۵,۰۴۲ بایت و MD5
  `e4443063921c342441c04cb5ae4ee4ea`.
- هر ۱۹۸ ماژول از رم‌دیسک جدید استخراج شدند و vermagic جدید را دارند؛
  فهرست ماژول‌ها تغییری نکرده است. `touch_common_o22.ko` مثل قبل با
  `tools/patch_touch_bootmode.py` دوباره پچ شد.
- `prebuilt/dtb.img` و `prebuilt/dtbo.img` بایت‌به‌بایت با بیلد قبلی یکسان‌اند
  (MD5 بدون تغییر)، و `recovery.fstab` و `init.recovery.samsung.rc` استوک هم
  تغییری نکرده‌اند.
- هدر بوت استوک اکنون برد `SRPVJ12A014` (قبلاً `SRPVJ12A013`) و سطح پچ
  `2026-10` (قبلاً `2026-07`) دارد؛ بنابراین `BoardConfig.mk` به‌روز شد.
- فرگمنت/توضیح fallback در `twrp_a14m.mk` اکنون `A145PXXUEDZJ2` است.
- `tools/extract_from_recovery.sh` دیگر فایل‌های سفارشی
  `recovery/root/init.recovery*.rc` را بازنویسی نمی‌کند؛ نسخهٔ استوک را در
  `tools/stock_init.recovery*.rc` ذخیره می‌کند تا diff/merge شود.

درخت به‌روزشده بدون خطا بیلد می‌شود: اجرای ۳۱ خروجی ریلیز `build-31` را
ساخت (`recovery.img`، ۸۰,۷۴۰,۳۵۲ بایت، MD5
`611214f68090fea98a37b1108298efe0`) با برد `SRPVJ12A014`، سطح پچ `2026-10`،
کرنل `6.6.118-android15-8-abA145PXXUEDZJ2-4k` و هر ۱۹۸ ماژول جدید. بیلد ۳۱
روی گوشی‌ای با فریمور `A145PXXUEDZJ2` فلش شد و تست میدانی را پاس کرد: بوت،
نمایشگر، تاچ و ذخیره‌سازی همه درست کار می‌کنند و رمزگشایی `/data` هم دقیقاً
مثل بخش ۹ (محدودیت بوت‌لودر، نه رگرسیون) همچنان ناموفق می‌ماند.

### بیلد ۳۰ — `62856e9`

مواردی که هنگام تست بیلد ۲۹ روی گوشی پیدا شد (لاگ‌های `twrp-diag`):

- **خطای سرخ «Failed to mount '/system_root'» پس از Wipe یک پارتیشن منطقی.**
  Wipe عمداً سوپربلاک erofs را پاک می‌کند (بخش ۸.۱)، پس پارتیشن
  فایل‌سیستمی ندارد و هر مانت بعدی با `EINVAL` شکست می‌خورد. فلش‌کردن و
  بوت مشکلی نداشتند، اما TWRP خطای سرخ `fail_mount` را هنگام بوت و بعد از
  هر «Updating partition details» نشان می‌داد. پچ ۰۰۲۱ برای پارتیشن‌های
  `Is_Super` این پیام را فقط در `recovery.log` نگه می‌دارد و دیگر خطای سرخ
  رابط گرافیکی نمی‌دهد، چون این شکست قابل انتظار است و از طریق رابط
  گرافیکی چیزی برای درست‌کردن وجود ندارد. (`Install Image` همچنان کار
  می‌کند.)
- **لاگ تشخیصی حالا نشان می‌دهد `.twrps` کجا ذخیره می‌شود.** اسکریپت
  `twrp-diag.sh` مسیر `/cache/recovery/.twrps` (محل پچ ۰۰۲۰) و خطوط
  `InfoManager loading from …` / `InfoManager saving …` را از
  `recovery.log` گزارش می‌کند، پس پایداری تنظیمات فقط از روی `diag.txt`
  قابل بررسی است.

بیلد ۳۰ روی گوشی فلش شد و لاگ‌های جدید همه را تأیید می‌کنند:

- فایل تنظیمات پس از ریبوت دوباره خوانده می‌شود:
  `InfoManager loading from '/cache/recovery/.twrps'`؛
- Wipe روی `/system_root` دیگر خطای سرخ نمی‌دهد؛ در `recovery.log` فقط یک
  خط `Unable to mount '/system_root'` می‌ماند و عملیات با
  `operation_end - status=0` تمام می‌شود؛
- در `recovery.log` جدید هیچ خط `E:` و هیچ خطای رابط گرافیکی نیست.

### بیلد ۲۹ — `4d14983`

دو رفع اشکال که هنگام تست بیلد ۲۵ روی گوشی پیدا شد (لاگ‌های `twrp-diag`):

- **تنظیمات TWRP هنوز بعد از ریبوت ریست می‌شد.** پچ ۰۰۲۰ فایل `.twrps`
  را روی `/metadata/recovery/` می‌گذاشت، اما TWRP و vold مسیر `/metadata`
  را برای دایرکتوری کلید رمزنگاری متادیتا فقط‌خواندنی مانت می‌کنند
  (`/proc/mounts`: `md_udc /metadata ext4 ro`). نتیجه این بود که `mkdir`
  با `EROFS` شکست می‌خورد، `fopen` هم همین‌طور، و `InfoManager` مقدار
  منفی برمی‌گرداند ولی TWRP آن را نمی‌دید (در لاگ همچنان
  «Saved settings file values» چاپ می‌شد). حالا تنظیمات در
  `/cache/recovery/.twrps` ذخیره می‌شوند: `/cache` یک پارتیشن واقعی ext4
  است، هنگام بوت با rw مانت می‌شود (TWRP از قبل
  `/cache/recovery/.version` را همان‌جا می‌نویسد) و بعد از ریبوت باقی
  می‌ماند. پچ ۰۰۲۰ حالا در صورت شکست، خطای واقعی لاگ می‌کند.
- **پاک‌کردن/فلش پارتیشن‌های `super` شکست می‌خورد.** دو علت جدا:
  متادیتای `super` سامسونگ همهٔ پارتیشن‌های منطقی را فقط‌خواندنی علامت
  زده (`liblp attr=0x1`)، پس نود `dm` فقط‌خواندنی است و `mkfs`/`dd` با
  `EACCES` شکست می‌خورند؛ و هر هشت پارتیشن **erofs** هستند که TWRP
  نمی‌تواند فرمت کند (در رم‌دیسک ریکاوری `mkfs.erofs` وجود ندارد).
  پچ ۰۰۰۸ حالا قبل از Wipe نود `dm` را آنمانت و از طریق liblp نوشتنی
  رمپ می‌کند، و یک مسیر Wipe برای erofs اضافه می‌کند که سوپربلاک را صفر
  می‌کند تا پارتیشن خالی و آمادهٔ `Install Image` شود. تغییر فایل‌سیستم
  به ext4/f2fs (Advanced Wipe → Repair or Change File System) هم کار
  می‌کند. `Install Image` از قبل همین رمپ نوشتنی را انجام می‌داد؛ حالا
  هر دو مسیر از یک تابع مشترک استفاده می‌کنند.

### بیلد ۲۵ — `c5d3cee`

رفع چهار ایشوی گزارش‌شده توسط Doorriiaann (ایشوهای #۲ تا #۵ در گیت‌هاب):

- **#۲ — فایل `init.recovery.samsung.rc` هیچ‌وقت import نمی‌شد.** فایل
  `init.rc` توو TWRP فقط `/init.recovery.${ro.hardware}.rc` را import
  می‌کند، پس فایلی که `/efs` و `/sec_efs` را می‌سازد کد مرده بود.
  حالا `init.recovery.mt6768.rc` آن را صریحاً import می‌کند
  (`import /init.recovery.samsung.rc`).
- **#۳ — fastbootd پارتیشن‌های منطقی را می‌بیند.** بخش ۸.۵ اصلاح شد:
  `fastboot getvar all` هر هشت پارتیشن `super` را با `is-logical:…:yes`
  فهرست می‌کند؛ فقط *فلش‌کردن* آن‌ها به‌خاطر متادیتای read-only
  `super` محدود است.
- **#۴ — اثر انگشت و توضیح بیلد به A145PXXSDDZH1 هارد‌کد شده بود.**
  حالا TWRP مقادیر واقعی `ro.build.fingerprint`، `ro.build.description`
  و `ro.build.version.*` را از سیستم نصب‌شده می‌خواند
  (`TW_OVERRIDE_SYSTEM_PROPS` در `BoardConfig.mk`)؛ مقادیر
  `twrp_a14m.mk` فقط به‌عنوان fallback برای وقتی که `/system` خوانده
  نمی‌شود نگه داشته شده‌اند.
- **#۵ — بکاپ، Data را از پیش انتخاب می‌کرد و شکست آن تصاویر نوشته‌شده را
  پاک می‌کرد.** پچ جدید ۰۰۱۹ جلوی انتخاب پیش‌فرض `/data` را در
  دستگاه‌های dynamic partition می‌گیرد (`tw_backup_list` حالا خالی است)؛
  `/data` همچنان `backup=1` را در fstab دارد تا روی فریمور
  رمزنگاری‌نشده قابل بکاپ باشد.

تنظیمات TWRP دیگر با هر ریبوت ریست نمی‌شود:

- **علت گم‌شدن تنظیمات این بود که `/data` رمزگشایی نمی‌شود.** TWRP مقدار
  `tw_settings_path` را فقط بعد از رمزگشایی موفق `/data` تنظیم می‌کند
  (`/data/recovery/`)؛ پس روی این گوشی مقدارش خالی می‌ماند و فایل `.twrps`
  با نام نسبی `TWRP.twrps` روی رم‌دیسک نوشته و در ریبوت بعدی گم می‌شد.
  بیلد ۲۵ یک fallback به `/metadata/recovery/` اضافه کرد (در بیلد بعدی
  جایگزین شد: `/metadata` فقط‌خواندنی است و فایل همچنان نوشته نمی‌شد).

### بیلد ۲۳ — `dabe5f4`

- پچ ۰۰۱۴ بازنویسی شد: به‌جای `execl` در همان فرایند (که هنگ می‌کرد)،
  `rebootfastboot.sh` خودش BCB را (`boot-recovery` + `recovery\n--fastboot`)
  می‌نویسد و TWRP با
  `RESTART2("recovery")` ریستارت می‌شود؛ fastbootd در بوت بعدی به‌صورت
  فرایند تازه بالا می‌آید.
- پچ ۰۰۱۸ جدید: `get_misc_blk_device()` وقتی `ReadDefaultFstab()` شکست
  می‌خورد، به `/dev/block/by-name/misc` برمی‌گردد؛ پیش از این
  `failed to read default fstab` باعث می‌شد BCB نه خوانده شود و نه
  نوشته شود.
- پچ ۰۰۱۷ بازنویسی شد: تریگر `transient` (که روی این درایور معکوس کار
  می‌کند) کنار گذاشته شد؛ ویبره با نوشتن مستقیم `brightness` روشن و در
  یک ترد جداگانه خاموش می‌شود. مشکل «همیشه روشن + قطع شدن با لمس» رفع شد.
- `init.recovery.mt6768.rc` در `on fs` و `on boot` مقدار
  `trigger=none` و `brightness=0` را می‌نویسد تا موتور از ابتدا خاموش
  باشد.
- پچ ۰۰۱۶: fallback به زون باتری وقتی کرنل ریکاوری هیچ زون CPU ندارد؛
  عدد نمایش‌داده‌شده دمای باتری است (بخش ۸.۵).
- `twrp-diag.sh`: ویبره قبل و بعد از آزمون تریگر ثبت می‌شود و در پایان
  `trigger=none`/`brightness=0` بازگردانده می‌شود.
- خروجی تأییدشده (GitHub Actions run number ۲۳، شناسهٔ `43225710875`،
  کامیت `dabe5f4`؛ هدر بوت فقط در اندازهٔ رم‌دیسک و digest با بیلد ۲۱
  تفاوت دارد):
  `recovery.img` = `23e2c99b27eea82b859dc0f852bdf290`،
  `twrp_a14m.tar.md5` = `d53f4f01d14300599c35e357fc0cbbed`.
  در رم‌دیسک بررسی شد: `rebootfastboot.sh` (0755)، `trigger none`/
  `brightness 0` در rc، رشتهٔ fallback باتری و `by-name/misc` در
  کتابخانه‌ها موجود هستند.
- تست روی گوشی و تأیید از لاگ‌های MicroSD:
  - `rebootfastboot.log`: نوشتن درست `boot-recovery` و
    `recovery\n--fastboot` در `misc`.
  - `last_kmsg`: `init: starting service 'fastbootd'` و
    `fastbootd: initializing functionfs`، سپس
    `reboot: Restarting system with command 'recovery'`.
  - dmesg: `trigger=[none]`، `brightness=0` و پالس‌های ویبرهٔ ۸۰ms فقط
    هنگام لمس (بدون روشن‌ماندن دائمی).
  - `diag.txt`: `thermal_zone6/7` (باتری) = ۳۶°C و پیام
    «No CPU thermal zone in this kernel; using the battery zone».

### بیلد ۲۱ — `75e9a52`

- پچ ۰۰۱۴: **Reboot → Fastboot** با اجرای مجدد `recovery --fastboot`
  در همان PID درست شد؛ دیگر ریبوت نرم به TWRP نداریم.
- پچ ۰۰۱۵: **Wipe Dalvik** دیگر با نبود `/data` کل عملیات را fail
  نمی‌کند؛ مسیرهای `/cache` پاک می‌شوند و پیام دقیق «Unable to mount
  /data» نمایش داده می‌شود.
- پچ ۰۰۱۶: دمای CPU با تشخیص زون `mtktscpu` (و fallbackهای نام‌محور)
  به‌جای `thermal_zone0` نمایش داده می‌شود.
- پچ ۰۰۱۷: ویبره با انتخاب تریگر LED `transient` در ریکاوری کار
  می‌کند؛ fallback به `timed_output` و `brightness`.
- `twrp-diag.sh`: افزودن زون‌های حرارتی، وضعیت ویبره/تریگر، ماژول‌های
  ویبره و تنظیمات هپتیک و دمای TWRP به `diag.txt`.
- خروجی تأییدشده (GitHub Actions run `43210526874`):
  `recovery.img` = `385a68bf44011c9190b621e9c2297d4f`،
  `twrp_a14m.tar.md5` = `cda7490defa69f6c86a1218cbc6ed5d3`.

### بیلد ۲۰ — `363347a`

- پچ ۰۰۱۲: پارتیشن‌های منطقی با `wipeingui` در **Advanced Wipe** دیده
  می‌شوند (بکاپ همچنان مدیریت‌شده).
- پچ ۰۰۱۳: **Reboot → Recovery** با نوشتن BCB و `RESTART2` مستقیم
  درست شد؛ دیگر «ریبوت نرم» به خود TWRP نداریم.
- `rebootrecovery.sh`: پاک‌کردن command/status، نوشتن `boot-recovery`،
  بررسی با `od` و کپی شاهد در `/sdcard`, `/external_sd`, `/cache`.
- `twrp-diag.sh`: افزودن dump پارتیشن‌های `misc`, `boot_para`, `para`
  و کپی `/proc/last_kmsg` و `/tmp/rebootrecovery.log`.
- فلگ `flashimg=1` برای هر هشت پارتیشن منطقی.

### بیلد ۱۹ — `6fae5cf`

- مانت فقط‌خواندنی پارتیشن‌های `super` (`fsflags=ro`) و اصلاح فلگ‌های
  fstab؛ حذف ورودی‌های مرده.
- `efs`/`sec_efs` در زمان رمزگشایی موقتاً read-write می‌شوند.
- بهبود تشخیص و ذخیرهٔ `twrp-diag` روی `/metadata` و MicroSD (exFAT).

### بیلد ۱۸ — `e4e351b` و پیش از آن

- حذف APEX برای رفع خطاهای `twrp.apex.loaded=false`.
- افزودن `flashimg` و تلاش برای نوشتن روی پارتیشن‌های منطقی.
- ساخت پشتهٔ رمزگشایی (KeyMint AIDL + TEEGRIS + gatekeeper) و کشف
  اینکه بوت‌لودر در حالت ریکاوری TEE را اجرا نمی‌کند.

---

## ۱۳) استخراج مجدد prebuiltها

اگر فریمور گوشی را آپدیت کردید:

```bash
cd device/samsung/a14m
./tools/extract_from_recovery.sh /path/to/recovery.img
```

اسکریپت هدر بوت v2 را می‌خواند، آفست‌ها را با page size حساب می‌کند،
`prebuilt/kernel`, `dtbo.img`, `dtb.img` را بیرون می‌کشد، رم‌دیسک را
(gzip/lz4/xz/lzma/bzip2) باز می‌کند، `lib/modules/*` را در
`prebuilt/modules/` می‌ریزد، `init.recovery*.rc` و `recovery.fstab` استوک را
برای مقایسه در `tools/` ذخیره می‌کند و MD5ها را چاپ می‌کند. فایل‌های سفارشی
داخل `recovery/root/` را **دست نمی‌زند**؛ تغییرات rc استوک را باید دستی
merge کنید. پیش‌نیاز: `python3` و ابزار فشرده‌سازی متناظر (`lz4` برای این
دستگاه).

پس از استخراج، نام برد، `os_patch_level` و فرگمنت fallback را از هدر/props
جدید به‌روز کنید (بخش ۳).

---

## ۱۴) هشدارها

- هرگز `preloader`, `lk`, `tee1` یا `tzar` را فلش نکنید؛ ریسک بریک سخت
  دارد. این درخت فقط `recovery` را هدف می‌گیرد.
- بازکردن بوت‌لودر `Warranty Bit` را برای همیشه ۱ می‌کند (Knox تریپ).
- `PLATFORM_SECURITY_PATCH` روی `2099-12-31` است تا anti-rollback جلوی
  بوت تصویر کاستوم را نگیرد.
- قبل از هر کاری از داده‌های مهم بکاپ بگیرید و فایل‌های استوک فریمور
  خودتان (`AP`, `BL`, `CSC`) را نگه دارید.

---

## ۱۵) مراجع

- منیفست: `minimal-manifest-twrp/platform_manifest_twrp_aosp` شاخهٔ `twrp-12.1`
- سورس TWRP: `TeamWin/android_bootable_recovery` شاخهٔ `android-12.1`
- fstab و نام پارتیشن‌ها: `system/etc/recovery.fstab` داخل رم‌دیسک استوک
  (`tools/stock_recovery.fstab` برای مقایسه)
- نام پنل/تاچ/بک‌لایت: `dtbo.img` و ماژول‌های استوک
- درخت‌های مشابه (فقط برای مقایسه، نه کپی): `twrpdtgen/android_device_samsung_a14m`,
  `forforksake/recovery_device_samsung_a14m`

---

## مجوز

```
SPDX-License-Identifier: Apache-2.0
```

فایل‌های prebuilt (کرنل، DTB/DTBO و ماژول‌ها) متعلق به سامسونگ/مدیاتک
هستند و تحت مجوز استوک فریمور توزیع می‌شوند.
