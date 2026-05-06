// node_modules/min-dash/dist/index.js
var nativeToString = Object.prototype.toString;
var nativeHasOwnProperty = Object.prototype.hasOwnProperty;
function isUndefined(obj) {
  return obj === void 0;
}
function isDefined(obj) {
  return obj !== void 0;
}
function isNil(obj) {
  return obj == null;
}
function isArray(obj) {
  return nativeToString.call(obj) === "[object Array]";
}
function isObject(obj) {
  return nativeToString.call(obj) === "[object Object]";
}
function isNumber(obj) {
  return nativeToString.call(obj) === "[object Number]";
}
function isFunction(obj) {
  const tag = nativeToString.call(obj);
  return tag === "[object Function]" || tag === "[object AsyncFunction]" || tag === "[object GeneratorFunction]" || tag === "[object AsyncGeneratorFunction]" || tag === "[object Proxy]";
}
function has(target, key) {
  return !isNil(target) && nativeHasOwnProperty.call(target, key);
}
function find(collection, matcher) {
  const matchFn = toMatcher(matcher);
  let match;
  forEach(collection, function(val, key) {
    if (matchFn(val, key)) {
      match = val;
      return false;
    }
  });
  return match;
}
function forEach(collection, iterator) {
  let val, result;
  if (isUndefined(collection)) {
    return;
  }
  const convertKey = isArray(collection) ? toNum : identity;
  for (let key in collection) {
    if (has(collection, key)) {
      val = collection[key];
      result = iterator(val, convertKey(key));
      if (result === false) {
        return val;
      }
    }
  }
}
function reduce(collection, iterator, result) {
  forEach(collection, function(value, idx) {
    result = iterator(result, value, idx);
  });
  return result;
}
function every(collection, matcher) {
  return !!reduce(collection, function(matches, val, key) {
    return matches && matcher(val, key);
  }, true);
}
function some(collection, matcher) {
  return !!find(collection, matcher);
}
function matchPattern(pattern) {
  return function(el) {
    return every(pattern, function(val, key) {
      return el[key] === val;
    });
  };
}
function toMatcher(matcher) {
  return isFunction(matcher) ? matcher : (e) => {
    return e === matcher;
  };
}
function identity(arg) {
  return arg;
}
function toNum(arg) {
  return Number(arg);
}

