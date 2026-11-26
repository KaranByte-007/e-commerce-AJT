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

const adminSections = document.querySelectorAll("[data-admin-section]");
if (adminSections.length) {
    const setActiveAdminSection = (section) => {
        adminSections.forEach((link) => {
            const active = link.dataset.adminSection === section;
            link.classList.toggle("is-active", active);
            if (active) link.setAttribute("aria-current", "location");
            else link.removeAttribute("aria-current");
        });
    };
    const updateActiveAdminSection = () => {
        const hash = window.location.hash.slice(1);
        if (hash && document.getElementById(hash)) {
            setActiveAdminSection(hash);
            return;
        }
        if (new URLSearchParams(window.location.search).get("action") === "admin-edit") {
            setActiveAdminSection("products");
            return;
        }
        const currentSection = Array.from(document.querySelectorAll(".admin-main > [id]"))
            .filter((section) => section.getBoundingClientRect().top <= 190)
            .pop();
        setActiveAdminSection(currentSection?.id || "overview");
    };
    updateActiveAdminSection();
    window.addEventListener("scroll", updateActiveAdminSection, { passive: true });
    window.addEventListener("resize", updateActiveAdminSection);
    window.addEventListener("hashchange", updateActiveAdminSection);
}
