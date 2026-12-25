# FF Panel 5656 — Monite OB56, local build

This project updates the supplied monite source for the previously supplied
OB56 UnityFramework and global-metadata.dat. The activation server, key/UDID
checks, offset downloads, login timeout crash and legacy byte patches are
excluded. No activation API or server IP is required. Local game runtime calls
are still required. Opening the Telegram channel uses the normal network/browser.

The dylib is injected into the game process; it is not a standalone TrollStore
TIPA. Only a loaded arm64 image with UUID
`58BED749-D178-303A-A66E-5B9B513B92BC` is accepted. A missing or different image
keeps game features inactive and is shown in INFO. Do not replace that check
with a different UUID without mapping its binary first.

## Changes

- 38 methods and four fields mapped from the supplied OB56 metadata and binary.
  The full signatures and provenance are in `reports/ob56_mapping.json`.
- Correct trailing MethodInfo argument, static versus instance calls, camera
  overloads, SetAimRotation bool argument and Vector3 return ABI.
- Nickname uses its own method rather than the IsLocalPlayer address.
- Player dictionary uses inflated runtime field offsets, entry size and tombstone
  handling. Stationary players no longer fail the old movement filter.
- Bone positions use mapped Transform getters. Visibility uses Player.IsVisible;
  the unverified legacy Raycast signature is removed.
- Fast weapon swap invokes the mapped ResetSwapWeaponTime method. No Recoil and
  Force 120 FPS have no validated replacement here and are shown as unavailable.
- Reset Guest is an explicit action with confirmation. It requests the mapped
  GarenaMSDKMgr.ResetGuest only when the SDK is ready and no live match/local
  player pair is present. It does not promise account creation or retention.
- INFO shows local mode and has the channel button. The channel opens once when
  the overlay first starts. Open/close the menu with a three-finger double tap.
- The title/channel have a local SHA-256 seal. Changing their bytes triggers
  abort; an experienced binary modifier can still bypass a client-side check.

## Build

Requires LLVM clang++, ld64.lld and an installed iPhoneOS SDK. This build targets
arm64 iOS 15+. Linux builds also need matching libc++ headers.

```bash
python3 tools/build.py --sdk /path/iPhoneOS16.5.sdk
```

Select compiler/linker with `--cxx` and `--linker`, and Linux libc++ includes with
`--libcxx`. A Theos Makefile is also included. Output is under `out/`.
The delivered dylib has no embedded signing certificate. Sign the modified app
with your installation tool as required by its installation method.

## Validation limits

Cross-compilation/linking and host tests cover managed-call arguments, dictionary
entries, guest-reset guards and local title/channel mutation detection. Mach-O checks cover arm64,
load dependencies and absent activation endpoints. No iPhone execution or game
feature behavior has been tested in this environment.
