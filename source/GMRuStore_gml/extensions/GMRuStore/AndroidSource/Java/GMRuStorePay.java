package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import android.content.Intent;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

import ru.rustore.sdk.core.tasks.Task;
import ru.rustore.sdk.pay.PurchaseInteractor;
import ru.rustore.sdk.pay.RuStorePayClient;
import ru.rustore.sdk.pay.callback.PurchaseEventListener;
import ru.rustore.sdk.pay.model.*;

// Payments: ru.rustore.sdk:pay. The SDK starts by itself, from the two meta-data lines in the manifest.
final class GMRuStorePay {

    private static SdkTheme theme = SdkTheme.LIGHT; // of the last purchase: its sheet is drawn again after a bank's app

    private GMRuStorePay() { }

    private static PurchaseInteractor purchases() { return RuStorePayClient.Companion.getInstance().getPurchaseInteractor(); }

    // The player comes back from a bank's app through the game's own link
    static void link(Intent intent) {
        try {
            RuStorePayClient.Companion.getInstance().getIntentInteractor().proceedIntent(intent, theme);
        } catch (Throwable t) {
            Log.w(TAG, "The payment SDK did not take the link: " + t);
        }
    }

    // -------------------------------------------------------------------------------------------------------- errors

    private static boolean error(Throwable e, Answer answer) {
        if (e instanceof RuStorePaymentException.ProductPurchaseCancelled) {
            RuStorePaymentException.ProductPurchaseCancelled c = (RuStorePaymentException.ProductPurchaseCancelled) e;
            answer.give(CANCELLED, "ProductPurchaseCancelled", message(e),
                purchase(null, c.getPurchaseId(), null, null, c.getPurchaseType(), c.getProductType(), null, null));
            return true;
        }
        JSONObject data = null; // the purchase, when the error has one
        if (e instanceof RuStorePaymentException.ProductPurchaseException) {
            RuStorePaymentException.ProductPurchaseException p = (RuStorePaymentException.ProductPurchaseException) e;
            data = purchase(p.getOrderId(), p.getPurchaseId(), p.getProductId(), p.getInvoiceId(), p.getPurchaseType(), p.getProductType(),
                p.getQuantity(), p.getSandbox());
            if (p.getCause() != null && p.getCause() != e) e = p.getCause(); // the real reason
        }
        if (!(e instanceof RuStorePaymentException)) {
            if (data == null) return false;
            answer.fail(e, data);
            return true;
        }
        int code = data != null ? PAYMENT_FAILED : SDK_ERROR;
        String sdk = e.getClass().getSimpleName();
        if (e instanceof RuStorePaymentException.RuStorePaymentNetworkException) {
            String number = ((RuStorePaymentException.RuStorePaymentNetworkException) e).getCode();
            if (number != null) sdk = number;
            code = number(number);
        }
        else if (e instanceof RuStorePaymentException.RuStorePayInvalidConsoleAppId
            || e instanceof RuStorePaymentException.ApplicationSchemeWasNotProvided
            || e instanceof RuStorePaymentException.RuStorePayClientNotCreated) code = MISCONFIGURED;
        else if (e instanceof RuStorePaymentException.RuStorePaySignatureException) code = SECURITY;
        answer.give(code, sdk, message(e), data);
        return true;
    }

    // "Error codes" of https://www.rustore.ru/help/sdk/pay/kotlin-java/11-3-0, read 2026-12-19
    private static int number(String code) {
        if (code == null) return NETWORK;
        switch (code) {
            case "4000002": case "4000004": case "4000005": case "4000016": case "4040005": return MISCONFIGURED;
            case "4000003": case "4000006": case "4000007": return GAME_BANNED;
            case "4000014": case "4000015": return PRODUCT_NOT_FOUND;
            case "4000020": case "4000041": return ALREADY_OWNED;
            case "4000021": return UNFINISHED_PURCHASE;
            case "4000022": return PURCHASE_NOT_FOUND;
            case "4000026": case "4000027": case "4000028": case "4000029": return WRONG_STATE;
            case "4000001": case "4000017": case "4000045": return INVALID_ARGUMENT;
            case "4010001": case "4010002": case "4010003": return NOT_LOGGED_IN;
            case "4030002": return USER_BANNED;
            case "4000018": case "4000025": case "4000030": case "4030001": case "4040002": case "4040003": case "4040004": return PAYMENT_FAILED;
        }
        return NETWORK;
    }

