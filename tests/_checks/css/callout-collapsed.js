// A collapsed callout hugs its title, an open one takes the full width, and
// the caption of a figure is centred.
const faults = [];
const main = document.querySelector("main");
const [closed, open] = document.querySelectorAll("div.callout");
const box = (element) => element.getBoundingClientRect();
// A narrow window leaves the title no room to hug.
if (innerWidth > 600 && box(closed).width > box(main).width * 0.6) faults.push(`closed width ${Math.round(box(closed).width)}`);
const header = closed.querySelector(":scope > .callout-header");
// The frame closes below the title by the margin of the title in its border.
if (box(closed).bottom - box(header).bottom > 10) faults.push(`empty space below the title: ${Math.round(box(closed).bottom - box(header).bottom)}px`);
if (box(open).width < box(main).width * 0.9) faults.push(`open width ${Math.round(box(open).width)}`);
const caption = document.querySelector("figcaption");
if (getComputedStyle(caption).textAlign !== "center") faults.push(`caption ${getComputedStyle(caption).textAlign}`);
// The long title wraps at the same words closed and open.
const long = document.querySelectorAll("div.callout")[2];
const words = () => {
  const node = long.querySelector(".callout-title-container");
  const walker = document.createTreeWalker(node, NodeFilter.SHOW_TEXT);
  const lines = [];
  for (let text = walker.nextNode(); text; text = walker.nextNode()) {
    for (const match of text.textContent.matchAll(/\S+/g)) {
      const range = document.createRange();
      range.setStart(text, match.index);
      range.setEnd(text, match.index + match[0].length);
      lines.push(`${match[0]}@${Math.round(range.getBoundingClientRect().left)}`);
    }
  }
  return lines.join(" ");
};
const shut = words();
long.querySelector(".callout-header").click();
await new Promise((resolve) => setTimeout(resolve, 1200));
if (words() !== shut) faults.push(`title moves: ${shut} -> ${words()}`);
return faults;
