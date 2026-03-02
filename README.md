# UAE Squawk

Real-time Twitter to Telegram relay for UAE/Gulf news. Walter Bloomberg style.

## What it does

Monitors Twitter accounts for UAE-related content and instantly relays to a Telegram channel in squawk box format:

```
*UAE CENTRAL BANK RAISES BENCHMARK RATE 25BPS TO 5.40%

x.com/deitaone/status/123456
```

## Features

- **Near-instant relay** — polls every 20 seconds
- **Keyword filtering** — UAE, Dubai, Emirates, Gulf, GCC, Houthi, Iran, Red Sea, etc.
- **Walter Bloomberg style** — caps, asterisk prefix, clean formatting
- **Systemd service** — auto-restarts, survives reboots
- **No API keys needed** — uses Twitter's public syndication endpoint

## Monitored Accounts

- [@deitaone](https://x.com/deitaone) (Walter Bloomberg)
- [@sentdefender](https://x.com/sentdefender)
- [@osinttechnical](https://x.com/osinttechnical)
- [@auroraintel](https://x.com/auroraintel)
- [@shipwreck75](https://x.com/shipwreck75)
- [@modgovae](https://x.com/modgovae) (UAE Ministry of Defence)
- [@vcdgf555](https://x.com/vcdgf555)
- [@faytuksnetwork](https://x.com/faytuksnetwork)

## Setup

### 1. Configure

Edit `config.env`:
```bash
export UAE_SQUAWK_CHANNEL_ID="@your_channel"
```

### 2. Install

```bash
# Copy service file
sudo cp uae-squawk.service /etc/systemd/system/

# Update paths in service file if needed
sudo nano /etc/systemd/system/uae-squawk.service

# Enable and start
sudo systemctl daemon-reload
sudo systemctl enable uae-squawk
sudo systemctl start uae-squawk
```

### 3. Verify

```bash
systemctl status uae-squawk
journalctl -u uae-squawk -f
```

## Files

| File | Purpose |
|------|---------|
| `monitor.sh` | Main script — fetches tweets, filters, posts |
| `daemon.sh` | Wrapper that runs monitor.sh in a loop |
| `config.env` | Configuration (channel ID) |
| `state.json` | Tracks seen tweets to avoid duplicates |
| `uae-squawk.service` | Systemd service file |

## Requirements

- bash, curl, jq
- [OpenClaw](https://github.com/anthropics/openclaw) (for Telegram posting)

## Customization

**Add accounts:** Edit `ACCOUNTS` array in `monitor.sh`

**Change keywords:** Edit `UAE_KEYWORDS` regex in `monitor.sh`

**Adjust poll interval:** Edit `POLL_INTERVAL` in `daemon.sh`

## License

MIT
