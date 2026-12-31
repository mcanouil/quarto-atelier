// At the end of a page "Back to top" covers no link and no text, and the footer
// keeps no empty space for it.
const button = document.querySelector("#quarto-back-to-top");
if (!button) return ["no back to top control"];
const footer = document.querySelector(".nav-footer");
const faults = [];
const scrollTo = async (top) => {
  window.scrollTo({ top, behavior: "instant" });
  await new Promise((resolve) => setTimeout(resolve, 400));
  button.style.display = "inline-block";
};

await scrollTo(document.documentElement.scrollHeight);
const box = button.getBoundingClientRect();
const style = getComputedStyle(footer);
if (style.paddingBottom !== style.paddingTop) {
  faults.push(`the footer keeps ${style.paddingBottom} under its links and ${style.paddingTop} above them`);
}
for (const item of [footer, ...document.querySelectorAll(".page-navigation a, main a, main p")]) {
  const other = item.getBoundingClientRect();
  if (other.right > box.left && other.left < box.right && other.bottom > box.top && other.top < box.bottom) {
    faults.push(`covered: ${item.textContent.trim().slice(0, 60)}`);
  }
}

await scrollTo(0);
if (footer.getBoundingClientRect().top > window.innerHeight + 100) {
  const back = window.innerHeight - button.getBoundingClientRect().bottom;
  const own = parseFloat(getComputedStyle(button).bottom);
  if (Math.abs(back - own) > 1) faults.push(`the button stays ${back}px from the bottom, not ${own}px`);
}
return faults;
