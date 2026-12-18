$(document).ready(function () {
	let list = [];
	let blocked = false;
	let notifCounter = 0;

	window.addEventListener("message", function (event) {
		switch (event["data"]["action"]) {
			case "notify":
				addNotification(event["data"]["data"]);
				break

			case "updateNotify":
				updateNotification(event["data"]["data"]);
				break

			case "showAll":
				if (list["length"] > 0) {
					showLast()
					$.post("http://notifycall/focusOn");
				}
				break

			case "hideAll":
				blocked = false;
				document.querySelector(".body").style.display = "none";
				$(".body").css("overflow", "hidden").html("").hide();
				$.post("http://notifycall/focusOff");
				break
		}
	});

	document.onkeyup = function (data) {
		if (data["which"] == 27) {
			blocked = false;
			$(".body").html('').hide();
			$(".body").css("overflow", "hidden");
			$.post("http://notifycall/focusOff");
		}
	};

	$(document).on("click", "#loc", function () {
		$.post("http://notifycall/setWay", JSON.stringify({ x: $(this).attr("data-x"), y: $(this).attr("data-y") }));
	});

	$(document).on("click", "#phone", function () {
		$.post("http://notifycall/phoneCall", JSON.stringify({ phone: $(this).attr("data-phone") }));
	});

	$(document).on("click", ".svc-accept", function (e) {
		e.stopPropagation();
		const nid = $(this).closest(".notification").attr("data-notify-id");
		if (nid)
			$.post("http://notifycall/serviceCallAccept", JSON.stringify({ notifyId: nid }));
	});

	$(document).on("click", ".svc-decline", function (e) {
		e.stopPropagation();
		const $n = $(this).closest(".notification");
		const id = parseInt($n.attr("data-id"));
		$n.remove();
		list = list.filter(item => item.id !== id);
	});

	const addNotification = data => {
		if (list["length"] > 19) list.shift();

		const notifId = ++notifCounter;
		const html = `<div class="notification" data-id="${notifId}"${data["notifyId"] ? ` data-notify-id="${data["notifyId"]}"` : ""}>
			<div class="content">
				<div class="tt" style="display: flex">
					${data["code"] === undefined ? "" : `<div class="code${data["code"] === "QRT" ? " code-qrt" : ""}${data["code"] == 10 ? " code-shots" : ""}${data["code"] == 71 ? " code-race" : ""}">${data["code"]}</div>`}
					<div class="titulo">${data["title"]}</div>
				</div>

				${data["name"] === undefined ? "" : `<div class="content-line"><svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.4325 13.25C13.4807 11.6044 12.0138 10.4244 10.3019 9.86499C11.1487 9.3609 11.8066 8.59279 12.1746 7.67861C12.5425 6.76444 12.6002 5.75474 12.3388 4.80459C12.0774 3.85444 11.5113 3.01636 10.7275 2.41907C9.94372 1.82178 8.9855 1.49829 8.00005 1.49829C7.01459 1.49829 6.05638 1.82178 5.27256 2.41907C4.48875 3.01636 3.92267 3.85444 3.66126 4.80459C3.39985 5.75474 3.45756 6.76444 3.82554 7.67861C4.19351 8.59279 4.8514 9.3609 5.69817 9.86499C3.9863 10.4237 2.51942 11.6037 1.56755 13.25C1.53264 13.3069 1.50949 13.3702 1.49945 13.4363C1.48942 13.5023 1.49271 13.5696 1.50912 13.6343C1.52554 13.6991 1.55476 13.7598 1.59504 13.8131C1.63533 13.8663 1.68587 13.911 1.74369 13.9444C1.8015 13.9778 1.86542 13.9992 1.93168 14.0075C1.99793 14.0158 2.06517 14.0108 2.12944 13.9926C2.1937 13.9745 2.25369 13.9437 2.30585 13.902C2.35802 13.8604 2.40131 13.8087 2.43317 13.75C3.61067 11.715 5.69192 10.5 8.00005 10.5C10.3082 10.5 12.3894 11.715 13.5669 13.75C13.5988 13.8087 13.6421 13.8604 13.6942 13.902C13.7464 13.9437 13.8064 13.9745 13.8707 13.9926C13.9349 14.0108 14.0022 14.0158 14.0684 14.0075C14.1347 13.9992 14.1986 13.9778 14.2564 13.9444C14.3142 13.911 14.3648 13.8663 14.4051 13.8131C14.4453 13.7598 14.4746 13.6991 14.491 13.6343C14.5074 13.5696 14.5107 13.5023 14.5006 13.4363C14.4906 13.3702 14.4675 13.3069 14.4325 13.25ZM4.50005 5.99999C4.50005 5.30776 4.70532 4.63107 5.0899 4.0555C5.47449 3.47992 6.02111 3.03132 6.66066 2.76641C7.3002 2.50151 8.00393 2.43219 8.68286 2.56724C9.3618 2.70229 9.98544 3.03563 10.4749 3.52512C10.9644 4.0146 11.2977 4.63824 11.4328 5.31718C11.5678 5.99611 11.4985 6.69984 11.2336 7.33938C10.9687 7.97892 10.5201 8.52555 9.94454 8.91014C9.36897 9.29472 8.69228 9.49999 8.00005 9.49999C7.07209 9.499 6.18243 9.12993 5.52627 8.47377C4.87011 7.81761 4.50104 6.92794 4.50005 5.99999Z" fill="white" fill-opacity="0.35"/>
</svg>
  ${data["name"]}</div>`}

				${data["street"] === undefined ? "" : `<div class="content-line"><svg width="14" height="14" viewBox="0 0 14 14" fill="none" xmlns="http://www.w3.org/2000/svg">
			<path d="M12.1864 1.17016L12.2482 1.16666L12.3241 1.17132L12.3766 1.18066L12.4483 1.20107L12.5107 1.22791L12.5691 1.26116L12.6216 1.30024L12.6694 1.34399L12.6997 1.37841L12.7476 1.44607L12.7779 1.50207C12.8053 1.56041 12.8228 1.62224 12.8304 1.68641L12.8333 1.74824C12.8333 1.79199 12.8286 1.83516 12.8193 1.87657L12.7989 1.94832L8.98856 12.4932C8.91633 12.6505 8.80049 12.7837 8.6548 12.8771C8.50911 12.9704 8.33969 13.02 8.16665 13.02C8.0108 13.0205 7.85748 12.9806 7.72162 12.9042C7.58576 12.8279 7.47199 12.7176 7.3914 12.5842L7.35348 12.5102L5.39815 8.60066L1.50731 6.65466C1.36335 6.58881 1.23919 6.48633 1.14726 6.35744C1.05534 6.22856 0.998859 6.0778 0.98348 5.92024L0.97998 5.83332C0.97998 5.50666 1.15556 5.20799 1.47056 5.03416L1.55223 4.99332L12.0621 1.19816L12.124 1.18066L12.1864 1.17016Z" fill="white" fill-opacity="0.25"/>
		</svg>  ${data["street"]}</div>`}

				${data["criminal"] === undefined ? "" : `<div class="content-line"><i class="fa fa-arrow-right"></i>  ${data["criminal"]}</div>`}

				${data["vehicle"] === undefined ? "" : `<div class="content-line"><i class="fa fa-arrow-right"></i>  ${data["vehicle"]}</div>`}

				${data["time"] === undefined ? "" : `<div class="content-line"><i class="fa fa-clock"></i>
  ${data["time"]}</div>`}

				${data["text"] === undefined ? "" : `<div class="texto">${data["text"]}</div>`}

				${data["serviceCallActions"] === true && data["notifyId"] !== undefined ? `<div class="service-call-inline">
					<div class="svc-mini svc-accept" title="Aceitar chamado"><i class="fas fa-check"></i></div>
					<div class="svc-mini svc-decline" title="Dispensar"><i class="fas fa-times"></i></div>
				</div>` : ""}
			</div>

			<div class="buttons">
				<div class="chamados" id="loc" data-x="${data["x"]}" data-y="${data["y"]}"><i class="fas fa-map-marker-alt fa-lg"></i></div>
				${data["phone"] === undefined ? "" : `<div class="chamados" id="phone" data-phone="${data["phone"]}"><i class="fas fa-phone-alt"></i></div>`}
				<div class="chamados notif-remove" data-id="${notifId}"><i class="fas fa-trash fa-sm"></i></div>
			</div>

		</div>`

		list.push({ id: notifId, html: html });

		if (!blocked) {
			$('.body').show()
			$(html).prependTo(".body")
				.fadeIn(500)
				.delay(5000)
				.fadeOut(500, function() {
					$(this).remove();
				});
		}
	};

	const updateNotification = data => {
		const el = $(`.body .notification[data-notify-id="${data["notifyId"]}"]`);
		if (el.length) {
			el.find(".accepted-by").remove();
			el.find(".content").append(`<div class="content-line accepted-by"><i class="fa fa-check"></i>  Aceito por: ${data["acceptedBy"]}</div>`);
		}
	};

	$(document).on("click", ".notif-remove", function () {
		const id = parseInt($(this).attr("data-id"));
		$(this).closest(".notification").remove();
		list = list.filter(item => item.id !== id);
	});

	const showLast = () => {
		blocked = true
		$(".body").css("overflow-y", "scroll").show().html("");
		for (i in list) {
			$(list[i].html).prependTo(".body");
		}
	};

	if (!window.invokeNative) {
		window.postMessage({
			action: "notify",
			data: {
				title: "Perseguição Policial",
				code: "80",
				name: "Teste",
				time: "00:00"
			}
		})
		window.postMessage({
			action: "notify",
			data: {
				title: "Perseguição Policial",
				code: "80",
				name: "Teste",
				time: "00:00"
			}
		})
		window.postMessage({
			action: "notify",
			data: {
				title: "Perseguição Policial",
				code: "80",
				name: "Teste",
				time: "00:00"
			}
		})
		setTimeout(() => {
			window.postMessage({
				action: 'showAll'
			})
		}, 1000);
		setTimeout(() => {
			window.postMessage({
				action: 'hideAll'
			})
		}, 2000);
		setTimeout(() => {
			window.postMessage({
				action: 'showAll'
			})
		}, 4000);
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
		// window.postMessage({
		// 	action: "notify",
		// 	data: {
		// 		title: "Perseguição Policial",
		// 		code: "80",
		// 		name: "Teste",
		// 		time: "00:00"
		// 	}
		// })
	}
});
