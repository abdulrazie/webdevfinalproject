/**
 * BP Tech Inventory Management System
 * Stripe Embedded Checkout (Checkout Form SDK - Dahlia)
 * Includes automatic Offline Demo Checkout fallback when the Python backend is not running.
 */

let activeCheckoutInstance = null;

const DEMO_STRIPE_SESSIONS_KEY = "bp_tech_demo_stripe_sessions";

const STRIPE_APPEARANCE = {
    theme: "night",
    labels: "above",
    inputs: "spaced",
    variables: {
        borderRadius: "6px",
        colorBackground: "#1f2937",
        colorDanger: "#f87171",
        colorPrimary: "#3b82f6",
        colorSuccess: "#10b981",
        colorText: "#f9fafb",
        colorTextSecondary: "#d1d5db",
        colorTextPlaceholder: "#9ca3af",
        fontFamily: "Noto Sans, system-ui, sans-serif",
        fontSizeBase: "15px",
        spacingUnit: "4px",
    },
};

const DEMO_FPX_BANKS = [
    { value: "maybank2u", label: "Maybank2u" },
    { value: "cimb", label: "CIMB Clicks" },
    { value: "public_bank", label: "Public Bank" },
    { value: "rhb", label: "RHB Bank" },
    { value: "hong_leong_bank", label: "Hong Leong Bank" },
    { value: "ambank", label: "AmBank" },
    { value: "bank_islam", label: "Bank Islam" },
    { value: "bsn", label: "BSN" },
    { value: "alliance_bank", label: "Alliance Bank" },
    { value: "affin_bank", label: "Affin Bank" },
    { value: "uob", label: "UOB Malaysia" },
    { value: "ocbc", label: "OCBC Bank" },
];

const MALAYSIA_STATES = [
    "Johor",
    "Selangor",
    "Kuala Lumpur",
    "Pulau Pinang",
    "Perak",
    "Melaka",
    "Negeri Sembilan",
    "Pahang",
    "Kedah",
    "Kelantan",
    "Terengganu",
    "Perlis",
    "Sabah",
    "Sarawak",
    "Putrajaya",
    "Labuan",
];

