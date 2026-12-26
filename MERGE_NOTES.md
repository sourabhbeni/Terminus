# Merge notes

Base: GenericCoding/Terminus (build.sh + GitHub Actions workflow)
Merged: Revealer-team/Terminus PR #8
  - 01328d7 Add iPhone18,2 24B156 target and RemoteCall offsets
  - c664065 Clarify validation scope and offset labels
Merge commit: 2c5829b on branch merged-pr8. No conflicts.

Build (Mac): ./build.sh  -> build/Terminus.ipa (unsigned)
Or push to a branch named gh-actions / run the workflow manually
(workflow_dispatch) to build on GitHub Actions (macos-12) and download
the IPA artifact. Note: workflow triggers on push only for branch
"gh-actions", not main.

Not compile-tested here (Linux, no Xcode/iOS SDK).
