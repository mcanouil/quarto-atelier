// No word of a title or a heading breaks across two lines.
const faults = [];
for (const heading of document.querySelectorAll("h1, h2, h3")) {
  if (!heading.checkVisibility()) continue;
  const walker = document.createTreeWalker(heading, NodeFilter.SHOW_TEXT);
  for (let node = walker.nextNode(); node; node = walker.nextNode()) {
    for (const match of node.textContent.matchAll(/[^\s-]+/g)) {
      const range = document.createRange();
      range.setStart(node, match.index);
      range.setEnd(node, match.index + match[0].length);
      const lines = new Set([...range.getClientRects()].map((rect) => Math.round(rect.top)));
      if (lines.size > 1) faults.push(`broken word: ${match[0]}`);
    }
  }
}
return [...new Set(faults)];
