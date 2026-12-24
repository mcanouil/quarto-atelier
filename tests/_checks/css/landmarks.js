// Every block of text of an about page sits inside a landmark.
return [...document.querySelectorAll("[class*=quarto-about]")]
  .filter((block) => block.textContent.trim() && !block.closest("main, header, footer, nav, aside, [role=main], [role=region][aria-label]"))
  .map((block) => `outside any landmark: ${block.className}`);
