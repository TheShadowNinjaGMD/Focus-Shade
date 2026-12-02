# Focus-Shade

<!-- badges:begin -->
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Top language](https://img.shields.io/github/languages/top/TheShadowNinjaGMD/Focus-Shade)
[![Stars](https://img.shields.io/github/stars/TheShadowNinjaGMD/Focus-Shade?style=flat)](https://github.com/TheShadowNinjaGMD/Focus-Shade/stargazers)
<!-- badges:end -->

> A free menu bar macOS app that dims everything on screen except the window you are focused on.
## Overview

A basic siwft-native macOS opens ource distraction dimmer. 
It is a completely free app. Unlike hazeover.

<!-- features:begin -->
## Key Features

- **Dims everything but your window**: Covers the screen with a shade and cuts a rounded hole over the window you are working in.
- **Follows your focus**: Moves the hole when you switch apps or move and resize the window.
- **Adjustable shade**: Slider from 0% to 80% opacity (default 55%), remembered between launches.
- **Solid or glass look**: Switch between a solid dark shade and a blurred, translucent one.
- **Multiple displays**: Shades every connected screen and adapts when you plug in or remove one.
- **Stays out of the way**: The shade ignores clicks, shows on every Space and over full-screen apps.
- **Menu bar control**: Toggle "Dim distractions", adjust settings and quit from the menu bar.
- **Optional Dock icon**: Off by default; turn it on if you want a regular app.
- **Remembers your setup**: Enabled state, opacity and style persist, and dimming resumes on launch if it was on.

### Requirements

Needs the **Accessibility** permission (System Settings → Privacy & Security → Accessibility) so it can see which window has focus. The app asks the first time you turn dimming on.
<!-- features:end -->

## Tech Stack

- Swift (Xcode)

## Installation

<!-- brew:begin -->
### Homebrew

```bash
brew tap theshadowninjagmd/tap
brew install --cask focus-shade
```
<!-- brew:end -->

### Build from source

Requires macOS and Xcode.

```bash
git clone https://github.com/TheShadowNinjaGMD/Focus-Shade.git
cd Focus-Shade
```

## Contributing

Issues and pull requests are welcome. For larger changes, please open an issue first to discuss what you would like to change.

<!-- license:begin -->
## License

Released under the [MIT License](LICENSE).
<!-- license:end -->

<!-- more-projects:begin -->
## Check Out My Other Projects

| Project | Type |
|---|---|
| [SwiftNote](https://github.com/TheShadowNinjaGMD/SwiftNote) | macOS app |
| [Timely.app](https://github.com/TheShadowNinjaGMD/Timely.app) | Web app |
| [cobra-chess](https://github.com/TheShadowNinjaGMD/cobra-chess) | Chess tool |
| [remindersmenubar](https://github.com/TheShadowNinjaGMD/remindersmenubar) | macOS app |
| [All projects](https://theshadowninjagmd.github.io/) | Portfolio |
<!-- more-projects:end -->
