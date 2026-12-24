// Each link or button that is not part of a line of text is 24 px or more in
// both directions (WCAG 2.5.8).
const faults = [];
for (const element of document.querySelectorAll("a[href], button, summary")) {
  if (!element.checkVisibility({ visibilityProperty: true, opacityProperty: true }) || element.closest(".visually-hidden, .sr-only")) continue;
  const inline = [...(element.parentElement?.childNodes ?? [])].some((node) => node.nodeType === 3 && node.textContent.trim().length > 1);
  if (inline && element.closest("p, li")) continue;
  const box = element.getBoundingClientRect();
  if (box.width === 0 || box.right < 0 || box.left > innerWidth || element.matches(".visually-hidden-focusable, .anchorjs-link")) continue;
  if (box.height < 23.5 || box.width < 23.5) faults.push(`${element.tagName.toLowerCase()}.${element.classList[0]} "${element.textContent.trim().slice(0, 24)}" ${Math.round(box.width)}x${Math.round(box.height)}`);
}
return faults;
