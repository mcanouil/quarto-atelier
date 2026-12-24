// The text of a callout is at least 0.8 of the size of the slide text.
const size = (selector) => parseFloat(getComputedStyle(document.querySelector(selector)).fontSize);
const text = size("#content > p");
const callout = size("#content .callout-content p");
return callout >= text * 0.8 ? [] : [`callout ${callout}px, text ${text}px`];
