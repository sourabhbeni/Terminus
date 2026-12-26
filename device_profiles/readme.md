# Device profiles

Exact machine/build records used while deriving Terminus target profiles.
They are evidence for bring-up, not runtime-loaded configuration; the active
table lives in [target_profile.m](../sources/krw/target_profile.m).

Kernel addresses, ANE geometry and build metadata are never transferred
between profile rows.

`iPhone18,2 / 24B156` was derived from its exact kernelcache and tested on
iPhone 17 Pro Max hardware for mapped kernel I/O, acknowledged bulk I/O, and
the SpringBoard RemoteCall demonstration. See
[`IPHONE18_2_24B156.md`](../docs/IPHONE18_2_24B156.md) for the offset evidence
and boot-scoped cleanup limit.

## Runtime-validated ports

- `iPhone18,1` / `24A446` (iPhone 17 Pro, iOS 27.0.1): mapped kernel
  read/write, the acknowledged bulk session and the SpringBoard RemoteCall
  overlay are runtime-validated on the exact kernel and AppleH16ANEInterface
  artifacts recorded in the profile. RemoteCall cleanup is boot-scoped and
  requires a reboot. This is not a root, persistence, SPTM-bypass, or
  complete-jailbreak claim.

- `iPhone18,2` / `24A446` (iPhone 17 Pro Max, iOS 27.0.1): derived
  2026-12-26 from the exact Apple CDN kernelcache (byte-identical, same
  SHA-256, to the iPhone18,1/24A446 kernelcache) and runtime-validated
  on iPhone18,2 hardware the same day: KRW PROOF PASS, KRW_API PROBE
  PASS, kernel I/O conformance passed. See
  [`IPHONE18_2_24A446.md`](../docs/IPHONE18_2_24A446.md).
