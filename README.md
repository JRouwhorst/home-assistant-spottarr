# Spottarr for Home Assistant

![Spottarr app logo](spottarr/logo.png)

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-0070BA?style=flat&logo=paypal)](https://www.paypal.com/donate/?hosted_button_id=3989J24TFEK9Y) [![Donate with Revolut](https://img.shields.io/badge/Donate-Revolut-191C1F?style=flat&logo=revolut)](https://revolut.me/j_rouwhorst)

Run [Spottarr](https://github.com/Spottarr/Spottarr) as a regular **Home Assistant app** (formerly called an add-on) and search **Spotnet** from **Prowlarr**, **Sonarr** and **Radarr**.

[![Add this repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FJRouwhorst%2Fhome-assistant-spottarr)

**[Documentation](spottarr/DOCS.md)** · **[Changelog](spottarr/CHANGELOG.md)** · **[Report an issue](https://github.com/JRouwhorst/home-assistant-spottarr/issues)** · **[♡ Support this project](#support-this-project)**

## Why this app exists

Spottarr is published as a Docker container. If you run it on Home Assistant OS with a tool such as Portainer, Home Assistant reports **Unsupported system - Unsupported software**. This app runs Spottarr inside Home Assistant's own app system instead, with your Usenet settings on the **Configuration** tab.

## Installation

You need a Usenet subscription and Home Assistant OS on a 64-bit system: `aarch64`, such as a Raspberry Pi 5, or `amd64`.

1. Click the **Add repository** button above. Or open the app store, choose **⋮ > Repositories** and add `https://github.com/JRouwhorst/home-assistant-spottarr`.
2. Install **Spottarr**.
3. On the **Configuration** tab, enter your Usenet server, username and password, choose how much history you want and make up an API key.
4. Start the app. In Prowlarr, add a **Generic Newznab** indexer with the URL `http://HOME-ASSISTANT-IP:8383/newznab` and your API key.

The first import can take a long time. All options, the full Prowlarr steps and troubleshooting are on the **Documentation** tab of the app in Home Assistant. You can also [read them here](spottarr/DOCS.md).

> [!NOTE]
> Every release is started on `aarch64` and `amd64` with a simulated Usenet server before it is published. Importing spots from a real Usenet provider has been confirmed with Spottarr 1.22.0 in Home Assistant on a Raspberry Pi 5.

## Support this project

If this app helped you, you can optionally support the project via [PayPal](https://www.paypal.com/donate/?hosted_button_id=3989J24TFEK9Y) or [Revolut](https://revolut.me/j_rouwhorst). Any amount is appreciated. The app and guide remain free for everyone; donations are never required.

## License

The files in this repository are available under the [MIT License](LICENSE). The published app image also contains Spottarr and jq, which are both available under the MIT License. See the [third-party notices](THIRD_PARTY_NOTICES.md). This project is not affiliated with Spottarr or Home Assistant.
