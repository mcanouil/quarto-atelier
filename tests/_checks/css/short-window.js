// In a short window no bar stays fixed over more than half of it (WCAG 1.4.10).
window.scrollTo(0, 600);
await new Promise((resolve) => setTimeout(resolve, 600));
window.scrollTo(0, 400);
await new Promise((resolve) => setTimeout(resolve, 600));
let covered = 0;
for (const element of document.querySelectorAll("body *")) {
  const style = getComputedStyle(element);
  if ((style.position !== "fixed" && style.position !== "sticky") || !element.checkVisibility({ visibilityProperty: true, opacityProperty: true })) continue;
  const box = element.getBoundingClientRect();
  // An empty layer with no paint, such as the click-away layer of a sidebar, hides nothing.
  const bare = !element.textContent.trim() && /, 0\)$/.test(style.backgroundColor) && style.backgroundImage === "none";
  if (bare || box.width < innerWidth / 2) continue;
  covered = Math.max(covered, Math.min(box.bottom, innerHeight) - Math.max(box.top, 0));
}
return covered > innerHeight / 2 ? [`bars cover ${Math.round(covered)} of ${innerHeight} px`] : [];
