document.addEventListener("submit", (event) => {
    const form = event.target;
    if (form instanceof HTMLFormElement && form.dataset.confirm
        && !window.confirm(form.dataset.confirm)) {
        event.preventDefault();
    }
});

document.addEventListener("error", (event) => {
    const image = event.target;
    if (!(image instanceof HTMLImageElement) || !image.dataset.imageFallback) return;

    const fallback = document.createElement("span");
    fallback.className = "image-fallback";
    fallback.textContent = image.dataset.imageFallback;
    image.replaceWith(fallback);
}, true);
