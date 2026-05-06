// node_modules/min-dash/dist/index.js
var nativeToString = Object.prototype.toString;
function isNumber(obj) {
  return nativeToString.call(obj) === "[object Number]";
}
function assign(target, ...others) {
  return Object.assign(target, ...others);
}

// node_modules/@bpmn-io/align-to-origin/lib/align-to-origin.js
var DEFAULT_OPTIONS = {
  offset: {
    x: 150,
    y: 75
  },
  tolerance: 50,
  alignOnSave: true
};
var HIGHER_PRIORITY = 1250;
function AlignToOrigin(config, injector, eventBus, commandStack, canvas, modeling) {
  function applyDefaults(config2) {
    var c = assign({}, DEFAULT_OPTIONS, config2 || {});
    if (isNumber(c.offset)) {
      c.offset = {
        x: c.offset,
        y: c.offset
      };
    }
    return c;
  }
  config = applyDefaults(config);
  function computeAdjustment(origin, config2) {
    var offset = config2.offset, tolerance = config2.tolerance;
    var adjustment = {};
    ["x", "y"].forEach(function(axis) {
      var delta = -origin[axis] + offset[axis];
      var gridSnapping = injector.get("gridSnapping", false);
      if (gridSnapping) {
        delta = quantize(delta, gridSnapping.getGridSpacing());
      }
      adjustment[axis] = Math.abs(delta) < tolerance ? 0 : delta;
    });
    return adjustment;
  }
  function align() {
    var bounds = canvas.viewbox().inner;
    var elements = canvas.getRootElement().children;
    if (!elements.length) {
      return;
    }
    var delta = computeAdjustment(bounds, config);
    if (delta.x === 0 && delta.y === 0) {
      return;
    }
    commandStack.execute("elements.alignToOrigin", {
      elements,
      delta
    });
  }
  function bindOnSave() {
    var parent = injector.get("_parent", false);
    var localEvents = eventBus;
    var parentEvents = parent && parent._eventBus;
    (parentEvents || localEvents).on("saveXML.start", HIGHER_PRIORITY, align);
    if (parentEvents) {
      localEvents.on("diagram.destroy", function() {
        parentEvents.off("saveXML.start", align);
      });
    }
  }
  function movementCompensator(direction) {
    return function(context) {
      eventBus.once("commandStack.changed", function() {
        var delta = context.delta;
        var scale = canvas.viewbox().scale;
        canvas.scroll({
          dx: direction * delta.x * scale,
          dy: direction * delta.y * scale
        });
      });
    };
  }
  commandStack.register("elements.alignToOrigin", {
    preExecute: function(context) {
      var delta = context.delta, elements = context.elements;
      modeling.moveElements(elements, delta);
    },
    execute: movementCompensator(-1),
    revert: movementCompensator(1)
  });
  if (config.alignOnSave) {
    bindOnSave();
  }
  this.align = align;
  this.computeAdjustment = computeAdjustment;
  this._config = config;
}
AlignToOrigin.$inject = [
  "config.alignToOrigin",
  "injector",
  "eventBus",
  "commandStack",
  "canvas",
  "modeling"
];
function quantize(value, quantum, fn) {
  if (!fn) {
    fn = "round";
  }
  return Math[fn](value / quantum) * quantum;
}

// node_modules/@bpmn-io/align-to-origin/lib/index.js
var lib_default = {
  __init__: ["alignToOrigin"],
  alignToOrigin: ["type", AlignToOrigin]
};

// app/javascript/bpmn_js_rails/entrypoints/align_to_origin.js
var align_to_origin_default = lib_default;
export {
  lib_default as alignToOriginModule,
  align_to_origin_default as default
};
//# sourceMappingURL=/assets/align_to_origin.js.map
