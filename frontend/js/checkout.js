/**
 * BP Tech Inventory Management System
 * Dedicated Checkout Page Script
 */

let pageCheckoutInstance = null;

function formatRM(amount) {
    return `RM ${Number(amount || 0).toFixed(2)}`;
}

document.addEventListener("DOMContentLoaded", () => {
    initializeDedicatedCheckout();
});

async function initializeDedicatedCheckout() {
    const cart = getCart();
    const emptyState = document.getElementById("emptyCartState");
    const grid = document.getElementById("checkoutGrid");

    if (!cart || cart.length === 0) {
        if (emptyState) emptyState.style.display = "block";
        if (grid) grid.style.display = "none";
        return;
    }

    if (emptyState) emptyState.style.display = "none";
    if (grid) grid.style.display = "grid";

    // Sync cart prices/stock with live backend if available
    await syncCartWithBackend(cart);
    renderOrderSummary();
    await mountStripeCheckout();
}

async function syncCartWithBackend(cart) {
    let changed = false;
    for (const item of cart) {
        try {
            const liveProduct = await api.getProduct(item.product_id);
            if (liveProduct) {
                item.product_name = liveProduct.product_name;
                item.selling_price = parseFloat(liveProduct.selling_price);
                item.condition = liveProduct.condition;
                item.sku = liveProduct.sku;
                item.image_url = liveProduct.image_url;
                item.max_stock = liveProduct.inventory ? liveProduct.inventory.quantity_available : item.max_stock;
                changed = true;
            }
        } catch (err) {
            // Keep existing cart data if backend is offline or product lookup fails
        }
    }
    if (changed) {
        saveCart(cart);
    }
}

function renderOrderSummary() {
    const cart = getCart();
    const container = document.getElementById("orderSummaryItems");
    const subtotalEl = document.getElementById("summarySubtotal");
    const grandTotalEl = document.getElementById("summaryGrandTotal");

    if (!container) return;

    if (cart.length === 0) {
        document.getElementById("emptyCartState").style.display = "block";
        document.getElementById("checkoutGrid").style.display = "none";
        return;
    }

    let total = 0;
    container.innerHTML = cart
        .map((item) => {
            const unitPrice = parseFloat(item.selling_price || 0);
            const lineTotal = unitPrice * (item.quantity || 1);
            total += lineTotal;
            const imgSrc = item.image_url || "https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?w=500";
            return `
            <div class="checkout-item-row">
                <div class="checkout-item-info">
                    <img src="${escapeHtml(imgSrc)}" alt="${escapeHtml(item.product_name)}" class="checkout-item-img">
                    <div>
                        <div style="font-weight: 600; color: #fff; font-size: 0.95rem;">${escapeHtml(item.product_name)}</div>
                        <div style="color: var(--text-muted); font-size: 0.82rem; margin: 2px 0 6px;">
                            ${escapeHtml(item.condition || "New")} • ${formatRM(unitPrice)} each
                        </div>
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <button type="button" class="qty-mini-btn" onclick="changeCheckoutQty(${item.product_id}, -1)">−</button>
                            <span style="font-size: 0.88rem; min-width: 18px; text-align: center;">${item.quantity}</span>
                            <button type="button" class="qty-mini-btn" onclick="changeCheckoutQty(${item.product_id}, 1)">+</button>
                            <button type="button" class="cart-remove-link" onclick="removeCheckoutItem(${item.product_id})">Remove</button>
                        </div>
                    </div>
                </div>
                <div style="font-weight: 700; color: #fff; white-space: nowrap;">${formatRM(lineTotal)}</div>
            </div>
        `;
        })
        .join("");

    if (subtotalEl) subtotalEl.textContent = formatRM(total);
    if (grandTotalEl) grandTotalEl.textContent = formatRM(total);
}

window.changeCheckoutQty = async function (productId, delta) {
    updateCartQty(productId, delta);
    renderOrderSummary();
    await mountStripeCheckout();
};

window.removeCheckoutItem = async function (productId) {
    removeFromCart(productId);
    renderOrderSummary();
    await mountStripeCheckout();
};

async function mountStripeCheckout() {
    const cart = getCart();
    const container = document.getElementById("checkout-form");
    const errorEl = document.getElementById("checkoutPageError");
    if (!container || !errorEl || cart.length === 0) return;

    errorEl.style.display = "none";
    errorEl.textContent = "";
    container.innerHTML = `<p style="color: #9ca3af;">Loading Stripe Checkout...</p>`;

    if (pageCheckoutInstance && typeof pageCheckoutInstance.destroy === "function") {
        pageCheckoutInstance.destroy();
        pageCheckoutInstance = null;
    }

    try {
        const items = cart.map((item) => ({
            product_id: item.product_id,
            quantity: item.quantity,
        }));

        const response = await fetch(`${CONFIG.API_BASE_URL}/create-checkout-session`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ items }),
        });
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.detail || "Failed to initialize Stripe Checkout session.");
        }

        const stripe = Stripe(data.publishable_key);
        container.innerHTML = "";

        const checkout = stripe.initCheckoutFormSdk({
            clientSecret: data.client_secret,
            appearance: STRIPE_APPEARANCE,
        });
        pageCheckoutInstance = checkout;

        const form = checkout.createForm({ layout: "expanded" });
        form.mount("#checkout-form");

        const loadActionsResult = await checkout.loadActions();
        if (loadActionsResult.type === "success") {
            form.on("confirm", async (event) => {
                errorEl.style.display = "none";
                errorEl.textContent = "";
                try {
                    const result = await loadActionsResult.actions.confirm({ formConfirmEvent: event });
                    if (result && result.type === "error" && result.error) {
                        errorEl.textContent = result.error.message || "Payment could not be confirmed.";
                        errorEl.style.display = "block";
                    }
                } catch (err) {
                    errorEl.textContent = err.message || "Payment confirmation failed.";
                    errorEl.style.display = "block";
                }
            });
        } else if (loadActionsResult.type === "error") {
            errorEl.textContent = loadActionsResult.error?.message || "Unable to load checkout actions.";
            errorEl.style.display = "block";
        }
    } catch (err) {
        if (isNetworkFailure(err)) {
            renderDemoStripeCheckout(container, errorEl, cart);
            return;
        }
        container.innerHTML = "";
        errorEl.textContent = err.message || "Unable to initialize Stripe Checkout.";
        errorEl.style.display = "block";
    }
}
