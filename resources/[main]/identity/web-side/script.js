const app = {
  open: ({name, wallet, passport, job, phone, maritalStatus}) => {
    const info = document.querySelectorAll('.info-value')
    document.body.style.display = 'flex'
    
    info.forEach((item, index) => {
      item.style.opacity = '0'
      item.style.transform = 'translateY(10px)'
      
      setTimeout(() => {
        item.style.transition = 'all 0.3s ease'
        item.style.opacity = '1'
        item.style.transform = 'translateY(0)'
      }, index * 50)
    })
    
    info[0].textContent = name || "N/A"
    info[1].textContent = passport || "N/A"
    info[2].textContent = phone || "N/A"
    info[3].textContent = job || "Desempregado"
    info[4].textContent = wallet ? `R$ ${wallet.toLocaleString('pt-BR', {minimumFractionDigits: 2})}` : "R$ 0,00"
    info[5].textContent = maritalStatus || "Solteiro"
    
    // console.log("✅ Identidade aberta:", {name, wallet, passport, job, phone, maritalStatus})
  },
  
  close: () => {
    const main = document.querySelector('main')

    main.style.transition = 'all 0.3s ease'
    main.style.opacity = '0'
    main.style.transform = 'translateX(30px)'
    
    setTimeout(() => {
      document.body.style.display = 'none'
      main.style.opacity = '1'
      main.style.transform = 'translateX(0)'
    }, 300)
    
    // console.log("❌ Identidade fechada")
  }
}

window.addEventListener('message', ({data}) => {
  // console.log("📨 Mensagem recebida:", data)
  
  if(data.action === "open" && data.infos) {
    app.open(data.infos)
  }
  
  if(data.action === "close") {
    app.close()
  }
})

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && document.body.style.display === 'flex') {
    app.close()
  }
})