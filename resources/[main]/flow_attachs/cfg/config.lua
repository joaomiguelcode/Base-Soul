config = {
  salvarAttachsDb = true, -- SALVAR OS ATTACHS APLICADOS NO BANCO DE DADOS
  perderAttachsAoMorrer = false,
}

comandos = {
  {
    comando = "att",
    perms = {
      "Attachs2", "Police32", "Police16", "Soul", "Diamante", 
      "Rubi", "Esmeralda", "Platina","Boost","StreamerT1","StreamerT2",
      "StreamerT3","StreamerT4", "Clevel", "Influencert3", "Influencert4",
      "Xtranho", "Runners", "Brasil", "Valorant", "Bobesponja", "Chihiro",
      "Ohana", "Hellokitty", "Labubu", "Stranger"
    }
  },
}

priceAttachs = {
  mira = 1000,
  cano = 2000,
  grip = 3000,
  lanterna = 4000,
  carregador = 5000,
  municao = 6000,
  textura = 3500,
  textura_slide = 2000,
  cor = 1000,
  stock = 500
}

attachsDefault = {
  ["mira"] = { text = "MIRA", price = 1000, imgCategoria = "https://i.postimg.cc/sxfrRrN9/acog.png" },
  ["cano"] = { text = "CANO", price = 2000, imgCategoria = "https://i.postimg.cc/yYWMhv4d/supressor.png" },
  ["grip"] = { text = "GRIP", price = 3000, imgCategoria = "https://i.postimg.cc/28KfggFh/grip.png" },
  ["lanterna"] = { text = "LANTERNA", price = 4000, imgCategoria = "https://i.postimg.cc/tTp0hbpQ/lanterna.png" },
  ["carregador"] = { text = "CARREGADOR", price = 5000, imgCategoria = "https://i.postimg.cc/G3zRx44M/mag.png" },
  ["municao"] = { text = "MUNIÇÃO", price = 6000, imgCategoria = "https://i.postimg.cc/JzkSv0hC/tracante.png" },
  ["cor"] = { text = "COR DA ARMA", price = 1000, imgCategoria = "https://i.postimg.cc/fWH401Pp/lata.png" },
  ["textura"] = { text = "TEXTURA DA ARMA", price = 3500, imgCategoria = "https://i.postimg.cc/fWH401Pp/lata.png" },
  ["textura_slide"] = { text = "TEXTURA DO SLIDE", price = 2000, imgCategoria = "https://i.postimg.cc/fWH401Pp/lata.png" },
}


attachsItens = {
  mira = "attmira",
  cano = "attcano",
  grip = "attgrip",
  lanterna = "attlanterna",
  carregador = "attcarregador",
  textura = "atttextura",
  textura_slide = "atttexturaslide",
  cor = "attlatatinta",
  stcok = "attachstcok"
}