// node_modules/bpmn-js/lib/util/ModelUtil.js
function is(element, type) {
  var bo = getBusinessObject(element);
  return bo && typeof bo.$instanceOf === "function" && bo.$instanceOf(type);
}
function isAny(element, types) {
  return some(types, function(t) {
    return is(element, t);
  });
}
function getBusinessObject(element) {
  return element && element.businessObject || element;
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/CopyPasteBehavior.js
var WILDCARD = "*";
var CopyPasteBehavior = class {
  constructor(eventBus) {
    eventBus.on("moddleCopy.canCopyProperty", (context) => {
      const {
        parent,
        property
      } = context;
      return this.canCopyProperty(property, parent);
    });
  }
  /**
   * Check wether to disallow copying property.
   */
  canCopyProperty(property, parent) {
    if (isObject(property) && !isAllowedInParent(property, parent)) {
      return false;
    }
    if (is(property, "camunda:InputOutput") && !this.canHostInputOutput(parent)) {
      return false;
    }
    if (isAny(property, ["camunda:Connector", "camunda:Field"]) && !this.canHostConnector(parent)) {
      return false;
    }
    if (is(property, "camunda:In") && !this.canHostIn(parent)) {
      return false;
    }
  }
  canHostInputOutput(parent) {
    const connector = getParent(parent, "camunda:Connector");
    if (connector) {
      return true;
    }
    const flowNode = getParent(parent, "bpmn:FlowNode");
    if (!flowNode) {
      return false;
    }
    if (isAny(flowNode, ["bpmn:StartEvent", "bpmn:Gateway", "bpmn:BoundaryEvent"])) {
      return false;
    }
    if (is(flowNode, "bpmn:SubProcess") && flowNode.get("triggeredByEvent")) {
      return false;
    }
    return true;
  }
  canHostConnector(parent) {
    const serviceTaskLike = getParent(parent, "camunda:ServiceTaskLike");
    if (is(serviceTaskLike, "bpmn:MessageEventDefinition")) {
      return getParent(parent, "bpmn:IntermediateThrowEvent") || getParent(parent, "bpmn:EndEvent");
    }
    return true;
  }
  canHostIn(parent) {
    const callActivity = getParent(parent, "bpmn:CallActivity");
    if (callActivity) {
      return true;
    }
    const signalEventDefinition = getParent(parent, "bpmn:SignalEventDefinition");
    if (signalEventDefinition) {
      return getParent(parent, "bpmn:IntermediateThrowEvent") || getParent(parent, "bpmn:EndEvent");
    }
    return true;
  }
};
CopyPasteBehavior.$inject = ["eventBus"];
function getParent(element, type) {
  if (!type) {
    return element.$parent;
  }
  if (is(element, type)) {
    return element;
  }
  if (!element.$parent) {
    return;
  }
  return getParent(element.$parent, type);
}
function isAllowedInParent(property, parent) {
  var descriptor = property.$type && property.$model.getTypeDescriptor(property.$type);
  var allowedIn = descriptor && descriptor.meta && descriptor.meta.allowedIn;
  if (!allowedIn || isWildcard(allowedIn)) {
    return true;
  }
  return some(allowedIn, function(type) {
    return getParent(parent, type);
  });
}
function isWildcard(allowedIn) {
  return allowedIn.includes(WILDCARD);
}

// node_modules/diagram-js/lib/command/CommandInterceptor.js
var DEFAULT_PRIORITY = 1e3;
function CommandInterceptor(eventBus) {
  this._eventBus = eventBus;
}
CommandInterceptor.$inject = ["eventBus"];
function unwrapEvent(fn, that) {
  return function(event) {
    return fn.call(that || null, event.context, event.command, event);
  };
}
CommandInterceptor.prototype.on = function(events, hook, priority, handlerFn, unwrap, that) {
  if (isFunction(hook) || isNumber(hook)) {
    that = unwrap;
    unwrap = handlerFn;
    handlerFn = priority;
    priority = hook;
    hook = null;
  }
  if (isFunction(priority)) {
    that = unwrap;
    unwrap = handlerFn;
    handlerFn = priority;
    priority = DEFAULT_PRIORITY;
  }
  if (isObject(unwrap)) {
    that = unwrap;
    unwrap = false;
  }
  if (!isFunction(handlerFn)) {
    throw new Error("handlerFn must be a function");
  }
  if (!isArray(events)) {
    events = [events];
  }
  var eventBus = this._eventBus;
  forEach(events, function(event) {
    var fullEvent = ["commandStack", event, hook].filter(function(e) {
      return e;
    }).join(".");
    eventBus.on(fullEvent, priority, unwrap ? unwrapEvent(handlerFn, that) : handlerFn, that);
  });
};
CommandInterceptor.prototype.canExecute = createHook("canExecute");
CommandInterceptor.prototype.preExecute = createHook("preExecute");
CommandInterceptor.prototype.preExecuted = createHook("preExecuted");
CommandInterceptor.prototype.execute = createHook("execute");
CommandInterceptor.prototype.executed = createHook("executed");
CommandInterceptor.prototype.postExecute = createHook("postExecute");
CommandInterceptor.prototype.postExecuted = createHook("postExecuted");
CommandInterceptor.prototype.revert = createHook("revert");
CommandInterceptor.prototype.reverted = createHook("reverted");
function createHook(hook) {
  const hookFn = function(events, priority, handlerFn, unwrap, that) {
    if (isFunction(events) || isNumber(events)) {
      that = unwrap;
      unwrap = handlerFn;
      handlerFn = priority;
      priority = events;
      events = null;
    }
    this.on(events, hook, priority, handlerFn, unwrap, that);
  };
  return hookFn;
}

// node_modules/diagram-js/lib/util/Collections.js
function remove(collection, element) {
  if (!collection || !element) {
    return -1;
  }
  var idx = collection.indexOf(element);
  if (idx !== -1) {
    collection.splice(idx, 1);
  }
  return idx;
}
function add(collection, element, idx) {
  if (!collection || !element) {
    return;
  }
  if (typeof idx !== "number") {
    idx = -1;
  }
  var currentIdx = collection.indexOf(element);
  if (currentIdx !== -1) {
    if (currentIdx === idx) {
      return;
    } else {
      if (idx !== -1) {
        collection.splice(currentIdx, 1);
      } else {
        return;
      }
    }
  }
  if (idx !== -1) {
    collection.splice(idx, 0, element);
  } else {
    collection.push(element);
  }
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/CopyPasteRootElementBehavior.js
var LOW_PRIORITY = 500;
var CopyPasteRootElementBehavior = class extends CommandInterceptor {
  constructor(bpmnFactory, bpmnjs, eventBus, moddleCopy) {
    super(eventBus);
    function hasRootElement(rootElement) {
      const definitions = bpmnjs.getDefinitions(), rootElements = definitions.get("rootElements");
      return !!find(rootElements, matchPattern({ id: rootElement.get("id") }));
    }
    this.executed("shape.create", (context) => {
      const { shape } = context;
      const businessObject = getBusinessObject(shape);
      if (!canHaveNestedRootElementReference(businessObject)) {
        return;
      }
      const referencedRootElements = getRootElements(businessObject, getReferencingElement(shape)), rootElements = bpmnjs.getDefinitions().get("rootElements");
      context.addedRootElements = [];
      referencedRootElements.forEach((reference) => {
        const { referencedElement } = reference;
        if (referencedElement && !hasRootElement(referencedElement)) {
          add(rootElements, referencedElement);
          context.addedRootElements.push(referencedElement);
        }
      });
    }, true);
    this.reverted("shape.create", (context) => {
      const { addedRootElements } = context;
      if (!addedRootElements) {
        return;
      }
      const rootElements = bpmnjs.getDefinitions().get("rootElements");
      addedRootElements.forEach((addedRootElement) => {
        remove(rootElements, addedRootElement);
      });
    }, true);
    eventBus.on("copyPaste.copyElement", function(context) {
      const {
        descriptor,
        element
      } = context;
      const businessObject = getBusinessObject(element);
      if (element.labelTarget || !canHaveNestedRootElementReference(businessObject)) {
        return;
      }
      const rootElements = getRootElements(businessObject, getReferencingElement(element));
      if (rootElements) {
        descriptor.referencedRootElements = rootElements;
      }
    });
    eventBus.on("copyPaste.pasteElement", LOW_PRIORITY, (context) => {
      const { descriptor } = context;
      const {
        businessObject,
        referencedRootElements
      } = descriptor;
      if (!referencedRootElements) {
        return;
      }
      referencedRootElements.forEach((reference) => {
        let {
          idx,
          referencedElement
        } = reference;
        if (!referencedElement) {
          return;
        }
        if (!hasRootElement(referencedElement)) {
          referencedElement = moddleCopy.copyElement(
            referencedElement,
            bpmnFactory.create(referencedElement.$type)
          );
        }
        setRootElement(businessObject, referencedElement, idx);
      });
      delete descriptor.referencedRootElements;
    });
  }
};
CopyPasteRootElementBehavior.$inject = [
  "bpmnFactory",
  "bpmnjs",
  "eventBus",
  "moddleCopy"
];
function getReferencingElement(element) {
  if (is(element, "bpmn:ServiceTask")) {
    return "camunda:ErrorEventDefinition";
  }
}
function getRootElementReferencePropertyName(bo) {
  if (is(bo, "camunda:ErrorEventDefinition")) {
    return "errorRef";
  }
}
function canHaveNestedRootElementReference(businessObject) {
  return is(businessObject, "bpmn:ServiceTask") && businessObject.get("type") === "external";
}
function getRootElements(businessObject, extensionElementType) {
  const extensionElements = businessObject.get("extensionElements");
  if (!extensionElements) {
    return [];
  }
  return extensionElements.get("values").filter((element) => is(element, extensionElementType)).reduce((result, element) => {
    const referencedElement = element.get(getRootElementReferencePropertyName(element));
    if (referencedElement) {
      result.push({
        idx: getExtensionElementId(businessObject, element),
        referencedElement
      });
    }
    return result;
  }, []);
}
function setRootElement(businessObject, rootElement, index) {
  const extensionElement = businessObject.get("extensionElements").get("values")[index];
  extensionElement.set(getRootElementReferencePropertyName(extensionElement), rootElement);
}
function getExtensionElementId(businessObject, extensionElement) {
  const extensionElements = businessObject.get("extensionElements");
  if (!extensionElements) {
    return -1;
  }
  return extensionElements.get("values").indexOf(extensionElement);
}

// node_modules/camunda-bpmn-js-behaviors/lib/util/ExtensionElementsUtil.js
function getExtensionElementsList(element, type = void 0) {
  const businessObject = getBusinessObject(element), extensionElements = businessObject.get("extensionElements");
  if (!extensionElements) {
    return [];
  }
  const values = extensionElements.get("values");
  if (!values || !values.length) {
    return [];
  }
  if (type) {
    return values.filter((value) => is(value, type));
  }
  return values;
}
function removeExtensionElements(element, businessObject, extensionElementsToRemove, commandStack) {
  if (!isArray(extensionElementsToRemove)) {
    extensionElementsToRemove = [extensionElementsToRemove];
  }
  const extensionElements = businessObject.get("extensionElements"), values = extensionElements.get("values").filter((value) => !extensionElementsToRemove.includes(value));
  commandStack.execute("element.updateModdleProperties", {
    element,
    moddleElement: extensionElements,
    properties: {
      values
    }
  });
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/DeleteErrorEventDefinitionBehavior.js
var HIGH_PRIORITY = 5e3;
var DeleteErrorEventDefinitionBehavior = class extends CommandInterceptor {
  constructor(commandStack, eventBus) {
    super(eventBus);
    this.postExecute([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], HIGH_PRIORITY, function(context) {
      const {
        element,
        moddleElement,
        properties
      } = context;
      const businessObject = moddleElement || getBusinessObject(element);
      if (is(element, "camunda:ExternalCapable") && is(businessObject, "camunda:ExternalCapable") && properties["camunda:type"] !== "external") {
        const errorEventDefinitions = getExtensionElementsList(businessObject, "camunda:ErrorEventDefinition");
        if (errorEventDefinitions.length) {
          removeExtensionElements(element, businessObject, errorEventDefinitions, commandStack);
        }
      }
    }, true);
  }
};
DeleteErrorEventDefinitionBehavior.$inject = [
  "commandStack",
  "eventBus"
];

// node_modules/camunda-bpmn-js-behaviors/lib/shared/DeleteParticipantBehaviour.js
var LOW_PRIORITY2 = 250;
var DeleteParticipantBehaviour = class extends CommandInterceptor {
  constructor(eventBus, canvas, modeling) {
    super(eventBus);
    this.postExecuted("shape.delete", LOW_PRIORITY2, function(context) {
      const {
        collaborationRoot,
        shape
      } = context;
      const newRoot = canvas.getRootElement();
      if (is(shape, "bpmn:Participant") && collaborationRoot && !collaborationRoot.businessObject.get("participants").length && is(newRoot, "bpmn:Process")) {
        const oldProcessBusinessObject = shape.businessObject.get("processRef");
        if (!oldProcessBusinessObject) {
          return;
        }
        modeling.updateProperties(newRoot, { isExecutable: oldProcessBusinessObject.get("isExecutable") });
      }
    }, true);
  }
};
DeleteParticipantBehaviour.$inject = [
  "eventBus",
  "canvas",
  "modeling"
];

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/DeleteRetryTimeCycleBehavior.js
var HIGH_PRIORITY2 = 5e3;
var DeleteRetryTimeCycleBehavior = class extends CommandInterceptor {
  constructor(commandStack, eventBus) {
    super(eventBus);
    this.postExecute([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], HIGH_PRIORITY2, function(context) {
      const {
        element,
        moddleElement,
        properties = {}
      } = context;
      const asyncAfter = properties["camunda:asyncAfter"], asyncBefore = properties["camunda:asyncBefore"];
      const businessObject = moddleElement || getBusinessObject(element);
      const failedJobRetryTimeCycle = getFailedJobRetryTimeCycle(element);
      if (!is(element, "camunda:AsyncCapable") || !is(businessObject, "camunda:AsyncCapable") || asyncAfter !== false && asyncBefore !== false || !failedJobRetryTimeCycle || getTimerEventDefinition(element) || isAsyncBefore(businessObject) || isAsyncAfter(businessObject)) {
        return;
      }
      removeExtensionElements(element, businessObject, failedJobRetryTimeCycle, commandStack);
    }, true);
  }
};
DeleteRetryTimeCycleBehavior.$inject = [
  "commandStack",
  "eventBus"
];
function isAsyncBefore(businessObject) {
  return !!(businessObject.get("camunda:asyncBefore") || businessObject.get("camunda:async"));
}
function isAsyncAfter(businessObject) {
  return !!businessObject.get("camunda:asyncAfter");
}
function getFailedJobRetryTimeCycle(element) {
  return getExtensionElementsList(element, "camunda:FailedJobRetryTimeCycle")[0];
}
function getTimerEventDefinition(element) {
  return getEventDefinition(element, "bpmn:TimerEventDefinition");
}
function getEventDefinition(element, type) {
  const businessObject = getBusinessObject(element);
  const eventDefinitions = businessObject.get("eventDefinitions");
  if (!eventDefinitions || !eventDefinitions.length) {
    return;
  }
  return eventDefinitions.find((eventDefinition) => {
    return is(eventDefinition, type);
  });
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/OrderExtensionElementsBehavior.js
var LOW_PRIORITY3 = 250;
var OrderExtensionElementsBehavior = class extends CommandInterceptor {
  constructor(eventBus, modeling) {
    super(eventBus);
    this._modeling = modeling;
    this.postExecuted([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], LOW_PRIORITY3, (context) => {
      const element = context.shape || context.newShape || context.element;
      if (is(element, "bpmn:CallActivity")) {
        this.orderCallActivityExtensionElements(element);
      }
    }, true);
  }
  orderCallActivityExtensionElements(element) {
    const extensionElements = element.businessObject.get("extensionElements");
    if (!extensionElements) {
      return;
    }
    const { input, output, rest } = getExtensionElementsList(element).reduce((acc, element2) => {
      if (is(element2, "camunda:In")) {
        acc.input.push(element2);
      } else if (is(element2, "camunda:Out")) {
        acc.output.push(element2);
      } else {
        acc.rest.push(element2);
      }
      return acc;
    }, { input: [], output: [], rest: [] });
    shiftVariablesToFront(input);
    shiftVariablesToFront(output);
    const values = [
      ...input,
      ...output,
      ...rest
    ];
    const oldValues = extensionElements.get("values");
    if (JSON.stringify(oldValues) === JSON.stringify(values)) {
      return;
    }
    this._modeling.updateModdleProperties(
      element,
      extensionElements,
      { values }
    );
  }
};
OrderExtensionElementsBehavior.$inject = [
  "eventBus",
  "modeling"
];
function shiftVariablesToFront(array) {
  const variablesIndex = array.findIndex((item) => !!item.variables);
  if (variablesIndex > 0) {
    const variablesItem = array.splice(variablesIndex, 1)[0];
    array.unshift(variablesItem);
  }
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/RemoveInitiatorBehaviour.js
var RemoveInitiatorBehaviour = class extends CommandInterceptor {
  constructor(eventBus, modeling) {
    super(eventBus);
    this.postExecuted(["shape.create", "shape.move"], (context) => {
      const {
        shape,
        parent,
        newParent = parent
      } = context;
      const businessObject = getBusinessObject(shape);
      if (is(shape, "bpmn:StartEvent") && isDefined(businessObject.get("camunda:initiator"))) {
        if (is(newParent || parent, "bpmn:SubProcess")) {
          modeling.updateProperties(shape, { "camunda:initiator": void 0 });
        }
      }
    }, true);
  }
};
RemoveInitiatorBehaviour.$inject = [
  "eventBus",
  "modeling"
];

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/RemoveVariableEventBehaviour.js
var RemoveVariableEventBehaviour = class extends CommandInterceptor {
  constructor(bpmnFactory, eventBus, moddleCopy, modeling) {
    super(eventBus);
    this.postExecuted(["shape.create", "shape.move"], (context) => {
      const {
        parent,
        newParent = parent,
        shape
      } = context;
      const newParentBusinessObject = getBusinessObject(newParent), shapeBusinessObject = getBusinessObject(shape);
      if (is(shape, "bpmn:StartEvent")) {
        if (!(is(newParent, "bpmn:SubProcess") && newParentBusinessObject.get("triggeredByEvent"))) {
          const eventDefinitions = shapeBusinessObject.get("eventDefinitions").slice();
          const update = eventDefinitions.reduce((update2, eventDefinition, index) => {
            if (!is(eventDefinition, "bpmn:ConditionalEventDefinition")) {
              return;
            }
            if (eventDefinition.get("camunda:variableEvents")) {
              const conditionalEventDefinition = bpmnFactory.create("bpmn:ConditionalEventDefinition");
              moddleCopy.copyElement(eventDefinition, conditionalEventDefinition);
              conditionalEventDefinition.$parent = eventDefinition.$parent;
              conditionalEventDefinition.variableEvents = void 0;
              eventDefinitions[index] = conditionalEventDefinition;
              return true;
            }
            return update2;
          }, false);
          if (update) {
            modeling.updateProperties(shape, {
              eventDefinitions
            });
          }
        }
      }
    }, true);
  }
};
RemoveVariableEventBehaviour.$inject = [
  "bpmnFactory",
  "eventBus",
  "moddleCopy",
  "modeling"
];

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/UpdateCamundaExclusiveBehavior.js
var HIGH_PRIORITY3 = 5e3;
var UpdateCamundaExclusiveBehavior = class extends CommandInterceptor {
  constructor(eventBus) {
    super(eventBus);
    this.preExecute([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], HIGH_PRIORITY3, function(context) {
      const {
        element,
        moddleElement,
        properties = {}
      } = context;
      const businessObject = moddleElement || getBusinessObject(element);
      const asyncAfter = properties["camunda:asyncAfter"], asyncBefore = properties["camunda:asyncBefore"];
      if (!is(element, "camunda:AsyncCapable") || !is(businessObject, "camunda:AsyncCapable") || asyncAfter !== false && asyncBefore !== false || isExclusive(businessObject) || isAsyncAfter2(businessObject) && asyncAfter !== false || isAsyncBefore2(businessObject) && asyncBefore !== false || (asyncAfter === true || asyncBefore === true)) {
        return;
      }
      properties["camunda:exclusive"] = true;
    }, true);
  }
};
UpdateCamundaExclusiveBehavior.$inject = [
  "eventBus"
];
function isAsyncBefore2(businessObject) {
  return !!(businessObject.get("camunda:asyncBefore") || businessObject.get("camunda:async"));
}
function isAsyncAfter2(businessObject) {
  return !!businessObject.get("camunda:asyncAfter");
}
function isExclusive(businessObject) {
  return !!businessObject.get("camunda:exclusive");
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/util/InputOutputUtil.js
function getInputParameters(inputOutput) {
  return inputOutput.get("inputParameters");
}
function getOutputParameters(inputOutput) {
  return inputOutput.get("outputParameters");
}
function isInputOutputEmpty(inputOutput) {
  const inputParameters = getInputParameters(inputOutput);
  const outputParameters = getOutputParameters(inputOutput);
  return !inputParameters.length && !outputParameters.length;
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/UpdateInputOutputBehavior.js
var LOW_PRIORITY4 = 250;
var UpdateInputOutputBehavior = class extends CommandInterceptor {
  constructor(commandStack, eventBus) {
    super(eventBus);
    this.postExecuted("element.updateModdleProperties", LOW_PRIORITY4, function(context) {
      const {
        element,
        moddleElement
      } = context;
      if (!is(moddleElement, "camunda:InputOutput")) {
        return;
      }
      if (isInputOutputEmpty(moddleElement)) {
        removeExtensionElements(element, getBusinessObject(element), moddleElement, commandStack);
      }
    }, true);
  }
};
UpdateInputOutputBehavior.$inject = [
  "commandStack",
  "eventBus"
];

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/UpdateResultVariableBehavior.js
var HIGH_PRIORITY4 = 5e3;
var UpdateResultVariableBehavior = class extends CommandInterceptor {
  constructor(eventBus) {
    super(eventBus);
    this.preExecute([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], HIGH_PRIORITY4, function(context) {
      const {
        element,
        moddleElement,
        properties
      } = context;
      const businessObject = moddleElement || getBusinessObject(element);
      if (is(element, "camunda:DmnCapable") && is(businessObject, "camunda:DmnCapable") && has(properties, "camunda:resultVariable") && isEmpty(properties["camunda:resultVariable"])) {
        properties["camunda:mapDecisionResult"] = void 0;
      }
    }, true);
  }
};
UpdateResultVariableBehavior.$inject = [
  "eventBus"
];
function isEmpty(value) {
  return value == void 0 || value === "";
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/UserTaskFormsBehavior.js
var UserTaskFormsBehavior = class extends CommandInterceptor {
  constructor(eventBus) {
    super(eventBus);
    this.preExecute([
      "element.updateProperties",
      "element.updateModdleProperties"
    ], function(context) {
      const {
        element,
        moddleElement,
        properties
      } = context;
      const businessObject = moddleElement || getBusinessObject(element);
      if (has(properties, "camunda:formKey")) {
        Object.assign(properties, {
          "camunda:formRef": void 0,
          "camunda:formRefBinding": void 0,
          "camunda:formRefVersion": void 0
        });
      } else if (has(properties, "camunda:formRef")) {
        Object.assign(properties, {
          "camunda:formKey": void 0
        });
        if (isUndefined(properties["camunda:formRef"])) {
          Object.assign(properties, {
            "camunda:formRefBinding": void 0,
            "camunda:formRefVersion": void 0
          });
        }
        if (!has(properties, "camunda:formRefBinding") && isUndefined(businessObject.get("camunda:formRefBinding"))) {
          Object.assign(properties, {
            "camunda:formRefBinding": "latest"
          });
        }
      }
      if (has(properties, "camunda:formRefBinding") && properties["camunda:formRefBinding"] !== "version") {
        Object.assign(properties, {
          "camunda:formRefVersion": void 0
        });
      }
    }, true);
  }
};
UserTaskFormsBehavior.$inject = ["eventBus"];

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/UserTaskGeneratedFormsBehavior.js
var UserTaskFormsBehavior2 = class extends CommandInterceptor {
  constructor(eventBus, modeling) {
    super(eventBus);
    this.preExecute("element.updateModdleProperties", function(context) {
      const {
        moddleElement,
        properties
      } = context;
      if (!is(moddleElement, "camunda:FormField")) {
        return;
      }
      if ("type" in properties && properties["type"] !== "enum" || "camunda:type" in properties && properties["camunda:type"] !== "enum") {
        properties["camunda:values"] = void 0;
      }
    }, true);
    this.preExecute("element.updateModdleProperties", function(context) {
      const {
        element,
        moddleElement,
        properties
      } = context;
      if (!is(moddleElement, "camunda:FormField") || !has(properties, "id") && !has(properties, "camunda:id")) {
        return;
      }
      const formData = getFormData(element);
      const businessKey = formData.get("camunda:businessKey");
      if (!businessKey) {
        return;
      }
      if (isBusinessKey(moddleElement, formData)) {
        modeling.updateModdleProperties(element, formData, {
          "camunda:businessKey": has(properties, "id") ? properties.id : properties["camunda:id"]
        });
      }
    }, true);
    this.postExecute("element.updateModdleProperties", function(context) {
      const {
        element,
        moddleElement,
        properties
      } = context;
      if (!is(moddleElement, "camunda:FormData") || !has(properties, "fields")) {
        return;
      }
      const businessKey = moddleElement.get("camunda:businessKey");
      if (!businessKey) {
        return;
      }
      const fieldWithBusinessKey = moddleElement.get("fields").find((field) => {
        return field.get("camunda:id") === businessKey;
      });
      if (!fieldWithBusinessKey) {
        modeling.updateModdleProperties(element, moddleElement, {
          "camunda:businessKey": void 0
        });
      }
    }, true);
  }
};
UserTaskFormsBehavior2.$inject = ["eventBus", "modeling"];
function isBusinessKey(formField, formData) {
  return formField.get("camunda:id") === formData.get("camunda:businessKey");
}
function getFormData(element) {
  const businessObject = getBusinessObject(element), extensionElements = businessObject.get("extensionElements");
  if (!extensionElements) {
    return;
  }
  const values = extensionElements.get("values");
  return values.find((value) => {
    return is(value, "camunda:FormData");
  });
}

// node_modules/camunda-bpmn-js-behaviors/lib/camunda-platform/index.js
var camunda_platform_default = {
  __init__: [
    "copyPasteBehavior",
    "copyPasteRootElementBehavior",
    "deleteErrorEventDefinitionBehavior",
    "deleteParticipantBehaviour",
    "deleteRetryTimeCycleBehavior",
    "orderExtensionElementsBehavior",
    "removeInitiatorBehaviour",
    "removeVariableEventBehaviour",
    "updateCamundaExclusiveBehavior",
    "updateResultVariableBehavior",
    "updateInputOutputBehavior",
    "userTaskFormsBehavior",
    "userTaskGeneratedFormsBehavior"
  ],
  copyPasteBehavior: ["type", CopyPasteBehavior],
  copyPasteRootElementBehavior: ["type", CopyPasteRootElementBehavior],
  deleteErrorEventDefinitionBehavior: ["type", DeleteErrorEventDefinitionBehavior],
  deleteParticipantBehaviour: ["type", DeleteParticipantBehaviour],
  deleteRetryTimeCycleBehavior: ["type", DeleteRetryTimeCycleBehavior],
  orderExtensionElementsBehavior: ["type", OrderExtensionElementsBehavior],
  removeInitiatorBehaviour: ["type", RemoveInitiatorBehaviour],
  removeVariableEventBehaviour: ["type", RemoveVariableEventBehaviour],
  updateCamundaExclusiveBehavior: ["type", UpdateCamundaExclusiveBehavior],
  updateResultVariableBehavior: ["type", UpdateResultVariableBehavior],
  updateInputOutputBehavior: ["type", UpdateInputOutputBehavior],
  userTaskFormsBehavior: ["type", UserTaskFormsBehavior],
  userTaskGeneratedFormsBehavior: ["type", UserTaskFormsBehavior2]
};

// app/javascript/bpmn_js_rails/entrypoints/camunda_behaviors.js
var camunda_behaviors_default = camunda_platform_default;
export {
  camunda_platform_default as behaviorsModule,
  camunda_behaviors_default as default
};
//# sourceMappingURL=/assets/camunda_behaviors.js.map
