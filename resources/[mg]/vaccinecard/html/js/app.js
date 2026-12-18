"use strict";

const resourceName = window.GetParentResourceName
    ? window.GetParentResourceName()
    : "vaccinecard";
let currentMode       = null;
let confirmedPatientId = null;

window.addEventListener("message", function (event) {
    const { action, data } = event.data;
    if (action === "open")  openApp(data);
    else if (action === "close") closeApp();
});

function openApp(data) {
    currentMode = data.mode;
    document.getElementById("app").style.display = "flex";

    if (data.mode === "register") {
        setupRegisterMode(data);
    } else if (data.mode === "view") {
        setupViewMode(data);
    }
}

function closeApp() {
    document.getElementById("app").style.display = "none";
    setScreenVisible("register", false);
    setScreenVisible("view", false);
    resetRegisterForm();
    currentMode        = null;
    confirmedPatientId = null;
}

function setScreenVisible(name, visible) {
    const el = document.getElementById("screen-" + name);
    if (el) el.style.display = visible ? "flex" : "none";
}

function setupRegisterMode(data) {
    resetRegisterForm();
    setScreenVisible("register", true);
}

function resetRegisterForm() {
    confirmedPatientId = null;

    const el = (id) => document.getElementById(id);

    const patientId = el("input-patient-id");
    if (patientId) patientId.value = "";

    hideMsg("patient-error");
    hideMsg("form-error");

    const found = el("patient-found");
    if (found) found.style.display = "none";

    const form = el("vaccine-form");
    if (form) form.classList.add("locked");

    const successOverlay = el("success-overlay");
    if (successOverlay) successOverlay.style.display = "none";

    ["input-vacina", "select-dose", "input-data"].forEach(function (id) {
        const input = el(id);
        if (!input) return;
        input.value    = "";
        input.disabled = true;
    });

    const btnRegistrar = el("btn-registrar");
    if (btnRegistrar) {
        btnRegistrar.disabled     = true;
        btnRegistrar.textContent  = "REGISTRAR";
    }

    const btnBuscar = el("btn-buscar");
    if (btnBuscar) {
        btnBuscar.disabled    = false;
        btnBuscar.textContent = "BUSCAR";
    }
}

function searchPatient() {
    const idInput = document.getElementById("input-patient-id");
    const userId  = parseInt(idInput && idInput.value, 10);

    if (!userId || userId <= 0) {
        showMsg("patient-error", "Por favor, insira um Passaporte válido.");
        return;
    }

    hideMsg("patient-error");
    document.getElementById("patient-found").style.display = "none";

    const btn = document.getElementById("btn-buscar");
    btn.disabled    = true;
    btn.textContent = "BUSCANDO...";

    post("buscarPaciente", { user_id: userId })
        .then(function (result) {
            btn.disabled    = false;
            btn.textContent = "BUSCAR";

            if (result && result.success) {
                confirmedPatientId = result.user_id;
                document.getElementById("patient-name").textContent = result.name;
                document.getElementById("patient-found").style.display = "flex";
                unlockVaccineForm();
            } else {
                showMsg("patient-error", (result && result.error) || "Erro ao buscar paciente.");
            }
        })
        .catch(function () {
            btn.disabled    = false;
            btn.textContent = "BUSCAR";
            showMsg("patient-error", "Erro de comunicação com o servidor.");
        });
}

function unlockVaccineForm() {
    const form = document.getElementById("vaccine-form");
    form.classList.remove("locked");

    ["input-vacina", "select-dose", "input-data"].forEach(function (id) {
        const el = document.getElementById(id);
        if (el) el.disabled = false;
    });

    const dataInput = document.getElementById("input-data");
    if (dataInput) dataInput.value = "";

    document.getElementById("btn-registrar").disabled = false;
}

function registerVaccine() {
    if (!confirmedPatientId) return;

    const nomeVacina    = document.getElementById("input-vacina").value || "";
    const dose          = document.getElementById("select-dose").value;
    const dataAplicacao = document.getElementById("input-data").value;

    if (!nomeVacina)    return showMsg("form-error", "Informe o nome da vacina.");
    if (!dose)          return showMsg("form-error", "Selecione a dose.");
    if (!dataAplicacao) return showMsg("form-error", "Informe a data de aplicação.");
    var dataISO = parseDateBRtoISO(dataAplicacao);
    if (!dataISO)       return showMsg("form-error", "Data inválida. Use o formato DD/MM/AAAA.");

    hideMsg("form-error");

    const btn = document.getElementById("btn-registrar");
    btn.disabled    = true;
    btn.textContent = "REGISTRANDO...";

    post("registrarVacina", {
        user_id:        confirmedPatientId,
        nome_vacina:    nomeVacina,
        dose:           dose,
        data_aplicacao: dataISO,
    })
        .then(function (result) {
            if (result && result.success) {
                showSuccessStamp(result.aplicado_por || "");
            } else {
                btn.disabled    = false;
                btn.textContent = "REGISTRAR";
                showMsg("form-error", (result && result.error) || "Erro ao registrar vacina.");
            }
        })
        .catch(function () {
            btn.disabled    = false;
            btn.textContent = "REGISTRAR";
            showMsg("form-error", "Erro de comunicação com o servidor.");
        });
}

