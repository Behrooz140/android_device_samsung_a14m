> 🌐 **English** · [فارسی](README.fa.md)

# TWRP Device Tree — Samsung Galaxy A14 4G (SM-A145P / `a14m`)

A dedicated device tree for building **TWRP 12.1** for the
**Samsung Galaxy A14 4G — SM-A145P**, based on the phone's own stock recovery file.

> **Status: builds 31, 32, 33, 34 and 35 have been tested on the phone and work.**
> Boot, display, touch, storage, the `super` logical partitions,
> `Install Image` to logical partitions, their visibility in
> **Advanced Wipe**, **Reboot → Recovery**, and persistent TWRP settings all
> work correctly.
>
> Build 31 introduced the refreshed prebuilts (from `A145PXXUEDZJ2`), build 32
> added the diagnostic script and the manual USB role switch, and build 33 is
> the first build based on `A145PXXSFDZK1` (security patch `2026-11-05`,
> kernel `6.6.118`). Build 33 was flashed and tested on the phone; the
> `twrp-diag` output confirms that the kernel and all 198 modules load from
> `SFDZK1`, the HX83112F touch panel is detected, and the `super` partitions,
> microSD, **Reboot → Recovery** and `.twrps` persistence all work.
>
> The tree also adds a **USB Role (OTG/ADB)** button to the Mount page, with
> **USB Host (OTG)** and **USB Device (ADB)** actions on a sub-page, and
> removes a noisy `matches was ...` debug print from TWRP's mount parser.
> Build 34 was flashed and confirmed both buttons exist and the host action
> runs.
>
> Build 35 finished USB-OTG storage support and was flashed and tested with a
> 15.9 GB FAT32 USB stick: the host action enables the charger's real 5 V
> boost through the extcon `vbus_switch` node, the stick enumerates as
> `/dev/block/sda`/`sda1`, mounts read-write at `/usb_otg`, and is selectable
> as **USB-OTG** in **Mount** and **Install → Select Storage** next to
> internal storage and MicroSD.
>
> Build 36 makes the role switch automatic. `usb_role_watch.sh` follows the
> Type-C controller's `vbus_switch` state (which is not blocked by
> `usb_notify_layer.usb_restrict=1`): when an OTG adapter is plugged in it
> writes `cmode=2`, creates a fresh VBUS edge and rescans the SCSI hosts; when
> the adapter is removed it returns to `cmode=3` so adb/MTP work again. Build
> 36 was flashed and confirmed: an OTG stick mounted automatically without
> pressing the **USB Role (OTG/ADB)** button, which remains as a manual
> override/fallback.
>
> Build 37 hardens the watcher: the SCSI rescan now runs in a bounded
> background worker (so a device that stalls during enumeration cannot block
> the loop or hide its log line), the role is re-checked after every switch,
> the service runs only when `usb_restrict=1`, and its actions are mirrored to
> `/dev/kmsg` for `twrp-diag`. Build 37 was flashed and tested too: with a
> working OTG adapter the stick was read automatically. A faulty OTG adapter
> produced `device descriptor read/64, error -71` and no `sda`; replacing the
> adapter fixed it.
>
> The only remaining limitation is **`/data` decryption**, which is practically
> impossible from the `recovery` partition (section 9). This limitation stems from
> the bootloader's behavior, not from a bug in the tree.

Repository: `https://github.com/Behrooz140/android_device_samsung_a14m`

---

## 1) Feature status

| Feature | Status | Notes |
|---|---|---|
| Booting TWRP from the `recovery` partition | ✅ | Boot header exactly matches stock |
| Display and brightness | ✅ | `TW_BRIGHTNESS_PATH` points to the real backlight |
| Touch (Himax HX83112) | ✅ | The touch firmware is included in the ramdisk |
| MicroSD read/write | ✅ | `/external_sd` (exFAT/vfat) |
| USB-OTG storage in Mount / Select Storage | ✅ | Build 36: automatic detection tested with a 15.9 GB FAT32 stick (`sda1` → `/usb_otg`); build 35 verified the manual host path. The GUI button remains as a fallback (section 8.9) |
| Internal storage `/sdcard` | ⚠️ | Only when `/data` is mounted |
| `super` logical partitions | ✅ | Read-only mount + `flashimg=1` |
| `Install Image` to `system`/`vendor`/… | ✅ | Patch 0008: resize + writable remap + raw/sparse write |
| Logical partitions visible in Advanced Wipe | ✅ | Patch 0012 + `wipeingui` |
| Wiping the filesystem on `super` | ✅ | Patch 0008: remap writable, then clear the erofs superblock (section 8.1) |
| Backup of logical partitions | ❌ (intentional) | TWRP disables backup for `super`; use the stock image |
| `Reboot → Recovery` | ✅ | Patch 0013 + writing the BCB directly |
| `Reboot → Fastboot` | ✅ | Patches 0014 + 0018: writing a `--fastboot` BCB and restarting into recovery |
| Displayed temperature | ⚠️ | Patch 0016; the recovery kernel has no CPU zone, so the battery temperature is shown |
| Vibration (haptics) | ✅ | Patch 0017: driving `brightness` directly and resetting the trigger |
| Settings survive a reboot | ✅ | Patch 0020: `.twrps` is stored on `/cache/recovery/` (section 9) |
| Wiping Dalvik / ART Cache | ⚠️ | Patch 0015; `/cache` is wiped, `dalvik-cache` inside the encrypted `/data` is not accessible |
| `Reboot → System` | ✅ | |
| fastbootd / repacktools / lptools | ✅ | |
| `/data` decryption | ❌ | The bootloader does not bring up the TEE in recovery mode |
| APEX | Removed | `TW_EXCLUDE_APEX := true` |

`Reboot → Fastboot`, vibration and the battery temperature were tested on the
phone in build 23 and re-confirmed in builds 30 and 31
(section 12).

---

## 2) Device specifications

| Item | Value |
|---|---|
| Model | Samsung Galaxy A14 4G |
| Device code | `SM-A145P` |
| Codename | `a14m` (Samsung product name: `a14mnnxx`) |
| Chipset | MediaTek **MT6768** (Helio G80/G85) |
| Architecture | arm64-v8a + armeabi-v7a (`cortex-a55`) |
| Android | 15 / One UI 7 |
| Stock build | `A145PXXSFDZK1` / `AP3A.240905.015.A2` |
| Security patch | `2026-11-05` |
| Fingerprint | `samsung/a14mnnxx/a14m:15/AP3A.240905.015.A2/A145PXXSFDZK1:user/release-keys` |
| Recovery partition | `80,740,352` bytes (p40) |
| `super` partition | `9,126,805,504` bytes (p46) |

Display: `BOE / TXD / INX / JDI` panels with the `hx83112f`, `jd9522t`,
`nl9922c`, `td4375` drivers.
Touch: `himax HX83112`, `jadard JD9522T`, `chipone` and `focaltech`.

---

## 3) Source of the prebuilts and the boot header

All of the files below were extracted **from the phone's own stock `recovery.img`**
(not from the internet, nor from a similar device). The kernel, DTB/DTBO and modules
therefore match the hardware of this exact build.

| File | Size | MD5 | Notes |
|---|---:|---|---|
| `prebuilt/kernel` | 14,025,725 | `582898d5bc3b62156c3e58b2f12f4e26` | Stock `Image.gz` (gzip), kernel `6.6.118-android15-8-abA145PXXSFDZK1-4k` |
| `prebuilt/dtb.img` | 182,127 | `ab5bacb2fe7589c25026e21ab718e5ef` | MT6768 base DTB (unchanged) |
| `prebuilt/dtbo.img` | 79,837 | `08eba6a650cffcad2e8209398b135364` | DTBO for the `A14M MEA OPEN 00` board (unchanged) |
| `prebuilt/modules/` | 25 MB | — | 198 `.ko` files + `modules.alias`, `modules.dep`, `modules.softdep`, `modules.load.recovery` |

The output boot header must be identical to stock **byte for byte**:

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

