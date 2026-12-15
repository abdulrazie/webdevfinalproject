/**
 * BP Tech Inventory Management System
 * Custom PC Builder Script
 */

const BUILD_SLOTS = [
    { key: "cpu", label: "Processor (CPU)", optional: false, categoryAliases: ["cpu", "processor", "processors"] },
    { key: "motherboard", label: "Motherboard", optional: false, categoryAliases: ["motherboard", "motherboards", "mobo"] },
    { key: "ram", label: "Memory (RAM)", optional: false, categoryAliases: ["ram", "memory", "memory (ram)"] },
    { key: "gpu", label: "Graphics Card (GPU)", optional: false, categoryAliases: ["gpu", "graphics card", "graphics cards"] },
    { key: "storage", label: "Storage (SSD / HDD)", optional: false, categoryAliases: ["ssd", "hdd", "storage"] },
    { key: "psu", label: "Power Supply (PSU)", optional: false, categoryAliases: ["psu", "power supply", "power supplies"] },
    { key: "case", label: "PC Case", optional: false, categoryAliases: ["case", "pc case", "pc cases"] },
    { key: "cooling", label: "Cooling (CPU Cooler / Fan)", optional: true, categoryAliases: ["cpu cooler", "cooling", "fan", "casing fan"] },
    { key: "monitor", label: "Monitor", optional: true, categoryAliases: ["monitor", "monitors"] },
];

let builderProducts = [];
let selectedBuild = {};

