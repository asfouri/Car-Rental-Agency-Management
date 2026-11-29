"use strict";

for (const form of document.querySelectorAll('form[method="post"]')) {
    form.addEventListener("submit", event => {
        if (form.dataset.submitting === "true") {
            event.preventDefault();
            return;
        }
        if (form.dataset.confirm && !window.confirm(form.dataset.confirm)) {
            event.preventDefault();
            return;
        }
        form.dataset.submitting = "true";
        const submitter = event.submitter || form.querySelector('button[type="submit"], input[type="submit"]');
        if (submitter) submitter.disabled = true;
    });
}
window.addEventListener("pageshow", () => {
    for (const form of document.querySelectorAll('form[method="post"]')) {
        delete form.dataset.submitting;
        const submitter = form.querySelector('button[type="submit"], input[type="submit"]');
        if (submitter) submitter.disabled = false;
    }
});
for (const trigger of document.querySelectorAll("[data-print]")) {
    trigger.addEventListener("click", () => window.print());
}

const booking = document.querySelector("form[data-rate]");
if (booking) {
    const estimate = booking.querySelector("[data-estimate]");
    const start = booking.elements.namedItem("start");
    const end = booking.elements.namedItem("end");
    const currency = new Intl.NumberFormat("fr-MA", { style: "currency", currency: "MAD" });
    const refresh = () => {
        const days = (end.valueAsNumber - start.valueAsNumber) / 86_400_000;
        estimate.hidden = !Number.isFinite(days) || days <= 0;
        if (estimate.hidden) return;
        const rental = days * Math.round(Number(booking.dataset.rate) * 100);
        const extras = [...booking.querySelectorAll("input[data-price]:checked")]
            .reduce((total, item) => total + days * Math.round(Number(item.dataset.price) * 100), 0);
        estimate.textContent = [
            `${days} j`,
            `Location ${currency.format(rental / 100)}`,
            `\u00C9quipements ${currency.format(extras / 100)}`,
            `Total estim\u00E9 HT ${currency.format((rental + extras) / 100)}`
        ].join(" \u00B7 ");
    };
    booking.addEventListener("input", refresh);
    refresh();
}
