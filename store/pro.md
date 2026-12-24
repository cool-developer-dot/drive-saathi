# Pro: the one-time purchase

Checked against Google's pages on 24 December 2026. You type in bank and tax
details and accept Google's terms yourself. Pakistan is on Google's list of
countries where sellers can register.

Pro removes every ad and the vehicle limit, once, for good. No subscription.
The app offers it only when ads are set up (`store/ads.md`): without ads there
is nothing to remove.

## 1. Payments profile

Play Console > Settings > Payments profile: your legal name, address, bank
account and tax details. A seller is a **trader** under EU and UK law, so look
at the trader answer again (`store/play-console.md`).

## 2. The product

A build with the purchase permission must be uploaded first (any test track is
enough; the complete app has it).

Monetize with Play > Products > One-time products > Create:

| Field | Value |
|---|---|
| Product ID | `drivesaathi_pro`: exactly this. It can never be changed |
| Name | DriveSaathi Pro |
| Description | No ads and as many vehicles as you like. Pay once. |
| Name and description in Urdu | ڈرائیو ساتھی پرو · نہ اشتہار، نہ گاڑیوں کی حد۔ ایک بار ادائیگی۔ |
| Name and description in Arabic | باقة DriveSaathi Pro · بلا إعلانات وبلا حد للمركبات. ادفع مرة واحدة. |
| Kind | bought once and kept (not used up). One per person |
| Price | yours to decide, for each country. The app always shows Google's price |

Press **Activate**. Until then the app says there is no price right now.

## 3. Try it without paying

1. Play Console > Settings > License testing: add your own Gmail address.
2. Install the app **from Play** (internal test). The payment sheet then shows
   test cards; no money moves.

| Try | Must happen |
|---|---|
| Buy with "test card, always approves" | Ads gone, "You have Pro", more vehicles |
| Buy with "always declines" | A short message, nothing changes |
| Close the payment sheet | Nothing changes, no error |
| "Slow test card, approves after a few minutes" | "Your payment is not finished yet", then Pro by itself |
| Remove the app, install again | Pro is back by itself; if not, "Restore purchase" |
| Refund the order (step 4), open the app the next day | Pro is gone, records and vehicles stay |

## 4. Refunds

Play Console > Order management > the order > Refund, with "remove
entitlement". The driver keeps every record and every vehicle.
