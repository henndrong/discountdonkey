#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required_files=(
  "index.html"
  "commands.html"
  "screenshots.html"
  "faq.html"
  "terms.html"
  "privacy.html"
  "styles.css"
  "assets/discountdonkey.png"
  "assets/ss1.png"
  "assets/ss2.png"
)

for file in "${required_files[@]}"; do
  test -f "$root/$file" || {
    echo "Missing required file: $file"
    exit 1
  }
done

grep -q "https://discord.com/oauth2/authorize?client_id=1516505603932029159" "$root/index.html" || {
  echo "Landing page is missing the Discord invite URL"
  exit 1
}

grep -q "assets/discountdonkey.png" "$root/index.html" || {
  echo "Landing page is missing the DiscountDonkey mascot image"
  exit 1
}

for command in "/wishlist add" "/wishlist list" "/wishlist remove" "/wishlist clear" "/alerts set-channel" "/alerts set-thread" "/alerts show" "/alerts test" "/settings timezone" "/settings steam-region"; do
  grep -q "$command" "$root/commands.html" || {
    echo "Commands page is missing $command"
    exit 1
  }
done

for phrase in "SUPER DUMBED DOWN GUIDE EASY TO FOLLOW!!" "one shared Steam deal wishlist" "never creates channels" "midnight" "Steam region"; do
  grep -q "$phrase" "$root/faq.html" || {
    echo "FAQ page is missing: $phrase"
    exit 1
  }
done

for screenshot in "assets/ss1.png" "assets/ss2.png" "Adding an alert thread" "Wishlist item on sale"; do
  grep -q "$screenshot" "$root/screenshots.html" || {
    echo "Screenshots page is missing: $screenshot"
    exit 1
  }
done

for page in index commands screenshots faq; do
  grep -q "href=\"$page.html\"" "$root/index.html" || {
    echo "Landing navigation is missing $page.html"
    exit 1
  }
done

for page in index commands screenshots faq terms privacy; do
  grep -q "href=\"styles.css\"" "$root/$page.html" || {
    echo "$page.html does not include styles.css"
    exit 1
  }
done

for page in index commands screenshots faq; do
  grep -q "terms.html" "$root/$page.html" || {
    echo "$page.html footer is missing terms.html"
    exit 1
  }
  grep -q "privacy.html" "$root/$page.html" || {
    echo "$page.html footer is missing privacy.html"
    exit 1
  }
done

echo "Static site checks passed."
