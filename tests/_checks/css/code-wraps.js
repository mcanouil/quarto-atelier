// A long line of code takes more than one line.
const line = document.querySelector("pre code > span[id$='-1']");
return line.getBoundingClientRect().height > parseFloat(getComputedStyle(line).lineHeight) * 1.5 ? [] : ["the long line does not wrap"];
