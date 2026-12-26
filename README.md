# homebrew-tap
Homebrew tap for Voice Strip and other tools by Paolo Mainardi

## Formulae

### birdcp

[birdcp](https://github.com/paolomainardi/birdcp) copies files and syncs folders between your own NetBird devices. It brings [Syncthing](https://syncthing.net) along, which does the syncing. It installs the release build on macOS and Linux, for Intel and ARM.

```bash
brew install paolomainardi/tap/birdcp
birdcp login             # once on each device
birdcp service install   # once on each device, and after each upgrade
```

### voice-strip

[Voice Strip](https://github.com/paolomainardi/voice-strip) makes a live microphone sound like a broadcast voice chain and publishes it as a virtual microphone. It installs the release build on Apple Silicon Macs with macOS 13 or later, and on Linux x86_64 with PipeWire and glibc 2.39 or later.

```bash
brew install paolomainardi/tap/voice-strip
voice-strip driver install   # macOS only
voice-strip
```

On macOS, `voice-strip driver install` installs the virtual microphone. It asks for your password and restarts Core Audio, so audio stops for a moment. Run it again when the app says a release ships a new driver, and run `voice-strip driver uninstall` before `brew uninstall voice-strip`.

Start `voice-strip` from Terminal the first time so macOS asks for the microphone permission. Then select **Voice Strip** (macOS) or **Voice Strip Microphone** (Linux) as the microphone in your call or recording app.

## Updates

Every 8 hours, this tap looks for a new release of each project. It tests the release on Linux and macOS, and then updates the formula.

To add a project, add its formula. It needs nothing else when each `url` is a file of a GitHub release with a tag such as `v1.2.3`, and its `sha256` is on the next line. When the project signs its builds, add the workflow that builds them, and only its files are accepted:

```ruby
# provenance: .github/workflows/release.yml
```
