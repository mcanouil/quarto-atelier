// A long line of code stays on one line, in a box that scrolls.
const line = document.querySelector("pre code > span[id$='-1']");
const pre = line.closest("pre");
const faults = [];
const height = parseFloat(getComputedStyle(line).lineHeight);
if (line.getBoundingClientRect().height > height * 1.5) faults.push("the long line wraps");
if (![pre, pre.parentElement].some((box) => box.scrollWidth > box.clientWidth + 1 && getComputedStyle(box).overflowX !== "visible")) faults.push("nothing scrolls");
return faults;
