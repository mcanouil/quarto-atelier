// In forced colours the current contents entry has an outline, and a read
// entry looks unlike an unread one.
const faults = [];
const toc = document.querySelector("#TOC");
const links = [...toc.querySelectorAll("a.nav-link")];
window.scrollTo(0, document.documentElement.scrollHeight);
await new Promise((resolve) => setTimeout(resolve, 800));
const active = toc.querySelector("a.nav-link.active");
if (!active || getComputedStyle(active).outlineStyle === "none") faults.push("the current entry has no outline");
if (!toc.classList.contains("atelier-toc-dots")) return [...faults, "no progress dots"];
const read = links.find((link) => link.classList.contains("atelier-read") && link !== active);
const unread = links[1];
if (!read) return [...faults, `no read entry: ${links.map((link) => link.className).join(", ")}`];
window.scrollTo(0, 0);
unread.classList.remove("atelier-read", "active");
const look = (link) => { const style = getComputedStyle(link, "::before"); return `${style.backgroundColor} ${style.borderColor} ${style.borderStyle} ${style.borderWidth}`; };
read.classList.remove("active");
if (look(read) === look(unread)) faults.push(`read and unread dots look the same: ${look(read)}`);
return faults;
