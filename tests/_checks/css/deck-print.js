// A PDF export keeps the footer row clear under the content of a slide.
await new Promise((resolve) => setTimeout(resolve, 1000));
const faults = [];
const pages = [...document.querySelectorAll(".pdf-page")];
const slide = document.querySelector(".pdf-page > #content");
const padding = parseFloat(getComputedStyle(slide).paddingBottom);
const row = document.querySelector(".pdf-page > .footer.kit-footer").getBoundingClientRect().height;
if (padding < row) faults.push(`a slide keeps ${padding}px for a footer row of ${Math.round(row)}px`);
return faults;
