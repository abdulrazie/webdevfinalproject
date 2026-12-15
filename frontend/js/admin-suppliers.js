/**
 * BP Tech Inventory Management System
 * Admin Suppliers & Categories Management Script
 */

let allSuppliers = [];
let allCategories = [];
let categoryProductCounts = {};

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

    setupTabs();
    setupModals();
    setupSearch();
    loadAllData();
});

function setupTabs() {
    const tabBtns = document.querySelectorAll(".tab-btn");
    const tabPanes = document.querySelectorAll(".tab-pane");

    tabBtns.forEach((btn) => {
        btn.addEventListener("click", () => {
            const targetId = btn.dataset.tab;
            tabBtns.forEach((b) => b.classList.remove("active"));
            btn.classList.add("active");

            tabPanes.forEach((pane) => {
                pane.style.display = pane.id === targetId ? "block" : "none";
            });
        });
    });
}

function setupSearch() {
    const supSearch = document.getElementById("supplierSearchInput");
    if (supSearch) {
        supSearch.addEventListener("input", () => renderSuppliers());
    }

    const catSearch = document.getElementById("categorySearchInput");
    if (catSearch) {
        catSearch.addEventListener("input", () => renderCategories());
    }
}

function setupModals() {
    // Supplier Modal
    const supModal = document.getElementById("supplierModal");
    const closeSup = () => supModal.classList.remove("open");

    document.getElementById("openAddSupplierBtn").addEventListener("click", () => {
        document.getElementById("supplierModalTitle").textContent = "Add New Supplier";
        document.getElementById("editSupplierId").value = "";
        document.getElementById("supplierForm").reset();
        supModal.classList.add("open");
    });

    document.getElementById("closeSupplierModalBtn").addEventListener("click", closeSup);
    document.getElementById("cancelSupplierModalBtn").addEventListener("click", closeSup);

    document.getElementById("supplierForm").addEventListener("submit", async (e) => {
        e.preventDefault();
        const id = document.getElementById("editSupplierId").value;
        const payload = {
            supplier_name: document.getElementById("supplierName").value.trim(),
            contact_number: document.getElementById("supplierPhone").value.trim() || null,
            email: document.getElementById("supplierEmail").value.trim() || null,
            address: document.getElementById("supplierAddress").value.trim() || null,
        };

        if (!payload.supplier_name) {
            showToast("Supplier name is required.", "error");
            return;
        }

        const saveBtn = document.getElementById("saveSupplierBtn");
        saveBtn.disabled = true;
        saveBtn.textContent = "Saving...";

        try {
            if (id) {
                await api.updateSupplier(id, payload);
                showToast("Supplier updated successfully.");
            } else {
                await api.createSupplier(payload);
                showToast("Supplier created successfully.");
            }
            closeSup();
            await loadAllData();
        } catch (err) {
            showToast(err.message || "Failed to save supplier.", "error");
        } finally {
            saveBtn.disabled = false;
            saveBtn.textContent = "Save Supplier";
        }
    });

    // Category Modal
    const catModal = document.getElementById("categoryModal");
    const closeCat = () => catModal.classList.remove("open");

    document.getElementById("openAddCategoryBtn").addEventListener("click", () => {
        document.getElementById("categoryModalTitle").textContent = "Add New Category";
        document.getElementById("editCategoryId").value = "";
        document.getElementById("categoryForm").reset();
        catModal.classList.add("open");
    });

    document.getElementById("closeCategoryModalBtn").addEventListener("click", closeCat);
    document.getElementById("cancelCategoryModalBtn").addEventListener("click", closeCat);

    document.getElementById("categoryForm").addEventListener("submit", async (e) => {
        e.preventDefault();
        const id = document.getElementById("editCategoryId").value;
        const payload = {
            category_name: document.getElementById("categoryName").value.trim(),
            description: document.getElementById("categoryDescription").value.trim() || null,
        };

        if (!payload.category_name) {
            showToast("Category name is required.", "error");
            return;
        }

        const saveBtn = document.getElementById("saveCategoryBtn");
        saveBtn.disabled = true;
        saveBtn.textContent = "Saving...";

        try {
            if (id) {
                await api.updateCategory(id, payload);
                showToast("Category updated successfully.");
            } else {
                await api.createCategory(payload);
                showToast("Category created successfully.");
            }
            closeCat();
            await loadAllData();
        } catch (err) {
            showToast(err.message || "Failed to save category.", "error");
        } finally {
            saveBtn.disabled = false;
            saveBtn.textContent = "Save Category";
        }
    });
}

async function loadAllData() {
    const supTbody = document.getElementById("suppliersTableBody");
    const catTbody = document.getElementById("categoriesTableBody");

    try {
        const [suppliers, categories, products] = await Promise.all([
            api.getSuppliers(),
            api.getCategories(),
            api.getProducts({ include_discontinued: true }),
        ]);

        allSuppliers = suppliers || [];
        allCategories = categories || [];
        categoryProductCounts = {};
        (products || []).forEach((p) => {
            if (p.category_id != null) {
                categoryProductCounts[p.category_id] = (categoryProductCounts[p.category_id] || 0) + 1;
            }
        });

        renderSuppliers();
        renderCategories();
    } catch (err) {
        const msg = escapeHtml(err.message || "Unable to connect to backend API.");
        if (supTbody) {
            supTbody.innerHTML = `<tr><td colspan="5" style="text-align: center; color: #f87171;">Error loading suppliers: ${msg}</td></tr>`;
        }
        if (catTbody) {
            catTbody.innerHTML = `<tr><td colspan="4" style="text-align: center; color: #f87171;">Error loading categories: ${msg}</td></tr>`;
        }
        showToast("Failed to load suppliers and categories from backend.", "error");
    }
}

