// In forced colours the chalkboard buttons still show.
const faults = [];
Reveal.slide(1, 0);
await new Promise((resolve) => setTimeout(resolve, 1500));
const paper = getComputedStyle(document.querySelector(".reveal-viewport")).backgroundColor;
const icons = [...document.querySelectorAll(".slide-chalkboard-buttons .fas")];
if (!icons.length) faults.push("no chalkboard button");
for (const icon of icons) {
  const style = getComputedStyle(icon, "::before");
  if (style.backgroundColor === paper || style.backgroundColor === "rgba(0, 0, 0, 0)") faults.push(`${icon.classList[1]} is ${style.backgroundColor} on ${paper}`);
}
return faults;
