# iPhone 17 Pro / iOS 27.0.1 (24A446) validation

Device: iPhone 17 Pro (`iPhone18,1`), iOS 27.0.1, build `24A446`.

These are the success transcripts from the 17 Pro port. The kernel addresses
in the logs are offset by the run's KASLR slide and belong to the exact build.

| Test | Result | Transcript |
|---|---|---|
| KASLR + KRW proof | `KREAD PASS`, `KWRITE PASS`, `KRW PROOF PASS total_ms=126837`, `KRW_API PROBE PASS` | [krw-proof-pass.log](krw-proof-pass.log) |
| Acknowledged bulk I/O | `KBULK PROBE PASS`, `KRW_API BULK_PROBE PASS` | [bulk-probe-pass.log](bulk-probe-pass.log) |
| SpringBoard RemoteCall | `RC DUO CALL overlay=PASS`, `RC DUO PASS`, `RemoteCall overall=PASS` | [demo-success.log](demo-success.log) |

The Demo command completed with process exit code 0 after reaching
`UI phase=5 (done!)`. The RemoteCall cleanup record is:

```text
RC DUO CLEANUP target_handler_retained=1 reason=threads-ro-rotated reboot_required=1
```

The device must be fully rebooted before another test. The RemoteCall overlay
does not disappear when the Demo app exits.

## Transcript SHA-256

```text
f5bbaf7f8dd391ef2b31e9d6dfb4365a45b067cd7222cb18cdb7d711c8692a68  bulk-probe-pass.log
ef883878d10d25e3cd86a9efbf971796dddf7632910cdf6b8fe72d88c0c8b557  demo-success.log
ca1eb77cbb7da1fddb23daef8479aec579aa3487ccb83346d63da312b57a35df  krw-proof-pass.log
```

The per-device profile and offset records are in
[device_profiles/iphone18,1-24a446.json](../../../device_profiles/iphone18,1-24a446.json).
The build and cleanup guide is [docs/IPHONE18_1_24A446.md](../../IPHONE18_1_24A446.md).