These values are set explicitly in `BoardConfig.mk`
(`--board SRPVJ12A015`, `--dtb_offset 0x0bc08000`,
`--os_version 15.0.0 --os_patch_level 2026-11`, `BOARD_RAMDISK_USE_LZ4`).
Changing any of them causes the bootloader to reject the image or the kernel
to fail to find the ramdisk.

> The modules **must** be of the same generation as `prebuilt/kernel`; if you change
> the kernel (e.g. to a custom kernel), these modules will no longer load, and display,
> touch, storage and USB will stop working.

---

## 4) Tree structure

```
device/samsung/a14m/
├── .github/workflows/build-twrp.yml ← build workflow for GitHub Actions
├── .gitignore
├── Android.bp / Android.mk / AndroidProducts.mk
├── BoardConfig.mk              ← kernel, partitions, AVB and TWRP flags
├── device.mk                   ← copies ramdisk files and modules
├── twrp_a14m.mk                ← twrp_a14m product
├── vendorsetup.sh
├── recovery.fstab              ← TWRP-specific fstab (v2 format)
├── prebuilt/
│   ├── kernel                  ← stock Image.gz
│   ├── dtb.img                 ← stock base DTB
│   ├── dtbo.img                ← stock DTBO
│   └── modules/                ← 198 stock kernel modules + dependencies
├── decrypt/                    ← software part of /data decryption
│   ├── Android.bp              ← defines langsdorff_decrypt and gk_verify
│   ├── langsdorff_decrypt.cpp  ← unlocks FBE v2 + metadata with KeyMint
│   └── gk_verify.cpp           ← password verification with gatekeeper HIDL 1.0
├── patches/                    ← TWRP source patches (0001 to 0023)
├── recovery/root/
│   ├── init.recovery.mt6768.rc ← USB, TEE, decrypt service, diag
│   ├── init.recovery.samsung.rc← efs preparation
│   ├── sbin/twrp-diag.sh       ← diagnostic log collection
│   ├── system/bin/             ← decrypt.sh, data_release.sh,
│   │                             fstab_crypto.sh, rebootrecovery.sh, …
│   ├── system/etc/init/        ← stock rc files (dsms, snapuserd, …)
│   ├── system/etc/twrp.flags   ← optional entries (USB-OTG)
│   └── system/tee/             ← Samsung TEE stack for the decryption attempt
└── tools/
    ├── extract_from_recovery.sh         ← re-extracts the prebuilts
    ├── stock_init.recovery.mt6768.rc    ← stock init rc for comparison
    ├── stock_init.recovery.samsung.rc   ← stock init rc for comparison
    └── stock_recovery.fstab             ← stock fstab for comparison
```

The `recovery/root/...` files are copied via `PRODUCT_COPY_FILES` to
`out/target/product/a14m/recovery/root/...` and end up inside the ramdisk.
The modules sit in `recovery/root/lib/modules/`, which is the same path
init searches for `modules.load.recovery` in recovery mode.

The patches are intentionally kept inside the repository itself; the workflow applies them to
the TWRP source before building, so there is no need to maintain a hand-modified copy of TWRP.

---

## 5) Building with GitHub Actions (main method)

A ready-made workflow is located in `.github/workflows/build-twrp.yml`, and it is
the same method that all of the tested builds were built with.

Steps:

1. Open the repository → **Actions** tab → the
   **Build TWRP (a14m)** workflow.
2. Click **Run workflow** and choose the inputs:
   - `variant`: `eng` (default) or `userdebug`
   - `target`: `recoveryimage` (for this phone) or `bootimage`
3. When it finishes (roughly 1 to 2 hours, 350-minute cap), download these
   files from the **Artifacts** section:
   - `recovery.img` — the raw image
   - `twrp_a14m.tar.md5` — ready-made Odin package (AP slot)
   - `MD5SUMS.txt` and `SHA256SUMS.txt`

The Artifact is named `twrp-a14m-<run number>`; the run number of the tested
build is **20**.

What the workflow does:

- Prepares the AOSP dependencies, `repo` and disk space
- `repo init/sync` of the manifest
  `minimal-manifest-twrp/platform_manifest_twrp_aosp`, branch `twrp-12.1`
  (`--depth=1` version)
- Copies the device tree to `device/samsung/a14m`
- Applies **all** `patches/*.patch` to `bootable/recovery`:

  ```bash
  patch -p1 --forward --fuzz=3 -d bootable/recovery < patches/0001-....patch
  ```

- Builds with `lunch twrp_a14m-eng` and `mka recoveryimage`
- Builds the Odin package (tar + MD5) and uploads the Artifact

Notes:

- `ccache` is intentionally not used; on the GitHub runner it produced
  a `Read-only file system` error on `~/.ccache/tmp`.
- Every successful build is published as a **GitHub Release** in addition to the
  Artifact: a `workflow_dispatch` build as `build-<run number>` (marked latest),
  and a pushed `v*` tag under its own tag:
  ```bash
  git tag v1.0.0 && git push origin v1.0.0
  ```
- If the build fails, an Artifact named `build-logs-<run>` containing
  `verbose.log.gz` and `error.log` is uploaded.
- Automatic runs on every push are disabled by default (each run uses up the
  Actions quota); to enable them, uncomment the `push.branches` block in the
  workflow file.

---

## 6) Local build (optional)

```bash
mkdir -p ~/twrp && cd ~/twrp

repo init --depth=1 \
  -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
  -b twrp-12.1
repo sync -j"$(nproc)" --force-sync --no-clone-bundle --no-tags

ln -s /root/device/samsung/a14m device/samsung/a14m

# Apply the patches manually (the workflow does this automatically)
shopt -s nullglob
for p in device/samsung/a14m/patches/*.patch; do
  echo "--- $p"
  patch -p1 --forward --fuzz=3 -d bootable/recovery < "$p"
done

. build/envsetup.sh
lunch twrp_a14m-eng
mka recoveryimage -j"$(nproc)"
```

Output: `out/target/product/a14m/recovery.img`

Requirements: 64-bit Linux, about 100 GB of free space, 8 to 16 GB of RAM,
and `git`, `repo`, `python3`, `lz4`, `cpio`, `openjdk-11`.

---

## 7) Installing on the phone

### 7.1 Preparation

1. Remove the Samsung account and the screen lock.
2. Enable `OEM unlocking` in Developer options.
3. Connect the phone to the internet so that **KG State = Checking** and
   **RMM State = Normal**; otherwise Odin will block the flash
   and a 7-day wait may be required.
4. Enter **Download Mode** with `Volume Down + Volume Up` + USB cable and
   unlock the bootloader (all data will be wiped).
5. Boot into the system once and check Developer options again.

### 7.2 Disabling AVB — mandatory

The stock `recovery.img` is signed with Samsung's key, and the phone's `vbmeta` holds the hash of that
same image. The image this tree builds is signed with the **AOSP test key**;
as long as the stock `vbmeta` is on the phone, the bootloader rejects the image,
and the result is the Samsung logo and a reboot.

A reliable method for Samsung (no fastboot required):

1. Download the full firmware for **exactly the same build** as the phone
   (`AP_...tar.md5` from SamFW / SamMobile).
2. Install the **Magisk** app on the phone.
3. In Magisk: `Install` → `Select and Patch a File` → select the
   `AP_....tar.md5` file so that `boot.img` and `vbmeta.img` get patched.
4. Flash the output file `magisk_patched-....tar` with Odin in the **AP** slot
   and uncheck `Auto Reboot`.
5. After `PASS`, immediately boot into recovery with `Volume Up + Power`.

If you don't want root: extract only `vbmeta.img` from that same output and
flash just that file in a tar.

### 7.3 Flashing the recovery

The `twrp_a14m.tar.md5` file that the Artifact produces is ready for Odin as is:

```
Odin → Options: uncheck Auto Reboot
Odin → AP: twrp_a14m.tar.md5 → Start
```

If you want to build it yourself:

```bash
tar -cf twrp_a14m.tar recovery.img
md5sum twrp_a14m.tar >> twrp_a14m.tar
mv twrp_a14m.tar twrp_a14m.tar.md5
```