function escapeHtml(str) {
    return String(str || "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
}

function isNetworkFailure(err) {
    if (!err) return true;
    const msg = err.message || "";
    return (
        err.name === "TypeError" ||
        msg.includes("Failed to fetch") ||
        msg.includes("NetworkError") ||
        msg.includes("Load failed") ||
        msg.includes("fetch")
    );
}

function detectCardBrand(digits) {
    if (digits.startsWith("4")) return "VISA";
    if (/^5[1-5]/.test(digits) || /^2(2[2-9]|[3-6]|7[0-1]|720)/.test(digits)) return "Mastercard";
    if (/^3[47]/.test(digits)) return "Amex";
    return "Card";
}

function formatCardNumber(value) {
    const digits = value.replace(/\D/g, "").slice(0, 16);
    return digits.replace(/(.{4})/g, "$1 ").trim();
}

function renderDemoStripeCheckout(container, errorEl, cart) {
    const totalAmount = cart.reduce(
        (sum, item) => sum + parseFloat(item.selling_price || 0) * (item.quantity || 1),
        0
    );

    const itemsSummaryHtml = cart
        .map((item) => {
            const lineTotal = parseFloat(item.selling_price || 0) * (item.quantity || 1);
            return `
                <div style="display: flex; justify-content: space-between; font-size: 0.88rem; color: #d1d5db; padding: 4px 0;">
                    <span>${escapeHtml(item.product_name)} × ${item.quantity}</span>
                    <strong>RM ${lineTotal.toFixed(2)}</strong>
                </div>
            `;
        })
        .join("");

    const bankOptionsHtml = DEMO_FPX_BANKS.map(
        (b) => `<option value="${b.value}">${escapeHtml(b.label)}</option>`
    ).join("");

    const stateOptionsHtml = MALAYSIA_STATES.map(
        (s) => `<option value="${s}" ${s === "Johor" ? "selected" : ""}>${escapeHtml(s)}</option>`
    ).join("");

    const inputStyle =
        "width: 100%; padding: 10px 12px; background: #1f2937; border: 1px solid #374151; border-radius: 6px; color: #f9fafb; font-size: 0.94rem; outline: none; box-sizing: border-box;";
    const labelStyle =
        "display: block; color: #d1d5db; font-size: 0.84rem; margin-bottom: 5px; font-weight: 500;";
    const sectionHeadingStyle =
        "font-size: 0.92rem; font-weight: 600; color: #f9fafb; margin: 4px 0 8px;";

    container.innerHTML = `
        <div style="background: rgba(245, 158, 11, 0.14); border: 1px solid #f59e0b; border-radius: 6px; padding: 10px 12px; margin-bottom: 14px; color: #fcd34d; font-size: 0.82rem; line-height: 1.45;">
            <strong>Demo Mode (Python Backend Offline):</strong> Simulating Stripe Checkout Form locally. Run the Python backend with Stripe API keys for live Stripe sessions.
        </div>

        <div style="background: #1f2937; border: 1px solid #374151; border-radius: 8px; padding: 12px 14px; margin-bottom: 16px;">
            <div style="font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.05em; color: #9ca3af; margin-bottom: 6px;">Order Summary</div>
            ${itemsSummaryHtml}
            <div style="border-top: 1px solid #374151; margin-top: 8px; padding-top: 8px; display: flex; justify-content: space-between; color: #fff; font-size: 1rem;">
                <strong>Total (MYR)</strong>
                <strong style="color: #60a5fa;">RM ${totalAmount.toFixed(2)}</strong>
            </div>
        </div>

        <form id="demoStripeForm" style="display: flex; flex-direction: column; gap: 14px;">
            <!-- Contact & Shipping -->
            <div>
                <div style="${sectionHeadingStyle}">Contact & Shipping Information</div>
                <div style="display: flex; flex-direction: column; gap: 10px;">
                    <div>
                        <label for="demoEmail" style="${labelStyle}">Email</label>
                        <input id="demoEmail" type="email" required value="customer@bptech.my" placeholder="you@example.com" style="${inputStyle}">
                    </div>
                    <div>
                        <label for="demoFullName" style="${labelStyle}">Full Name</label>
                        <input id="demoFullName" type="text" required value="BP Tech Customer" placeholder="Full name" style="${inputStyle}">
                    </div>
                    <div>
                        <label for="demoAddress" style="${labelStyle}">Address Line 1</label>
                        <input id="demoAddress" type="text" required value="No. 12, Jalan Rahmat" placeholder="Street address" style="${inputStyle}">
                    </div>
                    <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px;">
                        <div>
                            <label for="demoCity" style="${labelStyle}">City</label>
                            <input id="demoCity" type="text" required value="Batu Pahat" style="${inputStyle}">
                        </div>
                        <div>
                            <label for="demoPostcode" style="${labelStyle}">Postcode</label>
                            <input id="demoPostcode" type="text" required value="83000" maxlength="5" style="${inputStyle}">
                        </div>
                        <div>
                            <label for="demoState" style="${labelStyle}">State</label>
                            <select id="demoState" style="${inputStyle}">${stateOptionsHtml}</select>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Payment Method Accordion (Expanded Stripe Layout) -->
            <div>
                <div style="${sectionHeadingStyle}">Payment Method</div>
                <div style="border: 1px solid #374151; border-radius: 8px; overflow: hidden; background: #18212f;">
                    <!-- Card Option -->
                    <div style="border-bottom: 1px solid #374151;">
                        <label style="display: flex; align-items: center; justify-content: space-between; padding: 12px 14px; cursor: pointer; background: #1f2937;">
                            <span style="display: flex; align-items: center; gap: 10px; color: #f9fafb; font-weight: 500;">
                                <input type="radio" name="demoPaymentMethod" value="card" checked style="accent-color: #3b82f6;">
                                <span>💳 Card</span>
                            </span>
                            <span id="demoCardBrandBadge" style="font-size: 0.75rem; color: #93c5fd; background: rgba(59,130,246,0.15); border: 1px solid rgba(59,130,246,0.35); padding: 2px 8px; border-radius: 4px;">VISA / MC</span>
                        </label>
                        <div id="demoPanelCard" style="padding: 12px 14px; display: flex; flex-direction: column; gap: 10px; border-top: 1px solid #374151;">
                            <div>
                                <label for="demoCardNumber" style="${labelStyle}">Card number</label>
                                <input id="demoCardNumber" type="text" value="4242 4242 4242 4242" maxlength="19" placeholder="1234 1234 1234 1234" style="${inputStyle}">
                            </div>
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px;">
                                <div>
                                    <label for="demoCardExpiry" style="${labelStyle}">Expiration date</label>
                                    <input id="demoCardExpiry" type="text" value="12/28" maxlength="5" placeholder="MM / YY" style="${inputStyle}">
                                </div>
                                <div>
                                    <label for="demoCardCvc" style="${labelStyle}">Security code</label>
                                    <input id="demoCardCvc" type="text" value="424" maxlength="4" placeholder="CVC" style="${inputStyle}">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- FPX Option -->
                    <div style="border-bottom: 1px solid #374151;">
                        <label style="display: flex; align-items: center; justify-content: space-between; padding: 12px 14px; cursor: pointer; background: #1f2937;">
                            <span style="display: flex; align-items: center; gap: 10px; color: #f9fafb; font-weight: 500;">
                                <input type="radio" name="demoPaymentMethod" value="fpx" style="accent-color: #3b82f6;">
                                <span>🏦 FPX Online Banking</span>
                            </span>
                            <span style="font-size: 0.75rem; color: #9ca3af;">Malaysia Banks</span>
                        </label>
                        <div id="demoPanelFpx" style="display: none; padding: 12px 14px; border-top: 1px solid #374151;">
                            <label for="demoFpxBank" style="${labelStyle}">Select Bank</label>
                            <select id="demoFpxBank" style="${inputStyle}">
                                <option value="">Choose your bank...</option>
                                ${bankOptionsHtml}
                            </select>
                            <p style="margin: 8px 0 0; font-size: 0.78rem; color: #9ca3af;">
                                You will be redirected to the simulated FPX bank authorization screen to complete payment.
                            </p>
                        </div>
                    </div>

                    <!-- GrabPay Option -->
                    <div style="border-bottom: 1px solid #374151;">
                        <label style="display: flex; align-items: center; justify-content: space-between; padding: 12px 14px; cursor: pointer; background: #1f2937;">
                            <span style="display: flex; align-items: center; gap: 10px; color: #f9fafb; font-weight: 500;">
                                <input type="radio" name="demoPaymentMethod" value="grabpay" style="accent-color: #3b82f6;">
                                <span>📱 GrabPay</span>
                            </span>
                            <span style="font-size: 0.75rem; color: #34d399;">E-Wallet</span>
                        </label>
                        <div id="demoPanelGrabpay" style="display: none; padding: 12px 14px; border-top: 1px solid #374151;">
                            <p style="margin: 0; font-size: 0.84rem; color: #d1d5db;">
                                Authorize payment via simulated <strong>GrabPay</strong> wallet checkout after clicking Pay.
                            </p>
                        </div>
                    </div>

                    <!-- Link Option -->
                    <div>
                        <label style="display: flex; align-items: center; justify-content: space-between; padding: 12px 14px; cursor: pointer; background: #1f2937;">
                            <span style="display: flex; align-items: center; gap: 10px; color: #f9fafb; font-weight: 500;">
                                <input type="radio" name="demoPaymentMethod" value="link" style="accent-color: #3b82f6;">
                                <span>⚡ Link (1-Click Checkout)</span>
                            </span>
                            <span style="font-size: 0.75rem; color: #10b981;">Instant</span>
                        </label>
                        <div id="demoPanelLink" style="display: none; padding: 12px 14px; border-top: 1px solid #374151;">
                            <label for="demoLinkPhone" style="${labelStyle}">Mobile Number (Optional for Link)</label>
                            <input id="demoLinkPhone" type="tel" value="+60 12-345 6789" placeholder="+60 12-345 6789" style="${inputStyle}">
                        </div>
                    </div>
                </div>
            </div>

            <button type="submit" id="demoStripePayBtn" style="width: 100%; padding: 12px 16px; background: #3b82f6; color: #fff; border: none; border-radius: 6px; font-size: 1rem; font-weight: 600; cursor: pointer;">
                Pay RM ${totalAmount.toFixed(2)}
            </button>
        </form>
    `;

    const demoForm = document.getElementById("demoStripeForm");
    if (!demoForm) return;

    const methodRadios = demoForm.querySelectorAll('input[name="demoPaymentMethod"]');
    const panels = {
        card: document.getElementById("demoPanelCard"),
        fpx: document.getElementById("demoPanelFpx"),
        grabpay: document.getElementById("demoPanelGrabpay"),
        link: document.getElementById("demoPanelLink"),
    };

    const syncPaymentPanels = () => {
        const selected = demoForm.querySelector('input[name="demoPaymentMethod"]:checked')?.value || "card";
        Object.keys(panels).forEach((key) => {
            if (panels[key]) {
                panels[key].style.display = key === selected ? (key === "card" ? "flex" : "block") : "none";
            }
        });
    };

    methodRadios.forEach((radio) => radio.addEventListener("change", syncPaymentPanels));

    const cardInput = document.getElementById("demoCardNumber");
    const brandBadge = document.getElementById("demoCardBrandBadge");
    if (cardInput && brandBadge) {
        cardInput.addEventListener("input", (e) => {
            const formatted = formatCardNumber(e.target.value);
            e.target.value = formatted;
            const digits = formatted.replace(/\s+/g, "");
            brandBadge.textContent = digits ? detectCardBrand(digits) : "VISA / MC";
        });
    }

    demoForm.addEventListener("submit", (e) => {
        e.preventDefault();
        errorEl.style.display = "none";
        errorEl.textContent = "";

        const email = document.getElementById("demoEmail").value.trim();
        const selectedMethod = demoForm.querySelector('input[name="demoPaymentMethod"]:checked')?.value || "card";
        let paymentMethodLabel = "Card";

        if (selectedMethod === "card") {
            const cardDigits = document.getElementById("demoCardNumber").value.replace(/\s+/g, "");
            const expiry = document.getElementById("demoCardExpiry").value.trim();
            const cvc = document.getElementById("demoCardCvc").value.trim();

            if (cardDigits.length < 12 || !/^\d+$/.test(cardDigits)) {
                errorEl.textContent = "Please enter a valid test card number (e.g. 4242 4242 4242 4242).";
                errorEl.style.display = "block";
                return;
            }
            if (!/^\d{2}\/\d{2}$/.test(expiry)) {
                errorEl.textContent = "Please enter a valid expiry date in MM/YY format.";
                errorEl.style.display = "block";
                return;
            }
            if (cvc.length < 3 || !/^\d+$/.test(cvc)) {
                errorEl.textContent = "Please enter a valid 3 or 4 digit CVC.";
                errorEl.style.display = "block";
                return;
            }
            paymentMethodLabel = `${detectCardBrand(cardDigits)} •••• ${cardDigits.slice(-4)}`;
        } else if (selectedMethod === "fpx") {
            const bankSelect = document.getElementById("demoFpxBank");
            if (!bankSelect || !bankSelect.value) {
                errorEl.textContent = "Please select your FPX bank before continuing.";
                errorEl.style.display = "block";
                return;
            }
            const bankName = bankSelect.options[bankSelect.selectedIndex].text;
            paymentMethodLabel = `FPX (${bankName})`;
        } else if (selectedMethod === "grabpay") {
            paymentMethodLabel = "GrabPay";
        } else if (selectedMethod === "link") {
            paymentMethodLabel = "Link 1-Click";
        }

        // Check local demo stock before confirming
        try {
            const storedProductsRaw = localStorage.getItem("bp_tech_products");
            if (storedProductsRaw) {
                const storedProducts = JSON.parse(storedProductsRaw);
                for (const cartItem of cart) {
                    const found = storedProducts.find((p) => p.product_id == cartItem.product_id);
                    if (found && found.inventory && found.inventory.quantity_available < cartItem.quantity) {
                        errorEl.textContent = `Insufficient stock for ${found.product_name} (available: ${found.inventory.quantity_available}).`;
                        errorEl.style.display = "block";
                        return;
                    }
                }
            }
        } catch (err) {}

        const payBtn = document.getElementById("demoStripePayBtn");
        if (payBtn) {
            payBtn.disabled = true;
            payBtn.textContent =
                selectedMethod === "fpx" || selectedMethod === "grabpay"
                    ? `Redirecting to ${paymentMethodLabel}...`
                    : "Processing Demo Payment...";
        }

        const sessionId = `demo_cs_${Date.now()}`;
        let sessions = {};
        try {
            sessions = JSON.parse(localStorage.getItem(DEMO_STRIPE_SESSIONS_KEY) || "{}");
        } catch (err) {
            sessions = {};
        }

        sessions[sessionId] = {
            session_id: sessionId,
            status: "complete",
            payment_status: "paid",
            payment_method: paymentMethodLabel,
            customer_email: email,
            total_amount: totalAmount,
            items: cart.map((item) => ({
                product_id: item.product_id,
                product_name: item.product_name,
                quantity: item.quantity,
            })),
            processed: false,
            created_at: new Date().toISOString(),
        };

        try {
            localStorage.setItem(DEMO_STRIPE_SESSIONS_KEY, JSON.stringify(sessions));
        } catch (err) {}

        setTimeout(() => {
            window.location.href = `return.html?session_id=${encodeURIComponent(sessionId)}`;
        }, 550);
    });
}

async function openStripeCheckout() {
    const cart = typeof getCart === "function" ? getCart() : [];
    if (!cart || cart.length === 0) {
        alert("Your cart is empty! Please add items before paying with Stripe.");
        return;
    }

    const modal = document.getElementById("stripeCheckoutModal");
    const container = document.getElementById("checkout-form");
    const errorEl = document.getElementById("stripeCheckoutError");
    if (!modal || !container) return;

    if (typeof toggleCartDrawer === "function") {
        const drawer = document.getElementById("cartDrawer");
        if (drawer && drawer.classList.contains("open")) {
            toggleCartDrawer();
        }
    }

    errorEl.style.display = "none";
    errorEl.textContent = "";
    container.innerHTML = `<p style="color: #9ca3af;">Loading Stripe Checkout...</p>`;
    modal.style.display = "flex";

    try {
        const apiBase = typeof CONFIG !== "undefined" ? CONFIG.API_BASE_URL : "http://127.0.0.1:8000/api";
        const items = cart.map((item) => ({
            product_id: item.product_id,
            quantity: item.quantity,
        }));
        const response = await fetch(`${apiBase}/create-checkout-session`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ items }),
        });
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.detail || "Failed to initialize Stripe Checkout session.");
        }

        const publishableKey = data.publishable_key || "<your-publishable-key>";
        const stripe = Stripe(publishableKey);

        if (activeCheckoutInstance && typeof activeCheckoutInstance.destroy === "function") {
            activeCheckoutInstance.destroy();
        }

        container.innerHTML = "";
        const checkout = stripe.initCheckoutFormSdk({
            clientSecret: data.client_secret,
            appearance: STRIPE_APPEARANCE,
        });
        activeCheckoutInstance = checkout;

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
                } catch (error) {
                    console.error("Payment confirmation error:", error);
                    errorEl.textContent = error.message || "Payment confirmation failed.";
                    errorEl.style.display = "block";
                }
            });
        } else if (loadActionsResult.type === "error") {
            errorEl.textContent = loadActionsResult.error?.message || "Unable to load checkout actions.";
            errorEl.style.display = "block";
        }
    } catch (err) {
        if (isNetworkFailure(err)) {
            console.warn("Backend server offline. Switching to Offline Demo Stripe Checkout.");
            renderDemoStripeCheckout(container, errorEl, cart);
            return;
        }
        console.error("Stripe Checkout init error:", err);
        container.innerHTML = "";
        errorEl.textContent = err.message || "Unable to load Stripe Checkout.";
        errorEl.style.display = "block";
    }
}

function closeStripeCheckout() {
    const modal = document.getElementById("stripeCheckoutModal");
    if (modal) modal.style.display = "none";
}
