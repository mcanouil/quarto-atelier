// A PDF export holds all of the title slide on its page, and keeps the footer
// row clear under the content of the other slides.
// Reveal.js builds the print pages some time after the load.
for (let wait = 0; wait < 100 && !document.querySelector(".pdf-page > #content"); wait += 1) {
  await new Promise((resolve) => setTimeout(resolve, 100));
}
await new Promise((resolve) => setTimeout(resolve, 500));
const faults = [];
const pages = [...document.querySelectorAll(".pdf-page")];
const first = pages[0].getBoundingClientRect();
for (const element of pages[0].querySelectorAll(".kit-title-slide :is(h1, .subtitle, .kit-author, .date, .kit-title-rights)")) {
  if (!element.checkVisibility()) continue;
  const box = element.getBoundingClientRect();
  if (box.bottom > first.bottom + 1 || box.top < first.top - 1) faults.push(`cut: ${element.className || element.tagName} ${Math.round(box.bottom - first.top)} of ${Math.round(first.height)}`);
}
const slide = document.querySelector(".pdf-page > #content");
const padding = parseFloat(getComputedStyle(slide).paddingBottom);
const row = document.querySelector(".pdf-page > .footer.kit-footer").getBoundingClientRect().height;
if (padding < row) faults.push(`a slide keeps ${padding}px for a footer row of ${Math.round(row)}px`);
return faults;
