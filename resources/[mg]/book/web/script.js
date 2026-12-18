let images = ["polaroid.png"];
let currentBookConfig = null;
let currentBookType = null;

let currentIndex = 0;

const displayedImage = document.getElementById("displayedImage");
const prevBtn = document.getElementById("prevBtn");
const nextBtn = document.getElementById("nextBtn");
const currentImageNumber = document.getElementById("currentImageNumber");
const totalImages = document.getElementById("totalImages");

const pageSound = new Audio("assets/page.mp3");

function playPageSound() {
  if (currentBookConfig && currentBookConfig.sound) {
    pageSound.src = `assets/${currentBookConfig.sound}`;
  }
  pageSound.currentTime = 0;
  pageSound.play().catch((error) => {
    console.log("Não foi possível tocar o áudio:", error);
  });
}

function updateImage() {
  const imagePath = `assets/${images[currentIndex]}`;
  displayedImage.src = imagePath;
  displayedImage.alt = `Imagem ${currentIndex + 1}`;
  currentImageNumber.textContent = currentIndex + 1;

  displayedImage.style.opacity = "0";
  setTimeout(() => {
    displayedImage.style.opacity = "1";
  }, 100);
}

function updateImageContainerSize() {
  const imageContainer = document.querySelector(".image-container");
  if (currentBookType === "polaroid" ) {
    imageContainer.style.width = "1207px";
    imageContainer.style.height = "682px";
    displayedImage.style.objectFit = "contain";
  }
  else if (currentBookType === "certificadogrr") {
    imageContainer.style.width = "1280px";
    imageContainer.style.height = "720px";
    displayedImage.style.objectFit = "contain";
  }
  else {
    imageContainer.style.width = "";
    imageContainer.style.height = "";
    displayedImage.style.objectFit = "cover";
  }
}

function toggleNavigationControls() {
  const hasMultiplePages = images.length > 1;
  const imageCounter = document.querySelector(".image-counter");
  
  if (prevBtn) prevBtn.style.display = hasMultiplePages ? "flex" : "none";
  if (nextBtn) nextBtn.style.display = hasMultiplePages ? "flex" : "none";
  if (imageCounter) imageCounter.style.display = hasMultiplePages ? "block" : "none";
}

function previousImage() {
  if (images.length <= 1) return;
  playPageSound();
  currentIndex = (currentIndex - 1 + images.length) % images.length;
  updateImage();
}

function nextImage() {
  if (images.length <= 1) return;
  playPageSound();
  currentIndex = (currentIndex + 1) % images.length;
  updateImage();
}

function loadBookConfig(config, bookType) {
  currentBookConfig = config;
  currentBookType = bookType;
  images = config.images || images;
  totalImages.textContent = images.length;
  currentIndex = 0;
  updateImageContainerSize();
  toggleNavigationControls();
  updateImage();
}

prevBtn.addEventListener("click", previousImage);
nextBtn.addEventListener("click", nextImage);

document.addEventListener("keydown", (event) => {
  if (images.length <= 1) return;
  switch (event.key) {
    case "ArrowLeft":
      previousImage();
      break;
    case "ArrowRight":
      nextImage();
      break;
    case "Escape":
      break;
  }
});

displayedImage.style.transition = "opacity 0.3s ease";

window.addEventListener("keydown", ({ key }) => {
  if (key === "Escape") {
    document.body.style.display = "none";
    currentIndex = 0;
    updateImage();
    fetch("https://book/close", {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({})
    });
  }
});

window.addEventListener("message", ({ data }) => {
  if (data.action === "open") {
    document.body.style.display = "flex";
    if (data.bookConfig) {
      loadBookConfig(data.bookConfig, data.bookType);
    } else {
      currentBookType = null;
      updateImageContainerSize();
      toggleNavigationControls();
      currentIndex = 0;
      updateImage();
    }
  } else if (data.action === "close") {
    document.body.style.display = "none";
    currentIndex = 0;
    updateImage();
  }
});