> After flashing, boot into recovery **immediately** with `Volume Up + Power` (cable
> unplugged) so that the stock system doesn't get a chance to overwrite the recovery.
> On first entry, do `Swipe to Allow Modifications`.

### 7.4 Updating TWRP

To install a newer version you don't need to use Odin again; copy the
`recovery.img` file to the MicroSD and, inside TWRP, use
**Install → Install Image → Recovery**. Then tap
**Reboot → Recovery** (section 8.4).

### 7.5 Returning to stock

Extract the stock `recovery.img` from that same `AP_...tar.md5` (or from TWRP's own
backup) and flash it with Odin in the AP slot. Flashing `boot`/`lk`/`preloader`
is not necessary and not recommended.

---

## 8) Features and partition behavior

### 8.1 `super` logical partitions

Eight logical partitions are defined in `recovery.fstab`:

`system`, `vendor`, `product`, `odm`, `system_ext`, `vendor_dlkm`,
`system_dlkm`, `odm_dlkm`

Each entry has these flags:

```
flags=display=<name>;logical;backup=1;flashimg=1;fsflags=ro;wipeingui
```

- **`fsflags=ro` is required.** Samsung has marked these partitions in the
  `super` metadata with the read-only attribute (`liblp attr=0x1`);
  the `dm-*` devices are read-only, and mounting without `MS_RDONLY` fails with
  `EACCES (Permission denied)`.
- **`flashimg=1`** allows a raw image (`system.img`, `vendor.img`, …) to be
  written via `Install Image` directly to that same logical partition.
  Patch 0008 reads the real size (plain or sparse), resizes the partition in
  the `super` metadata, remaps it writable (`force_writable`) and only then
  writes the image. If the image does not fit in the free extents of `super`,
  the flash fails with "Size of image is larger than target device".
- **`wipeingui`** makes the partition appear in **Advanced Wipe**.
  While parsing the fstab, TWRP marks every `Is_Super` partition as "not wipeable"
  and applies the flags later; patch 0012 changes this behavior only when
  the fstab itself explicitly asks for `wipeingui`
  (`Wipe_Available_in_GUI`). Backup remains disabled for these partitions
  (`Set_Can_Be_Backed_Up(false)`) and they do not appear in the Backup menu.
- **Wiping a logical partition** works, with a caveat: before wiping, patch 0008
  unmounts the `dm` node and remaps it writable, because Samsung's read-only
  attribute otherwise makes every write fail with `EACCES`. All eight logical
  partitions are **erofs** and this recovery has no `mkfs.erofs`, so a plain
  Wipe clears the 4 KiB erofs superblock instead of recreating a filesystem:
  the partition becomes empty and a new image can be written with
  `Install Image`. To put an ext4/f2fs filesystem on it instead, use
  **Wipe → Advanced Wipe → Repair or Change File System → Change File System**
  (the writable remap is applied there too). Wiping does **not** free space in
  `super`; only the resize step in `Install Image` reuses the freed extents.
- **After a wipe, mounting a logical partition fails (expected).** Once the
  erofs superblock is cleared the partition has no filesystem, so TWRP can no
  longer mount it and logs `Unable to mount '/system_root'`; the partition
  still works with `Install Image`. Patch 0021 keeps that message in
  `recovery.log` for `super` partitions instead of showing the red
  "Failed to mount" GUI error, because the failure is expected and there is
  nothing to fix from the GUI.
- The `super` metadata itself *is* writable (it is a normal partition); the
  read-only attribute (`liblp attr=0x1`) is what makes the `dm` devices
  read-only, and liblp can change it when a partition is remapped.
- The `/super` partition itself is also added by TWRP as a separate entry
  (patch 0002 reads its size from the block device) and is available for
  dd/raw backup.

### 8.2 Boot and recovery images

`boot`, `recovery`, `init_boot`, `vendor_boot`, `dtbo` are defined with `flashimg=1`
and `backup=1`; you can take image backups or write new
images. `misc` is for display/reading only and intentionally has no `backup`, so that
a recovery BCB doesn't get restored by mistake.

### 8.3 Advanced Wipe and sensitive partitions

- Wipeable: `/data`, `/cache`, `/metadata`, `/external_sd` and the
  logical partitions (see the wipe caveat in section 8.1).
- The wipe option is **never** enabled on `efs`, `persist`, `nvdata`;
  these hold the IMEI, radio calibration and sensor data and cannot be
  recovered once wiped. These partitions are in the fstab only for backup and
  read-only mounting (`fsflags=ro`).
- `/prism`, `/optics`, `/md1img`, `/spmfw`, `/scp1`, `/sspm_1` are defined
  for display/backup only.
- During the decryption attempt, `/efs` is temporarily `remount,rw`, because
  on stock TEEGRIS and gatekeeper also write to these same partitions; this
  is done only inside `decrypt_stack.sh` and has no effect on the behavior of
  the Wipe menu.

### 8.4 The `Reboot → Recovery` mechanism

On this phone, `Reboot → Recovery` **did not work** via the usual init path:
TWRP replaces `/etc/recovery.fstab` with its own format (not `fs_mgr`),
so `read/write_bootloader_message()` in init fails,
init returns without rebooting, and because the `recovery` service in
`init.recovery.service.rc` lacks the `oneshot` option, init runs that same TWRP
again; the result was a "soft reboot" without the Samsung logo.

Fix (patch 0013 + script):

1. `rebootrecovery.sh` writes the BCB to `/dev/block/by-name/misc` itself:
   `command[32]` and `status[32]` are zeroed and the string `boot-recovery`
   is written; it is then verified with `od` and logged to
   `/tmp/rebootrecovery.log`.
2. Instead of relying on init, `tw_reboot(rb_recovery)` directly calls
   `syscall(__NR_reboot, LINUX_REBOOT_MAGIC1, LINUX_REBOOT_MAGIC2,
   LINUX_REBOOT_CMD_RESTART2, "recovery")`.
3. If the syscall is rejected, it falls back to `property_set(ANDROID_RB_PROPERTY, "reboot,")`;
   the BCB that was written still sends the bootloader into recovery.

Evidence of this operation is available in the next session in
`/sdcard/twrp-diag/rebootrecovery.log` (or `/external_sd/twrp-diag/` and
`/cache/twrp-diag/`).

### 8.5 Reboot to Fastboot, CPU temperature, vibration and Dalvik

**`Reboot → Fastboot`** (patches 0014 and 0018): for the `fastboot` target, init
also has to write the BCB and has the same problem as section 8.4; so it again ended in a "soft reboot".
In build 21, an attempt was made to have TWRP re-execute itself with
`execl("/system/bin/recovery", "recovery", "--fastboot")`, but this
hung: the new binary came up in the same process, with the same
DRM/USB and input devices already open.

As of build 23, the correct path is the same as the real boot path:

1. `rebootfastboot.sh` writes the BCB to `/dev/block/by-name/misc` itself
   (`command[32]` and `status[32]` zeroed, then `boot-recovery` and
   `recovery\n--fastboot`) and keeps evidence of it in
   `/tmp/rebootfastboot.log` and the `twrp-diag` folders.
2. `tw_reboot(rb_fastboot)` restarts the system with `LINUX_REBOOT_CMD_RESTART2` and the reason
   `recovery` (exactly like Reboot→Recovery), so
   the kernel and all processes come up from scratch.
3. On the next boot, `args::get_args()` reads the `recovery` field from `misc`,
   adds the `--fastboot` token, and fastbootd is started as a fresh
   process.
4. Patch 0018 is needed because `get_misc_blk_device()` uses `ReadDefaultFstab()`
   and does not understand the TWRP-format fstab (`failed to read
   default fstab`); it now falls back to `/dev/block/by-name/misc`
   on failure.

**fastbootd:** fastbootd itself also reads `/etc/recovery.fstab` with `fs_mgr`
and logs
(`ReadDefaultFstab(): failed to find device default fstab`). This error is
non-fatal: entering/exiting, `fastboot devices` and `fastboot getvar all` all
work, and the `super` logical partitions **are** visible — `getvar all` lists
`system`, `system_ext`, `product`, `vendor`, `odm`, `vendor_dlkm`, `odm_dlkm`
and `system_dlkm` with `is-logical:…:yes`, plus `partition-size:super:…`,
`is-userspace: yes` and `slot-count: 0`.

