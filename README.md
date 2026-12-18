# BASSFORGE

**Real-time bass engine, 10-band graphic EQ and FFT-driven subwoofer visualizer for Windows.**

BASSFORGE sits between your audio source and your speakers. It captures Windows system audio
(WASAPI loopback), a microphone / line-in, or plays audio files directly, rebuilds the low end
with a genuine DSP chain, and shows every kick on a physically animated 12" subwoofer, a
bass frequency analyzer, a waveform, a 64-band spectrum, input-style level meters and a bass
intensity gauge.

Version 1.0.0 · Windows 10 1809+ / Windows 11 (x64) · .NET 8 (self-contained, no runtime install needed)

---

## What is in the box

| Path | What it is |
| --- | --- |
| `artifacts\installer\BassForge-Setup-1.0.0.exe` | Installer (per-user, no admin prompt, Start-menu + optional desktop shortcut, uninstaller) |
| `artifacts\publish\win-x64\BassForge.exe` | Standalone portable build — one self-contained file, just run it |
| `src\BassForge.Core` | Audio engine and DSP library (`net8.0`) |
| `src\BassForge.App` | WPF desktop application (`net8.0-windows`, custom-drawn neon UI) |
| `tests\BassForge.Tests` | 17 DSP / engine regression tests |
| `tests\BassForge.UiTests` | 11 view-model tests (presets, onboarding, persistence, file validation) |
| `docs\` | User guide, architecture, building, troubleshooting, verification record |
| `installer\` | Inno Setup script + build script |
| `artifacts\snapshots\` | Reference screenshots rendered by the app itself |

## Quick start

1. Run `BassForge-Setup-1.0.0.exe` (or copy the portable `BassForge.exe` anywhere and run it).
2. The first launch opens a three-step tour. Click **Start Exploring**.
3. Choose a source on the left: **System Audio**, **Audio Input** or **Media File**.
4. Pick your routing (see *System Audio routing* below).
5. Press the big **START ENGINE / ENGINE ON** button at the bottom left.
6. Shape the low end in **BASS LAB** on the right. Every change is audible immediately and saved automatically.

> **System Audio needs two playback devices.** WASAPI loopback records what one playback
> device is playing, so the processed audio must leave through a *different* device.
> If your PC has only one output (typical with on-board audio), install a free virtual audio
> cable such as [VB-CABLE](https://vb-audio.com/Cable/) and follow the steps below.

### System Audio routing

WASAPI loopback taps a render endpoint *after* the Windows mixer. Playing the processed
signal back to the same endpoint would capture it again and build a feedback loop, so
BASSFORGE refuses that combination and only offers **distinct** devices for capture and
play-through.

**Option A — two real outputs** (e.g. speakers + headphones, or HDMI + speakers)
1. **Capture from** → the device your apps currently play to (usually the default, e.g. *Speakers (Realtek Audio)*).
2. **Play through** → the other device (e.g. *Headphones*).
3. Press the master button. Everything you play in a browser, player or game is captured, enhanced and sent to the second device.

**Option B — one output + VB-CABLE (recommended for single-output PCs)**

With only one physical output you cannot use *System Audio* for the whole PC: capture and
play-through would have to be the same speakers. A virtual cable solves it — apps play into
the cable, BASSFORGE listens on the cable's recording end and outputs to your real speakers:

1. Install VB-CABLE and reboot if asked. Two new endpoints appear: `CABLE Input` (a playback
   device) and `CABLE Output` (a recording device).
2. Open Windows **Settings → System → Sound** and set the default **output** to
   `CABLE Input (VB-Audio Virtual Cable)`. Every app on the PC now plays into the cable.
3. In BASSFORGE choose **Audio Input** on the left. Set **Capture from** to
   `CABLE Output (VB-Audio Virtual Cable)` and **Monitor through** to your speakers or
   headphones (e.g. `Speakers (Realtek Audio)`).
4. Press the master button. Signal flow: *apps → CABLE Input → CABLE Output → BASSFORGE
   DSP → your speakers*. Volume keys, media keys and per-app volume still work normally.

(The `CABLE Input` device also shows up as a *Play through* option in **System Audio** mode,
which is handy in multi-device setups or when you only want to route selected apps through
the cable.)

### Audio Input
Choose any recording endpoint (microphone, line-in, mixer, `CABLE Output`, `Stereo Mix`) as
the **Capture from** device and a playback device as **Monitor through**. Use headphones when
monitoring a live microphone to avoid acoustic feedback.

### Media File
Click the browse icon, pick a WAV, MP3, FLAC, AAC/M4A, OGG Vorbis, WMA or AIFF file, then
**Play**. Seeking, pause/resume and stop are on the same card. Files are decoded to stereo
float at their native sample rate and run through the same DSP chain. Supported decoders:
NAudio `AudioFileReader` (WAV/MP3/AIFF), NAudio.Vorbis (OGG) and the Windows Media Foundation
codecs (FLAC/AAC/M4A/WMA; the status line shows which decoder was used).

## The interface

```
+-----------------------+-----------------------------------------+----------------------+
|  AUDIO ROUTING        |  Status banner · visual sensitivity     |  BASS LAB            |
|  System Audio         |  +-----------------------------------+  |  Bass Boost          |
|  Audio Input          |  |  12" subwoofer (live cone sim)    |  |  Sub/Deep/Mid Bass   |
|  Media File           |  +-----------------------------------+  |  Punch/Warmth/Clarity|
|  Disconnect           |  Waveform (processed output)            |  Distortion · LPF    |
|  Capture / output     |  Spectrum analyzer | Bass freq analyzer  |  Gain · Limiter      |
|  Audio buffer         |                                         |  10-band graphic EQ  |
+-----------------------+-----------------------------------------+----------------------+
|  Master power   |  Preset picker + save/rename/delete |  Level meters · Intensity gauge · Status  |
+-----------------------+-----------------------------------------+----------------------+
```

### Master button — four states
| State | What pressing it does |
| --- | --- |
| Stopped | Starts the selected source (system loopback, input or file) through the engine. |
| Engine ON | Engages **true bypass**: the output cross-fades to the dry signal, delayed to match the limiter's latency so the switch is click-free and phase-aligned. |
| Bypassed | Re-engages processing. |
| Playing a file | Bypass/re-engage works the same; use the file card to pause, resume, seek or stop. |

`Disconnect` releases the devices and stops the stream.

### Bass Lab controls
| Control | Range | What it does |
| --- | --- | --- |
| **Bass Boost** | 0 – 100 % | Master amount of bass reconstruction (0 = dry, 100 = full chain). |
| **Sub Bass** | 0 – 100 % | Low-shelf band around 20 – 60 Hz. Rumble and depth below the kick. |
| **Deep Bass** | 0 – 100 % | 60 – 100 Hz band. Weight of bass lines and 808s. |
| **Mid Bass** | 0 – 100 % | 100 – 250 Hz band. Punch and body of drums/bass guitars. |
| **Bass Punch** | 0 – 100 % | Transient emphasis on kick attacks (not average loudness). |
| **Bass Warmth** | 0 – 100 % | Even-harmonic (2nd/4th order) saturation on the low band. |
| **Bass Clarity** | 0 – 100 % | Upper-bass harmonic excitation so bass stays defined on small speakers. |
| **Bass Distortion** | 0 – 100 % | Parallel waveshaping of the enhanced lows. |
| **Low-Pass Filter** | 80 Hz – 20 kHz (log) | Linked 24 dB/oct Linkwitz-Riley low-pass. 20 kHz = effectively open. |
| **Output Gain** | −12 … +12 dB | Master output trim. |
| **Limiter** | on/off, ceiling −12 … 0 dBFS | 5 ms look-ahead brick-wall limiter (default on, −0.5 dB). |
| **10-band EQ** | ±12 dB, 0.5 dB steps | 31, 63, 125, 250, 500 Hz, 1, 2, 4, 8, 16 kHz peaking filters. `Reset EQ` flattens all bands. |
| **Visual sensitivity** | 0.25× – 3.0× | Scales subwoofer excursion, glow and analyzer bars. **Visual only — never touches audio.** |

### Presets
Factory presets: **Deep Subwoofer**, **Earthquake Bass**, **Car Audio**, **Cinematic Bass**,
**EDM Bass**, **Hip-Hop Bass**, **Clean Studio Bass**, **Maximum Bass**, **Flat Studio**.
Pick one from the bottom preset box to apply it instantly.

* **Save** (disk icon) stores the current Bass Lab settings as a custom preset. Saving under a
  factory name is rejected; overwriting another custom preset asks for confirmation.
* **Rename** and **Delete** are enabled for custom presets only. Deleting falls back to the
  first factory preset. Custom presets are stored in `%APPDATA%\BassForge\presets.json`.
* A `MODIFIED` chip appears next to the preset name whenever the live settings differ from
  the selected preset. Switching presets discards unsaved tuning.

### Visuals — driven by real audio, never by random numbers
Every visual reads the same `AnalysisFrame` produced by `AudioAnalyzer` (FFT with a Hann
window + envelope and band analysis) from the **processed output** of the engine:

* **Subwoofer** — the cone is a spring/damper simulation driven by kick transients, bass
  envelope and dominant low frequency; excursion (in/out), surround roll bulge, dust-cap
  breathing, LED ring pulse, travelling energy arc, ambient glow and dust-puff ripples all
  follow the real signal. A softer track visibly idles. It is not a looping animation.
* **Waveform** — scrolling oscilloscope of the processed output.
* **Spectrum analyzer** — 64-band logarithmic radial spectrum, 20 Hz – 20 kHz, with falling
  peak caps and the dominant bass frequency in the centre.
* **Bass frequency analyzer** — SUB 20–60 Hz, DEEP 60–100 Hz, MID 100–250 Hz and PUNCH
  (kick transient) as 30-segment bars with percentages and a sub-bass activity indicator.
* **Output level** — stereo L/R 26-segment peak meter with hold markers and dBFS readout.
* **Bass intensity** — arc gauge combining envelope, bass energy and kick transient.

### Status, persistence and first launch
* **Signal Path** card shows source, stream format, output format and buffer stats
  (queue depth and underrun counter) in real time.
* **Audio buffer** options: 20 ms (Ultra low), 40 ms (Low), 60 ms (Balanced, default),
  100 ms (Safe), 200 ms (Maximum). Changing it while running restarts the stream cleanly.
* Settings (all Bass Lab values, selected preset, routing device IDs, latency, visual
  sensitivity, last file folder) are auto-saved 1.2 s after the last change and written
  immediately by **Save Settings**.
* On a **clean first launch** the selected factory preset (*Deep Subwoofer*) is copied into
  the live settings; on later launches your last tuned state is restored. Audio capture does
  not auto-start on launch for safety.
* Saved files: `%APPDATA%\BassForge\settings.json` and `presets.json`;
  diagnostics in `error.log` and `engine-errors.log`.

### Audio buffer and latency
BASSFORGE uses WASAPI shared mode (event-driven with automatic polling fallback) and a
lock-free-style stereo ring buffer between capture and playback. Total latency ≈ the
selected buffer plus the capture and render engine periods; the Signal Path card shows the
queue depth actually buffered. Start with 60 ms and lower it while watching the underrun
counter.

## Command line (optional)

`BassForge.exe` is a normal GUI app. A few hidden switches are used for QA and screenshots:

| Switch | Effect |
| --- | --- |
| `--demo` | Synthetic 112 BPM bass loop through the real analyzer; no audio devices touched. |
| `--snapshot <png>` | Render the UI off-screen with the demo signal to a 1460×900 PNG and exit. |
| `--onboarding [--page 0|1|2]` | Force the tour overlay (use with `--snapshot`). |
| `--live-snapshot <png>` | Real engine and real devices rendered off-screen to PNG, then exit. |
| `--skip-onboarding` | Close the first-run tour (for QA runs). |
| `--load-file <path>` / `--autostart` | QA helpers to load a file and press the master button at startup. |

## Building from source

Requirements: Windows 10/11 x64, .NET SDK 8 or newer (developed with SDK 11.0.100), Inno Setup 6
(only for the installer).

```powershell
cd C:\Users\ivand\BassForge

