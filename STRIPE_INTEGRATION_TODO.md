# Stripe Embedded Checkout Integration TODO

## Values to Replace

The following values are placeholders and must be updated before going live.

**Files containing placeholders:**
- [backend/app/routers/checkout.py](backend/app/routers/checkout.py)
- [backend/.env.example](backend/.env.example)
- [backend/app/config.py](backend/app/config.py)

| Field | Current Value | What to Set |
|-------|--------------|-------------|
| `mode` | `payment` | Set to `"payment"` for one-time charges or `"subscription"` for recurring billing. |
| `return_url` | `{DOMAIN}/return.html?session_id={CHECKOUT_SESSION_ID}` | Your actual return page URL (update `DOMAIN` in `backend/.env`). Keep the `{CHECKOUT_SESSION_ID}` template. |
| `line_items[].price` | `price_...` | Your actual Stripe Price ID from the [Stripe Dashboard](https://dashboard.stripe.com/prices) or API, or dynamically build `price_data` from your database `Product` records. |
| `STRIPE_PUBLISHABLE_KEY` | `pk_test_...` | Your Stripe Publishable Key from [API Keys](https://dashboard.stripe.com/test/apikeys) in `backend/.env`. |
| `STRIPE_SECRET_KEY` | `sk_test_...` | Your Stripe Secret Key from [API Keys](https://dashboard.stripe.com/test/apikeys) in `backend/.env`. |
| `STRIPE_WEBHOOK_SECRET` | `whsec_...` | Your Stripe Webhook signing secret from [Webhooks](https://dashboard.stripe.com/workbench/webhooks) in `backend/.env`. |

---

## Configured Parameters

These parameters were configured in Checkout Studio and are already set correctly.

**Files containing these parameters:**
- [backend/app/routers/checkout.py](backend/app/routers/checkout.py)

| Parameter | Value |
|-----------|-------|
| `ui_mode` | `form` |
| `billing_address_collection` | `required` |
| `phone_number_collection` | `{"enabled": False}` |
| `automatic_tax` | `{"enabled": False}` |
| `payment_method_collection` | `always` *(included only when `mode == "subscription"`)* |
| `submit_type` | `auto` |
| `shipping_address_collection` | `{"allowed_countries": ["MY"]}` |
| `name_collection` | `{"individual": {"enabled": True}}` |
| `integration_identifier` | `custom_embedded_web_0001` |

---

## Setup and Next Steps

### 1. Environment Variables & API Keys
1. Copy `backend/.env.example` to `backend/.env` if you don't already have `backend/.env`.
2. Add your Stripe test keys from the [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys):
   ```text
   STRIPE_PUBLISHABLE_KEY=pk_test_...
   STRIPE_SECRET_KEY=sk_test_...
   STRIPE_WEBHOOK_SECRET=whsec_...
   DOMAIN=http://127.0.0.1:8000
   ```
   > Never commit `backend/.env` to Git (it is already listed in `.gitignore`).

### 2. Install Dependencies & Run Server
From `backend/`:
```bash
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```
Then open `http://127.0.0.1:8000` in your browser.

### 3. Project Structure of Added / Modified Files
- [backend/app/routers/checkout.py](backend/app/routers/checkout.py) — FastAPI router with `POST /api/create-checkout-session` and `GET /api/checkout-session/{session_id}` (using Stripe API version `2026-03-25.dahlia`).
- [backend/app/routers/__init__.py](backend/app/routers/__init__.py) — Exports `checkout_router`.
- [backend/app/main.py](backend/app/main.py) — Registers `checkout_router`.
- [backend/app/config.py](backend/app/config.py) — Loads `STRIPE_PUBLISHABLE_KEY`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, and `DOMAIN`.
- [backend/.env.example](backend/.env.example) — Documents required Stripe environment variables.
- [backend/requirements.txt](backend/requirements.txt) — Adds `stripe>=14.0.0`.
- [frontend/index.html](frontend/index.html) — Loads `https://js.stripe.com/dahlia/stripe.js`, adds the **Pay with Stripe** button in the cart drawer, and adds the `#stripeCheckoutModal` / `#checkout-form` mount container.
- [frontend/js/stripe-checkout.js](frontend/js/stripe-checkout.js) — Initializes `stripe.initCheckoutFormSdk({ clientSecret, appearance })`, mounts the form, and wires `form.on('confirm', ...)`.
- [frontend/return.html](frontend/return.html) — Return page that verifies payment status via `/api/checkout-session/{session_id}` and clears the cart on completion.

### 4. How the Integration Works
1. Customer clicks **Pay with Stripe** in the cart drawer.
2. `openStripeCheckout()` in [frontend/js/stripe-checkout.js](frontend/js/stripe-checkout.js) calls `POST /api/create-checkout-session`.
3. [backend/app/routers/checkout.py](backend/app/routers/checkout.py) creates a Checkout Session (`ui_mode="form"`) using Stripe API `2026-03-25.dahlia` and returns `{ client_secret, publishable_key }`.
4. The frontend initializes `stripe.initCheckoutFormSdk(...)` with the configured appearance and mounts the embedded payment form into `#checkout-form`.
5. When the customer submits, `loadActionsResult.actions.confirm({ formConfirmEvent: event })` confirms payment and redirects to `return_url`.

### 5. Testing
Use Stripe test card numbers in Test Mode (e.g., `4242 4242 4242 4242`, any future expiry date, any 3-digit CVC). See [Stripe Testing Docs](https://docs.stripe.com/testing) for additional test cards (3DS, declined, etc.).

### 6. Next Steps
- **Connect your catalogue products:** Update `POST /api/create-checkout-session` in [backend/app/routers/checkout.py](backend/app/routers/checkout.py) to accept the cart's `product_id` and `quantity` list, look up each `Product` in SQLAlchemy, verify `Inventory.quantity_available`, and build `line_items` dynamically with `price_data` (in `myr` sen) or mapped Stripe Price IDs.
- **Fulfillment & inventory deduction:** Add a Stripe webhook endpoint (`POST /api/webhook`) listening for `checkout.session.completed` to deduct `Inventory.quantity_available` and log a `StockMovement` (`OUT`) record.

### 7. Resources
- Stripe Support: https://support.stripe.com
- Stripe MCP Documentation: https://docs.stripe.com/mcp
