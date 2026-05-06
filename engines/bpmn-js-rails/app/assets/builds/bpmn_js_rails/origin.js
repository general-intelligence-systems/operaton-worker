// node_modules/diagram-js-origin/node_modules/tiny-svg/dist/index.esm.js
function ensureImported(element, target) {
  if (element.ownerDocument !== target.ownerDocument) {
    try {
      return target.ownerDocument.importNode(element, true);
    } catch (e) {
    }
  }
  return element;
}
function appendTo(element, target) {
  return target.appendChild(ensureImported(element, target));
}
function append(target, node) {
  appendTo(node, target);
  return target;
}
var LENGTH_ATTR = 2;
var CSS_PROPERTIES = {
  "alignment-baseline": 1,
  "baseline-shift": 1,
  "clip": 1,
  "clip-path": 1,
  "clip-rule": 1,
  "color": 1,
  "color-interpolation": 1,
  "color-interpolation-filters": 1,
  "color-profile": 1,
  "color-rendering": 1,
  "cursor": 1,
  "direction": 1,
  "display": 1,
  "dominant-baseline": 1,
  "enable-background": 1,
  "fill": 1,
  "fill-opacity": 1,
  "fill-rule": 1,
  "filter": 1,
  "flood-color": 1,
  "flood-opacity": 1,
  "font": 1,
  "font-family": 1,
  "font-size": LENGTH_ATTR,
  "font-size-adjust": 1,
  "font-stretch": 1,
  "font-style": 1,
  "font-variant": 1,
  "font-weight": 1,
  "glyph-orientation-horizontal": 1,
  "glyph-orientation-vertical": 1,
  "image-rendering": 1,
  "kerning": 1,
  "letter-spacing": 1,
  "lighting-color": 1,
  "marker": 1,
  "marker-end": 1,
  "marker-mid": 1,
  "marker-start": 1,
  "mask": 1,
  "opacity": 1,
  "overflow": 1,
  "pointer-events": 1,
  "shape-rendering": 1,
  "stop-color": 1,
  "stop-opacity": 1,
  "stroke": 1,
  "stroke-dasharray": 1,
  "stroke-dashoffset": 1,
  "stroke-linecap": 1,
  "stroke-linejoin": 1,
  "stroke-miterlimit": 1,
  "stroke-opacity": 1,
  "stroke-width": LENGTH_ATTR,
  "text-anchor": 1,
  "text-decoration": 1,
  "text-rendering": 1,
  "unicode-bidi": 1,
  "visibility": 1,
  "word-spacing": 1,
  "writing-mode": 1
};
function getAttribute(node, name) {
  if (CSS_PROPERTIES[name]) {
    return node.style[name];
  } else {
    return node.getAttributeNS(null, name);
  }
}
function setAttribute(node, name, value) {
  var hyphenated = name.replace(/([a-z])([A-Z])/g, "$1-$2").toLowerCase();
  var type = CSS_PROPERTIES[hyphenated];
  if (type) {
    if (type === LENGTH_ATTR && typeof value === "number") {
      value = String(value) + "px";
    }
    node.style[hyphenated] = value;
  } else {
    node.setAttributeNS(null, name, value);
  }
}
function setAttributes(node, attrs) {
  var names = Object.keys(attrs), i, name;
  for (i = 0, name; name = names[i]; i++) {
    setAttribute(node, name, attrs[name]);
  }
}
function attr(node, name, value) {
  if (typeof name === "string") {
    if (value !== void 0) {
      setAttribute(node, name, value);
    } else {
      return getAttribute(node, name);
    }
  } else {
    setAttributes(node, name);
  }
  return node;
}
var toString = Object.prototype.toString;
function ClassList(el) {
  if (!el || !el.nodeType) {
    throw new Error("A DOM element reference is required");
  }
  this.el = el;
  this.list = el.classList;
}
ClassList.prototype.add = function(name) {
  this.list.add(name);
  return this;
};
ClassList.prototype.remove = function(name) {
  if ("[object RegExp]" == toString.call(name)) {
    return this.removeMatching(name);
  }
  this.list.remove(name);
  return this;
};
ClassList.prototype.removeMatching = function(re) {
  const arr = this.array();
  for (let i = 0; i < arr.length; i++) {
    if (re.test(arr[i])) {
      this.remove(arr[i]);
    }
  }
  return this;
};
ClassList.prototype.toggle = function(name, force) {
  if ("undefined" !== typeof force) {
    if (force !== this.list.toggle(name, force)) {
      this.list.toggle(name);
    }
  } else {
    this.list.toggle(name);
  }
  return this;
};
ClassList.prototype.array = function() {
  return Array.from(this.list);
};
ClassList.prototype.has = ClassList.prototype.contains = function(name) {
  return this.list.contains(name);
};
var ns = {
  svg: "http://www.w3.org/2000/svg"
};
var SVG_START = '<svg xmlns="' + ns.svg + '"';
function parse(svg) {
  var unwrap = false;
  if (svg.substring(0, 4) === "<svg") {
    if (svg.indexOf(ns.svg) === -1) {
      svg = SVG_START + svg.substring(4);
    }
  } else {
    svg = SVG_START + ">" + svg + "</svg>";
    unwrap = true;
  }
  var parsed = parseDocument(svg);
  if (!unwrap) {
    return parsed;
  }
  var fragment = document.createDocumentFragment();
  var parent = parsed.firstChild;
  while (parent.firstChild) {
    fragment.appendChild(parent.firstChild);
  }
  return fragment;
}
function parseDocument(svg) {
  var parser;
  parser = new DOMParser();
  parser.async = false;
  return parser.parseFromString(svg, "text/xml");
}
function create(name, attrs) {
  var element;
  name = name.trim();
  if (name.charAt(0) === "<") {
    element = parse(name).firstChild;
    element = document.importNode(element, true);
  } else {
    element = document.createElementNS(ns.svg, name);
  }
  if (attrs) {
    attr(element, attrs);
  }
  return element;
}

