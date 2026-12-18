let presets = [];
let maxSlots = 5;
let baseSlots = 5;
let renameTarget = null;
let deleteTarget = null;
var BASE_PRICE = 150000;
var PRICE_INCREMENT = 10000;

const app = document.getElementById("app");
const presetsList = document.getElementById("presetsList");

const saveModal = document.getElementById("saveModal");
const renameModal = document.getElementById("renameModal");
const deleteModal = document.getElementById("deleteModal");
const upgradeModal = document.getElementById("upgradeModal");
const slotCounter = document.getElementById("slotCounter");
const btnUpgrade = document.getElementById("btnUpgrade");

function post(event, data) {
    return fetch("https://soul_wardrobe/" + event, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data || {})
    }).then(function(r) { return r.json(); });
}

function showToast(msg, isError) {
    let existing = document.querySelector(".toast");
    if (existing) existing.remove();

    let toast = document.createElement("div");
    toast.className = "toast" + (isError ? " error" : "");
    toast.textContent = msg;
    document.body.appendChild(toast);

    requestAnimationFrame(function() {
        toast.classList.add("show");
    });

    setTimeout(function() {
        toast.classList.remove("show");
        setTimeout(function() { toast.remove(); }, 300);
    }, 2500);
}

function formatDate(val) {
    if (!val) return "";
    if (typeof val === "string") {
        let parts = val.split(/[-T ]/);
        if (parts.length >= 3) return parts[2].substring(0, 2) + "/" + parts[1] + "/" + parts[0];
    }
    if (typeof val === "number") {
        let d = new Date(val * 1000);
        return String(d.getDate()).padStart(2, "0") + "/" + String(d.getMonth() + 1).padStart(2, "0") + "/" + d.getFullYear();
    }
    return "";
}

function escapeHtml(str) {
    let div = document.createElement("div");
    div.textContent = str;
    return div.innerHTML;
}

function updateSlotCounter() {
    slotCounter.textContent = presets.length + "/" + maxSlots;
    if (maxSlots >= 30) {
        btnUpgrade.classList.add("max-reached");
    } else {
        btnUpgrade.classList.remove("max-reached");
    }
}

function renderPresets() {
    presetsList.innerHTML = "";

    if (presets.length === 0) {
        presetsList.innerHTML =
            '<div class="empty-state">' +
                '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">' +
                    '<path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/>' +
                '</svg>' +
                '<span>Nenhum preset salvo</span>' +
            '</div>';
        return;
    }

    for (let i = 0; i < presets.length; i++) {
        let p = presets[i];
        let item = document.createElement("div");
        item.className = "preset-item";

        item.innerHTML =
            '<div class="preset-top">' +
                '<div class="preset-icon">' +
                    '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">' +
                        '<path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/>' +
                    '</svg>' +
                '</div>' +
                '<div class="preset-details">' +
                    '<span class="preset-name">' + escapeHtml(p.name) + '</span>' +
                    '<span class="preset-badge">' + formatDate(p.created) + '</span>' +
                '</div>' +
            '</div>' +
            '<div class="preset-actions">' +
                '<button class="preset-action-btn apply-btn" data-id="' + p.id + '">' +
                    '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">' +
                        '<polyline points="20 6 9 17 4 12"/>' +
                    '</svg>' +
                    'Usar' +
                '</button>' +
                '<button class="preset-action-btn rename-btn" data-id="' + p.id + '">' +
                    '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">' +
                        '<path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/>' +
                        '<path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>' +
                    '</svg>' +
                '</button>' +
                '<button class="preset-action-btn delete-btn" data-id="' + p.id + '">' +
                    '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">' +
                        '<polyline points="3 6 5 6 21 6"/>' +
                        '<path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>' +
                    '</svg>' +
                '</button>' +
            '</div>';

        item.querySelector(".apply-btn").addEventListener("click", function() {
            applyPreset(p.id);
        });

        item.querySelector(".rename-btn").addEventListener("click", function() {
            openRenameModal(p);
        });

        item.querySelector(".delete-btn").addEventListener("click", function() {
            openDeleteModal(p);
        });

        presetsList.appendChild(item);
    }

    updateSlotCounter();
}

function applyPreset(id) {
    post("apply", { id: id }).then(function(res) {
        if (res.success) {
            showToast("Roupa aplicada com sucesso!");
        } else {
            showToast("Erro ao aplicar roupa", true);
        }
    });
}

document.getElementById("btnSave").addEventListener("click", function() {
    saveModal.classList.remove("hidden");
    let input = document.getElementById("presetNameInput");
    input.value = "";
    input.focus();
});

document.getElementById("saveModalClose").addEventListener("click", function() {
    saveModal.classList.add("hidden");
});

document.getElementById("saveCancel").addEventListener("click", function() {
    saveModal.classList.add("hidden");
});

