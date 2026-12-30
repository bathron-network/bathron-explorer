> **Historical repository — superseded by N; not maintained; see https://github.com/bathron-network/n-spec**

# Historical README

# BATHRON Explorer

> **Network status:** <https://bathron.org/docs/status.html>. This explorer was built for the
> former DMM public testnet; this repository is kept for reference.

Lightweight PHP block explorer for the former [BATHRON](https://bathron.org) DMM network:
chain tip, blocks, settlement supply and invariants (A5/A6/A7), legacy quorum certificates
and per-block delay, block producers, and in-consensus Bitcoin SPV state.

The current N application draft defines M0 as the only settlement asset. Settlement Providers
(SPs) and Liquidity Providers (LPs) are roles outside consensus; neither requires a registered
identity. Producers are registered identities selected to produce blocks. There is no native
finality in N. This explorer remains legacy DMM software and does not implement the N model.

BATHRON chain data is read from a **local BATHRON node** over RPC — the explorer serves no
consensus data it cannot verify against its own node. The burn panel additionally queries a
public Bitcoin API (`mempool.space`) for Bitcoin-side transaction lists; that data is
informational and not verified by the node.

Canonical documentation: **https://bathron.org/docs/** — network status:
<https://bathron.org/docs/status.html>; this README describes only the explorer software.

> **Bitcoin network of this source tree.** The former DMM measurement network used **Bitcoin
> testnet4**. This repository's burn how-to panel and its mempool.space links are still wired
> for the **signet**-era testnet (`bitcoin-cli -signet`, `mempool.space/signet`, signet faucets);
> the instance deployed for the DMM testnet had been adapted ahead of this source tree. Treat the
> in-app "How to burn" panel of a build from this repository as historical; current burn rules are explained at
> <https://bathron.org/docs/burns.html>, with application formats still reserved.

## Layout

```
public/     webroot (index.php + assets) — point your web server HERE only
src/        shared code (config loader, RPC client) — outside the webroot
tracker/    finality_tracker.php — daemon feeding the legacy quorum panel
contrib/systemd/  example unit for the tracker
tests/      configuration & anti-secret checks
maintenance/  static stand-by page for the public hostname (plain HTML, no PHP, no external resource)
```

## Requirements

> **Historical.** The requirements, configuration and run instructions below describe running the
> explorer against a node of the former DMM public testnet.

- PHP 8.x with `curl` (php-fpm or `php -S` behind a reverse proxy)
- A synced BATHRON node on the same machine (`bathrond -testnet`) with RPC
  enabled on loopback

## Configuration — no secrets in code, ever

The explorer and the tracker read the same configuration, in order:

1. real environment variables (e.g. a systemd `EnvironmentFile`), then
2. an env file **outside the webroot** — default `/etc/bathron/explorer-rpc.env`,
   overridable with `BATHRON_RPC_CONFIG_FILE`.

Copy `.env.example`, fill in your values, and install it root-owned:

```bash
sudo install -m 0640 -o root -g www-data .env.example /etc/bathron/explorer-rpc.env
sudo edit /etc/bathron/explorer-rpc.env
```

Use a **dedicated RPC credential** for the explorer (`rpcauth=` in
`bathron.conf`), never your node's primary credentials.

If the configuration is missing or incomplete the explorer **fails closed**
with a generic "data temporarily unavailable" page: no fallback, no default
password, no connection detail ever reaches the browser.

## Run

> Local/dev run only. **Do not deploy this PHP tree to <https://explorer.bathron.org/>**: that
> hostname is meant to serve only the static page in `maintenance/`.

```bash
# web UI: serve public/ (example with the PHP built-in server behind a proxy)
php -S 127.0.0.1:3001 -t public/

# legacy quorum tracker (or install the systemd unit from contrib/systemd/)
php tracker/finality_tracker.php
```

The tracker writes its state JSON to `<repo>/explorer-state/finality.json` by
default; override with `BATHRON_STATE_FILE`.

## Tests

```bash
tests/run_tests.sh
```

Checks: PHP lint, fail-closed behavior without credentials, config parsing,
and the anti-secret / anti-server-path guards (no credentials, no `/home/...`
paths, no operator IPs, no generated data tracked by git).

## Public instance

This explorer was built for the former DMM public testnet. Network status: <https://bathron.org/docs/status.html>.

## Security

This historical repository is not maintained, and the legacy explorer is no longer in service.
Occasional security fixes may be published. For security reports concerning N, follow the
[n-spec security policy](https://github.com/bathron-network/n-spec/blob/main/SECURITY.md). See [SECURITY.md](SECURITY.md).

## License — source-available (CC BY-NC-SA 4.0)

This explorer derives from [RPC Ace](https://github.com/stolendata/rpc-ace/)
v0.8.0 by Robin Leffmann, licensed **CC BY-NC-SA 4.0**; the ShareAlike terms
carry over, so this repository is published under the same license. That makes
it **source-available, not open source** in the OSI sense (the NonCommercial
clause restricts commercial use), and the license is inherited rather than
chosen — Creative Commons itself advises against CC licenses for software.

- Explorer (`public/index.php`, `tracker/`, `src/config.php`): CC BY-NC-SA 4.0
- `src/easybitcoin.php`: **MIT** (third-party, notice preserved in the file
  and in [licenses/](licenses/))

Full upstream pin (exact commit, verifiable archive SHA-256, per-file
derivation map): **[PROVENANCE-UPSTREAM.md](PROVENANCE-UPSTREAM.md)**.
See [LICENSE](LICENSE).
