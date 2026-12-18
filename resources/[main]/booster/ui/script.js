$(function() {
    ld_boost.init();
});
let selectedMenuItems = "";
let selectedVerticalMenuItems = "";
let selectedMenuOptions = "";
let selectedVerticalMenuOptions = "";
ld_boost = {

    init: function() {
        let isBoostActive = false;
        $("#root").css("display", "none");
        window.addEventListener('message', function(event) {
            isBoostActive = event.data.state
            var item = event.data;
            var itensHtml = "";
            var isFirst = false;

            document.getElementById("titulo").innerHTML = event.data.titulo;
            document.getElementById("paragrafo").innerHTML = event.data.texto;
            document.getElementById("boostSince").innerHTML = event.data.boostSince;

            for (var x = 0; x < event.data.cars.length; x++) {
                var carName = event.data.cars[x];
                var itemHtml = `<a href="#" class="menu-item ` + (isBoostActive ? "disabled-link" : "") + (isFirst ? "" : " selected") + `">${carName}</a>`;
                if (!isFirst){
                    isFirst = true
                }
                itensHtml += itemHtml;
            }
            $(".menu").html(itensHtml);
            if (item.setDisplay) {
                var $c = $(".container");
                $("#root").css("display", "flex");
                $c.addClass("slide-panel slide-panel-enter-from");
                requestAnimationFrame(function() {
                    requestAnimationFrame(function() {
                        $c.removeClass("slide-panel-enter-from").addClass("slide-panel-enter-to");
                    });
                });
            }
            const menuItems = document.querySelectorAll('.menu-item');
            const verticalMenuItems = document.querySelectorAll('.vertical-menu-item');
            const claimButton = document.querySelector('.claim');
            menuItems.forEach(item => {
                item.addEventListener('click', () => {
                    menuItems.forEach(item => {
                        item.classList.remove('selected');
                    });
                    item.classList.add('selected');
                });
            });
            verticalMenuItems.forEach(item => {
                item.addEventListener('click', () => {
                    verticalMenuItems.forEach(item => {
                        item.classList.remove('selected');
                    });
                    item.classList.add('selected');
                });
            });
            claimButton.addEventListener('click', () => {
                selectedMenuItems = document.querySelectorAll('.menu-item.selected');
                selectedVerticalMenuItems = document.querySelectorAll('.vertical-menu-item.selected');
                selectedMenuOptions = Array.from(selectedMenuItems).map(item => item.textContent);
                selectedVerticalMenuOptions = Array.from(selectedVerticalMenuItems).map(item => item.textContent);
                isBoostActive = true;
                updateIconColors();

                const date = new Date();
                let day = date.getDate(); let month = date.getMonth() + 1; let year = date.getFullYear();
                let minutes = date.getMinutes(); let hours = date.getHours(); let seconds = date.getSeconds();
                if (day < 10) { day = "0" + day }
                if (month < 10) { month = "0" + month }
                if (year < 10) { year = "0" + year }
                if (hours < 10) { hours = "0" + hours }
                if (seconds < 10) { seconds = "0" + seconds }
                if (minutes < 10) { minutes = "0" + minutes }
                document.getElementById("boostSince").innerHTML = "Booster desde: " + day + "/" + month + "/" + year + " " + hours + ":" + minutes + ":" + seconds;

                ld_boost.sendData("GetOptions", { vehicle: selectedMenuOptions, ped: selectedVerticalMenuOptions }, false);
            });

            function updateIconColors(upselect) {
                const boostIcon = document.querySelector('.statusleft svg');
                const noBoostIcon = document.querySelector('.statusright svg');
                const button = document.getElementById("claimbutton");

                if (isBoostActive) {
                    boostIcon.querySelector('path').setAttribute('stroke', '#363636');
                    noBoostIcon.querySelector('circle').setAttribute('stroke', 'white');
                    noBoostIcon.querySelector('path').setAttribute('stroke', 'white');


                    $("#adulto").addClass("disabled-link");
                    $("#kid").addClass("disabled-link");   

                    $("#adulto").removeClass("selected");
                    $("#kid").removeClass("selected");

                    button.disabled = true;
                    button.innerHTML = "RECOMPENSA RESGATADA"

                    itensHtml = "";
                    for (var x = 0; x < event.data.cars.length; x++) {
                        var carName = event.data.cars[x];
                        var itemHtml = `<a href="#" class="menu-item ` + (isBoostActive ? "disabled-link" : "") + `">${carName}</a>`;
                        itensHtml += itemHtml;
                    }
                    $(".menu").html(itensHtml);
                } else {
                    
                    $("#adulto").removeClass("disabled-link");
                    $("#kid").removeClass("disabled-link");
                    
                    $("#adulto").addClass("selected");
                    

                    button.disabled = false;
                    button.innerHTML = "RESGATAR RECOMPENSA"

                    boostIcon.querySelector('path').setAttribute('stroke', 'white');
                    noBoostIcon.querySelector('circle').setAttribute('stroke', '#363636');
                    noBoostIcon.querySelector('path').setAttribute('stroke', '#363636');
                }
            }
            updateIconColors();

        });
        document.onkeyup = function(data) {
            if (data.which == 27) {

                const menuItems = document.querySelectorAll('.menu-item');
                const verticalMenuItems = document.querySelectorAll('.vertical-menu-item');
                selectedMenuOptions = "";
                selectedVerticalMenuOptions = "";
                selectedMenuItems = "";
                selectedVerticalMenuItems = "";
                menuItems.forEach(item => {
                    item.classList.remove('selected');
                });
                verticalMenuItems.forEach(item => {
                    item.classList.remove('selected');
                });
                var $c = $(".container");
                $c.addClass("slide-panel slide-panel-leave");
                setTimeout(function() {
                    $("#root").css("display", "none");
                    $c.removeClass("slide-panel slide-panel-enter-to slide-panel-leave");
                    ld_boost.sendData("CloseBoostNui", { action: "close" }, false);
                }, 320);
            }
        }
    },
    sendData: function(name, data, load) {
        var time = 0;
        if (load !== false) {
            time = 500;
        }
        setTimeout(function() {
            $.post("http://booster/" + name, JSON.stringify(data));
        }, time);
    },
}