**Flashing** and **wiping** them is limited inside fastbootd: the `super`
metadata marks these partitions read-only (the same flag that forces
`fsflags=ro` in `recovery.fstab`), and fastbootd does not remap them writable
here. `fastboot flash` therefore cannot be relied on; use TWRP's own
`Install Image` (and Advanced Wipe) instead, which do the writable remap
through liblp (patch 0008, section 8.1).

**CPU temperature** (patch 0016): by default TWRP reads `/sys/class/thermal/thermal_zone0/temp`;
on this phone zone0 is `mtk-master-charger` and always returns 0.
The patch searches all `thermal_zone*` for a `type` equal to `mtktscpu`
(and then `mtkcput`/`cpu`/anything containing `cpu`) and returns the correct
path.

**Actual temperature limitation:** the stock recovery kernel is a reduced build and in
recovery mode it registers only the charger and battery zones (`thermal_zone0..7`);
the CPU zone (i.e. `mtktscpu`) does not exist at all. The evidence is build 21's
`diag.txt`: only `mtk-master-charger`, `mtk-slave-charger`, `mtk-gauge`
and `battery` are visible. So the SoC temperature cannot be read in recovery. In this case
the patch falls back to the battery zone (`battery`/`mtktsbattery`/`mtk-gauge`)
so that the number doesn't stay fixed at 0; the number you see is the **battery temperature**, not the CPU's, and
this is stated honestly in the README.

**Vibration** (patch 0017): the `regulator-vibrator` driver exposes the motor as an LED
with `brightness` up to `max_brightness` (255), and after probe it
stays on with `brightness=255`. The `transient` trigger also works **in reverse** on this
device: `activate=1` turns the motor **off** for `duration` milliseconds
and then leaves it on again; that is why in build 21
the vibration was always on and cut out for one second on every touch.

As of build 23, the trigger and `activate` have been dropped:

- `init.recovery.mt6768.rc` writes `trigger=none` and `brightness=0`
  in `on fs` and `on boot`, so the motor is off from the
  start.
- `vibrate()` writes `brightness=max_brightness` directly and, after
  `timeout_ms` (in a separate thread, without blocking input), sets `brightness=0`
  back; overlapping pulses are handled with a counter.

**Dalvik / ART Cache** (patch 0015): when mounting `/data` failed, the
`Wipe_Dalvik_Cache()` function returned `false` for the whole operation and only gave the generic message
"Failed to wipe dalvik". Now the `/cache/recovery/…` paths are wiped first,
and if `/data` doesn't mount, the specific message "Unable to mount /data"
is shown and the rest of the Wipe operation continues. The
`dalvik-cache` itself is inside the encrypted `/data` and, as long as recovery cannot
unlock `/data` (section 9), it cannot be wiped; wiping it completely is only possible from
within Android (with root) or once decryption has been enabled.

### 8.6 Internal storage and MicroSD

- The MicroSD is mounted at `/external_sd` and works with exFAT, vfat and ext4;
  TWRP detects the filesystem itself when mounting.
- `/sdcard` is mapped to `/data/media/0`
  (`RECOVERY_SDCARD_ON_DATA := true`) and is only available when `/data` is mounted.
  Put your backups on the MicroSD.

### 8.7 Bundled tools

`fastbootd`, `repacktools`, `lptools`, `resetprop`/`libresetprop`,
`ntfs-3g` and `TW_EXCLUDE_TWRPAPP` are enabled/disabled in `BoardConfig.mk`.
The APEX loader has been intentionally removed, because on this device's 6.6 kernel it
failed with the error `Value too large for defined data type` and
produced `twrp.apex.loaded=false`; nothing in this recovery needs
the APEX libraries.

### 8.8 Diagnostic log

The `twrpdiag` service (oneshot, from `init.recovery.mt6768.rc`) runs the script
`/sbin/twrp-diag.sh`. About 45 seconds after boot, these
files are saved to the first writable destination:

| Path | Notes |
|---|---|
| `/sdcard/twrp-diag/` | Only if `/data` is mounted |
| `/external_sd/twrp-diag/` | MicroSD (most persistent) |
| `/cache/twrp-diag/` | cache partition |
| `/metadata/twrp-diag/` | `md_udc`, unencrypted and persistent |
| `/tmp/twrp-diag/` | This session only |

Important files:

- `diag.txt` — dmesg, loaded modules, input/i2c devices, mounts,
  TEE and decryption status, all thermal zones, vibrator status (active trigger and
  `brightness`, `duration`/`activate`/`state` for comparison), TWRP
  haptics/temperature settings (including where `.twrps` was loaded from and
  saved to), and the first 128 bytes of `misc`/`boot_para`/`para`
- `recovery.log` — TWRP's own log
- `last_kmsg.txt` — kernel log of the previous session (for investigating reboots)
- `rebootrecovery.log` — evidence of the BCB write for Reboot→Recovery
- `rebootfastboot.log` — evidence of the BCB write for Reboot→Fastboot
- `decrypt.log`, `fstab_crypto.log` — details of the decryption attempt
- `SAVED-TO.txt` — list of the destinations the files were saved to

For sending, `diag.txt` alone is usually enough; if it isn't empty,
`recovery.log` is useful too.

### 8.9 USB role and USB-OTG

The stock recovery writes `cmode=2` (host) in
`on fs && property:ro.debuggable=0`. Build 31 is an `eng` build, so that rule
does not run. Instead, when the bootloader passes
`usb_notify_layer.usb_restrict=1` on the kernel command line (seen on some
SM-A145P units as well as SM-A145R), `init.recovery.mt6768.rc` runs
`usb_restrict.sh`, which writes `cmode=3` (force device mode). That is what
keeps adb/MTP alive on those units, but it also turns host mode and the 5 V
VBUS output off, so a USB-OTG mouse or keyboard will not power up
(issue #7).

**Build 36 and later switch automatically.** `usb_role_watch.sh` (started by
`init.recovery.mt6768.rc` on every boot) polls the Type-C controller's
`vbus_switch`. That node is independent of `usb_notify_layer.usb_restrict=1`.
On a `0 → 1` transition (OTG adapter plugged in) it writes `cmode=2`, drives
a fresh VBUS edge (`0` then `1`) so an already-powered device re-signals the
connect, waits a second and starts a SCSI rescan. Build 37 runs that rescan in
a bounded background worker (up to 4 tries, 3 s each) so a slow or broken
device cannot block the poll loop or delay the log line. After each switch the
watcher re-reads `vbus_switch` and corrects the role if the cable changed
meanwhile. On `1 → 0` (adapter removed) it writes `cmode=3`, but only when the
current mode is host, so adb and MTP come back. Because it acts only on
transitions, a manual switch is not fought until the cable changes. The service
only runs when `usb_restrict=1`; on other units the kernel's own role switching
is left alone.

The **USB Role (OTG/ADB)** button below is kept as a manual override and as
a fallback if the automatic detection does not fire.

The tree also has a **USB Role (OTG/ADB)** button on the **Mount** page
(in the slot normally used by *Mount USB Storage*, which this device does not
support). It opens a sub-page with:

- **USB Host (OTG)** — writes `cmode=2` to the MUSB driver, then enables the
  real 5 V boost (see below). A USB stick, mouse or keyboard can be used.
  adb/MTP disconnect while this mode is active.
- **USB Device (ADB)** — turns the boost off, writes `cmode=3` and restores
  adb/MTP.

These two buttons call `/system/bin/usb_role.sh`, so the behaviour is
identical to the manual command below. (`usb_role.sh auto` exists as well, but
has no dedicated GUI button.) The switch is temporary: `usb_restrict.sh`
forces device mode again on every boot.

Why two writes are needed: `cmode` only changes the MUSB role. The MUSB node
on this board has no `vbus-supply` (the kernel logs `supply vbus not found,
using dummy regulator`), so `cmode=2` starts the host controller but does not
power the port. The actual boost is the charger's `usb-otg-vbus` regulator
(UPM6910 on this board), owned by `extcon-mtk-usb` and exposed as
`/sys/devices/platform/extcon_usb/vbus_switch`. That node works even with
`usb_notify_layer.usb_restrict=1`, so `usb_role.sh host` writes `1` there
after switching the role.

USB mass storage then appears as `/dev/block/sda`. The tree also contains:

- `system/etc/twrp.flags` with
  `/usb_otg auto /dev/block/sda1 /dev/block/sda`, so the stick is listed as
  **USB-OTG** in **Mount** and **Install → Select Storage** (filesystem
  detected with blkid: vfat, exFAT, NTFS, ext4, …). `sda1` is the normal
  partitioned case; `sda` is the fallback for an unpartitioned stick.
- a cleaned-up `init.recovery.mt6768.rc`: the stock UFS boot-LUN
  `symlink /dev/block/sda /dev/block/mmcblk0boot0` lines are gone. They only
  ever created link names for `mmcblk0boot0/1`, failed with `File exists` on
  this eMMC, and are unrelated to the USB disk named `sda`. The
  `preloader_a/b` links still point at the boot areas directly.

Typical use on build 36+: plug the stick in and wait for it to enumerate.
TWRP switches to host automatically and the **USB-OTG** entry appears; if the
free-space figure still says 0 MB, tap **Refresh Sizes**. The **USB-OTG**
checkbox can then be mounted, and the stick can be selected as the storage
for Install or Backup. On build 35 and earlier, or if automatic detection
does not fire, open **Mount → USB Role (OTG/ADB) → USB Host (OTG)** first.
This was confirmed on build 35 (manual action) and build 36 (automatic): a
15.9 GB FAT32 stick appeared as `sda`/`sda1`, mounted read-write at
`/usb_otg`, and **Install → Select Storage** listed it as USB-OTG.

If `dmesg` shows `device descriptor read/64, error -71` or
`unable to enumerate USB device`, the role switch worked but the stick,
adapter or cable did not enumerate. Try the known-good stick and a different
OTG adapter/cable; this is not a TWRP role problem. In testing, replacing a
faulty OTG adapter removed these errors and the stick was read.

The previous workarounds remain available:

- use `adb shell twrp <command>` — TWRP's `twrp` CLI works even without touch;
- from TWRP's Terminal (build 32+), run `/system/bin/usb_role.sh host` (or
  `auto`) before plugging the OTG device; `/system/bin/usb_role.sh device`
  restores adb. On older builds only `cmode` existed, so the port was not
  powered; `echo 2 > /sys/class/udc/musb-hdrc/device/cmode` plus
  `echo 1 > /sys/devices/platform/extcon_usb/vbus_switch` does the same thing
  manually. Check `/proc/partitions` and `dmesg` afterwards.

