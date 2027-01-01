# Changelog

## 2026.12.19.2

* Rebuild on Home Assistant base Alpine 3.25, release 2026.12.0; NPMplus upstream release remains 2026-12-19-r1.
* Publish the existing app catalog configuration again: HTTPS and HTTP/3 default to port 443, with upstream user behavior (root by default) rather than the app-specific unprivileged mode of 2026.12.19.1. The `advanced.run_as_root` option is no longer part of the app schema. If upgrading from 2026.12.19.1, review custom network and user settings, remove the obsolete option if configured, verify that port 443 is free, and review any router forwarding from 443 to 8443. Explicit custom settings can change these defaults.

## 2026.12.19

* 📦 Update zoeyvid/npmplus to 2026-12-19-r1 (was 2026-12-09-r2).

<details>
<summary>Original upstream changelog</summary>

## What Changed since the last release
* (breaking): adjust the log format to match the current develop builds, make sure to update your crowdsec collections

## Image tags:
* `docker.io/zoeyvid/npmplus:2026-12-19-r1` (fixed to this release)
* `ghcr.io/zoeyvid/npmplus:2026-12-19-r1` (fixed to this release)
* `docker.io/zoeyvid/npmplus:latest` (latest stable)
* `ghcr.io/zoeyvid/npmplus:latest` (latest stable)
* `docker.io/zoeyvid/npmplus:beta` (latest beta/stable)
* `ghcr.io/zoeyvid/npmplus:beta` (latest beta/stable)

**Full Changelog**: https://github.com/ZoeyVid/NPMplus/compare/2026-12-09-r2...2026-12-19-r1

Source: [upstream release](https://github.com/ZoeyVid/NPMplus/releases/tag/2026-12-19-r1)
</details>

## 2026.12.10

* 📦 Update zoeyvid/npmplus to 2026-12-09-r2 (was 2026-11-18-r1).

* Original upstream changelog: [upstream release](https://github.com/ZoeyVid/NPMplus/releases/tag/2026-12-09-r2)

* The base image is Alpine 3.25. NPMplus is built on Alpine 3.24, whose Node.js cannot load the native sqlite driver on 3.25, so the build compiles that one driver against the Node.js of the base. The tests open a database to prove it.

## 2026.11.21.8

* The host name of the machine (*Settings → System → Network*) and its `.local` variant resolve to `127.0.0.1` inside the app, so proxy hosts can target `hassos:8123`.

## 2026.11.21.7

* The admin interface is reachable from the LAN again: `https://<address of the machine>:5594` (self-signed certificate). The ingress server shares the port, nginx tells them apart by the address a request was sent to. *Network → Admin interface port* changes the port (for example back to 81), *Admin interface on this machine only* closes it to the LAN.

## 2026.11.21.6

* Fixed the 403 error of the sidebar entry: NPMplus replaces the address of a request with the client address from `X-Forwarded-For`, so the check for the Supervisor never matched when Home Assistant passed the browser's address on. The check now looks at the address of the connection itself.
* The app uses the network of the host. It listens on 8080 for HTTP (forward port 80 of your router to it) and on 443 for HTTPS and HTTP/3; both ports are options under *Network*. The ingress server listens on the Supervisor's gateway only, and the admin interface over HTTPS moved to port 5594 on the loopback interface. Proxy hosts that point at names of the Home Assistant network need a new target, see the migration guide.
* The options area *Interface* is gone; the footer is always shown.
* The description now starts with "Nginx Proxy Manager", which is what the store search looks at.

## 2026.11.21.5

* The app is marked as experimental. It is new, and the ingress integration and the import of other Nginx Proxy Manager installations have only been exercised with test data so far.

## 2026.11.21.4

* The footer below the admin interface is back, as an option: *Interface → Show app footer*, on by default. It shows the app version, "Made with ❤️ in Germany 🇩🇪" and the links "Support my work ☕🍺" and PayPal.

## 2026.11.21.3

* The data of the edge version of the Community App for Nginx Proxy Manager can be imported as well (Migration → Import from → community_app_edge). Each variant is looked up by its own repository, so both may be installed at the same time.

## 2026.11.21.2

* The sidebar entry is faster: the app's nginx now serves the admin interface itself instead of forwarding to the TLS port, and the interface files ship precompressed (brotli, gzip and zstd at the highest level) with long-lived caching. The main bundle is sent in 0.4 ms instead of 12 ms and is a third smaller.

## 2026.11.21.1

* Removed the support footer from the admin interface and the base image digest from the Dockerfile.

## 2026.11.21

* First release: NPMplus 2026-11-18-r1 as a Home Assistant app for amd64 and aarch64. The admin UI opens in the sidebar through ingress and starts in dark mode, the NPMplus settings are options of the app, and the data of an existing Nginx Proxy Manager installation can be imported once.