function renderSuppliers() {
    const tbody = document.getElementById("suppliersTableBody");
    if (!tbody) return;

    const query = (document.getElementById("supplierSearchInput")?.value || "").trim().toLowerCase();
    const filtered = allSuppliers.filter((s) => {
        if (!query) return true;
        return (
            (s.supplier_name || "").toLowerCase().includes(query) ||
            (s.contact_number || "").toLowerCase().includes(query) ||
            (s.email || "").toLowerCase().includes(query) ||
            (s.address || "").toLowerCase().includes(query)
        );
    });

    if (filtered.length === 0) {
        tbody.innerHTML = `<tr><td colspan="5" style="text-align: center; color: var(--text-muted);">No matching suppliers found.</td></tr>`;
        return;
    }

    tbody.innerHTML = filtered
        .map(
            (s) => `
        <tr>
            <td><strong>${escapeHtml(s.supplier_name)}</strong></td>
            <td>${escapeHtml(s.contact_number || "—")}</td>
            <td>${escapeHtml(s.email || "—")}</td>
            <td style="max-width: 320px;">${escapeHtml(s.address || "—")}</td>
            <td>
                <div class="action-btn-group">
                    <button type="button" class="btn-sm btn-edit" onclick="openEditSupplier(${s.supplier_id})">Edit</button>
                    <button type="button" class="btn-sm btn-discontinue" onclick="handleDeleteSupplier(${s.supplier_id}, '${escapeHtml(s.supplier_name)}')">Delete</button>
                </div>
            </td>
        </tr>
    `
        )
        .join("");
}

function renderCategories() {
    const tbody = document.getElementById("categoriesTableBody");
    if (!tbody) return;

    const query = (document.getElementById("categorySearchInput")?.value || "").trim().toLowerCase();
    const filtered = allCategories.filter((c) => {
        if (!query) return true;
        return (
            (c.category_name || "").toLowerCase().includes(query) ||
            (c.description || "").toLowerCase().includes(query)
        );
    });

    if (filtered.length === 0) {
        tbody.innerHTML = `<tr><td colspan="4" style="text-align: center; color: var(--text-muted);">No matching categories found.</td></tr>`;
        return;
    }

    tbody.innerHTML = filtered
        .map((c) => {
            const count = categoryProductCounts[c.category_id] || 0;
            const disableDelete = count > 0;
            return `
        <tr>
            <td><strong>${escapeHtml(c.category_name)}</strong></td>
            <td style="max-width: 420px;">${escapeHtml(c.description || "—")}</td>
            <td><span class="badge-new" style="background: rgba(91, 131, 180, 0.16); color: #a9c2e0;">${count} product${count === 1 ? "" : "s"}</span></td>
            <td>
                <div class="action-btn-group">
                    <button type="button" class="btn-sm btn-edit" onclick="openEditCategory(${c.category_id})">Edit</button>
                    <button type="button" class="btn-sm btn-discontinue" ${disableDelete ? 'title="Cannot delete category with linked products"' : ""} onclick="handleDeleteCategory(${c.category_id}, '${escapeHtml(c.category_name)}', ${count})">Delete</button>
                </div>
            </td>
        </tr>
    `;
        })
        .join("");
}

window.openEditSupplier = function (supplierId) {
    const sup = allSuppliers.find((s) => s.supplier_id === supplierId);
    if (!sup) return;

    document.getElementById("supplierModalTitle").textContent = "Edit Supplier";
    document.getElementById("editSupplierId").value = sup.supplier_id;
    document.getElementById("supplierName").value = sup.supplier_name || "";
    document.getElementById("supplierPhone").value = sup.contact_number || "";
    document.getElementById("supplierEmail").value = sup.email || "";
    document.getElementById("supplierAddress").value = sup.address || "";
    document.getElementById("supplierModal").classList.add("open");
};

window.handleDeleteSupplier = async function (supplierId, supplierName) {
    if (!confirm(`Delete supplier "${supplierName}"? Any linked products will have their supplier unassigned.`)) {
        return;
    }
    try {
        await api.deleteSupplier(supplierId);
        showToast(`Supplier "${supplierName}" deleted.`);
        await loadAllData();
    } catch (err) {
        showToast(err.message || "Failed to delete supplier.", "error");
    }
};

window.openEditCategory = function (categoryId) {
    const cat = allCategories.find((c) => c.category_id === categoryId);
    if (!cat) return;

    document.getElementById("categoryModalTitle").textContent = "Edit Category";
    document.getElementById("editCategoryId").value = cat.category_id;
    document.getElementById("categoryName").value = cat.category_name || "";
    document.getElementById("categoryDescription").value = cat.description || "";
    document.getElementById("categoryModal").classList.add("open");
};

window.handleDeleteCategory = async function (categoryId, categoryName, productCount) {
    if (productCount > 0) {
        showToast(`Cannot delete "${categoryName}" because ${productCount} product(s) are assigned to it.`, "error");
        return;
    }
    if (!confirm(`Delete category "${categoryName}"?`)) {
        return;
    }
    try {
        await api.deleteCategory(categoryId);
        showToast(`Category "${categoryName}" deleted.`);
        await loadAllData();
    } catch (err) {
        showToast(err.message || "Failed to delete category.", "error");
    }
};