---

## 9) `/data` decryption limitation

Samsung's Android 15 uses both **FBE v2** and **metadata encryption**
(`dm-default-key`) for `/data`: all the raw `userdata` blocks are encrypted with a key
that is stored in `/metadata` (`md_udc`, p29). Unlocking it requires
Samsung's security stack (TEEGRIS, KeyMint, gatekeeper) to come up.

The tree ships this stack and tries to run it from the `recovery`
partition:

- `decrypt/langsdorff_decrypt.cpp` — unlocking the keys via KeyMint and
  building `dm-default-key` on `userdata`
- `decrypt/gk_verify.cpp` — password verification with gatekeeper HIDL 1.0
- `recovery/root/system/bin/decrypt.sh`, `decrypt_stack.sh`,
  `fstab_crypto.sh`, `data_release.sh`
- `recovery/root/system/tee/` — TEE libraries and binaries

But the evidence in the logs shows that **the bootloader intentionally does not bring up the TEE
in recovery mode**:

```
BOOTPROF: ... lk=6183, tfa=0, sec_os=0, gz=0
log_store: bootmode: 0x2
[rpmb] Recovery or Charging boot. Do not run TEEgris RPMB
TZDEV ERR tz_iwsock_connect(624): Failed to connect socket root_task, error=-111
```

That is, `tfa=0` and `sec_os=0`, and the explicit message "do not run TEEGRIS on a
recovery boot". The result is that KeyMint/gatekeeper are not available, and no
change to the kernel or ramdisk can compensate for this; the limitation is in
the `lk` (bootloader) partition.

Consequences:

- TWRP cannot unlock the encrypted `/data`; `/sdcard` is not
  available either.
- Use **MicroSD** (`/external_sd`) or USB-OTG for backups. On units with
  `usb_restrict=1`, build 36+ powers OTG automatically when the adapter is
  attached; the **Mount → USB Role (OTG/ADB) → USB Host (OTG)** button is the
  manual fallback (section 8.9).
