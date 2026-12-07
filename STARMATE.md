# Starmate

This is crow-misia/libwebrtc-bin (see LICENSE), forked so Starmate's Android MediaSoup kit
(creativefrenzy/starmate-mediasoup-android) can use WebRTC M137 with H.265.

Branch `starmate-h265` starts at upstream tag `137.7151.3.1`, the build the kit used before. It changes:

- `build/android/Makefile`: `rtc_use_h265=true`. Standalone WebRTC sets it from
  `proprietary_codecs`, which is off, so upstream's package has no H.265 RTP packetizer or
  depacketizer. The Java side (`HardwareVideoEncoderFactory`, `MediaCodecVideoDecoderFactory`)
  already lists H.265 on Android 10+.
- `.github/workflows/build.yml`: Android only. It runs on ubuntu-24.04 with upstream main's action
  versions and without ccache, checks that every ABI's `libwebrtc.a` has the H.265 objects, and on a tag push
  publishes `libwebrtc-android.tar.xz` as a release.
- `scripts/fetch_webrtc.sh`: syncs straight at `WEBRTC_COMMIT` (`gclient config`, then `gclient sync -r`).
  Upstream's `fetch` first syncs WebRTC main's HEAD, whose DEPS names a clang-format commit that
  chromium.googlesource.com answers with HTTP 400; tag `-h265.1` failed there.
- `patch/android_audio_mixer.patch` (from `-h265.3`), applied by `build/android/Makefile`: two WebRTC
  files. `PeerConnectionFactory.Builder` gets `setAudioMixer(long)`, and
  `sdk/android/src/jni/pc/peer_connection_factory.cc` puts that `webrtc::AudioMixer*` into
  `PeerConnectionFactoryDependencies::audio_mixer`. With 0, the default, WebRTC makes its own mixer
  as before. The kit's 3D rooms pan voices in a mixer of their own. The workflow checks the setter
  is in the jar.
- `patch/android_field_trials.patch` (from `-h265.4`), applied after the mixer patch, in
  `sdk/android/src/jni/pc/peer_connection_factory.cc`: `initializeFieldTrials` with the same trials as
  those installed does nothing, and disposing a factory no longer clears the field trials. Before, a second
  factory's `initialize` freed the trials string under the first factory's threads, and disposing one
  factory left the others with no trials. The kit runs two factories (the main engine and a 3D room's).
  The workflow checks each ABI's `peer_connection_factory.o` now reads the installed trials.
  Still a hazard: a *different* trials string (or null) installed while a factory lives is replaced
  and the old one freed, as before. The patch is safe only because the kit installs one constant string
  per process (`VartunoRtcEngine` and `RoomEngine` hold the same `FIELD_TRIALS`).

## Releases

Tags are `137.7151.3.1-h265.N`. The kit's `core/scripts/get-deps.sh` downloads
`https://github.com/creativefrenzy/libwebrtc-bin/releases/download/<tag>/libwebrtc-android.tar.xz`
and checks its SHA-256 against the kit's VERSIONS.

- `137.7151.3.1-h265.2` (2967a77): the first release, SHA-256 `484eae775d2a576941d4ee5a2b9e0580a439784b20354a425f84ca3ca520f1b3`.
  `-h265.1` has none.
- `137.7151.3.1-h265.3` (31f178a): `setAudioMixer`, SHA-256 `640765ab44a55fa344734ad3393887a49c444383cf9d2bdba9ea3b5307c38d54`.

The kit does not need `RTC_ENABLE_H265`. WebRTC keeps it in its private `common_config`, and the
only WebRTC header the kit reaches that checks it (`media/base/sdp_video_format_utils.h`, from
libmediasoupclient's `ortc.cpp`) uses it to hide one function declaration.

Do not sync this fork's `main` or push `m*` branches: upstream's workflow there builds every
platform.
