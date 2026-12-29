#!/bin/bash
# Uygulama ve uzantıda ağ, analitik, satın alma ya da dış paket olmadığını denetler.
set -uo pipefail
cd "$(dirname "$0")/.."
bul() { grep -rnE "$1" App Filter Shared --include='*.swift' --include='*.js'; }
hata=0
if bul 'URLSession|URLRequest|NWConnection|import (Network|WebKit|CFNetwork|CloudKit|AdSupport|AppTrackingTransparency)|WKWebView|SFSafariViewController|XMLHttpRequest|fetch\(|NSURLConnection|deferQueryRequestToNetwork|contentsOf: *URL\('; then echo "HATA: ağ kodu"; hata=1; fi
if bul 'Firebase|Amplitude|Mixpanel|PostHog|Sentry|AppsFlyer|Adjust|RevenueCat|TelemetryDeck'; then echo "HATA: analitik"; hata=1; fi
if bul 'Product\.products|Transaction\.|SKPayment|SKProduct|\.purchase\(|SubscriptionStoreView|StoreView|ProductView'; then echo "HATA: satın alma"; hata=1; fi
if grep -nE '^packages:|package:|ILMessageFilterExtensionNetworkURL' project.yml; then echo "HATA: dış paket ya da ağ adresi"; hata=1; fi
[ "$(bul 'import StoreKit' | wc -l)" -le 1 ] || { echo "HATA: StoreKit birden çok yerde"; hata=1; }
[ "$hata" -eq 0 ] && echo "Gizlilik denetimi geçti: ağ, analitik, satın alma ve dış paket yok."
exit "$hata"