document.getElementById("saveConfirm").addEventListener("click", function() {
    let name = document.getElementById("presetNameInput").value.trim();
    if (!name) {
        showToast("Digite um nome para o preset", true);
        return;
    }

    post("save", { name: name }).then(function(res) {
        if (res.success) {
            presets.unshift(res.preset);
            renderPresets();
            saveModal.classList.add("hidden");
            showToast("Preset salvo com sucesso!");
        } else {
            if (res.reason === "limit") {
                showToast("Limite de presets atingido!", true);
            } else {
                showToast("Erro ao salvar preset", true);
            }
        }
    });
});

document.getElementById("presetNameInput").addEventListener("keydown", function(e) {
    if (e.key === "Enter") {
        document.getElementById("saveConfirm").click();
    }
});

function openRenameModal(preset) {
    renameTarget = preset;
    renameModal.classList.remove("hidden");
    let input = document.getElementById("renameInput");
    input.value = preset.name;
    input.focus();
    input.select();
}

document.getElementById("renameModalClose").addEventListener("click", function() {
    renameModal.classList.add("hidden");
});

document.getElementById("renameCancel").addEventListener("click", function() {
    renameModal.classList.add("hidden");
});

document.getElementById("renameConfirm").addEventListener("click", function() {
    if (!renameTarget) return;
    let newName = document.getElementById("renameInput").value.trim();
    if (!newName) {
        showToast("Digite um nome valido", true);
        return;
    }

    post("rename", { id: renameTarget.id, name: newName }).then(function(res) {
        if (res.success) {
            for (let i = 0; i < presets.length; i++) {
                if (presets[i].id === renameTarget.id) {
                    presets[i].name = newName;
                    break;
                }
            }
            renderPresets();
            renameModal.classList.add("hidden");
            showToast("Preset renomeado!");
        } else {
            showToast("Erro ao renomear", true);
        }
    });
});

document.getElementById("renameInput").addEventListener("keydown", function(e) {
    if (e.key === "Enter") {
        document.getElementById("renameConfirm").click();
    }
});

function openDeleteModal(preset) {
    deleteTarget = preset;
    document.getElementById("deletePresetName").textContent = preset.name;
    deleteModal.classList.remove("hidden");
}

document.getElementById("deleteModalClose").addEventListener("click", function() {
    deleteModal.classList.add("hidden");
});

document.getElementById("deleteCancel").addEventListener("click", function() {
    deleteModal.classList.add("hidden");
});

document.getElementById("deleteConfirm").addEventListener("click", function() {
    if (!deleteTarget) return;

    post("delete", { id: deleteTarget.id }).then(function(res) {
        if (res.success) {
            presets = presets.filter(function(p) { return p.id !== deleteTarget.id; });
            renderPresets();
            deleteModal.classList.add("hidden");
            showToast("Preset deletado!");
        } else {
            showToast("Erro ao deletar", true);
        }
    });
});

function getUpgradePrice() {
    var extraSlots = maxSlots - baseSlots;
    return BASE_PRICE + (extraSlots * PRICE_INCREMENT);
}

function formatMoney(value) {
    return "R$" + value.toLocaleString("pt-BR");
}

btnUpgrade.addEventListener("click", function() {
    document.getElementById("upgradePriceText").textContent = formatMoney(getUpgradePrice());
    upgradeModal.classList.remove("hidden");
});

document.getElementById("upgradeModalClose").addEventListener("click", function() {
    upgradeModal.classList.add("hidden");
});

document.getElementById("upgradeCancel").addEventListener("click", function() {
    upgradeModal.classList.add("hidden");
});

document.getElementById("upgradeConfirm").addEventListener("click", function() {
    post("upgrade", {}).then(function(res) {
        if (res.success) {
            maxSlots = res.maxSlots;
            if (res.baseSlots) baseSlots = res.baseSlots;
            updateSlotCounter();
            upgradeModal.classList.add("hidden");
            document.getElementById("upgradePriceText").textContent = formatMoney(getUpgradePrice());
            showToast("Slot comprado com sucesso!");
        } else {
            if (res.reason === "no_money") {
                showToast("Dinheiro insuficiente!", true);
            } else if (res.reason === "max_reached") {
                showToast("Limite maximo de slots atingido!", true);
            } else {
                showToast("Erro ao comprar slot", true);
            }
        }
    });
});

window.addEventListener("message", function(e) {
    let data = e.data;

    if (data.action === "open") {
        presets = data.presets || [];
        maxSlots = data.maxSlots || 5;
        baseSlots = data.baseSlots || 5;
        app.classList.remove("hidden");
        renderPresets();
    }

    if (data.action === "close") {
        app.classList.add("hidden");
    }
});

document.addEventListener("keydown", function(e) {
    if (e.key === "Escape") {
        if (!saveModal.classList.contains("hidden")) {
            saveModal.classList.add("hidden");
            return;
        }
        if (!renameModal.classList.contains("hidden")) {
            renameModal.classList.add("hidden");
            return;
        }
        if (!upgradeModal.classList.contains("hidden")) {
            upgradeModal.classList.add("hidden");
            return;
        }
        if (!deleteModal.classList.contains("hidden")) {
            deleteModal.classList.add("hidden");
            return;
        }
        post("close", {});
        app.classList.add("hidden");
    }
});
