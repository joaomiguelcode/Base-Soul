let lights = [];

const app = document.getElementById("app");
const lightsList = document.getElementById("lightsList");
const placementHints = document.getElementById("placementHints");

function getResourceName() {
    if (typeof GetParentResourceName === "function") {
        return GetParentResourceName();
    }
    return "lights";
}

function post(event, data) {
    return fetch("https://" + getResourceName() + "/" + event, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data || {}),
    }).then(function (r) {
        return r.json();
    });
}

function imageUrl(path) {
    if (!path) return "";
    const clean = path.replace(/^\/+/, "");
    if (clean.startsWith("http://") || clean.startsWith("https://") || clean.startsWith("nui://")) {
        return clean;
    }
    return "nui://" + getResourceName() + "/" + clean;
}

function trashCanSvg() {
    const ns = "http://www.w3.org/2000/svg";
    const svg = document.createElementNS(ns, "svg");
    svg.setAttribute("viewBox", "0 0 24 24");
    svg.setAttribute("fill", "none");
    svg.setAttribute("stroke", "currentColor");
    svg.setAttribute("stroke-width", "2");
    svg.setAttribute("stroke-linecap", "round");
    svg.setAttribute("stroke-linejoin", "round");

    const poly = document.createElementNS(ns, "polyline");
    poly.setAttribute("points", "3 6 5 6 21 6");

    const path = document.createElementNS(ns, "path");
    path.setAttribute(
        "d",
        "M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"
    );

    const line1 = document.createElementNS(ns, "line");
    line1.setAttribute("x1", "10");
    line1.setAttribute("y1", "11");
    line1.setAttribute("x2", "10");
    line1.setAttribute("y2", "17");

    const line2 = document.createElementNS(ns, "line");
    line2.setAttribute("x1", "14");
    line2.setAttribute("y1", "11");
    line2.setAttribute("x2", "14");
    line2.setAttribute("y2", "17");

    svg.appendChild(poly);
    svg.appendChild(path);
    svg.appendChild(line1);
    svg.appendChild(line2);
    return svg;
}

function renderLights() {
    lightsList.innerHTML = "";

    if (!lights.length) {
        lightsList.innerHTML =
            '<div class="empty-state"><span>Nenhuma luz configurada</span></div>';
        return;
    }

    for (let i = 0; i < lights.length; i++) {
        const L = lights[i];
        const row = document.createElement("div");
        row.className = "light-item";

        const thumb = document.createElement("button");
        thumb.type = "button";
        thumb.className = "light-thumb";
        thumb.setAttribute("aria-label", "Selecionar " + (L.label || L.id));

        const img = document.createElement("img");
        img.src = imageUrl(L.image);
        img.alt = L.label || L.id;
        thumb.appendChild(img);

        thumb.addEventListener("click", function () {
            post("pick", { id: L.id });
        });

        const details = document.createElement("div");
        details.className = "light-details";

        const top = document.createElement("div");
        top.className = "light-details-top";

        const name = document.createElement("span");
        name.className = "light-name";
        name.textContent = L.label || L.id;
        top.appendChild(name);

        if (L.active) {
            const btnRemove = document.createElement("button");
            btnRemove.type = "button";
            btnRemove.className = "light-remove";
            btnRemove.setAttribute(
                "aria-label",
                "Remover " + (L.label || L.id)
            );
            btnRemove.appendChild(trashCanSvg());
            btnRemove.addEventListener("click", function (ev) {
                ev.stopPropagation();
                post("remove", { id: L.id });
            });
            top.appendChild(btnRemove);
        }

        details.appendChild(top);

        row.appendChild(thumb);
        row.appendChild(details);
        lightsList.appendChild(row);
    }
}

window.addEventListener("message", function (e) {
    const data = e.data;
    if (data.action === "open") {
        lights = data.lights || [];
        app.classList.remove("hidden");
        renderLights();
    }
    if (data.action === "close") {
        app.classList.add("hidden");
    }
    if (data.action === "updateLights") {
        lights = data.lights || [];
        renderLights();
    }
    if (data.action === "placementHints") {
        if (!placementHints) return;
        if (data.show) {
            placementHints.classList.remove("hidden");
            placementHints.setAttribute("aria-hidden", "false");
        } else {
            placementHints.classList.add("hidden");
            placementHints.setAttribute("aria-hidden", "true");
        }
    }
});

document.addEventListener("keydown", function (e) {
    if (e.key === "Escape") {
        post("close", {});
        app.classList.add("hidden");
    }
});
