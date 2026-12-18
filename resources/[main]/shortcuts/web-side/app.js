$(document).ready(function(){
	var notifyNumber = 0;
	window.addEventListener("message",function(event){
		if (event.data.shortcuts !== undefined){
			if (event.data.shortcuts === true){
				if ($("#Shortcuts").css("display") === "none"){
					$("#Shortcuts").css("display","flex");
				}

				if (event.data.shorts[1] !== ""){
					$(".Shorts-1").append(`<img src="http://images.soulrpgg.com.br/soulimages/newImages/${event.data.shorts[1]}.png">`);
				} 

				if (event.data.shorts[2] !== ""){
					$(".Shorts-2").append(`<img src="http://images.soulrpgg.com.br/soulimages/newImages/${event.data.shorts[2]}.png">`);
				} 

				if (event.data.shorts[3] !== ""){
					$(".Shorts-3").append(`<img src="http://images.soulrpgg.com.br/soulimages/newImages/${event.data.shorts[3]}.png">`);
				} 

				if (event.data.shorts[4] !== ""){
					$(".Shorts-4").append(`<img src="http://images.soulrpgg.com.br/soulimages/newImages/${event.data.shorts[4]}.png">`);
				} 

				if (event.data.shorts[5] !== ""){
					$(".Shorts-5").append(`<img src="http://images.soulrpgg.com.br/soulimages/newImages/${event.data.shorts[5]}.png">`);
				} 
			} else {
				if ($("#Shortcuts").css("display") === "flex"){
					document.querySelectorAll('img').forEach(e => e.remove());
					$("#Shortcuts").css("display","none");
				}
			}
		}
	});
});