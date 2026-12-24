// At the end of a page "Back to top" covers no link of the footer.
window.scrollTo(0, document.documentElement.scrollHeight);
await new Promise((resolve) => setTimeout(resolve, 800));
const button = document.querySelector("#quarto-back-to-top");
if (!button) return ["no back to top control"];
button.style.display = "inline-block";
const top = button.getBoundingClientRect();
return [...document.querySelectorAll("footer a")].filter((link) => {
  const box = link.getBoundingClientRect();
  return box.right > top.left && box.left < top.right && box.bottom > top.top && box.top < top.bottom;
}).map((link) => `covered: ${link.textContent.trim()}`);
