// A long title in the footer takes two lines, inside the footer row.
Reveal.slide(1, 0);
await new Promise((resolve) => setTimeout(resolve, 600));
const footer = [...document.querySelectorAll(".footer.kit-footer")].find((element) => element.checkVisibility());
const title = footer.querySelector(".kit-slot-left .atelier-slot-text");
const lines = Math.round(title.getBoundingClientRect().height / parseFloat(getComputedStyle(title).lineHeight));
const row = footer.getBoundingClientRect();
const box = title.getBoundingClientRect();
const faults = [];
if (lines !== 2) faults.push(`the title takes ${lines} line(s)`);
if (box.top < row.top - 3 || box.bottom > row.bottom + 3) faults.push(`the title leaves the footer: ${Math.round(box.top)}-${Math.round(box.bottom)} in ${Math.round(row.top)}-${Math.round(row.bottom)}`);
return faults;
