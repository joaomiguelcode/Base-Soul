const COOLDOWN_MS = 30000;
const cooldowns = {};

window.addEventListener("load", () => {
  document.querySelector("section").innerHTML = `
    ${Config.map((code, i) => {
      return `<container>
      <span id="btn-${i}" onclick="handleSend('${i}')">${code["code"]}</span>
      <p>${code["label"]}</p>
    </container>`;
    }).join('')}
  `;
});

const handleSend = (index) => {
  const now = Date.now();
  if (cooldowns[index] && now - cooldowns[index] < COOLDOWN_MS) return;

  cooldowns[index] = now;
  fetch("https://tencode/sendCode", {
    method: "POST",
    body: JSON.stringify(Config[Number(index)])
  });

  const btn = document.getElementById(`btn-${index}`);
  const originalText = Config[Number(index)]["code"];
  btn.classList.add("on-cooldown");

  let remaining = Math.ceil(COOLDOWN_MS / 1000);
  btn.textContent = remaining;

  const interval = setInterval(() => {
    remaining--;
    if (remaining <= 0) {
      clearInterval(interval);
      btn.textContent = originalText;
      btn.classList.remove("on-cooldown");
    } else {
      btn.textContent = remaining;
    }
  }, 1000);
}



const toggleVisibility = (visible) => {
  if (visible) {
    document.body.style.opacity = '1';
    document.body.style.transform = 'translateX(0)';
  } else {
    document.body.style.opacity = '0';
    document.body.style.transform = 'translateX(-50px)';
  }
};

window.addEventListener("message", ({data}) => {
  if (typeof data["setVisible"] === "boolean") {
    toggleVisibility(data["setVisible"])
  }
})

window.addEventListener("keyup", ({ key }) => {
  if (key === "Escape") {
    toggleVisibility(false)

    
    fetch("https://tencode/closeInterface", {
      method: "POST",
    })
  }
})