    // ---------------------------------------------------------------------------------------------------- the answers

    private static String value(PurchaseId v) { return v == null ? null : v.getValue(); }
    private static String value(InvoiceId v) { return v == null ? null : v.getValue(); }
    private static String value(ProductId v) { return v == null ? null : v.getValue(); }
    private static String value(Currency v) { return v == null ? null : v.getValue(); }
    private static String value(AmountLabel v) { return v == null ? null : v.getValue(); }
    private static Integer value(Price v) { return v == null ? null : v.getValue(); }

    private static JSONObject purchase(OrderId order, PurchaseId id, ProductId product, InvoiceId invoice, PurchaseType purchaseType,
            ProductType type, Quantity quantity, Boolean sandbox) {
        JSONObject o = new JSONObject();
        put(o, "order_id", order == null ? null : order.getValue());
        put(o, "purchase_id", value(id));
        put(o, "product_id", value(product));
        put(o, "invoice_id", value(invoice));
        put(o, "purchase_type", word(purchaseType));
        put(o, "type", word(type));
        put(o, "quantity", quantity == null ? null : quantity.getValue());
        return put(o, "sandbox", sandbox);
    }

    private static JSONObject read(Purchase p) {
        ProductId product = null;
        ProductType type = ProductType.SUBSCRIPTION;
        Quantity quantity = null;
        AcknowledgementState acknowledgement = null;
        PurchaseDiscount discount = null;
        JSONObject more = new JSONObject();
        if (p instanceof ProductPurchase) {
            ProductPurchase q = (ProductPurchase) p;
            product = q.getProductId();
            type = q.getProductType();
            quantity = q.getQuantity();
            acknowledgement = q.getAcknowledgementState();
            discount = q.getDiscount();
        } else if (p instanceof SubscriptionPurchase) {
            SubscriptionPurchase q = (SubscriptionPurchase) p;
            product = q.getProductId();
            acknowledgement = q.getAcknowledgementState();
            discount = q.getDiscount();
            put(put(more, "expiration_time", seconds(q.getExpirationDate())), "grace_period", q.getGracePeriodEnabled());
        } else if (p instanceof BillingSubscription) {
            BillingSubscription q = (BillingSubscription) p;
            product = q.getProductId();
            put(put(more, "expiration_time", seconds(q.getExpirationDate())), "grace_period", q.getGracePeriodEnabled());
            put(more, "subscription_token", q.getSubscriptionToken() == null ? null : q.getSubscriptionToken().getValue());
        }
        JSONObject o = purchase(p.getOrderId(), p.getPurchaseId(), product, p.getInvoiceId(), p.getPurchaseType(), type, quantity, p.getSandbox());
        put(o, "expiration_time", more.opt("expiration_time"));
        put(o, "grace_period", more.opt("grace_period"));
        put(o, "subscription_token", more.opt("subscription_token"));
        put(o, "acknowledgement", word(acknowledgement));
        put(o, "status", word(p.getStatus()));
        put(o, "description", p.getDescription() == null ? null : p.getDescription().getValue());
        put(o, "time", seconds(p.getPurchaseTime()));
        put(o, "price", value(p.getPrice()));
        put(o, "price_text", value(p.getAmountLabel()));
        put(o, "currency", value(p.getCurrency()));
        put(o, "developer_payload", p.getDeveloperPayload() == null ? null : p.getDeveloperPayload().getValue());
        if (discount != null) {
            put(o, "base_price", value(discount.getBasePrice()));
            JSONArray list = new JSONArray();
            if (discount.getDiscounts() != null) for (PurchaseDiscountItem i : discount.getDiscounts()) {
                JSONObject d = put(new JSONObject(), "value", value(i.getDiscountValue()));
                put(d, "kind", i instanceof CouponDiscount ? "coupon" : i instanceof PromotionDiscount ? "promotion" : "unknown");
                if (i instanceof PromotionDiscount && ((PromotionDiscount) i).getCode() != null)
                    put(d, "promotion_code", ((PromotionDiscount) i).getCode().getValue());
                list.put(d);
            }
            put(o, "discounts", list);
        }
        return o;
    }

