// In forced colours the chalkboard buttons and the diagram nodes still show.
const faults = [];
const luminance = (value) => value.match(/[\d.]+/g).slice(0, 3)
  .map((v) => (value.startsWith("color(") ? Number(v) : v / 255))
  .map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4))
  .reduce((sum, v, i) => sum + v * [0.2126, 0.7152, 0.0722][i], 0);
const contrast = (a, b) => {
  const [x, y] = [luminance(a), luminance(b)];
  return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
};
Reveal.slide(2, 0);
await new Promise((resolve) => setTimeout(resolve, 1500));
const paper = getComputedStyle(document.querySelector(".reveal-viewport")).backgroundColor;
const icons = [...document.querySelectorAll(".slide-chalkboard-buttons .fas")];
if (!icons.length) faults.push("no chalkboard button");
for (const icon of icons) {
  const style = getComputedStyle(icon, "::before");
  if (style.backgroundColor === paper || style.backgroundColor === "rgba(0, 0, 0, 0)") faults.push(`${icon.classList[1]} is ${style.backgroundColor} on ${paper}`);
}
const nodes = [...document.querySelectorAll("#diagram svg .node")];
if (!nodes.length) faults.push("no diagram node");
for (const node of nodes) {
  const shape = getComputedStyle(node.querySelector("rect, polygon, circle, path"));
  const label = node.querySelector("span, text, p");
  const ink = getComputedStyle(label)[label instanceof SVGElement ? "fill" : "color"];
  const ratio = contrast(ink, shape.fill);
  if (ratio < 4.5) faults.push(`node label ${ink} on ${shape.fill}: ${ratio.toFixed(2)}`);
  if (shape.stroke === paper || shape.stroke === "none") faults.push(`node outline ${shape.stroke}`);
}
return faults;
