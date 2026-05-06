// node_modules/bpmn-js/lib/util/ModelUtil.js
function is(element, type) {
  var bo = getBusinessObject(element);
  return bo && typeof bo.$instanceOf === "function" && bo.$instanceOf(type);
}
function getBusinessObject(element) {
  return element && element.businessObject || element;
}

// node_modules/bpmn-js-executable-fix/src/ExecutableFix.js
function fixIsExecutable(eventBus) {
  function fixIfProcess(element) {
    if (element.labelTarget) {
      return;
    }
    var bo = getBusinessObject(element);
    if (is(bo, "bpmn:Participant")) {
      bo = bo.processRef;
    }
    if (is(bo, "bpmn:Process")) {
      bo.isExecutable = !!bo.isExecutable;
    }
  }
  eventBus.on(["shape.added", "root.added"], function(event) {
    fixIfProcess(event.element);
  });
  eventBus.on("elements.changed", function(event) {
    var elements = event.elements;
    elements.forEach(function(element) {
      fixIfProcess(element);
    });
  });
}
fixIsExecutable.$inject = ["eventBus"];

// node_modules/bpmn-js-executable-fix/src/index.js
var src_default = {
  __init__: [
    fixIsExecutable
  ]
};

// node_modules/bpmn-js-executable-fix/index.js
var bpmn_js_executable_fix_default = src_default;

// app/javascript/bpmn_js_rails/entrypoints/executable_fix.js
var executable_fix_default = bpmn_js_executable_fix_default;
export {
  executable_fix_default as default,
  bpmn_js_executable_fix_default as executableFixModule
};
//# sourceMappingURL=/assets/executable_fix.js.map
