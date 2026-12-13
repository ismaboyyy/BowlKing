const stage = document.querySelector(".stage");
const slides = [...document.querySelectorAll(".slide")];
const dots = document.querySelector(".dots");
const count = document.querySelector(".count");

let current = 0;

function fitStage() {
  const scale = Math.min(
    window.innerWidth / stage.offsetWidth,
    window.innerHeight / stage.offsetHeight,
  );
  stage.style.transform = `translate(-50%, -50%) scale(${scale})`;
}

function show(index) {
  current = Math.max(0, Math.min(slides.length - 1, index));
  slides.forEach((slide, i) => {
    slide.classList.toggle("active", i === current);
    slide.classList.toggle("past", i < current);
  });
  [...dots.children].forEach((dot, i) => {
    dot.classList.toggle("current", i === current);
    dot.classList.toggle("done", i < current);
  });
  count.textContent = `${current + 1} / ${slides.length}`;
  history.replaceState(null, "", `#${current + 1}`);
}

function toggleFullscreen() {
  if (document.fullscreenElement) {
    document.exitFullscreen();
  } else {
    document.documentElement.requestFullscreen();
  }
}

slides.forEach((slide, i) => {
  const dot = document.createElement("button");
  dot.title = slide.dataset.title;
  dot.addEventListener("click", () => show(i));
  dots.append(dot);
});

document.addEventListener("keydown", (event) => {
  const next = ["ArrowRight", "ArrowDown", "PageDown", " ", "Enter"];
  const previous = ["ArrowLeft", "ArrowUp", "PageUp", "Backspace"];
  if (next.includes(event.key)) show(current + 1);
  else if (previous.includes(event.key)) show(current - 1);
  else if (event.key === "Home") show(0);
  else if (event.key === "End") show(slides.length - 1);
  else if (event.key === "f") toggleFullscreen();
  else return;
  event.preventDefault();
});

stage.addEventListener("click", (event) => {
  if (event.target.closest(".nav")) return;
  show(event.clientX < window.innerWidth / 3 ? current - 1 : current + 1);
});

window.addEventListener("resize", fitStage);
fitStage();
show((parseInt(location.hash.slice(1), 10) || 1) - 1);