# 1. Build + run tests
dotnet build BassForge.sln -c Release
dotnet run --project tests\BassForge.Tests\BassForge.Tests.csproj -c Release
dotnet run --project tests\BassForge.UiTests\BassForge.UiTests.csproj -c Release

# 2. Self-contained single-file publish
dotnet publish src\BassForge.App\BassForge.App.csproj -c Release -r win-x64 --self-contained true `
  -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=none `
  -o artifacts\publish\win-x64

# 3. Installer (uses installer\BassForge.iss)
powershell -ExecutionPolicy Bypass -File installer\build-installer.ps1
```

See `docs\BUILDING.md` for details and `docs\ARCHITECTURE.md` for the DSP/engine design.

## Troubleshooting (short version)

* **"System capture needs a second playback device"** — only one output endpoint exists.
  Use a virtual audio cable as described above, or use *Audio Input ← CABLE Output*.
* **No device listed** — check Windows Sound settings that the endpoint is enabled, then
  wait a moment: BASSFORGE listens for device hot-plug notifications and refreshes itself.
* **Stream stops with a device error** — the endpoint was removed or is exclusive to another
  app. Reconnect it, set it to shared mode, and press the master button again.
* **Crackles / underruns** — raise the audio buffer, close exclusive-mode audio apps, and
  keep the queue above the buffer size.
* **File will not play** — AAC/M4A/FLAC/WMA rely on Windows Media Foundation codecs. On
  Windows *N* editions install the Media Feature Pack, or convert to WAV/MP3/OGG.

Full list in `docs\TROUBLESHOOTING.md`.

## License

MIT — see `LICENSE.txt`. Third-party components: NAudio 2.2.1, NAudio.Vorbis 1.5.0 and the
.NET 8 runtime (all MIT).
