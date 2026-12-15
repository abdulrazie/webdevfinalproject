/**
 * BP Tech Inventory Management System
 * Admin Inventory Valuation & Restock Reports Script
 */

let valuationRows = [];
let restockRows = [];

function escapeHtml(str) {
    return String(str ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
}

function showToast(message, type = "success") {
    const toast = document.getElementById("toastAlert");
    if (!toast) return;
    toast.textContent = message;
    toast.className = `alert-toast ${type}`;
    setTimeout(() => {
        toast.className = "alert-toast";
    }, 3500);
}

document.addEventListener("DOMContentLoaded", () => {
    auth.requireAuth();

    const greeting = document.getElementById("adminUserGreeting");
    if (greeting) {
        greeting.textContent = `Logged in as: ${auth.getUsername()}`;
    }

    const logoutBtn = document.getElementById("logoutBtn");
    if (logoutBtn) {
        logoutBtn.addEventListener("click", () => auth.logout());
    }

    document.getElementById("exportValuationCsvBtn").addEventListener("click", exportValuationCsv);
    document.getElementById("exportRestockCsvBtn").addEventListener("click", exportRestockCsv);
    document.getElementById("printReportBtn").addEventListener("click", () => window.print());

    loadReports();
});

async function loadReports() {
    const valBody = document.getElementById("valuationTableBody");
    const resBody = document.getElementById("restockTableBody");

    try {
        const products = await api.getProducts();
        const activeProducts = (products || []).filter((p) => p.product_status === "Active");

        const categoryMap = {};
        let totalUnits = 0;
        let totalValue = 0;
        restockRows = [];

        activeProducts.forEach((p) => {
            const qty = p.inventory ? Number(p.inventory.quantity_available || 0) : 0;
            const reorder = p.inventory ? Number(p.inventory.reorder_level || 0) : 5;
            const price = Number(p.selling_price || 0);
            const retailVal = qty * price;
            const catName = p.category?.category_name || "Uncategorized";

            totalUnits += qty;
            totalValue += retailVal;

            if (!categoryMap[catName]) {
                categoryMap[catName] = {
                    category: catName,
                    productCount: 0,
                    totalUnits: 0,
                    totalValue: 0,
                };
            }
            categoryMap[catName].productCount += 1;
            categoryMap[catName].totalUnits += qty;
            categoryMap[catName].totalValue += retailVal;

            if (qty <= reorder) {
                const supplierInfo = p.supplier
                    ? `${p.supplier.supplier_name}${p.supplier.contact_number ? ` (${p.supplier.contact_number})` : ""}`
                    : "Unassigned";

                restockRows.push({
                    status: qty === 0 ? "Out of Stock" : "Low Stock",
                    sku: p.sku,
                    productName: p.product_name,
                    category: catName,
                    currentStock: qty,
                    reorderLevel: reorder,
                    supplier: supplierInfo,
                });
            }
        });

        valuationRows = Object.values(categoryMap).sort((a, b) => b.totalValue - a.totalValue);
        restockRows.sort((a, b) => a.currentStock - b.currentStock);

        document.getElementById("repTotalProducts").textContent = activeProducts.length;
        document.getElementById("repTotalUnits").textContent = totalUnits;
        document.getElementById("repTotalValue").textContent = `RM ${totalValue.toFixed(2)}`;
        document.getElementById("repRestockCount").textContent = restockRows.length;

        const genEl = document.getElementById("reportGeneratedAt");
        if (genEl) {
            genEl.textContent = `Generated on ${new Date().toLocaleString()} from live database records.`;
        }

        renderValuationTable(totalUnits, totalValue, activeProducts.length);
        renderRestockTable();
    } catch (err) {
        const msg = escapeHtml(err.message || "Unable to fetch data.");
        if (valBody) valBody.innerHTML = `<tr><td colspan="4" style="text-align: center; color: #f87171;">Error loading report: ${msg}</td></tr>`;
        if (resBody) resBody.innerHTML = `<tr><td colspan="7" style="text-align: center; color: #f87171;">Error loading report: ${msg}</td></tr>`;
        showToast("Failed to load report data from backend.", "error");
    }
}

function renderValuationTable(totalUnits, totalValue, totalProducts) {
    const tbody = document.getElementById("valuationTableBody");
    if (!tbody) return;

    if (valuationRows.length === 0) {
        tbody.innerHTML = `<tr><td colspan="4" style="text-align: center; color: var(--text-muted);">No active products found.</td></tr>`;
        return;
    }

    const rowsHtml = valuationRows
        .map(
            (r) => `
        <tr>
            <td><strong>${escapeHtml(r.category)}</strong></td>
            <td>${r.productCount}</td>
            <td>${r.totalUnits}</td>
            <td><strong>RM ${r.totalValue.toFixed(2)}</strong></td>
        </tr>
    `
        )
        .join("");

    const totalRowHtml = `
        <tr style="background: rgba(91, 131, 180, 0.08); font-weight: 700;">
            <td>Total (All Categories)</td>
            <td>${totalProducts}</td>
            <td>${totalUnits}</td>
            <td>RM ${totalValue.toFixed(2)}</td>
        </tr>
    `;

    tbody.innerHTML = rowsHtml + totalRowHtml;
}

function renderRestockTable() {
    const tbody = document.getElementById("restockTableBody");
    if (!tbody) return;

    if (restockRows.length === 0) {
        tbody.innerHTML = `<tr><td colspan="7" style="text-align: center; color: var(--accent-green);">All active products are above their reorder levels.</td></tr>`;
        return;
    }

    tbody.innerHTML = restockRows
        .map((r) => {
            const pillClass = r.currentStock === 0 ? "pill-out" : "pill-low";
            return `
            <tr>
                <td><span class="status-pill ${pillClass}">${escapeHtml(r.status)}</span></td>
                <td><code>${escapeHtml(r.sku)}</code></td>
                <td><strong>${escapeHtml(r.productName)}</strong></td>
                <td>${escapeHtml(r.category)}</td>
                <td><strong>${r.currentStock}</strong></td>
                <td>${r.reorderLevel}</td>
                <td>${escapeHtml(r.supplier)}</td>
            </tr>
        `;
        })
        .join("");
}

function downloadCsv(filename, headers, rows) {
    const escapeCsv = (val) => `"${String(val ?? "").replace(/"/g, '""')}"`;
    const csvLines = [
        headers.map(escapeCsv).join(","),
        ...rows.map((row) => row.map(escapeCsv).join(",")),
    ];
    const blob = new Blob([csvLines.join("\n")], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = filename;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
}

function exportValuationCsv() {
    if (valuationRows.length === 0) {
        showToast("No valuation data to export.", "error");
        return;
    }
    downloadCsv(
        "bp-tech-inventory-valuation.csv",
        ["Category", "Active Products", "Total Stock Units", "Retail Valuation (RM)"],
        valuationRows.map((r) => [r.category, r.productCount, r.totalUnits, r.totalValue.toFixed(2)])
    );
    showToast("Inventory valuation CSV downloaded.");
}

function exportRestockCsv() {
    if (restockRows.length === 0) {
        showToast("No restock items to export.", "error");
        return;
    }
    downloadCsv(
        "bp-tech-restock-report.csv",
        ["Status", "SKU", "Product Name", "Category", "Current Stock", "Reorder Level", "Supplier"],
        restockRows.map((r) => [r.status, r.sku, r.productName, r.category, r.currentStock, r.reorderLevel, r.supplier])
    );
    showToast("Restock report CSV downloaded.");
}
