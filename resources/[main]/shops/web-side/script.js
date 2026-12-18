var selectShop = "selectShop";
var selectType = "Buy";

$(document).ready(function () {
	window.addEventListener("message", function (event) {
		switch (event.data.Action) {
			case "Open":
				selectShop = event.data.name;
				selectType = event.data.type;
				$(".inventory").css("display", "flex");
				Request();
				break;

			case "Close":
				$(".inventory").css("display", "none");
				$(".ui-tooltip").hide();
				break;

			case "Request":
				Request();
				break;
		}
	});

	document.onkeyup = data => {
		if (data.key === "Escape") {
			$.post("http://shops/close");
			$(".invRight").html("");
			$(".invLeft").html("");
		}
	}
});

const updateDrag = () => {
	$(".populated").draggable({
		helper: "clone",
		'revert': false,
		'revertDuration': 0,
		'appendTo': '.inventory',
		'zIndex': 9999,
		'scroll': false,

		drag: function(event, ui) {
        	var zoom = parseFloat($('.inventory').css('zoom')) || 1;

			var finalX = (event.pageX / zoom) - 56;
			var finalY = (event.pageY / zoom) - 56;

			ui.position.left = finalX;
			ui.position.top = finalY;

			ui.offset.left = finalX; 
        	ui.offset.top = finalY;
		}
	});

	$('.empty').droppable({
		'hoverClass': 'hoverControl',
		'drop': function (event, ui) {
			if (ui.draggable.parent()[0] == undefined) return;

			const shiftPressed = event.shiftKey;
			const origin = ui.draggable.parent()[0].className;
			if (origin === undefined) return;
			const tInv = $(this).parent()[0].className;

			itemData = { key: ui.draggable.data('item-key'), slot: ui.draggable.data('slot') };
			const target = $(this).data('slot');

			if (itemData.key === undefined || target === undefined) return;

			let amount = $(".amount").val();
			if (shiftPressed) amount = ui.draggable.data('amount');

			if (tInv === "invLeft") {
				if (origin === "invLeft") {
					$.post("http://shops/populateSlot", JSON.stringify({
						item: itemData.key,
						slot: itemData.slot,
						target: target,
						amount: parseInt(amount)
					}))

					$(".amount").val("");
				} else if (origin === "invRight") {
					$.post("http://shops/functionShops", JSON.stringify({
						shop: selectShop,
						item: itemData.key,
						slot: target,
						amount: parseInt(amount)
					}));

					$(".amount").val("");
				}
			} else if (tInv === "invRight") {
				if (origin === "invLeft" && selectType === "Sell") {
					$.post("http://shops/functionShops", JSON.stringify({
						shop: selectShop,
						item: itemData.key,
						slot: itemData.slot,
						amount: parseInt(amount)
					}));

					$(".amount").val("");
				}
			}
		}
	});

	$('.populated').droppable({
		'hoverClass': 'hoverControl',
		'drop': function (event, ui) {
			if (ui.draggable.parent()[0] == undefined) return;

			const shiftPressed = event.shiftKey;
			const origin = ui.draggable.parent()[0].className;
			if (origin === undefined) return;
			const tInv = $(this).parent()[0].className;

			itemData = { key: ui.draggable.data('item-key'), slot: ui.draggable.data('slot') };
			const target = $(this).data('slot');

			if (itemData.key === undefined || target === undefined) return;

			let amount = $(".amount").val();
			if (shiftPressed) amount = ui.draggable.data('amount');

			if (tInv === "invLeft") {
				if (origin === "invLeft") {
					$.post("http://shops/updateSlot", JSON.stringify({
						item: itemData.key,
						slot: itemData.slot,
						target: target,
						amount: parseInt(amount)
					}));

					$(".amount").val("");
				} else if (origin === "invRight") {
					$.post("http://shops/functionShops", JSON.stringify({
						shop: selectShop,
						item: itemData.key,
						slot: target,
						amount: parseInt(amount)
					}));

					$(".amount").val("");
				}
			} else if (tInv === "invRight") {
				if (origin === "invLeft" && selectType === "Sell") {
					$.post("http://shops/functionShops", JSON.stringify({
						shop: selectShop,
						item: itemData.key,
						slot: itemData.slot,
						amount: parseInt(amount)
					}));

					$(".amount").val("");
				}
			}
		}
	});

	$(".populated").tooltip({
		'create': function (event, ui) {
			$(this).tooltip({
				'content': $(this).attr("data-description"),
				'position': { 'my': "center top + 10", 'at': "center bottom", 'collision': "flipfit" },
				'show': { 'duration': 10 },
				'hide': { 'duration': 10 }
			});
		}
	});
}

const formatarNumero = (n) => {
	var n = n.toString();
	var r = '';
	var x = 0;

	for (var i = n.length; i > 0; i--) {
		r += n.substr(i - 1, 1) + (x == 2 && i != 1 ? '.' : '');
		x = x == 2 ? 0 : x + 1;
	}

	return r.split('').reverse().join('');
}

