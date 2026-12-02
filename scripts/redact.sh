#!/bin/bash
# Redact device identifiers from text dumps.
# Usage: SERIAL=<serial> IMEI=<imei> redact.sh <in> [<out>]   (stdout if no out)
# Covers: serial, IMEI/MEID (14-16 digit runs), MAC/BT addresses, fastboot serialno/imei/meid
# lines, the Android ID inside net.hostname, and persist.sys.timezone.
set -e
in="$1"; out="${2:-/dev/stdout}"
: "${SERIAL:?set SERIAL}" "${IMEI:?set IMEI}"
sed -E \
  -e "s/${SERIAL}/[SERIAL-REDACTED]/g" \
  -e "s/${IMEI}/[IMEI-REDACTED]/g" \
  -e 's/\b[0-9]{14,16}\b/[IMEI-REDACTED]/g' \
  -e 's/\b([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b/[MAC-REDACTED]/g' \
  -e 's/((serialno|imei|meid|iccid|imsi|esn)[^:]*:[[:space:]]*).*/\1[REDACTED]/I' \
  -e 's/android-[0-9a-f]{16}/android-[ANDROID-ID-REDACTED]/g' \
  -e 's/(persist.sys.timezone\]: \[)[^]]*/\1REDACTED/' \
  "$in" > "$out"
