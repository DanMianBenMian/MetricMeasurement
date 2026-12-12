# MetricMeasurement (cloud build fork)

Upstream: https://github.com/abooodix0/SysMetricMeasurement

CocoaTop-inspired iOS process monitor. Non-jailbroken: uses `MetricMeasurement.framework` (private Framework, no special entitlement) trace service to list all running processes with live CPU/RAM readings.

**Modifications from upstream**:
- `TARGETED_DEVICE_FAMILY` changed from `1` (iPhone only) to `1,2` (iPhone + iPad).
- Added `.github/workflows/metricmeasurement-build.yml` for unsigned IPA cloud build.

## Build

Trigger `metricmeasurement-build` workflow on `main`; download the `MetricMeasurement.ipa` artifact. The IPA is **unsigned** - sign with your own development/distribution certificate before sideloading (e.g. Sideloadly, AppleCertTool).

## Supported

iOS / iPadOS 26.0 - 27.2.1 (deployment target 26.0). Tested device: iPad10 A14 / iPadOS 27.0 beta 2.

## Features

- Overall CPU % and used RAM updating ~1/sec
- Process list with command, PID, thread count, memory footprint; sortable/searchable
- Detail view: CPU time, memory, thread states, I/O counters (cumulative since process start)
- Share latest trace
