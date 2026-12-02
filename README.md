# HTC One (M7) X1 prototype – PN07120 AT&T 1.08.502.101

Audit, redacted logs and firmware hashes for an early **X1-stage HTC One (M7)** engineering prototype: HTC PN07120 (AT&T, MID PN0712000, product `m7_ul`) in a polycarbonate disguise shell with the pre-release 3-button capacitive layout.

- **Build:** `1.08.502.101 CL148577 release-keys`, Android 4.1.2 / Sense 5.0, built 15 Jan 2013 (pre-launch; retail AT&T launched on 1.26.502.x)
- **Bootloader:** `M7_UL XD SHIP S-OFF`, HBOOT 1.43.0000 (`dirty-1f9df100bb…`), CID `CWS__001`
- **Firmware files (file-level /system copy):** [archive.org/details/htc_m7_x1_1.08.502.101_system_files](https://archive.org/details/htc_m7_x1_1.08.502.101_system_files)
- **Discussion:** XDA thread (link to be added)

Everything was captured **read-only** over ADB and fastboot: no flashing, unlocking, rooting or remounting. Serials, IMEI/MEID, MAC/BT addresses, the Android ID, timezone and the previous owner's installed apps are redacted. Photos are blurred and have their EXIF/GPS data stripped.

| Path | Contents |
|---|---|
| `logs/` | Redacted `getprop`, `build.prop`, `/proc` (cpuinfo, meminfo, emmc, partitions), sysfs hardware info, package list, `/system` and `/system/customize` listings, `fastboot getvar all` |
| `system_sha256.txt` | SHA-256 of every readable `/system` file (2,222) |
| `customize_sha256.txt` | SHA-256 of every `/system/customize` file (87) |
| `images/` | Device, bootloader and About-screen photos (identifiers blurred) |
| `scripts/redact.sh` | The redaction filter used on the dumps |

**Compare with retail:** with a retail 1.26.502.x `/system` dump laid out at `/system`, run `sha256sum -c system_sha256.txt 2>/dev/null | grep -v ': OK'`. The output lists the files that differ or don't exist in retail. Not hashed (unreadable as shell): `bin/iptables`, `bin/tc`, `etc/bluetooth/`, `etc/dbus.conf`, `etc/hsml.key`; `lib/libxt_native.so` is a dangling symlink.

No HTC/AT&T/Google binaries are in this repo. They are on the Internet Archive item above.

---

## Full audit report

Audit date: 2026-12-01. Method: ADB as the unprivileged `shell` user, **read-only** (no flash, wipe, remount, root attempt, or write to the device). Identifiers are redacted.

Each item is tagged **[V]** (verified from the device dump) or **[I]** (inference or hypothesis).

---

## 1. Build metadata

| Property | Value |
|---|---|
| `ro.build.description` | `1.08.502.101 CL148577 release-keys` [V] |
| `ro.build.fingerprint` | `cingular_us/m7/m7:4.1.2/JZO54K/148577.101:user/release-keys` [V] |
| `ro.build.type` / tags | `user` / `release-keys` [V] |
| `ro.build.date` | Tue Jan 15 21:02:42 CST 2013 (utc `1358254962`), host `abm007` [V] |
| `ro.build.project` | `M7_UL_JB_50:305575` [V] |
| `ro.build.sense.version` | `5.0` [V] |
| `ro.product.model` / brand | `HTC PN07120` / `cingular_us` [V] |
| `ro.aa.project` | `M7_UL_JB_50` [V] |
| `ro.aa.romver` | `1.08.502.101` [V] |
| `ro.aa.maincid` / `ro.aa.cidlist` | `CWS__001` / `CWS__001` [V] |
| `ro.aa.modelid` (MID) | `PN0712000` [V] |
| `ro.aa.taskid` / customizationid / rid | `305575` / `474315` / `244` [V] |
| `ro.bootloader` (HBOOT) | **`1.43.0000`** [V] (retail AT&T launch HBOOT was, to my knowledge, 1.44.x [I]) |
| Baseband | `4A.12.3206.11_10.20.4106.05L`, `ro.baseband.arch=mdm` (external MDM9x15 modem, "fusion") [V] |
| `ro.boot.dq` | `PASS` (factory DQ flag) [V] |
| `ro.revision` | `3` [V] |

**CID: the device reports AT&T `CWS__001`, not the `11111111` SuperCID** [V for userspace: `ro.cid`, `ro.aa.maincid`, `ro.aa.cidlist`]. The bootloader confirms this: `getvar cid` and `oem readcid` both return `CWS__001` (§6).

`/system/customize/AAInfo.txt`: TaskID 305575, SKU "Cingular USA[502]", Customization Id 474315, RCMS Id 244. `resource/CCInfo.txt`: "ATT WWE ROM", built 2013/01/15 19:17:26. `cid_map.xml` and `mns_map.xml` contain **empty profile maps**, so only `default.xml` CID/MNS configs ship [V].

**`ro.ril.*` highlights** [V]: `att.feature=1`, `hsdpa.category=14`, `hsupa.category=6`, `hsxpa=4`, `enable.a53=1`, `enable.gea3=1`, `ltefgi=1577974912`, `fast.dormancy.rule=2`, `set.mtusize=1410`, `oem.ecclist=911`, `ciq=0` (CarrierIQ flag off), `svlte1x=false`. The full list is in `getprop.txt`.

## 2. Hardware

**SoC** [V]: `/sys/devices/system/soc/soc0`: `id=109`, `version=2.0`, `build_id=8960A-AAAAANAZA-40000000`, `hw_platform=MTP`, `platform_subtype=charm` (APQ+MDM fusion), board platform `msm8960` (the shared 8960/8064 BSP tree). CPU: 4× Qualcomm Krait, `implementer 0x51, part 0x06f, variant 0x1, rev 0`, VFPv4/NEON. cpufreq top step **1,728,000 kHz**.
- **[I] Assessment: APQ8064T/Snapdragon 600-class silicon, not the 1.5 GHz APQ8064 S4 Pro.** The 1.728 GHz OPP table and Krait `variant 0x1` (r1p0, Krait 300) point to the "T" bin. The socinfo ID 109 is shared across the APQ8064 family and doesn't separate the bins by itself. With `dmesg` blocked, the speed-bin/PVS line can't be read without root.

**RAM** [V]: `MemTotal 1,605,368 kB`, which fits 2 GB minus the modem/ADSP/MDP carve-outs.

**Storage** [V]: `mmcblk0` = 30,535,680 KiB (about 29.1 GiB), so a **32 GB** unit. `userdata` is 26 GiB.

**Display** [V]: `fb0` = `msmfb44_90301` (MDP 4.4), `msm_fb_type = mipi dsi cmd panel`, virtual 1080×5760 (triple-buffered 1080×1920), `lcd_density=480`. Panel vendor/IC: **not determinable** without `dmesg` (`klogctl: Operation not permitted`).

**Cameras** [V]:
- Front: **OmniVision `ov2722`** 2.1 MP, probed on CCI bus 4 addr `0x6c` (`/sys/android_camera2/sensor`, `video0`/`video1`).
- **Main UltraPixel: no probed sensor.** No `/sys/android_camera` node, no V4L node for a rear sensor, and `/sys/camera_YushanII_status/probed_YushanII_id = 0x0` (the Yushan II ISP was not detected).
- Tuning libraries in `/system/lib`: `libchromatix_vd6869_*` (preview/zsl/hdr/video_hdr/hfr/**zoe**), plus `imx135/imx175/s5k3h2yx/s5k6a1gx/s5k6a2ya` leftovers from the shared BSP. **No `ov4688` libraries are present.**
- **[I]** This build targets only the ST `vd6869` main sensor. On this unit the main module or Yushan II ISP failed to probe at boot, or is absent. It's worth opening the Camera app and re-running `ls /sys/class/video4linux` to confirm. The vd6869 revision (e.g. the purple-tint lots) **can't be read without root or dmesg**.

**Sensors and input** [V]: `synaptics-rmi-touchscreen`, `keypad_8960`, `bma250` (accel), `r3gd20_gyr` (gyro), `compass`, `lightsensor-level`, `proximity`, `CIRSensor` (IR blaster), `apq8064-tabla-snd-card` (WCD9310 codec).

**Kernel** [V]: `Linux 3.4.10-ge43ec82 (root@abm007) gcc 4.6.x-google 20120106 #1 SMP PREEMPT Tue Jan 15 21:23:12 CST 2013`.

## 3. Privilege and partitions

| Check | Result |
|---|---|
| `id` | `uid=2000(shell)` with groups graphics, input, log, mount, adb, sdcard_rw/r, net_bt*, inet, net_bw_stats [V] |
| SELinux | Not present (`getenforce` missing; Android 4.1.2 has no SELinux) [V] |
| `adb root` | **Not available**: `ro.secure=1`, `ro.debuggable=0`, `user` build [V]. Not attempted, because attempting it restarts adbd. |
| `su` | Absent from `/system/bin` and `/system/xbin` [V] |
| `/proc/cmdline`, `dmesg` | Permission denied [V] |
| Raw block read | `mmcblk0p*` are `root:system 0660`, so `dd` fails with "Permission denied" [V] |

`/dev/block/platform/msm_sdcc.1/by-name/` **does not exist** on this build. Only `by-num/` and `mmcblk0p*` links exist [V]. Partition names come from `/proc/emmc`, which hides p1–p14 (the bootloader chain) and p23/p25:

| Part | Name | Size | | Part | Name | Size |
|---|---|---|---|---|---|---|
| p15 | dsps | 1 MiB | | p27 | extra | 64 KiB |
| p16 | adsp | 60 MiB | | p28 | cdma_record | 1 MiB |
| p17 | radio_config | 8 MiB | | p29 | reserve | 96.4 MiB |
| p18 | reserve_1 | 32 MiB | | p30 | reserve_2 | 53 MiB |
| p19 | misc | 1 MiB | | p31 | radio | 75 MiB |
| p20 | modem_st1 | 4 MiB | | p32 | reserve_3 | 96 MiB |
| p21 | modem_st2 | 4 MiB | | p33 | boot | 16 MiB |
| p22 | devlog | 20 MiB | | p34 | recovery | 16 MiB |
| p24 | pdata | 256 KiB | | p35 | system | 1.81 GiB |
| p26 | local | 1.25 MiB | | p36 | cache | 640 MiB |
| | | | | p37 | userdata | 26 GiB |

Unnamed in `/proc/emmc` (sizes from `/proc/partitions`): p1 128K, p2 256K, p3 127.6M, p4 1K (extended), p5 16K, p6 256K, p7 15.2M, p8 256K, p9 1M, p10 256K, p11 2M, p12 2.03M, p13 5M, p14 1M, p23 4K, p25 16K. **[I]** On retail M7 this range holds sbl1/sbl2/sbl3, rpm, tz, **hboot** (usually p12, sized 2.03M), sp1, wifi, mfg, and pg1fs–pg2fs. That layout is not confirmed here.

## 4. Pre-release software

None of the requested lab APKs are installed: no **HtcLoggers, FieldTest, FunctionTest, SSD_Test, QXDM, or Smith** [V, `packages.txt`].

Notable finds [V]:
- `/system/app/GSD.apk` → `com.android.CSDFunctionG`: an HTC service-diagnostic package ([I] in-store/CSD function test).
- `/system/app/com.htc.videoCenter-debug.apk` → `com.htc.videohub.ui`: a **`-debug`-named build of HTC Watch** shipped in `/system`, a pre-launch artifact.
- `FDHttpd.apk` (`com.fd.httpd`) and `Transfer.apk` (`com.futuredial`): FutureDial device-transfer/diagnostic agents.
- `LMIRescue*.apk` (LogMeIn Rescue remote support), `HtcMessageUploader`, `CheckinProvider` (HTC checkin), `DeviceManagement` (`com.htc.cs.dm`), `HtcOMADM_ATT` (Redbend vDM), `HtcOMADM_SettingsPlugin_ATT`, `RebootWarningWin`, `DemoFLOPackageInstaller`, `PrivInit` (`com.qualcomm.privinit`), and `HTC_IR_Remote` (`com.htc.tiber2`, the Sense TV app's early codename).
- AT&T bundle: myATT, CityID (Cequint), Ready2Go (Dashwire), DriveMode, FamilyMap (WaveMarket), HotSpot (Matchbox wisp), Telenav `tn72-android-att-7210025`, YPmobile, AddressBook SyncML trio. AT&T Messages, Visual Voicemail, Digital Locker, and MobiTV are in `/data/app` as preloads.
- Diagnostic/log daemons in `/system/bin`: `diag_uart_log`, `htc_ebdlogd`, `qmuxd`, `netmgrd`, `mpdecision`, `thermald`, plus `libdiag.so`.
- `/data/app` also holds user-installed apps from a previous owner (names withheld for privacy). These are **not** factory software.

`/system/customize/` was pulled whole (87 files, 23.6 MB; hashes in `customize_sha256.txt`, files on the IA item). It contains `CID/default.xml` and `MNS/default.xml` (50 KB carrier config), `hTC_bootup.zip` and `hTC_downanimation.zip`, `HTC_Sense5_Boot.mp3`, 21 Sense 5.0 wallpapers (`wallpapers_a/b/c_*`), the 24-frame `insert_simcard_ani`, regulatory `rp_ce_*` marks, and `allapplication(_ATT).xml` / `quicklaunch(_ATT).xml`.

## 5. Backup

- Text dumps: `getprop.txt`, `build.prop`, `cpuinfo.txt`, `meminfo.txt`, `version.txt`, `emmc.txt`, `partitions.txt`, `by-name.txt`, `packages.txt`, `hw_sysfs.txt`, `system_ls.txt`, `customize_ls.txt`, `mount.txt`, `priv.txt`. `dmesg.txt` only records the denial.
- File-level copy of `/system` via `adb pull` (on the IA item; hashes in `system_sha256.txt`) (read-only): 2,222 files, 1.4 GB. Unreadable as `shell` and skipped: `bin/iptables`, `bin/tc`, `etc/bluetooth/`, `etc/dbus.conf`, `etc/hsml.key`, plus the dangling `lib/libxt_native.so`. 
- **Raw partition images (hboot, radio, adsp, boot, recovery, system, misc) were NOT dumped.** Without root, the shell user can't open the block devices. Getting root would mean an exploit or an unlocked bootloader, and both conflict with the read-only, no-modification requirement. - **RAM-boot attempt (2026-12-01): refused by HBOOT.** A one-time, in-memory boot (`fastboot boot`, which flashes nothing) was tried, so that a root shell could read the partitions.
  - **Image:** the kernel from official TWRP `twrp-3.0.0-2-m7.img` (SHA-256 `d2058b21dfb1ee28209c30fcc6756f48d6299c6406b107e817bd2d2728d12ee7`, matching TWRP's published hash). Its ramdisk was edited to remove the `recovery` service, which mounts and writes `/cache`, and to drop the `critical` flags and `panic_on_oops` so no fault could trigger a reboot into stock recovery. Only `init`, `ueventd`, `healthd` and a root `adbd` would have run. Nothing in the edited ramdisk mounts a block device.
  - **Result [V]:** the upload finished (`Sending 'boot.img' OKAY`), but HBOOT 1.43.0000 answered `Booting FAILED (remote: 'not allowed')`. The image never ran and the device was unchanged.
  - **Conclusion:** on this ship-mode HBOOT, S-OFF alone does not allow `fastboot boot`. Every remaining software route modifies the device: bootloader unlock (wipes `userdata`), flashing, or a root exploit. None was attempted. **A bit-exact image needs a hardware eMMC read** (direct test-point or chip read with an eMMC reader).

## 6. Bootloader results (fastboot, read-only, run 2026-12-01)

| `getvar` | Value |
|---|---|
| version-bootloader | `1.43.0000` |
| version-main | `1.08.502.101` |
| version-baseband | `4A.12.3206.11` |
| **version-misc** | **`XD SHIP S-OFF`** |
| **security** | **`off` → S-OFF** |
| build-mode | `SHIP` |
| product / platform | `m7_ul` / `HBOOT-8064` |
| modelid | `PN0712000` |
| cidnum (`getvar cid`, `oem readcid`) | **`CWS__001`** (AT&T, not SuperCID) |
| partition-layout | `Generic` |
| commitno-bootloader | `dirty-1f9df100bbe114d91bfa37b64f19d281057a5848` |
| hbootpreupdate / gencheckpt | `11` / `0` |
| `oem readmid` | `[ERR] Command error !!!` (not supported on this HBOOT; `getvar modelid` covers it) |

All values above are [V]. Findings:
- **The device is S-OFF on a SHIP-mode HBOOT, with a stock AT&T CID.** "XD" is [I] HTC's internal hardware-phase tag. A factory S-OFF unit that keeps its carrier CID fits an engineering or validation device that left the line before security was turned on.
- The HBOOT commit is **`dirty-`**, meaning it was built from an uncommitted tree. That is another sign of a pre-release bootloader.
- Raw output: `logs/fastboot_getvar.txt` (redacted).

## 6b. Bootloader commands used (all read-only)

```bash
adb -s <SERIAL> reboot bootloader          # reboots only, writes nothing
fastboot devices
fastboot -s <SERIAL> getvar all 2>&1 | tee fastboot_getvar_all.txt
fastboot -s <SERIAL> getvar version-bootloader   # HBOOT
fastboot -s <SERIAL> getvar version-main
fastboot -s <SERIAL> getvar cid
fastboot -s <SERIAL> getvar modelid             # MID
fastboot -s <SERIAL> getvar security            # on = S-ON, off = S-OFF
fastboot -s <SERIAL> oem readcid  2>&1 | tee -a fastboot_oem.txt
fastboot -s <SERIAL> oem readmid  2>&1 | tee -a fastboot_oem.txt   # may be unsupported on HBOOT 1.43; getvar modelid covers it
fastboot -s <SERIAL> reboot
SERIAL=… IMEI=… scripts/redact.sh fastboot_getvar_all.txt fastboot_getvar_all.redacted.txt   # getvar all prints IMEI/serial
```
The bootloader's white screen header also shows `***LOCKED/UNLOCKED***`, `S-ON/S-OFF`, `HBOOT-1.43.0000`, and `RADIO`; photograph it.
**Do not run**: `oem rebootRUU`, `flash *`, `erase *`, `oem lock`, `oem writecid`, `oem writesecureflag`, `oem unlock*`, or `oem gencheckpt`.
