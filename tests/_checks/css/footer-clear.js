// At the end of a page "Back to top" covers no link and no text, and the footer
// keeps no empty space for it.
const button = document.querySelector("#quarto-back-to-top");
if (!button) return ["no back to top control"];
const settle = () => new Promise((resolve) => setTimeout(resolve, 400));
const faults = [];

window.scrollTo({ top: document.documentElement.scrollHeight, behavior: "instant" });
await settle();
button.style.display = "inline-block";
const box = button.getBoundingClientRect();
const footer = document.querySelector(".nav-footer");
const style = getComputedStyle(footer);
if (style.paddingBottom !== style.paddingTop) {
  faults.push(`the footer keeps ${style.paddingBottom} under its links and ${style.paddingTop} above them`);
}
for (const item of document.querySelectorAll("footer a, .page-navigation a, main a, main p")) {
  const other = item.getBoundingClientRect();
  if (other.right > box.left && other.left < box.right && other.bottom > box.top && other.top < box.bottom) {
    faults.push(`covered: ${item.textContent.trim().slice(0, 60)}`);
  }
}
const footerBox = footer.getBoundingClientRect();
if (footerBox.bottom > box.top && footerBox.top < box.bottom) faults.push("the button is on the footer");

// The button goes back to its place when the footer leaves the window.
window.scrollTo({ top: 0, behavior: "instant" });
await settle();
button.style.display = "inline-block";
if (footer.getBoundingClientRect().top > window.innerHeight + 100) {
  const back = window.innerHeight - button.getBoundingClientRect().bottom;
  const own = parseFloat(getComputedStyle(button).bottom);
  if (Math.abs(back - own) > 1) faults.push(`the button stays ${back}px from the bottom, not ${own}px`);
}
return faults;
