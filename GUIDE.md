# GMRuStore: guide

1. [Set-up](#set-up)
2. [How requests answer](#how-requests-answer)
3. [The pretend store](#the-pretend-store)
4. [Payments](#payments)
5. [Check purchases on a server](#check-purchases-on-a-server)
6. [Reviews](#reviews)
7. [Updates](#updates)
8. [Remote config](#remote-config)
9. [Install referrer](#install-referrer)
10. [Push messages](#push-messages)
11. [The store itself](#the-store-itself)
12. [Errors](#errors)
13. [Privacy](#privacy)
14. [What is not here](#what-is-not-here)

RuStore's pages named here were read on 2026-12-19.

## Set-up

1. Add to your project: the extensions `ExtensionCore` and `GMRuStore`, and the scripts `ExtensionCore_api`,
   `ExtensionCore_exports`, `GMRuStore_API`, `GMRuStore_functions` and `GMRuStore_pretend`. (Not the demo: `scr_rustore_*`,
   `obj_rustore_demo`, `rm_rustore_demo`.)
2. Android options: Minimum SDK **23** or higher.
3. Open the extension `GMRuStore` and set its options:

| Option | What to write |
|---|---|
| Payments, Reviews, Updates, RemoteConfig, InstallReferrer, Push | The parts your game uses. One that is off adds nothing to the game. |
| App ID | The number in the address of your app in RuStore Console: `console.rustore.ru/apps/<this number>/versions`. Payments need it. |
| Return link (scheme) | Brings the player back from a bank's app. Letters, digits, `.`, `+`, `-`; starts with a letter. Empty: your package name, with `-` for `_`. It is written in lower case. |
| Push project ID | RuStore Console > your app > Push notifications > Projects. |

For payments the package name and the **signing key** of the APK must be the ones that RuStore Console knows. Otherwise
every request answers `Misconfigured`.

## How requests answer

Every request takes a callback. It is called **exactly once, always in a later frame**, also when the request can't run.
You may pass `undefined` when you don't need the answer.

```gml
rustore_pay_check(function(_r)
{
    if (_r.success) show_shop();
    else show_debug_message($"{_r.code_name} {_r.sdk_code}: {_r.message}");
});
```

| Field | What it is |
|---|---|
| `success` | true or false |
| `code` | a `RuStoreError` (see [Errors](#errors)) |
| `code_name` | its name, for the log |
| `sdk_code` | RuStore's own number (as text) or the name of its error; `""` when it has none |
| `message` | a text for you, not for the player |
| `pretend` | true when the pretend store answered |

The tables below name the other fields. They are always there, also after an error, with empty values.

A wrong argument answers `InvalidArgument`, and the message says which one. Only a callback that isn't a function stops the
game, because then nobody could get the answer.

## The pretend store

A store inside the game, to build and test a shop on any platform. Nothing is bought and nothing is sent anywhere. It
forgets everything when the game closes.

```gml
// Create
if (rustore_pretend_is_allowed()) rustore_pretend_start();
// Draw GUI, the last line
rustore_pretend_draw(); // its windows, and a red mark at the bottom of the screen
```

**Players can't get it by accident.** It starts only when you press Run or Debug in GameMaker. In a package
`rustore_pretend_start` answers false and changes nothing. To give it to your testers, make a configuration for them and
write this in one of your scripts:

```gml
#macro Testers:RUSTORE_PRETEND_IN_PACKAGES true
```

| Function | What it does |
|---|---|
| `rustore_pretend_is_allowed()` | May it run in this build? |
| `rustore_pretend_start([options])` | Starts it, or starts it anew. On Android it replaces the real store until you stop it. Returns false when it isn't allowed. |
| `rustore_pretend_stop()` | Ends it. An open window counts as closed by the player. |
| `rustore_pretend_is_running()` | |
| `rustore_pretend_draw()` | Draws the windows and the mark, and reads the buttons. Call it in Draw GUI, last. |
| `rustore_pretend_get_window()` | `""`, `"purchase"`, `"review"` or `"update"` |
| `rustore_pretend_answer(answer)` | Presses a button from code: `RuStorePretendAnswer.Yes`, `No` or `Fail` |
| `rustore_pretend_fail_next(code)` | The next request fails with this `RuStoreError` |
| `rustore_pretend_set(name, value)` | Changes `"store_installed"`, `"logged_in"`, `"update"`, `"config"` or `"referrer"` |
| `rustore_pretend_push_message(title, body, [data])` | A push message arrives |

Options of the start, all optional:

```gml
rustore_pretend_start({
    products: [{ product_id: "coins_100", type: RuStoreProductType.Consumable, title: "100 coins", description: "A bag", price: 9900 }], // kopecks
    store_installed: true, logged_in: true,
    update: { version_name: "2.0", version_code: 200, file_size: 48000000, whats_new: "A new world" }, // undefined = none
    config: { double_coins: "true" }, referrer: "source=friend"
});
```

RuStore has a test mode of its own with test cards, and there `sandbox` is true in the results. It needs an app that passed
moderation, and testers who are added to it as employees:
<https://www.rustore.ru/help/developers/monetization/sandbox>

## Payments

Players need no RuStore app to pay: without it they sign in with VK ID in RuStore's own window.

### A shop that loses no purchase

1. At the start of the game call `rustore_pay_get_purchases`. Give the goods of every purchase that is not `Acknowledged`
   yet. This brings back purchases after a crash, and things that stay (no ads, subscriptions) on a new phone.
2. `rustore_pay_get_products` gives the names and prices to show. Never write prices into the game.
3. `rustore_pay_purchase` opens RuStore's window.
4. After **any** answer, also an error, ask for the purchases again. RuStore says that after a closed window the real state
   is unknown until you ask: the bank may still be working.
5. Give the goods, save the game, then `rustore_pay_acknowledge`, so step 1 doesn't give them twice. With a server: the
   server checks first.

The demo (`obj_rustore_demo`, Create event) does exactly this.

### One step or two

- **One step**: the player pays at once. Nothing to confirm.
- **Two steps**: the money is held. You give the goods and call `rustore_pay_confirm` to take it, or `rustore_pay_cancel` to
  return it. Only some ways of paying can hold money, and subscriptions can't. With `TwoStep` the purchase becomes
  one-step when the player chooses another way: look at `purchase_type` of the result. With `TwoStepOnly` the player sees only
  the ways that can.

| Function | Result |
|---|---|
| `rustore_pay_check(callback)` | Can this game take payments here and now? |
| `rustore_pay_is_user_logged_in(callback)` | `logged_in`. You don't have to ask: the payment window lets the player sign in. |
| `rustore_pay_get_products(product_ids, callback)` | `products`. 1 to 1000 ids. Products that RuStore doesn't know are left out. |
| `rustore_pay_purchase(product_id, callback, [options])` | The fields of a purchase marked * below. `Busy` while another purchase started less than 30 seconds ago and has no answer. |
| `rustore_pay_set_step_callback(callback)` | See below |
| `rustore_pay_get_purchases(callback, [filter])` | `purchases`: paid products and running subscriptions |
| `rustore_pay_get_purchase(purchase_id, callback)` | `purchase`, in any state |
| `rustore_pay_confirm(purchase_id, callback, [developer_payload])` | Takes the held money |
| `rustore_pay_cancel(purchase_id, callback)` | Returns the held money |
| `rustore_pay_acknowledge(purchase_id, callback, [done = true], [developer_payload])` | `acknowledgement`. Your own note on the purchase; it moves no money. |
| `rustore_pay_get_old_subscriptions(callback)` | `purchases`: subscriptions bought with RuStore's older BillingClient SDK |

**Options of a purchase**, all optional: `purchase_type` (`RuStorePurchaseType.OneStep`, `TwoStep`, `TwoStepOnly`), `quantity`
(consumables only), `order_id` (yours, up to 150 characters), `developer_payload` (your text, up to 250), `app_user_id` (your
player's id, up to 128), `app_user_email` (filled into the window), `dark_theme`.

**Filter**: `type` (`RuStoreProductType`), `status` (`Paid`, `Confirmed`, `Active` or `Paused`), `acknowledgement`.

**A product**: `product_id`, `type`, `title`, `description`, `price` (in kopecks: 9900 is 99 roubles), `price_text` (show this
one), `currency`, `image_url`, `promo_image_url`, `periods` (subscriptions: an array of `{ kind, duration, price, currency }`,
kind is `"trial"`, `"promo"`, `"main"`, `"grace"` or `"hold"`, duration as in `"P1M"`), `promotion` (undefined, or
`{ code, title, kind, base_price, discount, discount_text, start_time, end_time }`).

**A purchase**: `purchase_id`*, `product_id`*, `invoice_id`*, `order_id`*, `type`*, `purchase_type`*, `quantity`*, `sandbox`*,
`status`, `status_name`, `acknowledgement`, `price`, `price_text`, `currency`, `base_price` and `discounts`
(`{ kind, value, promotion_code }`), `description`, `time`, `developer_payload`, and for subscriptions `expiration_time`,
`grace_period`, `subscription_token`. Times are Unix seconds.

**Steps of a running purchase**: `rustore_pay_set_step_callback(function(_e) { ... })` tells
`{ step : RuStorePayStep, step_name, purchase_id, invoice_id, pretend }`. Save `purchase_id` at `RuStorePayStep.Created`: if the
game dies, `rustore_pay_get_purchase` tells what became of it. `PaymentCompleted` here is news, not proof.

## Check purchases on a server

Anybody can change a game on their own phone, so a game with a server should let the server decide. The game sends
`invoice_id` of the result to your server. The server asks RuStore, gives the goods once, and answers the game.

1. In RuStore Console make a key for the API. Its private part stays on the server, **never in the game**.
2. The server gets a token: <https://www.rustore.ru/help/work-with-rustore-api/api-authorization-token>
3. It asks for the invoice:
   <https://www.rustore.ru/help/work-with-rustore-api/api-subscription-payment/v2-purchase-invoiceid>.
   Subscriptions have their own method, with `purchase_id`:
   <https://www.rustore.ru/help/work-with-rustore-api/api-subscription-payment>
4. RuStore can also send a message to your server when a payment changes. It expects `200 OK` within 3 seconds, and the message
   only says *that* something changed: ask as in step 3.
   <https://www.rustore.ru/help/developers/monetization/payment-callback>

A small example for Node.js 18 or newer, written from those pages. **It was never run against RuStore** (that needs an account):

```js
import crypto from "node:crypto";
const API = "https://public-api-m.rustore.ru/public";
const KEY_ID = process.env.RUSTORE_KEY_ID, PRIVATE_KEY = process.env.RUSTORE_PRIVATE_KEY; // Base64, PKCS8
const APP_ID = Number(process.env.RUSTORE_APP_ID);
let token = { jwe: "", until: 0 };

async function getToken() {
  if (Date.now() < token.until) return token.jwe; // a token is good for many requests
  const timestamp = new Date().toISOString();     // may differ from RuStore's clock by 60 seconds at most
  const key = crypto.createPrivateKey({ key: Buffer.from(PRIVATE_KEY, "base64"), format: "der", type: "pkcs8" });
  const signature = crypto.sign("sha512", Buffer.from(KEY_ID + timestamp), key).toString("base64");
  const answer = await (await fetch(`${API}/auth/`, { method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ keyId: KEY_ID, timestamp, signature }) })).json();
  if (answer.code !== "OK") throw new Error(answer.message);
  token = { jwe: answer.body.jwe, until: Date.now() + (answer.body.ttl - 60) * 1000 };
  return token.jwe;
}

// True when this invoice is paid, belongs to your game and is for this product
export async function isPaid(invoiceId, productId, sandbox = false) {
  if (!/^\d{1,20}$/.test(String(invoiceId))) return false; // it comes from the game: trust nothing
  const url = `${API}${sandbox ? "/sandbox" : ""}/v2/invoices/${invoiceId}`;
  const answer = await (await fetch(url, { headers: { "Public-Token": await getToken() } })).json();
  if (answer.code !== "OK") return false;
  const i = answer.body, status = String(i.invoiceStatus).toUpperCase();
  return i.appId === APP_ID && i.order?.itemCode === productId && (status === "CONFIRMED" || status === "PAID"); // PAID: held, confirm it
}
// Then: write invoiceId into a table with a unique index, and give the goods only when that worked.
// Accept sandbox invoices for your own testers only: they cost nothing.
```

## Reviews

```gml
rustore_review_show(function(_r) { go_on_with_the_game(); });
```

| Function | What it does |
|---|---|
| `rustore_review_prepare(callback)` | Optional: loads the form early. It stays good for 4 minutes. |
| `rustore_review_show(callback)` | Opens RuStore's form |

`success` means that the form was closed. RuStore never tells whether the player wrote anything, and limits how often the
form may come (`RequestLimit`). RuStore asks games to go on as normal after any answer, to show no error to the player, and
not to ask "do you like the game?" first. Good moments: after a won level or boss; never during play.

## Updates

```gml
rustore_update_set_callback(function(_e)
{
    if (_e.status == RuStoreUpdateStatus.Downloading) progress = _e.bytes / max(1, _e.total_bytes);
    if (_e.status == RuStoreUpdateStatus.Downloaded) ask_to_restart(); // then: rustore_update_install(RuStoreUpdateType.Flexible, cb)
});
rustore_update_check(function(_r)
{
    if (_r.available) rustore_update_start(RuStoreUpdateType.Flexible, function(_r) { });
});
```

| Function | Result |
|---|---|
| `rustore_update_check(callback)` | `available`, `availability` (`RuStoreUpdateAvailability`), `status` (`RuStoreUpdateStatus`), `version_name`, `version_code`, `file_size` (bytes), `priority` (0 to 5, you set it in the console), `updated_at`, `whats_new`, `immediate_allowed`, `silent_allowed` |
| `rustore_update_start(type, callback)` | `success`: the player agreed. `Cancelled`: they didn't. |
| `rustore_update_install(type, callback)` | Installs what was downloaded. **The game closes: save first.** |
| `rustore_update_set_callback(callback)` | `{ status, bytes, total_bytes, install_error, pretend }` again and again |

Types: `Flexible` downloads while the player plays, and the game starts again by itself after the installation.
`Immediate` covers the game until it is done, and needs no `rustore_update_install`. `Silent` shows no window of RuStore: tell
the player yourself; the game closes and stays closed after the installation.

A game installed from somewhere else (your computer, another store) can't be updated by RuStore.

## Remote config

```gml
rustore_config_start("<app id of remote config>", function(_r)
{
    if (_r.success) rustore_config_fetch(["double_coins", "max_lives"], function(_r) { lives = rustore_config_get_real("max_lives", 3); });
}, { account: player_id });
```

| Function | What it does |
|---|---|
| `rustore_config_start(app_id, callback, [options])` | Once per start of the game. Options, all texts: `account`, `language`, `device_id`, `device_model`, `os_version`, `app_version`, `app_build`, `environment` (`"alpha"`, `"beta"`, `"release"`). They choose which values this player gets. |
| `rustore_config_fetch(keys, callback)` | Asks the server for these keys. `count` = how many exist. After an error the old values stay. |
| `rustore_config_get(key, [default = ""])` | The value as text. No waiting. |
| `rustore_config_get_real(key, [default = 0])` | As a number; `"true"` is 1 and `"false"` is 0 |

Each fetch asks the server anew. (RuStore's SDK can also keep the values and refresh them in the background; this extension
doesn't use that, because it wants to start before GameMaker does.)

## Install referrer

`rustore_referrer_get(callback)` tells which link the install came from: `found`, `referrer` (the text of the link),
`click_time` and `install_time` (the phone's clock), `click_time_server` and `install_time_server` (RuStore's clock),
`from_rustore`. `found = false` with `success = true` means: no such link. RuStore keeps it for 90 days.

## Push messages

Needs the RuStore app on the phone, allowed to work in the background. Android 13 and newer also ask the player: call
`os_request_permission("android.permission.POST_NOTIFICATIONS")` at a good moment.

| Function | What it does |
|---|---|
| `rustore_push_check(callback)` | Can this phone get messages? |
| `rustore_push_get_token(callback)` | `token`: the address of this phone. Send it to your server. |
| `rustore_push_delete_token(callback)` | Ends the messages to this phone |
| `rustore_push_subscribe(topic, callback)`, `rustore_push_unsubscribe(topic, callback)` | Messages to everybody who follows a topic |
| `rustore_push_set_callback(callback)` | What arrives, see below |

An event has `kind`:
- `"message"`: `message_id`, `from`, `data` (your own fields, as texts), `shown` (RuStore showed a notification), `title`, `body`,
  `image_url`, `click_action`.
- `"token"`: `token` is new; send it to your server.
- `"deleted"`: messages were lost because there were too many or they were too old.
- `"error"`: `code`, `code_name`, `sdk_code`, `message`.

Messages that arrive while the game is closed are shown by RuStore. The game doesn't learn which one the player tapped.

## The store itself

| Function | What it does |
|---|---|
| `rustore_is_supported()` | true on Android, and while the pretend store runs |
| `rustore_is_part_included(part)` | `RuStorePart.Payments`, `Reviews`, `Updates`, `RemoteConfig`, `InstallReferrer`, `Push`: is it in this build? |
| `rustore_is_store_installed()` | Is the RuStore app on this phone? |
| `rustore_get_installer()` | The package name of the app that installed the game. RuStore is `"ru.vk.store"`. `""`: unknown. |
| `rustore_open_store()`, `rustore_open_store_login()` | Opens the RuStore app, or its login |
| `rustore_open_store_download_page()` | Opens RuStore's web page about installing the app |
| `rustore_get_version()` | The version of this extension |
| `rustore_error_name(code)` | |

## Errors

| `RuStoreError` | Number | What it means, what to do |
|---|---|---|
| `None` | 0 | It worked |
| `StoreNotInstalled`, `StoreOutdated` | 1, 2 | Offer `rustore_open_store_download_page()` |
| `NotLoggedIn` | 3 | Offer `rustore_open_store_login()` |
| `UserBanned`, `GameBanned` | 4, 5 | RuStore blocked the player, or your game or its payments: see the console |
| `Cancelled` | 6 | The player closed the window. Show nothing. |
| `Network` | 7 | No network, or RuStore's server has a problem. Offer "try again". |
| `StoreUnavailable` | 8 | The RuStore app doesn't answer or can't do this |
| `PaymentFailed` | 9 | The bank or the way of paying refused |
| `Misconfigured` | 10 | App ID, package name, signing key, return link or push project don't match the console |
| `RequestLimit`, `AlreadyReviewed` | 11, 12 | Reviews: not now. Show nothing. |
| `InstallFailed` | 13 | Updates: `sdk_code` is RuStore's number |
| `AlreadyOwned` | 14 | Ask for the purchases and give it |
| `ProductNotFound`, `PurchaseNotFound` | 15, 16 | Is the product active in the console? |
| `UnfinishedPurchase` | 17 | An older purchase of it is still open: ask for the purchases |
| `WrongState` | 18 | Confirm or cancel: the purchase is not two-step and `Paid` |
| `Security` | 19 | RuStore found something wrong with the phone or its answers |
| `NotSupported` | -2 | Not Android |
| `InvalidArgument` | -3 | `message` says which |
| `NotIncluded` | -4 | Turn the part on in the extension's options |
| `NoActivity` | -5 | The game is closing |
| `Busy` | -6 | The same request is still running |
| `NotReady` | -7 | `message` says what is missing |
| `SdkError` | -100 | Anything else |

RuStore's payment numbers: <https://www.rustore.ru/help/sdk/pay/kotlin-java/11-3-0>. Numbers of updates:
<https://www.rustore.ru/help/sdk/updates/kotlin-java/10-6-0>.

## Privacy

What we saw in RuStore's libraries. Tell your players, and ask a lawyer what your countries need.

- **Payments**: the player signs in with VK ID (VK LLC) and pays in RuStore's window. The library looks which bank apps are
  on the phone, and sends usage numbers to RuStore. It adds the permission to start after a restart of the phone
  (`RECEIVE_BOOT_COMPLETED`) for that.
- **Payments and push** bring **Tracer** (`ru.ok.tracer`), a crash reporter of the company behind the OK network. Its own page
  says its data is stored in Russia. It has its own licence at <https://apptracer.ru/license/>. We could not read it: that address
  showed us only the front page. **Open it yourself before you ship.**
- **Push** gives this phone an address at RuStore.
- `app_user_id`, `app_user_email`, `developer_payload` and the options of remote config go to RuStore: put nothing in them that
  you don't want there.
- **Permissions** (from the libraries' own manifests; none of them needs the player's yes, but notifications on Android 13):
  payments and the install referrer add internet, network state and start after a restart; remote config adds internet and
  start after a restart; push adds those three, `POST_NOTIFICATIONS`, and through Android's WorkManager also `WAKE_LOCK` and
  `FOREGROUND_SERVICE`. Reviews and updates add none.
- The functions of the referrer SDK that send phone numbers and events to VK's adverts are **not** in this extension.
- A part that is off brings none of this. Only `ru.rustore.sdk:core` is always there: it knows whether the RuStore app is
  installed, and opens it.

## What is not here

- RuStore's GameCenter (achievements, leaderboards): RuStore ends its support on 1 January 2027.
  <https://www.rustore.ru/help/sdk/game-center/kotlin/10-5-2>
- The old BillingClient payments: retired on 1 August 2026. <https://www.rustore.ru/help/sdk/payments>
- Lists of promotions and coupons. The promotion of a product and the discounts of a purchase are there.
- Test notifications of the push SDK, and which notification the player tapped.
- VK ID sign-in for your own game, and RuStore's SDKs for iOS.