- Backup no longer preselects `/data` (patch 0019), so a backup of the other
  partitions is not aborted by the `/data` mount failure (issue #5).
- TWRP's own settings (timezone, haptics, screen timeout, TWRP folder) are
  written to `/cache/recovery/.twrps` instead of `/data/recovery/`
  (patch 0020), because `/data` is never decrypted here. `/cache` is a real
  ext4 partition and is mounted read-write during boot; `/metadata` cannot be
  used because it is mounted read-only for the metadata-encryption key.
- If the data doesn't matter, use `Format Data` so that `/data` becomes usable
  with a fresh key.
- The only technically possible route to decryption is running TWRP from the `boot` partition on
  a normal boot (in which the TEE comes up) or modifying `lk`; neither has been done in this
  version, and each carries its own risks.

---

## 10) Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| Samsung logo and reboot | Stock `vbmeta` | Section 7.2 |
| Black screen, but `adb devices` responds | Brightness/panel or module | Check `diag.txt` and `TW_BRIGHTNESS_PATH` |
| Touch doesn't work | Different panel/touch revision | `diag.txt` and replacing the modules with those from the same firmware |
| Aftermarket HX83112F panel: `ID = 0, 0, 0`, `probe of spi2.0 failed with error -9` | Panel power/reset sequencing (VCCD/VCCA/VSP/VSN or TP_RST) differs from stock; the firmware files are present | Check `diag.txt`; collect `regulator_summary` and the result of rebinding `spi2.0` (issue #7) |
| `Reboot → Recovery` is quick and without a logo | BCB not written | Check `misc` in `diag.txt`; flash a version that includes patch 0013 |
| `Reboot → Fastboot` brings TWRP up again or hangs | init cannot write the BCB | Patches 0014 and 0018; check `rebootfastboot.log` |
| CPU temperature always 0 | Reading `thermal_zone0` (charger) | Patch 0016; check `diag.txt` |
| Displayed temperature is lower than the actual SoC temperature | The recovery kernel has no CPU zone | This is normal; the number is the battery temperature (section 8.5) |
| Vibration is always on or cuts out on touch | Inverted `transient` trigger | Patch 0017; check `trigger`/`brightness` in `diag.txt` |
| Vibration doesn't work in recovery | `brightness`/`max_brightness` | Patch 0017; check the `brightness` value in `diag.txt` |
| Dalvik isn't wiped, or "Failed to wipe dalvik" | `/data` doesn't mount | Patch 0015; `dalvik-cache` inside the encrypted `/data` is not accessible without decryption |
| `/data` doesn't mount | Metadata encryption | This is normal; section 9 |
| Backup fails on `/data` and deletes the images already written | `/data` was preselected | Untick `Data`, or use a build with patch 0019 (issue #5) |
| TWRP settings (timezone, haptics, …) reset on every reboot | `.twrps` could not be written: `/data` is never decrypted and `/metadata` is mounted read-only | Use a build with patch 0020; the settings are stored in `/cache/recovery/.twrps` |
| "Unable to wipe System" / no effect when wiping `system` | Build before patch 0008's writable remap; erofs has no `mkfs` | Flash the latest build; see section 8.1 for what "wipe" does on `super` |
| Red "Failed to mount '/system_root'" after wiping a `super` partition | The wipe cleared the erofs superblock, so the partition has no filesystem | Expected; flash an image, or use a build with patch 0021 to keep it in the log only (section 8.1) |
| Zips report the wrong build or fingerprint | The ramdisk identity was hard-coded | Section 12 / issue #4; TWRP now reads it from the system |
| `/sec_efs` is missing | `init.recovery.samsung.rc` was never imported | Section 12 / issue #2 |
| Logical partition missing from Wipe | `wipeingui` or patch 0012 | Flash build 20 or later |
| `E:Unhandled flag: 'inlinecrypt'` | Unknown token in the fstab | Don't add `inlinecrypt` to `/data` |
| Odin gets stuck at `FAIL` | KG/RMM or wrong `vbmeta`/model | Section 7.1 |
| USB-OTG mouse/keyboard is not powered in TWRP | `usb_restrict=1` makes `usb_restrict.sh` force `cmode=3` (device), so host mode and 5 V VBUS are off | Build 36+ switches automatically when the Type-C adapter is attached; if it does not, use **Mount → USB Role (OTG/ADB) → USB Host (OTG)** or `/system/bin/usb_role.sh host` (issue #7, section 8.9) |

If TWRP comes up but something is wrong, first grab `diag.txt` from the MicroSD;
almost every "why" question is answered in that one file.

---

## 11) Patch list

The patches are applied to `bootable/recovery` (branch `android-12.1`).
Numbers 0004 and 0006 were removed; their contents were merged into later patches.

| Patch | Subject |
|---|---|
| `0001-decrypt-through-ce-unlock` | Routing the password to `decrypt_user.sh` and the TEE stack instead of keymaster 4 HIDL |
| `0002-super-partition-size` | Showing the real size of `/super` on the backup screen |
| `0003-data-on-decrypted-mapper` | Mounting `/data` on `/dev/block/mapper/userdata` after decryption |
| `0005-format-data-raw-partition` | Releasing `dm-default-key` before formatting `/data` |
| `0007-storage-path-after-late-data-mount` | Fixing `/sdcard` when `/data` is mounted late |
| `0008-flash-image-to-logical-partitions` | Resizing and remapping logical partitions writable, raw/sparse image flash, erofs wipe |
| `0009-wait-for-decrypt-during-splash` | Waiting for `decrypt.sh` during the splash and setting the encryption state |
| `0010-fscrypt-policies-through-decrypt-refs` | Mapping fscrypt v2 policies in backup/restore |
| `0011-remount-data-under-stale-sdcard-bind` | Clearing the stale `/sdcard` bind on `/data` |
| `0012-keep-logical-wipe-flags` | Honoring `wipeingui` for `super` partitions |
| `0013-direct-reboot-recovery` | Direct `LINUX_REBOOT_CMD_RESTART2` for Reboot→Recovery |
| `0014-direct-fastboot-restart` | `--fastboot` BCB + `RESTART2("recovery")` for Reboot→Fastboot |
| `0015-dalvik-without-data` | Wiping Dalvik without failing when `/data` isn't mounted |
| `0016-autodetect-cpu-temp-zone` | Finding the CPU zone by `type`, with fallback to the battery zone |
| `0017-enable-leds-vibrator-trigger` | Driving the vibrator with `brightness` only and resetting the trigger |
| `0018-bootloader-message-misc-fallback` | BCB read/write fallback to `/dev/block/by-name/misc` |
| `0019-do-not-preselect-data` | Backup no longer preselects `/data` on dynamic-partition devices |
| `0020-persist-settings-in-cache` | Storing `.twrps` in `/cache/recovery/` when `/data` cannot be decrypted |
| `0021-quiet-super-mount-failures` | Keeping the "failed to mount" message of a `super` partition in the log instead of a red GUI error |
| `0022-usb-otg-gui-toggle` | USB Role (OTG/ADB) button on the Mount page and a sub-page with USB Host (OTG) / USB Device (ADB), backed by `usb_role.sh` |
| `0023-quiet-mounts-debug` | Removing the `matches was ...` debug print from `mtdutils/mounts.c` |

---

## 12) Changes

### Automatic USB-OTG detection (build 36, tested)

- New `/system/bin/usb_role_watch.sh` and an `usb-role-watch` init service
  follow the Type-C controller's `vbus_switch`. On attach it switches MUSB to
  host (`cmode=2`), creates a fresh VBUS edge and rescans the SCSI hosts; on
  detach it returns to `cmode=3` when the current mode is host. The GUI
  **USB Role (OTG/ADB)** button is unchanged and remains a manual
  override/fallback.
- The watcher exists because `usb_notify.c`'s `reserve_state_check()` returns
  before clearing `booting_delay_sec` when `usb_restrict=1`, so the kernel
  never delivers the host event itself.
- `twrp-diag.sh` now also dumps `/tmp/usb_role_watch.log`.
- Build 36 was flashed and confirmed: an OTG stick mounted automatically
  without pressing the button; `twrp-diag` shows the `cmode 3 → 2` transition
  and `vbus_switch 0 → 1` before enumeration.

### Hardened USB-OTG watcher (build 37, tested)

- The SCSI rescan now runs in a background worker (`timeout 3`, up to four
  tries, one worker at a time) so a device that stalls during enumeration can
  neither block the `vbus` poll loop nor delay the `host:` log line.
- After every switch the watcher re-reads `vbus_switch` and applies the
  opposite role if the cable changed while it was busy, so a quick unplug and
  replug cannot leave host mode enabled with nothing attached.
- The service now exits quietly unless `usb_restrict=1`, leaving the kernel's
  own role switching alone on other units.
- Actions are mirrored to `/dev/kmsg`, and `twrp-diag.sh` greps
  `usb_role_watch` in its dmesg section, so the role changes always survive in
  a report.
- Build 37 was flashed and tested: OTG storage was read with a working
  adapter. A faulty OTG adapter caused `error -71` and no `sda` before it was
  replaced, confirming that the earlier enumeration failure was hardware-side.

### USB-OTG switch, storage and quieter logs (build 35, tested)

- Patch `0022-usb-otg-gui-toggle` adds a **USB Role (OTG/ADB)** button to the
  Mount page and a sub-page with **USB Host (OTG)** and **USB Device (ADB)**
  buttons. They call `/system/bin/usb_role.sh`, so host mode no longer needs a
  terminal or adb. The setting is per-session; a reboot goes back to device
  mode through `usb_restrict.sh`.
- `usb_role.sh host` now also writes `1` to
  `/sys/devices/platform/extcon_usb/vbus_switch`, which enables the UPM6910
  charger's 5 V boost. `usb_role.sh device` powers the port down before
  returning to peripheral mode. The script logs the chosen node, the write
  result, the final `cmode`, the `sd*` partitions, and waits briefly for
  enumeration.
- `system/etc/twrp.flags` enables `/usb_otg auto /dev/block/sda1
  /dev/block/sda`, so an OTG stick appears as **USB-OTG** in Mount and in
  Install → Select Storage. The `auto` filesystem lets TWRP probe vfat,
  exFAT, NTFS or ext4 with blkid.
- `init.recovery.mt6768.rc` no longer carries the stock UFS boot-LUN symlink
  lines that failed with `File exists` on this eMMC.
- `twrp-diag.sh` now records `vbus_switch`, power supplies, `/proc/partitions`,
  `/dev/block/sd*`, SCSI devices, and USB/storage dmesg lines.
- Patch `0023-quiet-mounts-debug` removes the
  `matches was N on <<...>>` debug print from TWRP's `mtdutils/mounts.c`.
  Opening the Mount page used to add hundreds of those lines to
  `recovery.log`; the parser still skips malformed lines silently.
- Both patches are applied automatically by the CI workflow. Build 34 was
  flashed and confirmed the two USB Role buttons and the host action; build 35
  was flashed and tested with a real 15.9 GB FAT32 USB stick. The `twrp-diag`
  output confirms `cmode=2`, `vbus_switch=1`, `otg` online, `sda`/`sda1`
  enumeration, a read-write vfat mount at `/usb_otg`, and the stick listed in
  **Install → Select Storage** as USB-OTG. The `usb_otg` host-notify
  `booster` stays `OFF`, which shows the extcon path alone is sufficient.

### Device tree refresh — `A145PXXSFDZK1` (build 33)

The prebuilts were re-extracted from the stock recovery image of the November
2026 firmware (`A145PXXSFDZK1`, security patch `2026-11-05`):

- `prebuilt/kernel` is now `6.6.118-android15-8-abA145PXXSFDZK1-4k` (was
  `6.6.118-android15-8-abA145PXXUEDZJ2-4k`), 14,025,725 bytes, MD5
  `582898d5bc3b62156c3e58b2f12f4e26`.
- all 198 modules were re-extracted from the new ramdisk and carry the new
  vermagic; `modules.alias`, `modules.dep`, `modules.softdep` and the module
  list are unchanged. `touch_common_o22.ko` was re-patched with
  `tools/patch_touch_bootmode.py` as before.
- `prebuilt/dtb.img` and `prebuilt/dtbo.img` are byte-identical to the previous
  build (MD5 unchanged), and the stock `recovery.fstab`,
  `init.recovery.mt6768.rc` and `init.recovery.samsung.rc` are unchanged, so no
  merge was needed.
- the stock boot header now says board `SRPVJ12A015` (was `SRPVJ12A014`) and
  OS patch level `2026-11` (was `2026-10`), so `BoardConfig.mk` was updated.
- the fallback fingerprint/description in `twrp_a14m.mk` now uses
  `A145PXXSFDZK1`.

Build 33 was the first build from `A145PXXSFDZK1`; it was flashed and tested on
the phone. The `twrp-diag` output confirmed that the kernel banner
`6.6.118-android15-8-abA145PXXSFDZK1-4k` and all 198 modules with the new
vermagic load without version/symbol errors, the Himax HX83112F touch panel
works (`ID = 83, 11, 2F`, firmware and touch events), all eight `super` logical
partitions mount as erofs, and **Reboot → Recovery** saves and reloads
`.twrps` from `/cache/recovery/`. `/data` decryption remains impossible because
the bootloader does not start TEE in recovery.

### Documentation, diagnostics and USB role switch (build 32)

- Documented the aftermarket HX83112F panel symptom and the `usb_restrict=1`
  OTG limitation from issue #7 (sections 8.9 and 10).
- Added `/system/bin/usb_role.sh device|host|auto` for temporary OTG host
  mode without changing the safe boot default.
- `twrp-diag.sh` now also records the USB role, `usb_restrict`, the Type-C
  state and a Himax rebind attempt, so a report contains the evidence needed
  without another round trip.
- Fixed the patch range in section 4 (`0001 to 0021`).

### Device tree refresh — `A145PXXUEDZJ2` (build 31)

The prebuilts were re-extracted from the stock recovery image that shipped with
the October 2026 firmware (`A145PXXUEDZJ2`, security patch `2026-10-05`):

- `prebuilt/kernel` is now `6.6.118-android15-8-abA145PXXUEDZJ2-4k` (was
  `6.6.92-...-A145PXXSDDZH1`), 14,025,042 bytes, MD5
  `e4443063921c342441c04cb5ae4ee4ea`.
- all 198 modules were re-extracted from the new ramdisk and carry the new
  vermagic; the module list itself is unchanged. `touch_common_o22.ko` was
  re-patched with `tools/patch_touch_bootmode.py` as before.
- `prebuilt/dtb.img` and `prebuilt/dtbo.img` are byte-identical to the previous
  build (MD5 unchanged), and the stock `recovery.fstab` and
  `init.recovery.samsung.rc` are unchanged.
- the stock boot header now says board `SRPVJ12A014` (was `SRPVJ12A013`) and
  OS patch level `2026-10` (was `2026-07`), so `BoardConfig.mk` was updated.
- the fallback fingerprint/description in `twrp_a14m.mk` now uses
  `A145PXXUEDZJ2`.
- `tools/extract_from_recovery.sh` no longer overwrites the customized
  `recovery/root/init.recovery*.rc`; it saves the stock copies as
  `tools/stock_init.recovery*.rc` for diffing/merging.

The refreshed tree builds cleanly: run 31 produced the `build-31` release
(`recovery.img`, 80,740,352 bytes, MD5 `611214f68090fea98a37b1108298efe0`) with
board `SRPVJ12A014`, `os_patch_level 2026-10`, kernel
`6.6.118-android15-8-abA145PXXUEDZJ2-4k` and all 198 new modules. Build 31 was
flashed on a phone running `A145PXXUEDZJ2` and passed the on-device test:
boot, display, touch and storage all work, and `/data` still fails to decrypt
exactly as documented in section 9 (a bootloader limitation, not a regression).

### Build 30 — `62856e9`

Found while testing build 29 on the phone (the `twrp-diag` logs):

- **Red "Failed to mount '/system_root'" after wiping a logical partition.**
  The wipe intentionally clears the erofs superblock (section 8.1), so the
  partition has no filesystem and every later mount fails with `EINVAL`.
  Flashing and booting were unaffected, but TWRP showed the red `fail_mount`
  GUI error at boot and after every "Updating partition details". Patch 0021
  keeps that message in `recovery.log` for `Is_Super` partitions and no longer
  raises a GUI error, since the failure is expected and there is nothing to fix
  from the GUI. (`Install Image` still works.)
- **The diagnostic log now shows where `.twrps` is stored.** `twrp-diag.sh`
  reports `/cache/recovery/.twrps` (the patch-0020 location) and the
  `InfoManager loading from …` / `InfoManager saving …` lines from
  `recovery.log`, so settings persistence is verifiable from `diag.txt` alone.

Build 30 was flashed on the phone and the new logs confirm it:

- the settings file is read back after a reboot:
  `InfoManager loading from '/cache/recovery/.twrps'`;
- wiping `/system_root` no longer shows the red error; `recovery.log` keeps a
  single `Unable to mount '/system_root'` line and the operation ends with
  `operation_end - status=0`;
- the new `recovery.log` has no `E:` line and no GUI error.

### Build 29 — `4d14983`

Two fixes found while testing build 25 on the phone (`twrp-diag` logs):

- **TWRP settings still reset on reboot.** Patch 0020 stored `.twrps` on
  `/metadata/recovery/`, but TWRP and vold mount `/metadata` read-only for the
  metadata-encryption key directory (`/proc/mounts` shows `md_udc /metadata ext4 ro`).
  `mkdir` failed with `EROFS`, `fopen` failed too, and `InfoManager` returned -1
  without TWRP noticing (the log still said "Saved settings file values").
  The settings now go to `/cache/recovery/.twrps`: `/cache` is a real ext4
  partition, is mounted read-write during boot (TWRP already writes
  `/cache/recovery/.version` there), and survives a reboot. Patch 0020 also
  logs a real error when the save fails, instead of the misleading "Saved"
  message.
- **Wiping/flashing `super` partitions failed.** Two separate causes:
  Samsung's `super` metadata marks every logical partition read-only
  (`liblp attr=0x1`), so the `dm` node is read-only and `mkfs`/`dd` fail with
  `EACCES`; and all eight partitions are **erofs**, which TWRP cannot format
  (there is no `mkfs.erofs` in the recovery ramdisk). Patch 0008 now
  unmounts the `dm` node and remaps it writable through liblp before a wipe,
  and adds an erofs wipe path that clears the superblock so the partition is
  empty and ready for `Install Image`. Changing the filesystem to
  ext4/f2fs (Advanced Wipe → Repair or Change File System) works as well.
  `Install Image` already used the same writable remap; it now shares one
  helper with the wipe path.

### Build 25 — `c5d3cee`

Fixes for the four issues reported by Doorriiaann (GitHub issues #2–#5):

- **#2 — `init.recovery.samsung.rc` was never imported.** TWRP's `init.rc`
  imports only `/init.recovery.${ro.hardware}.rc`, so the file that creates
  `/efs` and `/sec_efs` was dead code. `init.recovery.mt6768.rc` now imports
  it explicitly (`import /init.recovery.samsung.rc`).
- **#3 — fastbootd does see the logical partitions.** Section 8.5 corrected:
  `fastboot getvar all` lists all eight `super` partitions
  (`is-logical:…:yes`); only *flashing* them is limited by the read-only
  `super` metadata.
- **#4 — the build fingerprint/description were hard-coded to A145PXXSDDZH1.**
  TWRP now reads the real `ro.build.fingerprint`, `ro.build.description` and
  `ro.build.version.*` from the installed system
  (`TW_OVERRIDE_SYSTEM_PROPS` in `BoardConfig.mk`); the values in
  `twrp_a14m.mk` are kept only as a fallback for when `/system` cannot be read.
- **#5 — Backup preselected `/data`, and its failure deleted the images already
  written.** New patch 0019 stops TWRP from preselecting `/data` on
  dynamic-partition devices (`tw_backup_list` now defaults to empty); `/data`
  keeps `backup=1` in the fstab, so it can still be backed up on unencrypted
  firmware.

TWRP settings no longer reset on every reboot:

- **Settings were lost because `/data` cannot be decrypted.** TWRP only sets
  `tw_settings_path` after a successful `/data` decrypt (`/data/recovery/`), so
  on this phone the value stayed empty and `.twrps` was written to the ramdisk
  under the relative name `TWRP.twrps` and disappeared on reboot. Build 25
  added a fallback to `/metadata/recovery/` (superseded in the next build:
  `/metadata` is read-only, so the file still was not written).

### Build 23 — `dabe5f4`

- Patch 0014 rewritten: instead of `execl` in the same process (which hung),
  `rebootfastboot.sh` writes the BCB itself (`boot-recovery` + `recovery\n--fastboot`)
  and TWRP is restarted with
  `RESTART2("recovery")`; fastbootd comes up on the next boot as a
  fresh process.
- New patch 0018: when `ReadDefaultFstab()` fails, `get_misc_blk_device()`
  falls back to `/dev/block/by-name/misc`; previously
  `failed to read default fstab` meant the BCB was neither read nor
  written.
- Patch 0017 rewritten: the `transient` trigger (which works inverted on this
  driver) was dropped; the vibrator is turned on by writing `brightness` directly and
  turned off in a separate thread. The "always on + cuts out on touch" problem is fixed.
- `init.recovery.mt6768.rc` writes `trigger=none` and `brightness=0`
  in `on fs` and `on boot` so that the motor is off from the
  start.
- Patch 0016: fallback to the battery zone when the recovery kernel has no CPU zone at all;
  the displayed number is the battery temperature (section 8.5).
- `twrp-diag.sh`: the vibrator is logged before and after the trigger test, and at the end
  `trigger=none`/`brightness=0` is restored.
- Verified output (GitHub Actions run number 23, ID `43225710875`,
  commit `dabe5f4`; the boot header differs from build 21 only in the ramdisk size and
  digest):
  `recovery.img` = `23e2c99b27eea82b859dc0f852bdf290`,
  `twrp_a14m.tar.md5` = `d53f4f01d14300599c35e357fc0cbbed`.
  Checked in the ramdisk: `rebootfastboot.sh` (0755), `trigger none`/
  `brightness 0` in the rc, and the battery fallback string and `by-name/misc` in the
  libraries are present.
- Tested on the phone and confirmed from the MicroSD logs:
  - `rebootfastboot.log`: `boot-recovery` and
    `recovery\n--fastboot` correctly written to `misc`.
  - `last_kmsg`: `init: starting service 'fastbootd'` and
    `fastbootd: initializing functionfs`, then
    `reboot: Restarting system with command 'recovery'`.
  - dmesg: `trigger=[none]`, `brightness=0` and 80ms vibration pulses only
    on touch (no staying on permanently).
  - `diag.txt`: `thermal_zone6/7` (battery) = 36°C and the message
    "No CPU thermal zone in this kernel; using the battery zone".

### Build 21 — `75e9a52`

- Patch 0014: **Reboot → Fastboot** fixed by re-executing `recovery --fastboot`
  in the same PID; no more soft reboot into TWRP.
- Patch 0015: **Wipe Dalvik** no longer fails the whole operation when `/data` is
  missing; the `/cache` paths are wiped and the specific message "Unable to mount
  /data" is shown.
- Patch 0016: the CPU temperature is shown by detecting the `mtktscpu` zone (and name-based fallbacks)
  instead of `thermal_zone0`.
- Patch 0017: vibration works in recovery by selecting the `transient` LED trigger;
  fallback to `timed_output` and `brightness`.
- `twrp-diag.sh`: added thermal zones, vibrator/trigger status, vibrator
  modules, and TWRP haptics and temperature settings to `diag.txt`.
- Verified output (GitHub Actions run `43210526874`):
  `recovery.img` = `385a68bf44011c9190b621e9c2297d4f`,
  `twrp_a14m.tar.md5` = `cda7490defa69f6c86a1218cbc6ed5d3`.

### Build 20 — `363347a`

- Patch 0012: logical partitions with `wipeingui` are visible in **Advanced Wipe**
  (backup still managed).
- Patch 0013: **Reboot → Recovery** fixed by writing the BCB and a direct `RESTART2`;
  no more "soft reboot" back into TWRP itself.
- `rebootrecovery.sh`: clearing command/status, writing `boot-recovery`,
  verifying with `od`, and copying the evidence to `/sdcard`, `/external_sd`, `/cache`.
- `twrp-diag.sh`: added a dump of the `misc`, `boot_para`, `para` partitions
  and copying of `/proc/last_kmsg` and `/tmp/rebootrecovery.log`.
- `flashimg=1` flag for all eight logical partitions.

### Build 19 — `6fae5cf`

- Read-only mounting of the `super` partitions (`fsflags=ro`) and fixes to the
  fstab flags; removal of dead entries.
- `efs`/`sec_efs` are temporarily made read-write during decryption.
- Improved detection and saving of `twrp-diag` on `/metadata` and MicroSD (exFAT).

### Build 18 — `e4e351b` and earlier

- Removed APEX to fix the `twrp.apex.loaded=false` errors.
- Added `flashimg` and attempted writing to logical partitions.
- Built the decryption stack (KeyMint AIDL + TEEGRIS + gatekeeper) and discovered
  that the bootloader does not run the TEE in recovery mode.

---

## 13) Re-extracting the prebuilts

If you have updated the phone's firmware:

```bash
cd device/samsung/a14m
./tools/extract_from_recovery.sh /path/to/recovery.img
```

The script reads the v2 boot header, computes the offsets from the page size,
extracts `prebuilt/kernel`, `dtbo.img`, `dtb.img`, unpacks the ramdisk
(gzip/lz4/xz/lzma/bzip2), puts `lib/modules/*` into `prebuilt/modules/`, saves
the stock `init.recovery*.rc` and `recovery.fstab` under `tools/` for
comparison, and prints the MD5s. It does **not** touch the customized files in
`recovery/root/`; merge any stock rc changes manually. Requirements: `python3`
and the corresponding compression tool (`lz4` for this device).

Afterwards update the board name, `os_patch_level` and fallback fingerprint
from the new header/props, as described in section 3.

---

## 14) Warnings

- Never flash `preloader`, `lk`, `tee1` or `tzar`; doing so risks a hard
  brick. This tree targets `recovery` only.
- Unlocking the bootloader permanently sets `Warranty Bit` to 1 (Knox trip).
- `PLATFORM_SECURITY_PATCH` is set to `2099-12-31` so that anti-rollback doesn't block
  booting the custom image.
- Before doing anything, back up your important data and keep your own stock firmware
  files (`AP`, `BL`, `CSC`).

---

## 15) References

- Manifest: `minimal-manifest-twrp/platform_manifest_twrp_aosp`, branch `twrp-12.1`
- TWRP source: `TeamWin/android_bootable_recovery`, branch `android-12.1`
- fstab and partition names: `system/etc/recovery.fstab` inside the stock ramdisk
  (`tools/stock_recovery.fstab` for comparison)
- Panel/touch/backlight names: `dtbo.img` and the stock modules
- Similar trees (for comparison only, not copied): `twrpdtgen/android_device_samsung_a14m`,
  `forforksake/recovery_device_samsung_a14m`

---

## License

```
SPDX-License-Identifier: Apache-2.0
```

The prebuilt files (kernel, DTB/DTBO and modules) belong to Samsung/MediaTek
and are distributed under the stock firmware's license.
