/**
 * atelier - deck probe for the check hooks
 * Visits the slides named in window.DECK_PROBE_SLIDES, after the fonts
 * load, and writes one line per measure into a pre element with the id
 * deck-probe:
 * - "<slide> boxes <n>": the number of line boxes of text and images that the
 *   probe read on the slide.
 * - "<slide> outside x0 y0 x1 y1": a line box of text, or an image, that
 *   passes the edge of the slide by more than one pixel, in slide pixels.
 * - "<slide> colour <name> <ratio> <threshold>": the focus ring of a control,
 *   read with the control focused as a keyboard user focuses it, against the
 *   background around the control, and the ratio it needs (3:1, WCAG 2.2
 *   success criterion 1.4.11). A control with no ring reads 0.
 * - "<slide> slidefocus <style>": the outline style of the slide itself when it
 *   holds the keyboard focus.
 * - "<slide> error <message>": the probe failed on the slide.
 *
 * @license MIT
 * @copyright 2026 Mickaël Canouil
 * @author Mickaël Canouil
 */
(function () {
  "use strict";

  var lines = [];

  function parseColours(text) {
    var found = [];
    var pattern = /rgba?\(([^)]+)\)|color\(srgb ([^)]+)\)/g;
    var match;
    while ((match = pattern.exec(text || "")) !== null) {
      if (match[1] !== undefined) {
        var parts = match[1].split(/[\s,/]+/).filter(Boolean).map(Number);
        found.push([parts[0] / 255, parts[1] / 255, parts[2] / 255, parts.length > 3 ? parts[3] : 1]);
      } else {
        var srgb = match[2].split(/[\s/]+/).filter(Boolean).map(Number);
        found.push([srgb[0], srgb[1], srgb[2], srgb.length > 3 ? srgb[3] : 1]);
      }
    }
    return found;
  }

  function over(top, bottom) {
    var alpha = top[3];
    return [
      top[0] * alpha + bottom[0] * (1 - alpha),
      top[1] * alpha + bottom[1] * (1 - alpha),
      top[2] * alpha + bottom[2] * (1 - alpha),
      1,
    ];
  }

  function luminance(colour) {
    function channel(value) {
      return value <= 0.03928 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
    }
    return 0.2126 * channel(colour[0]) + 0.7152 * channel(colour[1]) + 0.0722 * channel(colour[2]);
  }

  function ratio(a, b) {
    var x = luminance(a);
    var y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
  }

  // Colours of a computed background: the gradient stops, else the colour.
  function paints(style) {
    var stops = style.backgroundImage && style.backgroundImage !== "none" ? parseColours(style.backgroundImage) : [];
    var colour = parseColours(style.backgroundColor)[0];
    if (stops.length > 0) {
      return stops.map(function (stop) { return colour && colour[3] > 0 ? over(stop, over(colour, [1, 1, 1, 1])) : stop; });
    }
    return colour && colour[3] > 0 ? [colour] : [];
  }

  // Opaque colours behind the current slide: its Reveal.js background, where
  // Reveal.js sets the gradient or the colour, or its content layer; else the
  // body.
  function slideBases() {
    var innermost = Reveal.getSlideBackground(Reveal.getCurrentSlide());
    var content = innermost ? innermost.querySelector(":scope > .slide-background-content") : null;
    var found = innermost ? paints(getComputedStyle(innermost)) : [];
    var image = content ? paints(getComputedStyle(content)) : [];
    if (image.length > 0) {
      found = image;
    }
    if (found.length === 0 || found.every(function (c) { return c[3] === 0; })) {
      found = paints(getComputedStyle(document.body));
    }
    return found.map(function (c) { return c[3] < 1 ? over(c, [1, 1, 1, 1]) : c; });
  }

  // The focus ring of an element against the backgrounds between the slide
  // and the element, outermost first. The element's own background is left
  // out, as the outline is drawn outside it.
  function measureRing(slide, name, element) {
    element.focus({ focusVisible: true });
    if (!element.matches(":focus-visible")) {
      lines.push([slide, "error", name + "_not_focus_visible"].join(" "));
      return;
    }
    var style = getComputedStyle(element);
    var backgrounds = slideBases();
    var chain = [];
    for (var node = element.parentElement; node && node !== document.body; node = node.parentElement) {
      chain.unshift(node);
    }
    chain.forEach(function (layer) {
      var own = paints(getComputedStyle(layer));
      if (own.length === 0) { return; }
      var next = [];
      backgrounds.forEach(function (base) { own.forEach(function (paint) { next.push(over(paint, base)); }); });
      backgrounds = next;
    });
    var drawn = style.outlineStyle !== "none" && parseFloat(style.outlineWidth) > 0;
    var rings = drawn ? parseColours(style.outlineColor) : [[0, 0, 0, 0]];
    var lowest = Infinity;
    backgrounds.forEach(function (base) {
      rings.forEach(function (ring) {
        lowest = ring[3] === 0 ? 0 : Math.min(lowest, ratio(ring[3] < 1 ? over(ring, base) : ring, base));
      });
    });
    // With no colour read, the lowest ratio stays at its start and would pass.
    if (!isFinite(lowest)) {
      lines.push([slide, "error", name + "_colour_not_read"].join(" "));
      return;
    }
    lines.push([slide, "colour", name, lowest.toFixed(2), 3].join(" "));
    element.blur();
  }

  // Focus the slide as revealjs-a11y does on a change of slide.
  function measureSlideFocus(slide, section) {
    var tabindex = section.getAttribute("tabindex");
    section.setAttribute("tabindex", "-1");
    section.focus({ focusVisible: true, preventScroll: true });
    if (section.matches(":focus-visible")) {
      lines.push([slide, "slidefocus", getComputedStyle(section).outlineStyle].join(" "));
    } else {
      lines.push([slide, "error", "slide_not_focus_visible"].join(" "));
    }
    section.blur();
    if (tabindex === null) { section.removeAttribute("tabindex"); } else { section.setAttribute("tabindex", tabindex); }
  }

  // Each line box of text and each image of the slide, in slide pixels from
  // the top left corner of the slide area, against the width and height of
  // the slide in the Reveal.js configuration.
  function measureOverflow(slide, section) {
    var scale = Reveal.getScale();
    var origin = document.querySelector(".reveal .slides").getBoundingClientRect();
    var width = Reveal.getConfig().width;
    var height = Reveal.getConfig().height;
    var count = 0;
    // A client rect of text spans the content area of the font, which is
    // taller than the line box when the line height is below the font's own
    // ascent and descent; the half-leading it passes the line box by is cut.
    function check(rect, lineHeight) {
      if (rect.width === 0 || rect.height === 0) { return; }
      count += 1;
      var cut = lineHeight > 0 ? Math.max(0, (rect.height - lineHeight) / 2) : 0;
      var box = [(rect.left - origin.left) / scale, (rect.top + cut - origin.top) / scale,
        (rect.right - origin.left) / scale, (rect.bottom - cut - origin.top) / scale];
      if (box[0] < -1 || box[1] < -1 || box[2] > width + 1 || box[3] > height + 1) {
        lines.push([slide, "outside"].concat(box.map(function (v) { return v.toFixed(1); })).join(" "));
      }
    }
    var walker = document.createTreeWalker(section, NodeFilter.SHOW_TEXT);
    for (var node = walker.nextNode(); node; node = walker.nextNode()) {
      if (!node.textContent.trim() || node.parentElement.closest("svg, .visually-hidden, .sr-only")) { continue; }
      var range = document.createRange();
      range.selectNodeContents(node);
      var lineHeight = parseFloat(getComputedStyle(node.parentElement).lineHeight) * scale;
      Array.prototype.forEach.call(range.getClientRects(), function (rect) { check(rect, lineHeight); });
    }
    section.querySelectorAll("img").forEach(function (image) { check(image.getBoundingClientRect(), 0); });
    lines.push([slide, "boxes", count].join(" "));
  }

  function measureSlide(slide) {
    var section = document.getElementById(slide);
    measureOverflow(slide, section);
    measureSlideFocus(slide, section);
    var controls = [
      ["menu-button-ring", ".reveal .slide-menu-button a"],
      ["slide-number-ring", ".reveal .slide-number a"],
    ];
    controls.forEach(function (control) {
      var element = document.querySelector(control[1]);
      if (element && element.checkVisibility({ visibilityProperty: true })) {
        measureRing(slide, control[0], element);
      }
    });
    section.querySelectorAll("a[href]").forEach(function (link) {
      measureRing(slide, "link-ring", link);
    });
  }

  function measure(slide) {
    try {
      measureSlide(slide);
    } catch (error) {
      lines.push([slide, "error", String(error).replace(/\s+/g, "_")].join(" "));
    }
  }

  function next(slides) {
    if (slides.length === 0) {
      var out = document.createElement("pre");
      out.id = "deck-probe";
      out.textContent = lines.join("\n");
      document.body.appendChild(out);
      return;
    }
    var slide = slides[0];
    var indices = Reveal.getIndices(document.getElementById(slide));
    Reveal.slide(indices.h, indices.v);
    // Scroll view moves to a slide by scrolling, which takes longer than a
    // jump between slides.
    setTimeout(function () {
      measure(slide);
      next(slides.slice(1));
    }, Reveal.isScrollView() ? 1000 : 300);
  }

  function wait() {
    if (window.Reveal && Reveal.isReady()) {
      document.fonts.ready.then(function () { next(window.DECK_PROBE_SLIDES.slice()); });
    } else {
      setTimeout(wait, 50);
    }
  }
  wait();
})();