// node_modules/diagram-js-origin/lib/configure-origin.js
var CROSS_COLOR = "#CCC";
var BORDER_COLOR = "rgba(0,0,0,0.1)";
function ConfigureOrigin(config, canvas) {
  config = config || {};
  var borderColor = config.borderColor || BORDER_COLOR, crossColor = config.crossColor || CROSS_COLOR;
  var w = 30, h = 2, w_half = w / 2, s = -h / 2, lineStart = w_half + 7;
  var parent = canvas.getLayer("djs-origin", -1);
  var g, line, cross, label;
  g = createEl("g", {
    "pointer-events": "none"
  });
  append(parent, g);
  if (config.showBorder !== false) {
    line = createEl("path", {
      "class": cls("border"),
      "d": path([
        "M",
        -lineStart,
        s,
        "H",
        -1e3,
        "M",
        lineStart,
        s,
        "H",
        6e3,
        "M",
        s,
        -lineStart,
        "V",
        -1e3,
        "M",
        s,
        lineStart,
        "V",
        3e3
      ]),
      "fill": "none",
      "stroke": borderColor,
      "stroke-width": h + "px",
      "stroke-dasharray": "6, 6",
      "shape-rendering": "crispedges"
    });
    append(g, line);
  }
  cross = createEl("path", {
    d: path([
      "M",
      -w_half,
      s,
      "H",
      w_half,
      "M",
      s,
      -w_half,
      "V",
      w_half
    ]),
    "class": cls("cross"),
    "fill": "none",
    "stroke": crossColor,
    "stroke-width": h + "px",
    "stroke-linecap": "round"
  });
  append(g, cross);
  label = createEl("text", {
    x: -40,
    y: -10,
    fill: crossColor,
    "class": cls("label")
  });
  label.textContent = "(0, 0)";
  append(g, label);
}
ConfigureOrigin.$inject = [
  "config.origin",
  "canvas"
];
function path(parts) {
  return parts.join(" ");
}
function cls(name) {
  return "djs-origin-" + name;
}
function createEl(type, attrs) {
  var el = create(type);
  attr(el, attrs);
  return el;
}

// node_modules/diagram-js-origin/index.js
var diagram_js_origin_default = {
  __init__: [
    ConfigureOrigin
  ]
};

// app/javascript/bpmn_js_rails/entrypoints/origin.js
var origin_default = diagram_js_origin_default;
export {
  origin_default as default,
  diagram_js_origin_default as diagramOriginModule
};
//# sourceMappingURL=/assets/origin.js.map