    private static JSONObject readList(List<? extends Purchase> list) {
        JSONArray a = new JSONArray();
        if (list != null) for (Purchase p : list) a.put(read(p));
        return put(new JSONObject(), "purchases", a);
    }

    private static JSONObject period(String kind, String duration, Integer price, String currency) {
        return put(put(put(put(new JSONObject(), "kind", kind), "duration", duration), "price", price), "currency", currency);
    }

    private static JSONObject readProduct(Product p) {
        JSONObject o = new JSONObject();
        put(o, "product_id", value(p.getProductId()));
        put(o, "type", word(p.getType()));
        put(o, "price_text", value(p.getAmountLabel()));
        put(o, "price", value(p.getPrice()));
        put(o, "currency", value(p.getCurrency()));
        put(o, "image_url", p.getImageUrl() == null ? null : p.getImageUrl().getValue());
        put(o, "promo_image_url", p.getPromoImageUrl() == null ? null : p.getPromoImageUrl().getValue());
        put(o, "title", p.getTitle() == null ? null : p.getTitle().getValue());
        put(o, "description", p.getDescription() == null ? null : p.getDescription().getValue());
        if (p.getSubscriptionInfo() != null && p.getSubscriptionInfo().getPeriods() != null) {
            JSONArray a = new JSONArray();
            for (SubscriptionPeriod s : p.getSubscriptionInfo().getPeriods()) {
                if (s instanceof TrialPeriod) { TrialPeriod t = (TrialPeriod) s; a.put(period("trial", t.getDuration(), t.getPrice(), t.getCurrency())); }
                else if (s instanceof PromoPeriod) { PromoPeriod t = (PromoPeriod) s; a.put(period("promo", t.getDuration(), t.getPrice(), t.getCurrency())); }
                else if (s instanceof MainPeriod) { MainPeriod t = (MainPeriod) s; a.put(period("main", t.getDuration(), t.getPrice(), t.getCurrency())); }
                else if (s instanceof GracePeriod) a.put(period("grace", ((GracePeriod) s).getDuration(), null, null));
                else if (s instanceof HoldPeriod) a.put(period("hold", ((HoldPeriod) s).getDuration(), null, null));
            }
            put(o, "periods", a);
        }
        PromotionInfo i = p.getPromotionInfo();
        if (i != null) {
            JSONObject d = new JSONObject();
            put(d, "code", i.getCode() == null ? null : i.getCode().getValue());
            put(d, "title", i.getName());
            put(d, "kind", word(i.getType()));
            put(d, "base_price", value(i.getBasePrice()));
            put(d, "discount", value(i.getDiscountValue()));
            put(d, "discount_text", value(i.getDiscountValueLabel()));
            put(d, "start_time", seconds(i.getStartDate()));
            put(d, "end_time", seconds(i.getEndDate()));
            put(o, "promotion", d);
        }
        return o;
    }

    // ------------------------------------------------------------------------------------------------------- requests

