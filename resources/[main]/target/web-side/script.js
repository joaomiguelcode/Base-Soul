var targetMenuRoot = [];

function renderTargetMenu(items, isSubmenu) {
    $(".Text").html("");
    if (isSubmenu) {
        $(".Text").append("<div id='Target-back'><li>« Voltar</li></div>");
        $("#Target-back").data("isBack", true);
    }
    $.each(items, function(index, item) {
        var id = isSubmenu ? ("Target-sub-" + index) : ("Target-" + index);
        $(".Text").append("<div id='" + id + "'><li>" + item["label"] + "</li></div>");
        var $el = $("#" + id);
        $el.data("Target", item["event"]);
        $el.data("Tunnel", item["tunnel"]);
        $el.data("Service", item["service"]);
        $el.data("Submenu", item["submenu"]);
    });
}

$(document).ready(function() {
    document.onkeyup = function(event) {
        switch (event["key"]) {
            case "Escape":
                $(".Text").html("");
                $(".target-eye").css("color", "#fff");
                $(".Target").css("display", "none");

                $.post("http://target/Close");
                break;
        }
    }
});

window.addEventListener("message", function(event) {
    switch (event["data"]["Action"]) {
        case "Open":
            $(".Text").html("");
            $(".Target").css("display", "flex");
            $(".target-eye").css("color", "#fff");
            break;

        case "Close":
            $(".Text").html("");
            $(".Target").css("display", "none");
            $(".target-eye").css("color", "#fff");
            break;

        case "Valid":
            $(".target-eye").css("color", "rgba(255, 255, 255, 0.8);");
            targetMenuRoot = event["data"]["data"] || [];
            renderTargetMenu(targetMenuRoot, false);
            break;

        case "Left":
            $(".Text").html("");
            $(".target-eye").css("color", "#fff");
            $(".Target").css("display", "none");

            $.post("http://target/Close");
            break;
    }
});

$(document).on("mousedown", ".Text > div", function(event) {
    var $row = $(event.currentTarget);
    var id = $row.attr("id");
    if (!id || id.indexOf("Target") !== 0) {
        return;
    }

    if ($row.data("isBack")) {
        renderTargetMenu(targetMenuRoot, false);
        return;
    }

    var sub = $row.data("Submenu");
    if (sub && Array.isArray(sub) && sub.length > 0) {
        renderTargetMenu(sub, true);
        return;
    }

    var Target = $row.data("Target");
    var Tunnel = $row.data("Tunnel");
    var Service = $row.data("Service");

    $.post("http://target/Select", JSON.stringify({ event: Target, tunnel: Tunnel, service: Service }));

    $(".Text").html("");
    $(".Eye").css("color", "#fff");
    $(".Target").css("display", "none");
});
