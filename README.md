# GMRuStore

A GameMaker extension for games in **RuStore**, the Android app store: payments and subscriptions, the review form,
updates of the game, remote config, the install referrer and push messages. All functions start with `rustore_`.

**This extension is not made by RuStore and is not affiliated with it.** "RuStore" is the name of the store it works with.

- [GUIDE.md](GUIDE.md): set-up, every function, how to check purchases on a server, privacy.
- [HANDOFF.md](HANDOFF.md): how it is built, tested and updated.

```gml
rustore_pay_get_products(["coins_100"], function(_r) { if (_r.success) show_debug_message(_r.products[0].price_text); });

rustore_pay_purchase("coins_100", function(_r)
{
    if (_r.success) { global.coins += 100; save_game(); rustore_pay_acknowledge(_r.purchase_id, undefined); }
});
```

## When to use it

**A good choice for:**

- Android games in the RuStore app store: payments, subscriptions, reviews, updates and push messages.
- Trying the purchase flow with a pretend store on your computer; a real purchase was never tried by us.

**Better with something else:**

- Games on Google Play or the App Store: RuStore's payments are for its own store, so use GMRevenueCat there.
- Developers outside Russia without a company: RuStore opens accounts for private persons only if they live in Russia.
- Before you sign up, check the law in your country: EU sanctions name VK, whose login RuStore uses. This is not legal advice.

## What it has

| Part | Option (default) | RuStore's SDK | Needs the RuStore app on the phone |
|---|---|---|---|
| Products, purchases in one or two steps, subscriptions | Payments (on) | pay 11.3.0 | no |
| Review form | Reviews (on) | review 11.0.0 | yes |
| Look for an update, download, install | Updates (on) | appupdate 10.6.0 | yes |
| Remote config | RemoteConfig (off) | remoteconfig 10.5.3 | no |
| Install referrer | InstallReferrer (off) | installreferrer 10.6.3 | yes |
| Push messages | Push (off) | pushclient 7.6.1 | yes |

- A part that is off adds nothing to the game. Gradle fetches the parts that are on from RuStore's own server when the
  game is built; this repository holds none of their files.
- **A pretend store** plays the whole flow on any platform, without an account or a phone. Every answer says
  `pretend = true`, a red mark stays on the screen, and it refuses to start in a package made for players.
- Every request answers its callback exactly once, also without RuStore, without a network or on Windows.

Versions: RuStore's list `bom 2026.12.01`, read on 2026-12-19 at <https://www.rustore.ru/help/sdk>. All parts need
Android 6 (API 23) or newer.

## Platforms and tests

Self-test, GameMaker runtime 2024.14.4, 19 and 20 December 2026:

| Platform | What works | Result |
|---|---|---|
| Android, every part on, minify on | RuStore's real SDKs, and the pretend store | 173 checks, 0 failed (Android 15 emulator, no RuStore app) |
| Android, every part off | `NotIncluded` answers, and the pretend store | 170 checks, 0 failed (same emulator) |
| Windows | `NotSupported` answers, and the pretend store | 148 checks, 0 failed |
| Windows, a build like a player's | The pretend store refuses to start | 65 checks, 0 failed |
| HTML5 | As on Windows | 148 checks, 0 failed (headless browser) |
| macOS, Linux, iOS | Should be as on Windows: the same GML, no native code | Not built, not run |

What RuStore's real SDKs answered in the emulator, where the app is unknown to RuStore and the RuStore app is missing:

- Payments reached RuStore's server: "Application not found" (`Misconfigured`, 4000002). The product list answered
  "Internal error" (`Network`).
- Remote config reached its server, which refused the invented app ID (HTTP 400, `Network`).
- Reviews, updates, the referrer and the push check: `StoreNotInstalled`. Asking for a push token without the store gives
  `SdkError`: call `rustore_push_check` first.
- The APK with every part off holds only RuStore's small `core` library: no payments, push or Tracer classes.

### Not tried

- **No real purchase, refund or subscription.** That needs a RuStore developer account and an app that passed their
  moderation, also for their test mode.
- **No real phone, and no phone with the RuStore app.** The emulator has none, so the real review form, an update, the
  referrer and a push message were never seen. Coming back from a bank's app to the payment window was not tried either.
- Remote config never gave a value back: we had no real app ID.
- The server example in the guide was never run against RuStore's server.

## Before you use it

Facts from official pages, read on 2026-12-19. This is no legal advice: ask somebody who can give it.

- **Who runs RuStore.** The agreement for developers outside Russia (revision of 11 November 2026) is with the company
  "MANY APPLICATIONS LLC" (Moscow, OGRN 1237700094752). Signing in goes through VK ID, a service of VK LLC (its clause 3.5).
  <https://www.rustore.ru/help/legal/devs/non-resident-developers-agreement>
- **European Union sanctions name VK.** Council Implementing Regulation (EU) 2026/1708 of 13 July 2026 put "VK Company"
  on the list of Regulation (EU) 2024/1485.
  <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A32026R1708>.
  We did not find RuStore or Many Applications LLC named in the acts we read. The press wrote in July 2026 that VK agreed to
  sell RuStore; we found no confirmation that the sale is complete. We did not check the lists of other countries fully.
- **Who can open an account.** Private persons only if they are residents of Russia; companies and sole proprietors from
  other countries can, with their papers in English or Russian and a check by RuStore.
  <https://www.rustore.ru/help/developers/developer-account/registration-developer>
- **Money to other countries.** In RUB, CNY, KZT or USD, from 100,000 RUB; "at the moment" not to the USA; Russian taxes may
  be withheld. <https://www.rustore.ru/help/developers/faq/monetize/non-residents>
- **A library with its own licence.** The payment and push SDKs bring a crash reporter named Tracer, whose licence is not MIT.
  See [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) and "Privacy" in the guide.

## Support

GMRuStore is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

The extension: [LICENSE](LICENSE). RuStore's SDKs: MIT, "All RuStore SDKs are free under the MIT licence"
(<https://www.rustore.ru/help/sdk>). Their notices: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Put them in your
game's credits.