const colorPicker = (percent) => {
	var colorPercent = "#2e6e4c";

	if (percent >= 100)
		colorPercent = "#2e6e4c";

	if (percent >= 51 && percent <= 75)
		colorPercent = "#fcc458";

	if (percent >= 26 && percent <= 50)
		colorPercent = "#fc8a58";

	if (percent <= 25)
		colorPercent = "#fc5858";

	return colorPercent;
}

const COLLECTIONS_RESOURCE = 'dn_collections';

const getImageUrl = (item) => {
	if (item.isCollection && item.collectionIcon) {
		return `nui://${COLLECTIONS_RESOURCE}/shared/img/${item.collectionIcon}`;
	}
	
	if (item.isCollection) {
		return `nui://dn_collections/shared/img/${item.index}`;
	}
	
	return `http://images.soulrpgg.com.br/soulimages/newImages/${item.index}.png`;
}

const Request = () => {
	$.post("http://shops/Request", JSON.stringify({ shop: selectShop }), (data) => {
		$("#peso").html(`<span>${(data.invPeso).toFixed(2)}</span> <span>/ ${(data.invMaxpeso).toFixed(2)}kg</span>`);
		$("#weightBarLeft").html(`<div id="weightContent" style="width: ${data.invPeso / data.invMaxpeso * 100}%"></div>`);
		if (selectShop === "PoliceCoinsShop" && data.policeCoins !== false) {
			$("#peso").append(` <span id="policeCoinsBalance">Police Coins: <b>${formatarNumero(data.policeCoins || 0)}</b></span>`);
		} else {
			$("#policeCoinsBalance").remove();
		}

		$(".invLeft").html("");
		$(".invRight").html("");

		if (data.invMaxpeso > 100)
			data.invMaxpeso = 100;

		for (let x = 1; x <= data.invMaxpeso; x++) {
			const slot = x.toString();

			if (data.inventoryUser[slot] !== undefined) {
				const v = data.inventoryUser[slot];

				var hasDurability = false;
				var durabilityPercent = 0;

				if (v.durabilityPercent !== undefined && v.durabilityPercent !== null && v.durabilityPercent > 0) {
					hasDurability = true;
					durabilityPercent = parseFloat(v.durabilityPercent);
				} else if (v.charges !== undefined && v.charges !== null && v.charges > 0) {
					hasDurability = true;
					durabilityPercent = v.charges;
				} else if (v.durability !== undefined && v.durability !== null &&
					v.days !== undefined && v.days !== null && v.days > 0) {
					hasDurability = true;
					var maxDurability = 3600 * v.days;
					var used = (maxDurability - (v.durability || 0)) / maxDurability;
					durabilityPercent = used * 100;
				}

				if (hasDurability) {
					if (durabilityPercent < 1) durabilityPercent = 1;
					if (durabilityPercent > 100) durabilityPercent = 100;
				}

				var durabilityHTML = '';
				if (hasDurability) {
					durabilityHTML = '<div class="cDurability"><div class="durability" style="height: ' + durabilityPercent + '%; background: ' + colorPicker(durabilityPercent) + ';"></div></div>';
				}

				const imageUrl = getImageUrl(v);

				const item = `<div class="item populated" title="" 
					style="background-image: url('${imageUrl}'); background-position: center; background-repeat: no-repeat;" 
					data-amount="${v.amount}" 
					data-item-key="${v.key}" 
					data-slot="${slot}" 
					data-peso="${v.peso}" 
					data-description="${v.desc}">
					<div class="top">
						<div class="itemWeight">${(v.peso * v.amount).toFixed(2)}</div>
						<div class="itemAmount">${formatarNumero(v.amount)}x</div>
					</div>
					${durabilityHTML}
					<div class="nameItem">${v.name}</div>
				</div>`;

				$(".invLeft").append(item);
			} else {
				const item = `<div class="item empty" data-slot="${slot}"></div>`;
				$(".invLeft").append(item);
			}
		}

		const nameList2 = data.inventoryShop.sort((a, b) => (a.name > b.name) ? 1 : -1);

		for (let x = 1; x <= data.shopSlots; x++) {
			const slot = x.toString();

			if (nameList2[x - 1] !== undefined) {
				const v = nameList2[x - 1];
				
				const imageUrl = getImageUrl(v);
				
				const item = `<div class="item populated" 
					style="background-image: url('${imageUrl}'); background-position: center; background-repeat: no-repeat;" 
					data-amount="${v.amount}" 
					data-item-key="${v.key}" 
					data-peso="${v.peso}" 
					data-slot="${slot}">
					<div class="top">
						<div class="itemWeight">${(v.peso).toFixed(2)}</div>
						<div class="itemPrice">$${formatarNumero(v.price)}</div>
					</div>
					<div class="nameItem">${v.name}</div>
				</div>`;

				$(".invRight").append(item);
			} else {
				const item = `<div class="item empty" data-slot="${slot}"></div>`;
				$(".invRight").append(item);
			}
		}
		updateDrag();
	});
}

function somenteNumeros(e) {
	var charCode = e.charCode ? e.charCode : e.keyCode;
	if (charCode != 8 && charCode != 9) {
		var max = 9;
		var num = $(".amount").val();

		if ((charCode < 48 || charCode > 57) || (num.length >= max)) {
			return false;
		}
	}
}

if (!window.invokeNative) {
	$('.inventory').css('display', 'flex');
}