function escapeHtml(str) {
    return String(str ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
}

document.addEventListener("DOMContentLoaded", () => {
    loadBuilderProducts();

    document.getElementById("addBuildToCartBtn").addEventListener("click", handleAddBuildToCart);
    document.getElementById("whatsappBuildBtn").addEventListener("click", handleWhatsappBuild);
    document.getElementById("resetBuildBtn").addEventListener("click", () => {
        selectedBuild = {};
        document.querySelectorAll(".slot-select").forEach((sel) => {
            sel.value = "";
        });
        document.querySelectorAll(".slot-meta").forEach((meta) => {
            meta.innerHTML = `<span style="color: var(--text-muted);">No component selected</span>`;
        });
        renderBuildSummary();
    });
});

async function loadBuilderProducts() {
    const container = document.getElementById("componentSlotsContainer");
    const errEl = document.getElementById("builderError");

    try {
        const products = await api.getProducts();
        builderProducts = (products || []).filter((p) => p.product_status === "Active");
        errEl.style.display = "none";
        renderComponentSlots();
        renderBuildSummary();
    } catch (err) {
        errEl.textContent = `Unable to load live components from database (${err.message}).`;
        errEl.style.display = "block";
        container.innerHTML = `<div class="slot-card" style="text-align: center; color: #f87171;">Failed to load components. Please ensure the FastAPI backend is running.</div>`;
    }
}

function getProductsForSlot(slot) {
    return builderProducts.filter((p) => {
        const catName = (p.category?.category_name || "").trim().toLowerCase();
        return slot.categoryAliases.includes(catName);
    });
}

function renderComponentSlots() {
    const container = document.getElementById("componentSlotsContainer");
    if (!container) return;

    container.innerHTML = BUILD_SLOTS.map((slot) => {
        const options = getProductsForSlot(slot);
        const optionsHtml = options
            .map((p) => {
                const stock = p.inventory ? p.inventory.quantity_available : 0;
                const price = Number(p.selling_price || 0).toFixed(2);
                const stockLabel = stock > 0 ? `${stock} in stock` : "Out of Stock";
                return `<option value="${p.product_id}" ${stock <= 0 ? "disabled" : ""}>
                    ${escapeHtml(p.product_name)} [${escapeHtml(p.condition)}] — RM ${price} (${stockLabel})
                </option>`;
            })
            .join("");

        return `
        <div class="slot-card">
            <div class="slot-header">
                <span class="slot-title">${escapeHtml(slot.label)}</span>
                ${slot.optional ? `<span class="slot-optional">Optional</span>` : ""}
            </div>
            <select class="slot-select" id="slot-${slot.key}" data-slot="${slot.key}">
                <option value="">-- Select ${escapeHtml(slot.label)} (${options.length} available) --</option>
                ${optionsHtml}
            </select>
            <div class="slot-meta" id="meta-${slot.key}">
                <span style="color: var(--text-muted);">No component selected</span>
            </div>
        </div>
    `;
    }).join("");

    document.querySelectorAll(".slot-select").forEach((select) => {
        select.addEventListener("change", (e) => {
            const slotKey = e.target.dataset.slot;
            const productId = parseInt(e.target.value, 10);
            const metaEl = document.getElementById(`meta-${slotKey}`);

            if (!productId) {
                delete selectedBuild[slotKey];
                if (metaEl) metaEl.innerHTML = `<span style="color: var(--text-muted);">No component selected</span>`;
            } else {
                const product = builderProducts.find((p) => p.product_id === productId);
                if (product) {
                    selectedBuild[slotKey] = product;
                    const stock = product.inventory ? product.inventory.quantity_available : 0;
                    const badgeClass = product.condition === "New" ? "badge-new" : "badge-used";
                    if (metaEl) {
                        metaEl.innerHTML = `
                            <span><span class="${badgeClass}" style="padding: 2px 7px; border-radius: 4px; font-size: 0.75rem;">${escapeHtml(product.condition)}</span> &nbsp; Stock: <strong>${stock}</strong></span>
                            <strong style="color: #fff;">RM ${Number(product.selling_price).toFixed(2)}</strong>
                        `;
                    }
                }
            }
            renderBuildSummary();
        });
    });
}

function renderBuildSummary() {
    const listEl = document.getElementById("buildSummaryList");
    const totalEl = document.getElementById("buildTotalPrice");
    if (!listEl || !totalEl) return;

    const selectedEntries = BUILD_SLOTS.filter((slot) => selectedBuild[slot.key]);
    if (selectedEntries.length === 0) {
        listEl.innerHTML = `<p style="color: var(--text-muted); font-size: 0.9rem;">No components selected yet.</p>`;
        totalEl.textContent = "RM 0.00";
        return;
    }

    let total = 0;
    listEl.innerHTML = selectedEntries
        .map((slot) => {
            const p = selectedBuild[slot.key];
            const price = Number(p.selling_price || 0);
            total += price;
            return `
            <div class="build-summary-row">
                <div>
                    <div style="color: var(--text-muted); font-size: 0.76rem; text-transform: uppercase;">${escapeHtml(slot.label)}</div>
                    <div style="color: #fff; font-weight: 600;">${escapeHtml(p.product_name)}</div>
                    <div style="color: var(--text-secondary); font-size: 0.78rem;">${escapeHtml(p.condition)}</div>
                </div>
                <strong style="color: #fff; white-space: nowrap;">RM ${price.toFixed(2)}</strong>
            </div>
        `;
        })
        .join("");

    totalEl.textContent = `RM ${total.toFixed(2)}`;
}

function handleAddBuildToCart() {
    const selectedProducts = Object.values(selectedBuild);
    if (selectedProducts.length === 0) {
        alert("Please select at least one component before adding to cart.");
        return;
    }

    selectedProducts.forEach((product) => {
        addToCart(product, false);
    });
    openCartDrawer();
}

function handleWhatsappBuild() {
    const selectedEntries = BUILD_SLOTS.filter((slot) => selectedBuild[slot.key]);
    if (selectedEntries.length === 0) {
        alert("Please select at least one component to enquire on WhatsApp.");
        return;
    }

    const phone = typeof CONFIG !== "undefined" && CONFIG.WHATSAPP_PHONE ? CONFIG.WHATSAPP_PHONE : "60123456789";
    let total = 0;
    const lines = ["Hi BP Tech, I would like to enquire about this Custom PC Build:", ""];

    selectedEntries.forEach((slot) => {
        const p = selectedBuild[slot.key];
        const price = Number(p.selling_price || 0);
        total += price;
        lines.push(`• ${slot.label}: ${p.product_name} (${p.condition}) - RM ${price.toFixed(2)}`);
    });

    lines.push("");
    lines.push(`*Estimated Total: RM ${total.toFixed(2)}*`);
    lines.push("Could you confirm compatibility and assembly availability?");

    const url = `https://wa.me/${phone}?text=${encodeURIComponent(lines.join("\n"))}`;
    window.open(url, "_blank");
}