    static void available(GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().getPurchaseAvailability(), answer, GMRuStorePay::error, r -> {
                if (!(r instanceof PurchaseAvailabilityResult.Unavailable)) return null;
                Throwable cause = ((PurchaseAvailabilityResult.Unavailable) r).getCause();
                if (cause == null) answer.fail(STORE_UNAVAILABLE, "Payments are not available");
                else failed(cause, GMRuStorePay::error, answer);
                return null; // the answer is given already: the next one is ignored
            }));
    }

    static void user(GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(RuStorePayClient.Companion.getInstance().getUserInteractor().getUserAuthorizationStatus(), answer, GMRuStorePay::error,
                s -> put(new JSONObject(), "logged_in", s == UserAuthorizationStatus.AUTHORIZED)));
    }

    static void products(String ids, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) -> {
            JSONArray a = new JSONArray(ids);
            List<ProductId> list = new ArrayList<>();
            for (int i = 0; i < a.length(); i++) list.add(new ProductId(a.getString(i)));
            finish(RuStorePayClient.Companion.getInstance().getProductInteractor().getProducts(list), answer, GMRuStorePay::error, found -> {
                JSONArray out = new JSONArray();
                for (Product p : found) out.put(readProduct(p));
                return put(new JSONObject(), "products", out);
            });
        });
    }

    static void buy(String params, GMFunction callback, final GMFunction onEvent) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) -> {
            JSONObject o = new JSONObject(params);
            String order = optional(o, "order_id"), payload = optional(o, "developer_payload"), user = optional(o, "app_user_id"),
                email = optional(o, "app_user_email");
            ProductPurchaseParams p = new ProductPurchaseParams(new ProductId(o.getString("product_id")), new Quantity(o.optInt("quantity", 1)),
                order == null ? null : new OrderId(order), payload == null ? null : new DeveloperPayload(payload),
                user == null ? null : new AppUserId(user), email == null ? null : new AppUserEmail(email));
            theme = o.optBoolean("dark") ? SdkTheme.DARK : SdkTheme.LIGHT;
            PurchaseEventListener steps = new PurchaseEventListener() {
                private void tell(String step, PurchaseId id, InvoiceId invoice) {
                    if (onEvent != null) onEvent.call(put(put(put(new JSONObject(), "step", step), "purchase_id", value(id)),
                        "invoice_id", value(invoice)).toString());
                }
                @Override public void onPurchaseCreated(PurchaseId id, InvoiceId invoice) { tell("created", id, invoice); }
                @Override public void onPaymentStarted(PurchaseId id, InvoiceId invoice) { tell("payment_started", id, invoice); }
                @Override public void onPaymentCompleted(PurchaseId id, InvoiceId invoice) { tell("payment_completed", id, invoice); }
                @Override public void onPaymentFailed(PurchaseId id, InvoiceId invoice) { tell("payment_failed", id, invoice); }
                @Override public void onPurchaseCancelled(PurchaseId id, InvoiceId invoice) { tell("cancelled", id, invoice); }
            };
            int mode = o.optInt("mode", 0);
            Task<ProductPurchaseResult> task = mode == 2 ? purchases().purchaseTwoStep(p, theme, steps)
                : purchases().purchase(p, mode == 1 ? PreferredPurchaseType.TWO_STEP : PreferredPurchaseType.ONE_STEP, theme, steps);
            finish(task, answer, GMRuStorePay::error, r -> purchase(r.getOrderId(), r.getPurchaseId(), r.getProductId(), r.getInvoiceId(),
                r.getPurchaseType(), r.getProductType(), r.getQuantity(), r.getSandbox()));
        });
    }

    private static PurchaseStatus status(String name) {
        if (name.isEmpty()) return null;
        for (ProductPurchaseStatus s : ProductPurchaseStatus.values()) if (s.name().equals(name)) return s;
        return SubscriptionPurchaseStatus.valueOf(name);
    }

    static void list(String type, String status, String acknowledgement, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().getPurchases(type.isEmpty() ? null : ProductType.valueOf(type), status(status),
                acknowledgement.isEmpty() ? null : AcknowledgementState.valueOf(acknowledgement)), answer, GMRuStorePay::error, GMRuStorePay::readList));
    }

    static void info(String id, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().getPurchase(new PurchaseId(id)), answer, GMRuStorePay::error, GMRuStorePay::read));
    }

    static void confirm(String id, String payload, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().confirmTwoStepPurchase(new PurchaseId(id), payload.isEmpty() ? null : new DeveloperPayload(payload)),
                answer, GMRuStorePay::error, null));
    }

    static void cancel(String id, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().cancelTwoStepPurchase(new PurchaseId(id)), answer, GMRuStorePay::error, null));
    }

    static void acknowledge(String id, boolean done, String payload, GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().updateAcknowledgementState(new PurchaseId(id), done ? AcknowledgementState.ACKNOWLEDGED : AcknowledgementState.PENDING,
                payload.isEmpty() ? null : new DeveloperPayload(payload)), answer, GMRuStorePay::error,
                s -> put(new JSONObject(), "acknowledgement", word(s))));
    }

    static void oldSubscriptions(GMFunction callback) {
        onMainThread(callback, GMRuStorePay::error, (activity, answer) ->
            finish(purchases().getBillingSubscriptions(), answer, GMRuStorePay::error, GMRuStorePay::readList));
    }
}
