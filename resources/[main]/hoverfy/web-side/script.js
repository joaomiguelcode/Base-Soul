var display = document.getElementById("displayNotify");

if (!window.invokeNative) {
    document.body.style.background = "#1a1a2e";

    window.postMessage({
        show: true,
        key: "E",
        title: "Banco Central",
        legend: "Acessar o caixa eletrônico"
    });

    setTimeout(function () {
        window.postMessage({ show: false });
    }, 3000);

    setTimeout(function () {
        window.postMessage({
            show: true,
            key: "E",
            title: "Loja de Roupas",
            legend: "Abrir catálogo"
        });
    }, 4500);
}

window.addEventListener("message", function (event) {
    var data = event.data;

    if (data.show === true) {
        var key = data.key !== undefined ? "<div id='key'>" + data.key + "</div>" : "";
        display.innerHTML = "<div class='container'>" + key + "<div id='text'><b>" + data.title + "</b><span>" + data.legend + "</span></div></div>";
        requestAnimationFrame(function () {
            display.classList.add("visible");
        });
    }

    if (data.show === false) {
        display.classList.remove("visible");
    }
});