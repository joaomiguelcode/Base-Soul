


  

 

fx_version "bodacious"
game "gta5"
ui_page "web-side/index.html"
client_scripts {
	"@vrp/lib/Utils.lua",
	"client-side/*"
}
server_scripts {
	"@vrp/Config/Item.lua",
	"@vrp/lib/Utils.lua",
	"server-side/*",
}
files {
	"web-side/*",
	"web-side/**/*"
}              
              