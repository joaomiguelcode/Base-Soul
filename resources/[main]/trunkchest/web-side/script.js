window.addEventListener("message", function(event) {
	switch(event.data.action) {
		case "Open":
			Request();
			$(".inventory").css("display", "flex");
			break;

		case "Close":
			$(".inventory").css("display", "none");
			$(".ui-tooltip").hide();
			break;

		case "Request":
			Request();
			break;

		case "updateWeight":
			$("#pesoRight").html(`<span>${(event.data.chestPeso).toFixed(2)}</span> <span>/ ${(event.data.chestMaxpeso).toFixed(2)}kg</span>`);
			$("#pesoLeft").html(`<span>${(event.data.invPeso).toFixed(2)}</span> <span>/ ${(event.data.invMaxpeso).toFixed(2)}kg</span>`);

			$("#weightBarLeft").html(`<div id="weightContent" style="width: ${event.data.invPeso / event.data.invMaxpeso * 100}%"></div>`);
			$("#weightBarRight").html(`<div id="weightContent" style="width: ${event.data.chestPeso / event.data.chestMaxpeso * 100}%"></div>`);
			break;
	}
});

$(document).ready(function() {
	document.onkeyup = data => {
		if (data.key === "Escape") {
			$.post("http://trunkchest/Close");
			$(".invRight").html("");
			$(".invLeft").html("");
		}
	};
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
		'drop': function(event, ui) {
			if(ui.draggable.parent()[0] == undefined) return;

			const shiftPressed = event.shiftKey;
			const origin = ui.draggable.parent()[0].className;
			if (origin === undefined) return;
			const tInv = $(this).parent()[0].className;
			
			itemData = { key: ui.draggable.data('item-key'), slot: ui.draggable.data('slot') };
			const target = $(this).data('slot');

			if (itemData.key === undefined || target === undefined) return;

			let amount = 0;
			let itemAmount = parseInt(ui.draggable.data('amount'));

			if (shiftPressed)
				amount = itemAmount;
			else if($(".amount").val() == "" | parseInt($(".amount").val()) <= 0)
				amount = 1;
			else
				amount = parseInt($(".amount").val());

			if(amount > itemAmount)
				amount = itemAmount;

			$('.populated, .empty').off("draggable droppable");

			let clone1 = ui.draggable.clone();
			let slot2 = $(this).data("slot"); 

			if(amount == itemAmount) {
				let clone2 = $(this).clone();
				let slot1 = ui.draggable.data("slot");

				$(this).replaceWith(clone1);
				ui.draggable.replaceWith(clone2);
				
				$(clone1).data("slot", slot2);
				$(clone2).data("slot", slot1);
			} else {
				let newAmountOldItem = itemAmount - amount;
				let weight = parseFloat(ui.draggable.data("peso"));
				let newWeightClone1 = (amount*weight).toFixed(2);
				let newWeightOldItem = (newAmountOldItem*weight).toFixed(2);

				ui.draggable.data("amount", newAmountOldItem);

				clone1.data("amount", amount);

				$(this).replaceWith(clone1);
				$(clone1).data("slot", slot2);

				ui.draggable.children(".top").children(".itemAmount").html(ParseFormat(ui.draggable.data("amount")) + "x");
				ui.draggable.children(".top").children(".itemWeight").html(newWeightOldItem);
				
				$(clone1).children(".top").children(".itemAmount").html(ParseFormat(clone1.data("amount")) + "x");
				$(clone1).children(".top").children(".itemWeight").html(newWeightClone1);
			}

			updateDrag();

			if (origin === "invLeft" && tInv === "invLeft") {
				$.post("http://inventory/Update", JSON.stringify({
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invRight" && tInv === "invLeft") {
				$.post("http://trunkchest/Take", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invLeft" && tInv === "invRight") {
				$.post("http://trunkchest/Store", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invRight" && tInv === "invRight") {
				$.post("http://trunkchest/Update", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			}

			$(".amount").val("");
		}
	});

	$('.populated').droppable({
		'hoverClass': 'hoverControl',
		'drop': function(event, ui) {
			if(ui.draggable.parent()[0] == undefined) return;

			const shiftPressed = event.shiftKey;
			const origin = ui.draggable.parent()[0].className;
			if (origin === undefined) return;
			const tInv = $(this).parent()[0].className;

			itemData = { key: ui.draggable.data('item-key'), slot: ui.draggable.data('slot') };
			const target = $(this).data('slot');

			if (itemData.key === undefined || target === undefined) return;

			let amount = 0;
			let itemAmount = parseInt(ui.draggable.data('amount'));

			if (shiftPressed)
				amount = itemAmount;
			else if($(".amount").val() == "" | parseInt($(".amount").val()) <= 0)
				amount = 1;
			else
				amount = parseInt($(".amount").val());

			if(amount > itemAmount)
				amount = itemAmount;

			$('.populated, .empty').off("draggable droppable");

			if(ui.draggable.data('item-key') == $(this).data('item-key')) {
				let newSlotAmount = amount + parseInt($(this).data('amount'));
				let newSlotWeight = ui.draggable.data("peso") * newSlotAmount;

				$(this).data('amount', newSlotAmount);
				$(this).children(".top").children(".itemAmount").html(ParseFormat(newSlotAmount) + "x");
				$(this).children(".top").children(".itemWeight").html(newSlotWeight.toFixed(2));

				if(amount == itemAmount) {
					ui.draggable.replaceWith(`<div class="item empty" data-slot="${ui.draggable.data('slot')}"></div>`);
				} else {
					let newMovedAmount = itemAmount - amount;
					let newMovedWeight = parseFloat(ui.draggable.data("peso")) * newMovedAmount;

					ui.draggable.data('amount', newMovedAmount);
					ui.draggable.children(".top").children(".itemAmount").html(ParseFormat(newMovedAmount) + "x");
					ui.draggable.children(".top").children(".itemWeight").html(newMovedWeight.toFixed(2));
				}
			} else {
				if (origin === "invRight" && tInv === "invLeft") return;

				let clone1 = ui.draggable.clone();
				let clone2 = $(this).clone();

				let slot1 = ui.draggable.data("slot");
				let slot2 = $(this).data("slot");

				ui.draggable.replaceWith(clone2);
				$(this).replaceWith(clone1);

				$(clone1).data("slot", slot2);
				$(clone2).data("slot", slot1);
			}

			updateDrag();

			if (origin === "invLeft" && tInv === "invLeft") {
				$.post("http://inventory/Update", JSON.stringify({
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invRight" && tInv === "invLeft") {
				$.post("http://trunkchest/Take", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invLeft" && tInv === "invRight") {
				$.post("http://trunkchest/Store", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			} else if (origin === "invRight" && tInv === "invRight") {
				$.post("http://trunkchest/Update", JSON.stringify({
					item: itemData.key,
					slot: itemData.slot,
					target: target,
					amount: parseInt(amount)
				}));
			}

			$(".amount").val("");
		}
	});

	$(".populated").tooltip({
		'create': function(event, ui) {
			$(this).tooltip({
				'content': $(this).attr("data-description"),
				'position': { 'my': "center top + 10", 'at': "center bottom", 'collision': "flipfit" },
				'show': { 'duration': 10 },
				'hide': { 'duration': 10 }
			});
		}
	});
}

const colorPicker = percent => {
	var color = "#2e6e4c";

	if (percent >= 100) {
		color = "#2e6e4c";
	} else if (percent >= 51 && percent <= 75) {
		color = "#fcc458";
	} else if (percent >= 26 && percent <= 50) {
		color = "#fc8a58";
	} else if (percent < 26) {
		color = "#fc5858";
	}

	return color;
};

const Request = () => {
	$.post("http://trunkchest/Request", JSON.stringify({}), (data) => {
		$("#pesoRight").html(`<span>${(data.chestPeso).toFixed(2)}</span> <span>/ ${(data.chestMaxpeso).toFixed(2)}kg</span>`);
		$("#pesoLeft").html(`<span>${(data.invPeso).toFixed(2)}</span> <span>/ ${(data.invMaxpeso).toFixed(2)}kg</span>`);

		$("#weightBarLeft").html(`<div id="weightContent" style="width: ${data.invPeso / data.invMaxpeso * 100}%"></div>`);
		$("#weightBarRight").html(`<div id="weightContent" style="width: ${data.chestPeso / data.chestMaxpeso * 100}%"></div>`);

		$(".invLeft").html("");
		$(".invRight").html("");

		if (data.invMaxpeso > 100)
			data.invMaxpeso = 100;

		for (let x = 1; x <= data.invMaxpeso; x++) {
			const slot = x.toString();

			if (data.myInventory[slot] !== undefined) {
				const v = data.myInventory[slot];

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
					var maxDurability = 86400 * v.days;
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

				const item = `<div class="item populated" title="" data-max="${v.max}" data-economy="${v.economy}" data-description="${v.desc}" style="background-image: url('http://images.soulrpgg.com.br/soulimages/newImages/${v.index}.png'); background-position: center; background-repeat: no-repeat;" data-amount="${v.amount}" data-peso="${v.peso}" data-item-key="${v.key}" data-name-key="${v.name}" data-slot="${slot}">
					<div class="top">
						<div class="itemWeight">${(v.peso * v.amount).toFixed(2)}</div>
						<div class="itemAmount">${ParseFormat(v.amount)}x</div>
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

		for (let x = 1; x <= 50; x++) {
			const slot = x.toString();

			if (data.myChest[slot] !== undefined) {
				const v = data.myChest[slot];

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
					var maxDurability = 86400 * v.days;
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

				const item = `<div class="item populated" title="" data-max="${v.max}" data-economy="${v.economy}" data-description="${v.desc}" style="background-image: url('http://images.soulrpgg.com.br/soulimages/newImages/${v.index}.png'); background-position: center; background-repeat: no-repeat;" data-amount="${v.amount}" data-peso="${v.peso}" data-item-key="${v.key}" data-name-key="${v.name}" data-slot="${slot}">
					<div class="top">
						<div class="itemWeight">${(v.peso * v.amount).toFixed(2)}</div>
						<div class="itemAmount">${ParseFormat(v.amount)}x</div>
					</div>
					${durabilityHTML}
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

const ParseFormat = n => {
	var n = n.toString();
	var r = '';
	var x = 0;

	for (var i = n.length; i > 0; i--) {
		r += n.substr(i - 1, 1) + (x == 2 && i != 1 ? '.' : '');
		x = x == 2 ? 0 : x + 1;
	}

	return r.split('').reverse().join('');
};