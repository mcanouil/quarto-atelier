// The focus ring of the answer toggle is not cut by a box that hides overflow.
const summary = document.querySelector("details.kit-ws-answer > summary");
if (!summary) return ["no answer toggle"];
const style = getComputedStyle(summary);
if (style.outlineStyle === "none") return ["no focus ring"];
const reach = parseFloat(style.outlineWidth) + parseFloat(style.outlineOffset);
const box = summary.getBoundingClientRect();
const faults = [];
for (let node = summary.parentElement; node && node !== document.body; node = node.parentElement) {
  const outer = getComputedStyle(node);
  if (outer.overflow === "visible") continue;
  const clip = node.getBoundingClientRect();
  if (box.left - reach < clip.left - 0.5 || box.top - reach < clip.top - 0.5 || box.right + reach > clip.right + 0.5) {
    faults.push(`ring cut by ${node.tagName.toLowerCase()}.${node.classList[0]}`);
  }
}
return faults;
