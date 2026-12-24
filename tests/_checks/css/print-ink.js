// Every text of the page reads at 3:1 or more on paper, both ways a reader
// prints it: with no backgrounds, which keeps only those of an element that
// asks for them with `print-color-adjust: exact`, and with every background.
const parse = (value) => {
  const rgb = value.match(/^rgba?\(([^)]+)\)/);
  if (rgb) { const p = rgb[1].split(/[\s,/]+/).filter(Boolean).map(Number); return [p[0] / 255, p[1] / 255, p[2] / 255, p[3] ?? 1]; }
  const srgb = value.match(/^color\(srgb ([^)]+)\)/);
  if (srgb) { const p = srgb[1].split(/[\s/]+/).filter(Boolean).map(Number); return [p[0], p[1], p[2], p[3] ?? 1]; }
  return null;
};
const lum = (c) => [0, 1, 2].map((i) => c[i] <= 0.03928 ? c[i] / 12.92 : ((c[i] + 0.055) / 1.055) ** 2.4)
  .reduce((sum, v, i) => sum + v * [0.2126, 0.7152, 0.0722][i], 0);
const over = (top, bottom) => [...[0, 1, 2].map((i) => top[i] * top[3] + bottom[i] * (1 - top[3])), 1];
const paper = (element, kept) => {
  const layers = [];
  for (let node = element; node; node = node.parentElement) {
    const style = getComputedStyle(node);
    const colour = kept || style.printColorAdjust === "exact" ? parse(style.backgroundColor) : null;
    if (colour && colour[3] > 0) layers.unshift(colour);
  }
  return layers.reduce((under, layer) => over(layer, under), [1, 1, 1, 1]);
};
const contrast = (ink, ground) => {
  const [x, y] = [lum(over(ink, ground)), lum(ground)];
  return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
};
const faults = [];
const seen = (element, text, style) => {
  const colour = parse(element instanceof SVGElement && element.tagName !== "svg" ? style.fill : style.color);
  if (!colour) return;
  for (const kept of [false, true]) {
    const ratio = contrast(colour, paper(element, kept));
    if (ratio < 3) {
      faults.push(`${element.tagName.toLowerCase()}.${String(element.className.baseVal ?? element.className).split(" ")[0]} "${text.slice(0, 30)}" ${ratio.toFixed(2)} backgrounds ${kept ? "kept" : "dropped"}`);
    }
  }
};
for (const element of document.querySelectorAll("body *")) {
  if (!element.checkVisibility({ visibilityProperty: true, opacityProperty: true }) || element.closest(".visually-hidden, .sr-only, .screen-reader-only")) continue;
  const text = [...element.childNodes].filter((n) => n.nodeType === 3).map((n) => n.textContent.trim()).join("");
  if (text) seen(element, text, getComputedStyle(element));
  if (element.matches("input, select, textarea")) seen(element, element.value, getComputedStyle(element));
  for (const pseudo of ["::before", "::after"]) {
    const style = getComputedStyle(element, pseudo);
    const content = style.content.match(/^(?:counter\([^)]*\)|"(.+)")/);
    if (content && style.content !== "none") seen(element, `${pseudo} ${style.content}`, style);
  }
}
return [...new Set(faults)];
