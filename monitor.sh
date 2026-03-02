#!/bin/bash
# UAE Squawk Monitor - Walter Bloomberg style
# Checks Twitter accounts for UAE-related content and posts to Telegram

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_FILE="$SCRIPT_DIR/state.json"
CHANNEL_ID="${UAE_SQUAWK_CHANNEL_ID:-}"

# Twitter accounts to monitor
ACCOUNTS=(
  "shipwreck75"
  "modgovae"
  "osinttechnical"
  "vcdgf555"
  "faytuksnetwork"
  "auroraintel"
  "sentdefender"
  "deitaone"
)

# UAE-related keywords (case insensitive)
UAE_KEYWORDS="UAE|Dubai|Abu Dhabi|Emirates|Sharjah|Ajman|Fujairah|Ras Al Khaimah|ADNOC|Etihad|Emirati|DXB|AUH|DIFC|Houthi|Yemen|Gulf|GCC|Saudi|Iran|Hormuz|Persian Gulf|Red Sea|Oman|Bahrain|Qatar|Kuwait"

# Check if channel ID is set
if [[ -z "$CHANNEL_ID" ]]; then
  echo "ERROR: UAE_SQUAWK_CHANNEL_ID not set"
  exit 1
fi

# Initialize state file if needed
if [[ ! -f "$STATE_FILE" ]]; then
  echo '{"seen": []}' > "$STATE_FILE"
fi

# Function to check if tweet was already seen
is_seen() {
  local tweet_id="$1"
  jq -e ".seen | index(\"$tweet_id\")" "$STATE_FILE" > /dev/null 2>&1
}

# Function to mark tweet as seen
mark_seen() {
  local tweet_id="$1"
  local tmp=$(mktemp)
  jq ".seen = (.seen + [\"$tweet_id\"])[-500:]" "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
}

# Function to fetch tweets using Twitter syndication API
fetch_tweets() {
  local account="$1"
  curl -sf --max-time 15 \
    "https://syndication.twitter.com/srv/timeline-profile/screen-name/$account" \
    -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    2>/dev/null
}

# Function to post to Telegram
post_to_telegram() {
  local message="$1"
  openclaw message send --channel telegram --target "$CHANNEL_ID" --message "$message" 2>/dev/null || true
}

# Function to convert to Walter Bloomberg style
format_walter() {
  local text="$1"
  local link="$2"
  
  # Clean up text: remove URLs, extra whitespace, emojis at start
  text=$(echo "$text" | sed 's|https\?://[^ ]*||g' | tr -s ' ' | sed 's/^ *//;s/ *$//')
  text=$(echo "$text" | sed 's/^[🚨⚠️🔴🇮🇱🇺🇸🇨🇳🇷🇺🇺🇦 ]*//g')
  
  # Convert to uppercase
  text=$(echo "$text" | tr '[:lower:]' '[:upper:]')
  
  # Truncate if too long
  if [[ ${#text} -gt 280 ]]; then
    text="${text:0:277}..."
  fi
  
  echo "*$text

$link"
}

# Main monitoring loop
echo "$(date -Iseconds) - Starting UAE Squawk check..."

for account in "${ACCOUNTS[@]}"; do
  echo "Checking @$account..."
  
  html=$(fetch_tweets "$account") || {
    echo "  Failed to fetch @$account"
    continue
  }
  
  # Extract JSON from __NEXT_DATA__ script tag
  json=$(echo "$html" | grep -oP '(?<=<script id="__NEXT_DATA__" type="application/json">).*?(?=</script>)' | head -1)
  
  if [[ -z "$json" ]]; then
    echo "  No JSON data found for @$account"
    continue
  fi
  
  # Parse tweets from JSON
  tweets=$(echo "$json" | jq -r '.props.pageProps.timeline.entries[]? | select(.type=="tweet") | .content.tweet | "\(.id_str)|\(.full_text)"' 2>/dev/null) || {
    echo "  Failed to parse tweets for @$account"
    continue
  }
  
  while IFS='|' read -r tweet_id text; do
    [[ -z "$tweet_id" || "$tweet_id" == "0" ]] && continue
    
    # Skip if already seen
    if is_seen "$tweet_id"; then
      continue
    fi
    
    # Check for UAE keywords
    if echo "$text" | grep -qiE "$UAE_KEYWORDS"; then
      echo "  MATCH: $text"
      
      twitter_link="https://x.com/$account/status/$tweet_id"
      
      # Format and post
      message=$(format_walter "$text" "$twitter_link")
      post_to_telegram "$message"
      
      # Mark as seen
      mark_seen "$tweet_id"
      
      # Rate limit
      sleep 1
    fi
    
  done <<< "$tweets"
  
  sleep 2
done

echo "$(date -Iseconds) - Check complete"