function showSuccessStamp(doctorName) {
    const signEl = document.getElementById("sign-name");
    if (signEl) signEl.textContent = doctorName || "—";

    const overlay = document.getElementById("success-overlay");
    overlay.style.display = "none";
    void overlay.offsetWidth;
    overlay.style.display = "flex";

    setTimeout(function () {
        post("fechar", {});
    }, 2800);
}

var MIN_ROWS = 8;

function setupViewMode(data) {
    setScreenVisible("view", true);

    const ownerEl = document.getElementById("owner-name");
    if (ownerEl) ownerEl.textContent = data.playerName || "—";

    const vaccines = data.vaccines || [];
    const tbody    = document.getElementById("tbody-vaccines");
    if (!tbody) return;

    tbody.innerHTML = "";

    vaccines.forEach(function (v) {
        const tr = document.createElement("tr");
        tr.innerHTML =
            "<td>" + formatDateBR(v.data_aplicacao) + "</td>" +
            "<td>" + esc(v.nome_vacina)    + "</td>" +
            "<td>" + esc(v.dose)           + "</td>" +
            "<td>" + esc(v.aplicado_por)   + "</td>";
        tbody.appendChild(tr);
    });

    var fillers = Math.max(0, MIN_ROWS - vaccines.length);
    for (var i = 0; i < fillers; i++) {
        var tr = document.createElement("tr");
        tr.className = "blank-row";
        tr.innerHTML = "<td></td><td></td><td></td><td></td>";
        tbody.appendChild(tr);
    }
}

document.addEventListener("DOMContentLoaded", function () {
    document.getElementById("btn-buscar")
        .addEventListener("click", searchPatient);

    document.getElementById("btn-registrar")
        .addEventListener("click", registerVaccine);

    document.getElementById("btn-cancelar")
        .addEventListener("click", function () { post("fechar", {}); });

    document.getElementById("input-patient-id")
        .addEventListener("keydown", function (e) {
            if (e.key === "Enter") searchPatient();
        });

    document.getElementById("input-data")
        .addEventListener("input", function (e) {
            var digits = e.target.value.replace(/\D/g, "").slice(0, 8);
            var out = digits;
            if (digits.length > 2) out = digits.slice(0, 2) + "/" + digits.slice(2);
            if (digits.length > 4) out = digits.slice(0, 2) + "/" + digits.slice(2, 4) + "/" + digits.slice(4);
            e.target.value = out;
        });

    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape" && currentMode) {
            post("fechar", {});
        }
    });

    document.getElementById("screen-view")
        .addEventListener("click", function (e) {
            const card = document.getElementById("view-card-click");
            if (card && !card.contains(e.target)) {
                post("fechar", {});
            }
        });
});

function showMsg(id, text) {
    const el = document.getElementById(id);
    if (!el) return;
    el.textContent    = text;
    el.style.display  = "block";
}

function hideMsg(id) {
    const el = document.getElementById(id);
    if (el) {
        el.style.display = "none";
        el.textContent   = "";
    }
}

function parseDateBRtoISO(str) {
    var parts = (str || "").split("/");
    if (parts.length !== 3) return null;
    var d = parts[0].trim(), m = parts[1].trim(), y = parts[2].trim();
    if (d.length !== 2 || m.length !== 2 || y.length !== 4) return null;
    var date = new Date(y + "-" + m + "-" + d);
    if (isNaN(date.getTime())) return null;
    return y + "-" + m + "-" + d;
}

function formatDateBR(dateStr) {
    if (dateStr == null) return "—";
    var parts = String(dateStr).split("-");
    if (parts.length === 3) return parts[2] + "/" + parts[1] + "/" + parts[0];
    return esc(dateStr);
}

function esc(str) {
    if (str == null) return "—";
    const d = document.createElement("div");
    d.appendChild(document.createTextNode(String(str)));
    return d.innerHTML;
}

function post(event, data) {
    return fetch("https://" + resourceName + "/" + event, {
        method:  "POST",
        headers: { "Content-Type": "application/json" },
        body:    JSON.stringify(data || {}),
    })
        .then(function (r) { return r.json(); })
        .catch(function ()  { return null; });
}
