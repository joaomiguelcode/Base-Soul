var Rows = [];
var saved = "";
var RowsData = [];

if (!window.invokeNative) {
    document.body.style.background = "#1a1a2e";

    window.postMessage({
        action: "OPEN_MENU",
        data: {
            title: "Registro de Veículo",
            rows: [
                { id: "placa", txt: "Placa", copy: "ABC-1234" },
                { id: "modelo", txt: "Modelo" },
                { id: "cor", txt: "Cor do Veículo" },
                { id: "obs", txt: "Observações", area: true }
            ]
        }
    });
}

const OpenMenu = (data) => {
    $(".Keyboard").css("display", "flex");
    if (data.title) {
        $(".panel-title").text(data.title);
        $(".panel-header").show();
    } else {
        $(".panel-header").hide();
    }

    AddRow(data.rows);
}

const CloseMenu = () => {
    $(".Keyboard").css("display", "none");
    $(saved).remove();
    RowsData = [];
    saved = "";
    Rows = [];
    $(".panel-body").empty();
}

function AddRow(data) {
    RowsData = data;

    for (var i = 0; i < RowsData.length; i++) {
        var message = RowsData[i]["txt"];
        var Copy = RowsData[i].copy;
        var Area = RowsData[i]["area"];
        var Word = RowsData[i]["word"];
        var id = RowsData[i]["id"];
        var element;

        var wrapper = $('<div class="input-wrapper"></div>');
        var label = $('<label for="' + id + '">' + message + '</label>');

        var copyValue = (Copy === undefined || Copy === null || Copy === "undefined") ? "" : Copy;

        if (!Copy || Copy === "undefined") {
            if (Area == undefined || Area == "undefined") {
                if (Word == undefined || Word == "undefined") {
                    element = $('<input type="text" placeholder="Preencha o campo..." id="' + id + '" />');
                } else {
                    element = $('<input type="password" placeholder="Preencha o campo..." id="' + id + '" />');
                }
            } else {
                element = $('<textarea placeholder="Preencha o campo..." id="' + id + '" rows="1"></textarea>');
            }
        } else {
            if (Area == undefined || Area == "undefined") {
                element = $(`<input type="text" placeholder="Preencha o campo..." value='${copyValue}' id='${id}' />`);
            } else {
                element = $('<textarea placeholder="Preencha o campo..." id="' + id + '" rows="1">' + copyValue + '</textarea>');
            }
        }

        if (element.is('textarea')) {
            element.on('input', function() {
                this.style.height = 'auto';
                this.style.height = (this.scrollHeight) + 'px';
            });
        }

        wrapper.append(label);
        wrapper.append(element);
        $(".panel-body").append(wrapper);

        Rows[id] = wrapper;
    }

    setTimeout(() => {
        $(".panel-body input, .panel-body textarea").first().focus();
    }, 100);
}

$("#submit").click(() => {
    SubmitData();
});

$("#cancel").click(() => {
    CancelMenu();
});

function SubmitData() {
    const returnData = [];

    for (var i = 0; i < RowsData.length; i++) {
        var id = RowsData[i].id;
        var data = document.getElementById(id);

        if (data && data.value) {
            returnData.push({
                _id: id,
                input: data.value
            });
        } else {
            returnData.push({
                _id: id,
                input: null
            });
        }

        $(Rows[id]).remove();
    }

    PostData({ data: returnData });
    CloseMenu();
}

const PostData = (data) => {
    if (!window.invokeNative) {
        console.log("Submit:", JSON.stringify(data, null, 2));
        return;
    }
    return $.post("https://keyboard/success", JSON.stringify(data));
}

const CancelMenu = () => {
    for (var i = 0; i < RowsData.length; i++) {
        var id = RowsData[i].id;
        $(Rows[id]).remove();
    }

    if (!window.invokeNative) {
        console.log("Cancelled");
    } else {
        $.post("https://keyboard/failure");
    }
    return CloseMenu();
}

window.addEventListener("message", (evt) => {
    const data = evt.data;
    const info = data.data;
    const action = data.action;

    switch (action) {
        case "OPEN_MENU":
            return OpenMenu(info);

        case "CLOSE_MENU":
            return CloseMenu();

        default:
            return;
    }
});

document.onkeyup = function(event) {
    event = event || window.event;
    var charCode = event.keyCode || event.which;

    if (charCode == 27) {
        CancelMenu();
    } else if (charCode == 13) {
        if (!$(document.activeElement).is('textarea')) {
            SubmitData();
        }
    }
};