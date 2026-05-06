// node_modules/bpmn-js-create-append-anything/dist/index.es.js
var nativeToString$2 = Object.prototype.toString;
var nativeHasOwnProperty$2 = Object.prototype.hasOwnProperty;
function isUndefined$2(obj) {
  return obj === void 0;
}
function isNil$2(obj) {
  return obj == null;
}
function isArray$2(obj) {
  return nativeToString$2.call(obj) === "[object Array]";
}
function isFunction$2(obj) {
  const tag = nativeToString$2.call(obj);
  return tag === "[object Function]" || tag === "[object AsyncFunction]" || tag === "[object GeneratorFunction]" || tag === "[object AsyncGeneratorFunction]" || tag === "[object Proxy]";
}
function has$2(target, key) {
  return !isNil$2(target) && nativeHasOwnProperty$2.call(target, key);
}
function find$1(collection, matcher) {
  const matchFn = toMatcher$1(matcher);
  let match;
  forEach$2(collection, function(val, key) {
    if (matchFn(val, key)) {
      match = val;
      return false;
    }
  });
  return match;
}
function forEach$2(collection, iterator) {
  let val, result;
  if (isUndefined$2(collection)) {
    return;
  }
  const convertKey = isArray$2(collection) ? toNum$2 : identity$2;
  for (let key in collection) {
    if (has$2(collection, key)) {
      val = collection[key];
      result = iterator(val, convertKey(key));
      if (result === false) {
        return val;
      }
    }
  }
}
function toMatcher$1(matcher) {
  return isFunction$2(matcher) ? matcher : (e2) => {
    return e2 === matcher;
  };
}
function identity$2(arg) {
  return arg;
}
function toNum$2(arg) {
  return Number(arg);
}
function assign(target, ...others) {
  return Object.assign(target, ...others);
}
var EVENT_GROUP = {
  id: "events",
  name: "Events"
};
var TASK_GROUP = {
  id: "tasks",
  name: "Tasks"
};
var DATA_GROUP = {
  id: "data",
  name: "Data"
};
var PARTICIPANT_GROUP = {
  id: "participants",
  name: "Participants"
};
var SUBPROCESS_GROUP = {
  id: "subprocess",
  name: "Sub-processes"
};
var GATEWAY_GROUP = {
  id: "gateways",
  name: "Gateways"
};
var NONE_EVENTS = [
  {
    label: "Start event",
    actionName: "none-start-event",
    className: "bpmn-icon-start-event-none",
    target: {
      type: "bpmn:StartEvent"
    }
  },
  {
    label: "Intermediate throw event",
    actionName: "none-intermediate-throwing",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:IntermediateThrowEvent"
    }
  },
  {
    label: "Boundary event",
    actionName: "none-boundary-event",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:BoundaryEvent"
    }
  },
  {
    label: "End event",
    actionName: "none-end-event",
    className: "bpmn-icon-end-event-none",
    target: {
      type: "bpmn:EndEvent"
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP }));
var TYPED_START_EVENTS = [
  {
    label: "Message start event",
    actionName: "message-start",
    className: "bpmn-icon-start-event-message",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Timer start event",
    actionName: "timer-start",
    className: "bpmn-icon-start-event-timer",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition"
    }
  },
  {
    label: "Conditional start event",
    actionName: "conditional-start",
    className: "bpmn-icon-start-event-condition",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition"
    }
  },
  {
    label: "Signal start event",
    actionName: "signal-start",
    className: "bpmn-icon-start-event-signal",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP }));
var TYPED_NON_INTERRUPTING_START_EVENTS = [
  {
    label: "Message start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-message-start",
    className: "bpmn-icon-start-event-non-interrupting-message",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Timer start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-timer-start",
    className: "bpmn-icon-start-event-non-interrupting-timer",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Conditional start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-conditional-start",
    className: "bpmn-icon-start-event-non-interrupting-condition",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Signal start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-signal-start",
    className: "bpmn-icon-start-event-non-interrupting-signal",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Escalation start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-escalation-start",
    className: "bpmn-icon-start-event-non-interrupting-escalation",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      isInterrupting: false
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP, rank: -1 }));
var TYPED_INTERMEDIATE_EVENT = [
  {
    label: "Message intermediate catch event",
    actionName: "message-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-message",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Message intermediate throw event",
    actionName: "message-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-message",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Timer intermediate catch event",
    actionName: "timer-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-timer",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition"
    }
  },
  {
    label: "Escalation intermediate throw event",
    actionName: "escalation-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-escalation",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition"
    }
  },
  {
    label: "Conditional intermediate catch event",
    actionName: "conditional-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-condition",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition"
    }
  },
  {
    label: "Link intermediate catch event",
    actionName: "link-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-link",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:LinkEventDefinition",
      eventDefinitionAttrs: {
        name: ""
      }
    }
  },
  {
    label: "Link intermediate throw event",
    actionName: "link-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-link",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:LinkEventDefinition",
      eventDefinitionAttrs: {
        name: ""
      }
    }
  },
  {
    label: "Compensation intermediate throw event",
    actionName: "compensation-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-compensation",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition"
    }
  },
  {
    label: "Signal intermediate catch event",
    actionName: "signal-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-signal",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  },
  {
    label: "Signal intermediate throw event",
    actionName: "signal-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-signal",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP }));
var TYPED_BOUNDARY_EVENT = [
  {
    label: "Message boundary event",
    actionName: "message-boundary",
    className: "bpmn-icon-intermediate-event-catch-message",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Timer boundary event",
    actionName: "timer-boundary",
    className: "bpmn-icon-intermediate-event-catch-timer",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition"
    }
  },
  {
    label: "Escalation boundary event",
    actionName: "escalation-boundary",
    className: "bpmn-icon-intermediate-event-catch-escalation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition"
    }
  },
  {
    label: "Conditional boundary event",
    actionName: "conditional-boundary",
    className: "bpmn-icon-intermediate-event-catch-condition",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition"
    }
  },
  {
    label: "Error boundary event",
    actionName: "error-boundary",
    className: "bpmn-icon-intermediate-event-catch-error",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ErrorEventDefinition"
    }
  },
  {
    label: "Cancel boundary event",
    actionName: "cancel-boundary",
    className: "bpmn-icon-intermediate-event-catch-cancel",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:CancelEventDefinition"
    }
  },
  {
    label: "Signal boundary event",
    actionName: "signal-boundary",
    className: "bpmn-icon-intermediate-event-catch-signal",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  },
  {
    label: "Compensation boundary event",
    actionName: "compensation-boundary",
    className: "bpmn-icon-intermediate-event-catch-compensation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition"
    }
  },
  {
    label: "Message boundary event (non-interrupting)",
    actionName: "non-interrupting-message-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-message",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Timer boundary event (non-interrupting)",
    actionName: "non-interrupting-timer-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-timer",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Escalation boundary event (non-interrupting)",
    actionName: "non-interrupting-escalation-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-escalation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Conditional boundary event (non-interrupting)",
    actionName: "non-interrupting-conditional-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-condition",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Signal boundary event (non-interrupting)",
    actionName: "non-interrupting-signal-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-signal",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      cancelActivity: false
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP }));
var TYPED_END_EVENT = [
  {
    label: "Message end event",
    actionName: "message-end",
    className: "bpmn-icon-end-event-message",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Escalation end event",
    actionName: "escalation-end",
    className: "bpmn-icon-end-event-escalation",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition"
    }
  },
  {
    label: "Error end event",
    actionName: "error-end",
    className: "bpmn-icon-end-event-error",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:ErrorEventDefinition"
    }
  },
  {
    label: "Cancel end event",
    actionName: "cancel-end",
    className: "bpmn-icon-end-event-cancel",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:CancelEventDefinition"
    }
  },
  {
    label: "Compensation end event",
    actionName: "compensation-end",
    className: "bpmn-icon-end-event-compensation",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition"
    }
  },
  {
    label: "Signal end event",
    actionName: "signal-end",
    className: "bpmn-icon-end-event-signal",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  },
  {
    label: "Terminate end event",
    actionName: "terminate-end",
    className: "bpmn-icon-end-event-terminate",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:TerminateEventDefinition"
    }
  }
].map((option) => ({ ...option, group: EVENT_GROUP }));
var GATEWAY$1 = [
  {
    label: "Exclusive gateway",
    actionName: "exclusive-gateway",
    className: "bpmn-icon-gateway-xor",
    target: {
      type: "bpmn:ExclusiveGateway"
    }
  },
  {
    label: "Parallel gateway",
    actionName: "parallel-gateway",
    className: "bpmn-icon-gateway-parallel",
    target: {
      type: "bpmn:ParallelGateway"
    }
  },
  {
    label: "Inclusive gateway",
    search: "or",
    actionName: "inclusive-gateway",
    className: "bpmn-icon-gateway-or",
    target: {
      type: "bpmn:InclusiveGateway"
    },
    rank: -1
  },
  {
    label: "Complex gateway",
    actionName: "complex-gateway",
    className: "bpmn-icon-gateway-complex",
    target: {
      type: "bpmn:ComplexGateway"
    },
    rank: -1
  },
  {
    label: "Event-based gateway",
    actionName: "event-based-gateway",
    className: "bpmn-icon-gateway-eventbased",
    target: {
      type: "bpmn:EventBasedGateway",
      instantiate: false,
      eventGatewayType: "Exclusive"
    }
  }
].map((option) => ({ ...option, group: GATEWAY_GROUP }));
var SUBPROCESS = [
  {
    label: "Call activity",
    actionName: "call-activity",
    className: "bpmn-icon-call-activity",
    target: {
      type: "bpmn:CallActivity"
    }
  },
  {
    label: "Transaction",
    actionName: "transaction",
    className: "bpmn-icon-transaction",
    target: {
      type: "bpmn:Transaction",
      isExpanded: true
    }
  },
  {
    label: "Event sub-process",
    search: "subprocess",
    actionName: "event-subprocess",
    className: "bpmn-icon-event-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      triggeredByEvent: true,
      isExpanded: true
    }
  },
  {
    label: "Sub-process (collapsed)",
    search: "subprocess",
    actionName: "collapsed-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: false
    }
  },
  {
    label: "Sub-process (expanded)",
    search: "subprocess",
    actionName: "expanded-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: true
    }
  },
  {
    label: "Ad-hoc sub-process (collapsed)",
    search: "adhoc subprocess",
    actionName: "collapsed-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: false
    }
  },
  {
    label: "Ad-hoc sub-process (expanded)",
    search: "adhoc subprocess",
    actionName: "expanded-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: true
    }
  }
].map((option) => ({ ...option, group: SUBPROCESS_GROUP }));
var TASK$1 = [
  {
    label: "Task",
    actionName: "task",
    className: "bpmn-icon-task",
    target: {
      type: "bpmn:Task"
    }
  },
  {
    label: "User task",
    actionName: "user-task",
    className: "bpmn-icon-user",
    target: {
      type: "bpmn:UserTask"
    }
  },
  {
    label: "Service task",
    actionName: "service-task",
    className: "bpmn-icon-service",
    target: {
      type: "bpmn:ServiceTask"
    }
  },
  {
    label: "Send task",
    actionName: "send-task",
    className: "bpmn-icon-send",
    target: {
      type: "bpmn:SendTask"
    },
    rank: -1
  },
  {
    label: "Receive task",
    actionName: "receive-task",
    className: "bpmn-icon-receive",
    target: {
      type: "bpmn:ReceiveTask"
    },
    rank: -1
  },
  {
    label: "Manual task",
    actionName: "manual-task",
    className: "bpmn-icon-manual",
    target: {
      type: "bpmn:ManualTask"
    },
    rank: -1
  },
  {
    label: "Business rule task",
    actionName: "rule-task",
    className: "bpmn-icon-business-rule",
    target: {
      type: "bpmn:BusinessRuleTask"
    }
  },
  {
    label: "Script task",
    actionName: "script-task",
    className: "bpmn-icon-script",
    target: {
      type: "bpmn:ScriptTask"
    }
  }
].map((option) => ({ ...option, group: TASK_GROUP }));
var DATA_OBJECTS = [
  {
    label: "Data store reference",
    actionName: "data-store-reference",
    className: "bpmn-icon-data-store",
    target: {
      type: "bpmn:DataStoreReference"
    }
  },
  {
    label: "Data object reference",
    actionName: "data-object-reference",
    className: "bpmn-icon-data-object",
    target: {
      type: "bpmn:DataObjectReference"
    }
  }
].map((option) => ({ ...option, group: DATA_GROUP }));
var PARTICIPANT$1 = [
  {
    label: "Expanded pool/participant",
    search: "Non-empty pool/participant",
    actionName: "expanded-pool",
    className: "bpmn-icon-participant",
    target: {
      type: "bpmn:Participant",
      isExpanded: true
    }
  },
  {
    label: "Empty pool/participant",
    search: "Collapsed pool/participant",
    actionName: "collapsed-pool",
    className: "bpmn-icon-lane",
    target: {
      type: "bpmn:Participant",
      isExpanded: false
    }
  }
].map((option) => ({ ...option, group: PARTICIPANT_GROUP }));
var CREATE_OPTIONS = [
  ...GATEWAY$1,
  ...TASK$1,
  ...SUBPROCESS,
  ...NONE_EVENTS,
  ...TYPED_START_EVENTS,
  ...TYPED_NON_INTERRUPTING_START_EVENTS,
  ...TYPED_INTERMEDIATE_EVENT,
  ...TYPED_END_EVENT,
  ...TYPED_BOUNDARY_EVENT,
  ...DATA_OBJECTS,
  ...PARTICIPANT$1
];
function AppendMenuProvider(elementFactory, popupMenu, create, autoPlace, rules, mouse, translate, modeling, selection) {
  this._elementFactory = elementFactory;
  this._popupMenu = popupMenu;
  this._create = create;
  this._autoPlace = autoPlace;
  this._rules = rules;
  this._mouse = mouse;
  this._translate = translate;
  this._modeling = modeling;
  this._selection = selection;
  this.register();
}
AppendMenuProvider.$inject = [
  "elementFactory",
  "popupMenu",
  "create",
  "autoPlace",
  "rules",
  "mouse",
  "translate",
  "modeling",
  "selection"
];
AppendMenuProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-append", this);
};
AppendMenuProvider.prototype.getPopupMenuEntries = function(element) {
  const rules = this._rules;
  const translate = this._translate;
  const entries = {};
  if (!rules.allowed("shape.append", { element })) {
    return [];
  }
  const appendOptions = this._filterEntries(CREATE_OPTIONS);
  appendOptions.forEach((option) => {
    const {
      actionName,
      className,
      label,
      target,
      description,
      group,
      search,
      rank
    } = option;
    entries[`append-${actionName}`] = {
      label: label && translate(label),
      className,
      description,
      group: group && {
        ...group,
        name: translate(group.name)
      },
      search,
      rank,
      action: this._createEntryAction(element, target)
    };
  });
  return entries;
};
AppendMenuProvider.prototype._filterEntries = function(entries) {
  return entries.filter((option) => {
    const target = option.target;
    const {
      type,
      eventDefinitionType
    } = target;
    if ([
      "bpmn:StartEvent",
      "bpmn:Participant"
    ].includes(type)) {
      return false;
    }
    if (type === "bpmn:BoundaryEvent" && isUndefined$2(eventDefinitionType)) {
      return false;
    }
    return true;
  });
};
AppendMenuProvider.prototype._createEntryAction = function(element, target) {
  const elementFactory = this._elementFactory;
  const autoPlace = this._autoPlace;
  const create = this._create;
  const mouse = this._mouse;
  const modeling = this._modeling;
  const selection = this._selection;
  const autoPlaceElement = (newElement) => {
    autoPlace.append(element, newElement);
  };
  const autoAttach = (newElement) => {
    const attachPosition = getBoundaryElementAttachPosition(element);
    const createdElements = modeling.createElements(newElement, attachPosition, element, { attach: true });
    selection.select(createdElements[0]);
  };
  const manualPlaceElement = (event, newElement) => {
    if (event instanceof KeyboardEvent) {
      event = mouse.getLastMoveEvent();
    }
    return create.start(event, newElement, {
      source: element
    });
  };
  const clickActionHandler = (event) => {
    const newElement = elementFactory.create("shape", target);
    if (this._canAutoAttach(element, newElement, target)) {
      autoAttach(newElement);
    } else if (this._canAutoPlaceElement(target)) {
      autoPlaceElement(newElement);
    } else {
      manualPlaceElement(event, newElement);
    }
  };
  const dragActionHandler = (event) => {
    const newElement = elementFactory.create("shape", target);
    manualPlaceElement(event, newElement);
  };
  return {
    click: clickActionHandler,
    dragstart: dragActionHandler
  };
};
AppendMenuProvider.prototype._canAutoAttach = function(element, newElement, target) {
  if (target.type === "bpmn:BoundaryEvent") {
    const attachPosition = getBoundaryElementAttachPosition(element);
    const canAttach = this._rules.allowed("shape.attach", {
      shape: newElement,
      target: element,
      position: attachPosition
    });
    return canAttach === "attach" && (!element.attachers || element.attachers.length === 0);
  }
  return false;
};
AppendMenuProvider.prototype._canAutoPlaceElement = (target) => {
  const { type } = target;
  if (type === "bpmn:BoundaryEvent") {
    return false;
  }
  if (type === "bpmn:SubProcess" && target.triggeredByEvent) {
    return false;
  }
  if (type === "bpmn:IntermediateCatchEvent" && target.eventDefinitionType === "bpmn:LinkEventDefinition") {
    return false;
  }
  return true;
};
var getBoundaryElementAttachPosition = (targetElement) => {
  return {
    x: targetElement.x + targetElement.width / 2,
    y: targetElement.y + targetElement.height
  };
};
var appendIcon = `<svg width="22" height="22" viewBox="0 0 5.82 5.82" xmlns="http://www.w3.org/2000/svg" fill="currentColor">
  <path d="M1.3 3.4c.3 0 .5-.2.5-.5s-.2-.4-.5-.4c-.2 0-.4.1-.4.4 0 .3.2.5.4.5zM3 3.4c.2 0 .4-.2.4-.5s-.2-.4-.4-.4c-.3 0-.5.1-.5.4 0 .3.2.5.5.5zM4.6 3.4c.2 0 .4-.2.4-.5s-.2-.4-.4-.4c-.3 0-.5.1-.5.4 0 .3.2.5.5.5z"/>
</svg>`;
var createIcon = `<svg width="46" height="46" viewBox="-2 -2 9.82 9.82" xmlns="http://www.w3.org/2000/svg" fill="currentColor">
  <path d="M1.3 3.4c.3 0 .5-.2.5-.5s-.2-.4-.5-.4c-.2 0-.4.1-.4.4 0 .3.2.5.4.5zM3 3.4c.2 0 .4-.2.4-.5s-.2-.4-.4-.4c-.3 0-.5.1-.5.4 0 .3.2.5.5.5zM4.6 3.4c.2 0 .4-.2.4-.5s-.2-.4-.4-.4c-.3 0-.5.1-.5.4 0 .3.2.5.5.5z"/>
</svg>`;
function AppendContextPadProvider(contextPad, popupMenu, translate, canvas, rules) {
  this._contextPad = contextPad;
  this._popupMenu = popupMenu;
  this._translate = translate;
  this._canvas = canvas;
  this._rules = rules;
  this.register();
}
AppendContextPadProvider.$inject = [
  "contextPad",
  "popupMenu",
  "translate",
  "canvas",
  "rules"
];
AppendContextPadProvider.prototype.register = function() {
  this._contextPad.registerProvider(this);
};
AppendContextPadProvider.prototype.getContextPadEntries = function(element) {
  const popupMenu = this._popupMenu;
  const translate = this._translate;
  const rules = this._rules;
  const getAppendMenuPosition = this._getAppendMenuPosition.bind(this);
  if (rules.allowed("shape.append", { element })) {
    return {
      "append": {
        group: "model",
        html: `<div class="entry">${appendIcon}</div>`,
        title: translate("Append element"),
        action: {
          click: function(event, element2) {
            const position = assign(getAppendMenuPosition(element2), {
              cursor: { x: event.x, y: event.y }
            });
            popupMenu.open(element2, "bpmn-append", position, {
              title: translate("Append element"),
              width: 300,
              search: true
            });
          }
        }
      }
    };
  }
};
AppendContextPadProvider.prototype._getAppendMenuPosition = function(element) {
  const X_OFFSET = 5;
  const pad = this._canvas.getContainer().querySelector(".djs-context-pad");
  const padRect = pad.getBoundingClientRect();
  const pos = {
    x: padRect.right + X_OFFSET,
    y: padRect.top
  };
  return pos;
};
function e(e2, t) {
  t && (e2.super_ = t, e2.prototype = Object.create(t.prototype, { constructor: { value: e2, enumerable: false, writable: true, configurable: true } }));
}
var nativeToString$1 = Object.prototype.toString;
var nativeHasOwnProperty$1 = Object.prototype.hasOwnProperty;
function isUndefined$1(obj) {
  return obj === void 0;
}
function isNil$1(obj) {
  return obj == null;
}
function isArray$1(obj) {
  return nativeToString$1.call(obj) === "[object Array]";
}
function isFunction$1(obj) {
  const tag = nativeToString$1.call(obj);
  return tag === "[object Function]" || tag === "[object AsyncFunction]" || tag === "[object GeneratorFunction]" || tag === "[object AsyncGeneratorFunction]" || tag === "[object Proxy]";
}
function has$1(target, key) {
  return !isNil$1(target) && nativeHasOwnProperty$1.call(target, key);
}
function find(collection, matcher) {
  const matchFn = toMatcher(matcher);
  let match;
  forEach$1(collection, function(val, key) {
    if (matchFn(val, key)) {
      match = val;
      return false;
    }
  });
  return match;
}
function forEach$1(collection, iterator) {
  let val, result;
  if (isUndefined$1(collection)) {
    return;
  }
  const convertKey = isArray$1(collection) ? toNum$1 : identity$1;
  for (let key in collection) {
    if (has$1(collection, key)) {
      val = collection[key];
      result = iterator(val, convertKey(key));
      if (result === false) {
        return val;
      }
    }
  }
}
function some(collection, matcher) {
  return !!find(collection, matcher);
}
function toMatcher(matcher) {
  return isFunction$1(matcher) ? matcher : (e2) => {
    return e2 === matcher;
  };
}
function identity$1(arg) {
  return arg;
}
function toNum$1(arg) {
  return Number(arg);
}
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
function getDi(element) {
  return element && element.di;
}
var nativeToString = Object.prototype.toString;
var nativeHasOwnProperty = Object.prototype.hasOwnProperty;
function isUndefined(obj) {
  return obj === void 0;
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
function identity(arg) {
  return arg;
}
function toNum(arg) {
  return Number(arg);
}
function isLabel(value) {
  return isObject(value) && has(value, "labelTarget");
}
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
    var fullEvent = ["commandStack", event, hook].filter(function(e2) {
      return e2;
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
function RuleProvider(eventBus) {
  CommandInterceptor.call(this, eventBus);
  this.init();
}
RuleProvider.$inject = ["eventBus"];
e(RuleProvider, CommandInterceptor);
RuleProvider.prototype.addRule = function(actions, priority, fn) {
  var self = this;
  if (typeof actions === "string") {
    actions = [actions];
  }
  actions.forEach(function(action) {
    self.canExecute(action, priority, function(context, action2, event) {
      return fn(context);
    }, true);
  });
};
RuleProvider.prototype.init = function() {
};
function AppendRules(eventBus) {
  RuleProvider.call(this, eventBus);
}
e(AppendRules, RuleProvider);
AppendRules.$inject = [
  "eventBus"
];
AppendRules.prototype.init = function() {
  this.addRule("shape.append", function(context) {
    const source = context.element;
    const businessObject = getBusinessObject(source);
    if (isLabel(source)) {
      return false;
    }
    if (isAny(source, [
      "bpmn:EndEvent",
      "bpmn:Group",
      "bpmn:TextAnnotation",
      "bpmn:Lane",
      "bpmn:Participant",
      "bpmn:DataStoreReference",
      "bpmn:DataObjectReference"
    ])) {
      return false;
    }
    if (isConnection(source)) {
      return false;
    }
    if (is(source, "bpmn:IntermediateThrowEvent") && hasEventDefinition(source, "bpmn:LinkEventDefinition")) {
      return false;
    }
    if (is(source, "bpmn:SubProcess") && businessObject.triggeredByEvent) {
      return false;
    }
  });
};
function hasEventDefinition(element, eventDefinition) {
  const bo = getBusinessObject(element);
  return !!find$1(bo.eventDefinitions || [], function(definition) {
    return is(definition, eventDefinition);
  });
}
function isConnection(element) {
  return element.waypoints;
}
var AppendMenuModule = {
  __init__: [
    "appendMenuProvider",
    "appendContextPadProvider",
    "appendRules"
  ],
  appendMenuProvider: ["type", AppendMenuProvider],
  appendContextPadProvider: ["type", AppendContextPadProvider],
  appendRules: ["type", AppendRules]
};
function CreateMenuProvider(elementFactory, popupMenu, create, autoPlace, mouse, translate) {
  this._elementFactory = elementFactory;
  this._popupMenu = popupMenu;
  this._create = create;
  this._autoPlace = autoPlace;
  this._mouse = mouse;
  this._translate = translate;
  this.register();
}
CreateMenuProvider.$inject = [
  "elementFactory",
  "popupMenu",
  "create",
  "autoPlace",
  "mouse",
  "translate"
];
CreateMenuProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-create", this);
};
CreateMenuProvider.prototype.getPopupMenuEntries = function() {
  const entries = {};
  CREATE_OPTIONS.forEach((option) => {
    const {
      actionName,
      className,
      label,
      target,
      description,
      group,
      search,
      rank
    } = option;
    const targetAction = this._createEntryAction(target);
    entries[`create-${actionName}`] = {
      label: label && this._translate(label),
      className,
      description,
      group: group && {
        ...group,
        name: this._translate(group.name)
      },
      search,
      rank,
      action: {
        click: targetAction,
        dragstart: targetAction
      }
    };
  });
  return entries;
};
CreateMenuProvider.prototype._createEntryAction = function(target) {
  const create = this._create;
  const mouse = this._mouse;
  const popupMenu = this._popupMenu;
  const elementFactory = this._elementFactory;
  let newElement;
  return (event) => {
    popupMenu.close();
    if (target.type === "bpmn:Participant") {
      newElement = elementFactory.createParticipantShape(target);
    } else {
      newElement = elementFactory.create("shape", target);
    }
    if (event instanceof KeyboardEvent) {
      event = mouse.getLastMoveEvent();
    }
    return create.start(event, newElement);
  };
};
var componentEvent = {};
var hasRequiredComponentEvent;
function requireComponentEvent() {
  if (hasRequiredComponentEvent) return componentEvent;
  hasRequiredComponentEvent = 1;
  var bind, unbind, prefix;
  function detect() {
    bind = window.addEventListener ? "addEventListener" : "attachEvent";
    unbind = window.removeEventListener ? "removeEventListener" : "detachEvent";
    prefix = bind !== "addEventListener" ? "on" : "";
  }
  componentEvent.bind = function(el, type, fn, capture) {
    if (!bind) detect();
    el[bind](prefix + type, fn, capture || false);
    return fn;
  };
  componentEvent.unbind = function(el, type, fn, capture) {
    if (!unbind) detect();
    el[unbind](prefix + type, fn, capture || false);
    return fn;
  };
  return componentEvent;
}
requireComponentEvent();
function query(selector, el) {
  el = el || document;
  return el.querySelector(selector);
}
var LOWER_PRIORITY = 900;
function CreatePaletteProvider(palette, translate, popupMenu, canvas, mouse) {
  this._palette = palette;
  this._translate = translate;
  this._popupMenu = popupMenu;
  this._canvas = canvas;
  this._mouse = mouse;
  this.register();
}
CreatePaletteProvider.$inject = [
  "palette",
  "translate",
  "popupMenu",
  "canvas",
  "mouse"
];
CreatePaletteProvider.prototype.register = function() {
  this._palette.registerProvider(LOWER_PRIORITY, this);
};
CreatePaletteProvider.prototype.getPaletteEntries = function(element) {
  const translate = this._translate, popupMenu = this._popupMenu, canvas = this._canvas, mouse = this._mouse;
  const getPosition = (event) => {
    const X_OFFSET = 35;
    const Y_OFFSET = 10;
    if (event instanceof KeyboardEvent) {
      event = mouse.getLastMoveEvent();
      return { x: event.x, y: event.y };
    }
    const target = event && event.target || query('.djs-palette [data-action="create"]');
    const targetPosition = target.getBoundingClientRect();
    return target && {
      x: targetPosition.left + targetPosition.width / 2 + X_OFFSET,
      y: targetPosition.top + targetPosition.height / 2 + Y_OFFSET
    };
  };
  return {
    "create": {
      group: "create",
      html: `<div class="entry"> ${createIcon}</div>`,
      title: translate("Create element"),
      action: {
        click: function(event) {
          const position = getPosition(event);
          const element2 = canvas.getRootElement();
          popupMenu.open(element2, "bpmn-create", position, {
            title: translate("Create element"),
            width: 300,
            search: true
          });
        }
      }
    }
  };
};
var CreateMenuModule = {
  __init__: [
    "createMenuProvider",
    "createPaletteProvider"
  ],
  createMenuProvider: ["type", CreateMenuProvider],
  createPaletteProvider: ["type", CreatePaletteProvider]
};
function CreateAppendEditorActions(injector) {
  this._injector = injector;
  this.registerActions();
}
CreateAppendEditorActions.$inject = [
  "injector"
];
CreateAppendEditorActions.prototype.registerActions = function() {
  const editorActions = this._injector.get("editorActions", false);
  const selection = this._injector.get("selection", false);
  const contextPad = this._injector.get("contextPad", false);
  const palette = this._injector.get("palette", false);
  const popupMenu = this._injector.get("popupMenu", false);
  const actions = {};
  if (selection && contextPad && palette && popupMenu && palette) {
    assign(actions, {
      "appendElement": function(event) {
        const selected = selection && selection.get();
        if (selected.length == 1 && !popupMenu.isEmpty(selected[0], "bpmn-append")) {
          contextPad.triggerEntry("append", "click", event);
        } else {
          palette.triggerEntry("create", "click", event);
        }
      }
    });
  }
  if (palette) {
    assign(
      actions,
      {
        "createElement": function(event) {
          palette.triggerEntry("create", "click", event);
        }
      }
    );
  }
  editorActions && editorActions.register(actions);
};
var EditorActionsModule = {
  __depends__: [
    AppendMenuModule,
    CreateMenuModule
  ],
  __init__: [
    "createAppendEditorActions"
  ],
  createAppendEditorActions: ["type", CreateAppendEditorActions]
};
var KEYS_COPY = ["c", "C"];
var KEYS_PASTE = ["v", "V"];
var KEYS_DUPLICATE = ["d", "D"];
var KEYS_CUT = ["x", "X"];
var KEYS_REDO = ["y", "Y"];
var KEYS_UNDO = ["z", "Z"];
function isCmd(event) {
  if (event.altKey) {
    return false;
  }
  return event.ctrlKey || event.metaKey;
}
function isKey(keys, event) {
  keys = isArray(keys) ? keys : [keys];
  return keys.indexOf(event.key) !== -1 || keys.indexOf(event.code) !== -1;
}
function isShift(event) {
  return event.shiftKey;
}
function isCopy(event) {
  return isCmd(event) && isKey(KEYS_COPY, event);
}
function isPaste(event) {
  return isCmd(event) && isKey(KEYS_PASTE, event);
}
function isDuplicate(event) {
  return isCmd(event) && isKey(KEYS_DUPLICATE, event);
}
function isCut(event) {
  return isCmd(event) && isKey(KEYS_CUT, event);
}
function isUndo(event) {
  return isCmd(event) && !isShift(event) && isKey(KEYS_UNDO, event);
}
function isRedo(event) {
  return isCmd(event) && (isKey(KEYS_REDO, event) || isKey(KEYS_UNDO, event) && isShift(event));
}
var LOW_PRIORITY = 500;
function KeyboardBindings(eventBus, keyboard) {
  var self = this;
  eventBus.on("editorActions.init", LOW_PRIORITY, function(event) {
    var editorActions = event.editorActions;
    self.registerBindings(keyboard, editorActions);
  });
}
KeyboardBindings.$inject = [
  "eventBus",
  "keyboard"
];
KeyboardBindings.prototype.registerBindings = function(keyboard, editorActions) {
  function addListener(action, fn) {
    if (editorActions.isRegistered(action)) {
      keyboard.addListener(fn);
    }
  }
  addListener("undo", function(context) {
    var event = context.keyEvent;
    if (isUndo(event)) {
      editorActions.trigger("undo");
      return true;
    }
  });
  addListener("redo", function(context) {
    var event = context.keyEvent;
    if (isRedo(event)) {
      editorActions.trigger("redo");
      return true;
    }
  });
  addListener("copy", function(context) {
    var event = context.keyEvent;
    if (isCopy(event)) {
      editorActions.trigger("copy");
      return true;
    }
  });
  addListener("paste", function(context) {
    var event = context.keyEvent;
    if (isPaste(event)) {
      editorActions.trigger("paste");
      return true;
    }
  });
  addListener("duplicate", function(context) {
    var event = context.keyEvent;
    if (isDuplicate(event)) {
      editorActions.trigger("duplicate");
      return true;
    }
  });
  addListener("cut", function(context) {
    var event = context.keyEvent;
    if (isCut(event)) {
      editorActions.trigger("cut");
      return true;
    }
  });
  addListener("stepZoom", function(context) {
    var event = context.keyEvent;
    if (isKey(["+", "Add", "="], event) && isCmd(event)) {
      editorActions.trigger("stepZoom", { value: 1 });
      return true;
    }
  });
  addListener("stepZoom", function(context) {
    var event = context.keyEvent;
    if (isKey(["-", "Subtract"], event) && isCmd(event)) {
      editorActions.trigger("stepZoom", { value: -1 });
      return true;
    }
  });
  addListener("zoom", function(context) {
    var event = context.keyEvent;
    if (isKey("0", event) && isCmd(event)) {
      editorActions.trigger("zoom", { value: 1 });
      return true;
    }
  });
  addListener("removeSelection", function(context) {
    var event = context.keyEvent;
    if (isKey(["Backspace", "Delete", "Del"], event)) {
      editorActions.trigger("removeSelection");
      return true;
    }
  });
};
function CreateAppendKeyboardBindings(injector) {
  this._injector = injector;
  this._keyboard = this._injector.get("keyboard", false);
  this._editorActions = this._injector.get("editorActions", false);
  if (this._keyboard) {
    this._injector.invoke(KeyboardBindings, this);
  }
}
e(CreateAppendKeyboardBindings, KeyboardBindings);
CreateAppendKeyboardBindings.$inject = [
  "injector"
];
CreateAppendKeyboardBindings.prototype.registerBindings = function() {
  const keyboard = this._keyboard;
  const editorActions = this._editorActions;
  KeyboardBindings.prototype.registerBindings.call(this, keyboard, editorActions);
  function addListener(action, fn) {
    if (editorActions && editorActions.isRegistered(action)) {
      keyboard && keyboard.addListener(fn);
    }
  }
  addListener("appendElement", function(context) {
    const event = context.keyEvent;
    if (keyboard && keyboard.hasModifier(event)) {
      return;
    }
    if (keyboard && keyboard.isKey(["a", "A"], event)) {
      editorActions && editorActions.trigger("appendElement", event);
      return true;
    }
  });
  addListener("createElement", function(context) {
    const event = context.keyEvent;
    if (keyboard && keyboard.hasModifier(event)) {
      return;
    }
    if (keyboard && keyboard.isKey(["n", "N"], event)) {
      editorActions && editorActions.trigger("createElement", event);
      return true;
    }
  });
};
var KeyboardBindingsModule = {
  __depends__: [
    AppendMenuModule,
    CreateMenuModule
  ],
  __init__: [
    "createAppendKeyboardBindings"
  ],
  createAppendKeyboardBindings: ["type", CreateAppendKeyboardBindings]
};
var index$1 = {
  __depends__: [
    AppendMenuModule,
    CreateMenuModule,
    EditorActionsModule,
    KeyboardBindingsModule
  ]
};
function ElementTemplatesAppendProvider(popupMenu, translate, elementTemplates, autoPlace, create, mouse, rules) {
  this._popupMenu = popupMenu;
  this._translate = translate;
  this._elementTemplates = elementTemplates;
  this._autoPlace = autoPlace;
  this._create = create;
  this._mouse = mouse;
  this._rules = rules;
  this.register();
}
ElementTemplatesAppendProvider.$inject = [
  "popupMenu",
  "translate",
  "elementTemplates",
  "autoPlace",
  "create",
  "move",
  "rules"
];
ElementTemplatesAppendProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-append", this);
};
ElementTemplatesAppendProvider.prototype.getPopupMenuEntries = function(element) {
  return (entries) => {
    if (!this._rules.allowed("shape.append", { element })) {
      return [];
    }
    const filteredTemplates = this._filterTemplates(this._elementTemplates.getLatest());
    assign(entries, this.getTemplateEntries(element, filteredTemplates));
    return entries;
  };
};
ElementTemplatesAppendProvider.prototype.getTemplateEntries = function(element, templates) {
  const templateEntries = {};
  templates.map((template) => {
    const {
      icon = {},
      category,
      keywords = []
    } = template;
    const entryId = `append.template-${template.id}`;
    const defaultGroup = {
      id: "templates",
      name: this._translate("Templates")
    };
    templateEntries[entryId] = {
      label: template.name,
      description: template.description,
      documentationRef: template.documentationRef,
      search: keywords,
      imageUrl: icon.contents,
      group: category || defaultGroup,
      action: this._getEntryAction(element, template)
    };
  });
  return templateEntries;
};
ElementTemplatesAppendProvider.prototype._filterTemplates = function(templates) {
  return templates.filter((template) => {
    const {
      appliesTo,
      elementType
    } = template;
    const type = elementType && elementType.value || appliesTo[0];
    if ([
      "bpmn:StartEvent",
      "bpmn:Participant"
    ].includes(type)) {
      return false;
    }
    if ("bpmn:SequenceFlow" === type) {
      return false;
    }
    return true;
  });
};
ElementTemplatesAppendProvider.prototype._getEntryAction = function(element, template) {
  const autoPlaceElement = () => {
    const newElement = this._elementTemplates.createElement(template);
    this._autoPlace.append(element, newElement);
  };
  const manualPlaceElement = (event) => {
    const newElement = this._elementTemplates.createElement(template);
    if (event instanceof KeyboardEvent) {
      event = this._mouse.getLastMoveEvent();
    }
    return this._create.start(event, newElement, {
      source: element
    });
  };
  return {
    click: canAutoPlaceElement(template) ? autoPlaceElement : manualPlaceElement,
    dragstart: manualPlaceElement
  };
};
function canAutoPlaceElement(elementTemplate) {
  const {
    appliesTo = [],
    elementType = {}
  } = elementTemplate;
  const type = elementType.value || appliesTo[0];
  if (type === "bpmn:BoundaryEvent") {
    return false;
  }
  if (type === "bpmn:IntermediateCatchEvent" && elementType.eventDefinition === "bpmn:LinkEventDefinition") {
    return false;
  }
  return true;
}
function ElementTemplatesCreateProvider(popupMenu, translate, elementTemplates, mouse, create) {
  this._popupMenu = popupMenu;
  this._translate = translate;
  this._elementTemplates = elementTemplates;
  this._mouse = mouse;
  this._create = create;
  this.register();
}
ElementTemplatesCreateProvider.$inject = [
  "popupMenu",
  "translate",
  "elementTemplates",
  "mouse",
  "create"
];
ElementTemplatesCreateProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-create", this);
};
ElementTemplatesCreateProvider.prototype.getPopupMenuEntries = function(element) {
  return (entries) => {
    assign(entries, this.getTemplateEntries(element));
    return entries;
  };
};
ElementTemplatesCreateProvider.prototype.getTemplateEntries = function() {
  const templates = this._elementTemplates.getLatest();
  const templateEntries = {};
  templates.map((template) => {
    const {
      icon = {},
      category,
      keywords = []
    } = template;
    const entryId = `create.template-${template.id}`;
    const defaultGroup = {
      id: "templates",
      name: this._translate("Templates")
    };
    templateEntries[entryId] = {
      label: template.name,
      description: template.description,
      documentationRef: template.documentationRef,
      imageUrl: icon.contents,
      group: category || defaultGroup,
      search: keywords,
      action: {
        click: this._getEntryAction(template),
        dragstart: this._getEntryAction(template)
      }
    };
  });
  return templateEntries;
};
ElementTemplatesCreateProvider.prototype._getEntryAction = function(template) {
  const create = this._create;
  const popupMenu = this._popupMenu;
  const elementTemplates = this._elementTemplates;
  const mouse = this._mouse;
  return (event) => {
    popupMenu.close();
    let newElement = elementTemplates.createElement(template);
    if (event instanceof KeyboardEvent) {
      event = mouse.getLastMoveEvent();
    }
    return create.start(event, newElement);
  };
};
function ElementTemplatesReplaceProvider(popupMenu, translate, elementTemplates) {
  this._popupMenu = popupMenu;
  this._translate = translate;
  this._elementTemplates = elementTemplates;
  this.register();
}
ElementTemplatesReplaceProvider.$inject = [
  "popupMenu",
  "translate",
  "elementTemplates"
];
ElementTemplatesReplaceProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-replace", this);
};
ElementTemplatesReplaceProvider.prototype.getPopupMenuEntries = function(element) {
  return (entries) => {
    let entrySet = Object.entries(entries);
    entrySet = [...entrySet, ...this.getTemplateEntries(element)];
    return entrySet.reduce((entries2, [key, value]) => {
      entries2[key] = value;
      return entries2;
    }, {});
  };
};
ElementTemplatesReplaceProvider.prototype.getTemplateEntries = function(element) {
  const templates = this._getMatchingTemplates(element);
  return templates.map((template) => {
    const {
      icon = {},
      category,
      keywords = []
    } = template;
    const entryId = `replace.template-${template.id}`;
    const defaultGroup = {
      id: "templates",
      name: this._translate("Templates")
    };
    return [entryId, {
      label: template.name,
      description: template.description,
      documentationRef: template.documentationRef,
      imageUrl: icon.contents,
      search: keywords,
      group: category || defaultGroup,
      action: () => {
        this._elementTemplates.applyTemplate(element, template);
      }
    }];
  });
};
ElementTemplatesReplaceProvider.prototype._getMatchingTemplates = function(element) {
  return this._elementTemplates.getLatest(element).filter((template) => {
    return !isTemplateApplied(element, template);
  });
};
function isTemplateApplied(element, template) {
  const businessObject = getBusinessObject(element);
  if (businessObject) {
    return businessObject.get("zeebe:modelerTemplate") === template.id;
  }
  return false;
}
function isExpanded(element, di) {
  if (is(element, "bpmn:CallActivity")) {
    return false;
  }
  if (is(element, "bpmn:SubProcess")) {
    di = di || getDi(element);
    if (di && is(di, "bpmndi:BPMNPlane")) {
      return true;
    }
    return di && !!di.isExpanded;
  }
  if (is(element, "bpmn:Participant")) {
    return !!getBusinessObject(element).processRef;
  }
  return true;
}
function isDifferentType(element) {
  return function(entry) {
    var target = entry.target;
    var businessObject = getBusinessObject(element), eventDefinition = businessObject.eventDefinitions && businessObject.eventDefinitions[0];
    var isTypeEqual = businessObject.$type === target.type;
    var isEventDefinitionEqual = (eventDefinition && eventDefinition.$type) === target.eventDefinitionType;
    var isTriggeredByEventEqual = (
      // coherse to <false>
      !!target.triggeredByEvent === !!businessObject.triggeredByEvent
    );
    var isExpandedEqual = target.isExpanded === void 0 || target.isExpanded === isExpanded(element);
    return !isTypeEqual || !isEventDefinitionEqual || !isTriggeredByEventEqual || !isExpandedEqual;
  };
}
var START_EVENT = [
  {
    label: "Start event",
    actionName: "replace-with-none-start",
    className: "bpmn-icon-start-event-none",
    target: {
      type: "bpmn:StartEvent"
    }
  },
  {
    label: "Intermediate throw event",
    actionName: "replace-with-none-intermediate-throwing",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:IntermediateThrowEvent"
    }
  },
  {
    label: "End event",
    actionName: "replace-with-none-end",
    className: "bpmn-icon-end-event-none",
    target: {
      type: "bpmn:EndEvent"
    }
  },
  {
    label: "Message start event",
    actionName: "replace-with-message-start",
    className: "bpmn-icon-start-event-message",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Timer start event",
    actionName: "replace-with-timer-start",
    className: "bpmn-icon-start-event-timer",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition"
    }
  },
  {
    label: "Conditional start event",
    actionName: "replace-with-conditional-start",
    className: "bpmn-icon-start-event-condition",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition"
    }
  },
  {
    label: "Signal start event",
    actionName: "replace-with-signal-start",
    className: "bpmn-icon-start-event-signal",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  }
];
var START_EVENT_SUB_PROCESS = [
  {
    label: "Start event",
    actionName: "replace-with-none-start",
    className: "bpmn-icon-start-event-none",
    target: {
      type: "bpmn:StartEvent"
    }
  },
  {
    label: "Intermediate throw event",
    actionName: "replace-with-none-intermediate-throwing",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:IntermediateThrowEvent"
    }
  },
  {
    label: "End event",
    actionName: "replace-with-none-end",
    className: "bpmn-icon-end-event-none",
    target: {
      type: "bpmn:EndEvent"
    }
  }
];
var INTERMEDIATE_EVENT = [
  {
    label: "Start event",
    actionName: "replace-with-none-start",
    className: "bpmn-icon-start-event-none",
    target: {
      type: "bpmn:StartEvent"
    }
  },
  {
    label: "Intermediate throw event",
    actionName: "replace-with-none-intermediate-throw",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:IntermediateThrowEvent"
    }
  },
  {
    label: "End event",
    actionName: "replace-with-none-end",
    className: "bpmn-icon-end-event-none",
    target: {
      type: "bpmn:EndEvent"
    }
  },
  {
    label: "Message intermediate catch event",
    actionName: "replace-with-message-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-message",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Message intermediate throw event",
    actionName: "replace-with-message-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-message",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Timer intermediate catch event",
    actionName: "replace-with-timer-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-timer",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition"
    }
  },
  {
    label: "Escalation intermediate throw event",
    actionName: "replace-with-escalation-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-escalation",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition"
    }
  },
  {
    label: "Conditional intermediate catch event",
    actionName: "replace-with-conditional-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-condition",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition"
    }
  },
  {
    label: "Link intermediate catch event",
    actionName: "replace-with-link-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-link",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:LinkEventDefinition",
      eventDefinitionAttrs: {
        name: ""
      }
    }
  },
  {
    label: "Link intermediate throw event",
    actionName: "replace-with-link-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-link",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:LinkEventDefinition",
      eventDefinitionAttrs: {
        name: ""
      }
    }
  },
  {
    label: "Compensation intermediate throw event",
    actionName: "replace-with-compensation-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-compensation",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition"
    }
  },
  {
    label: "Signal intermediate catch event",
    actionName: "replace-with-signal-intermediate-catch",
    className: "bpmn-icon-intermediate-event-catch-signal",
    target: {
      type: "bpmn:IntermediateCatchEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  },
  {
    label: "Signal intermediate throw event",
    actionName: "replace-with-signal-intermediate-throw",
    className: "bpmn-icon-intermediate-event-throw-signal",
    target: {
      type: "bpmn:IntermediateThrowEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  }
];
var END_EVENT = [
  {
    label: "Start event",
    actionName: "replace-with-none-start",
    className: "bpmn-icon-start-event-none",
    target: {
      type: "bpmn:StartEvent"
    }
  },
  {
    label: "Intermediate throw event",
    actionName: "replace-with-none-intermediate-throw",
    className: "bpmn-icon-intermediate-event-none",
    target: {
      type: "bpmn:IntermediateThrowEvent"
    }
  },
  {
    label: "End event",
    actionName: "replace-with-none-end",
    className: "bpmn-icon-end-event-none",
    target: {
      type: "bpmn:EndEvent"
    }
  },
  {
    label: "Message end event",
    actionName: "replace-with-message-end",
    className: "bpmn-icon-end-event-message",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition"
    }
  },
  {
    label: "Escalation end event",
    actionName: "replace-with-escalation-end",
    className: "bpmn-icon-end-event-escalation",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition"
    }
  },
  {
    label: "Error end event",
    actionName: "replace-with-error-end",
    className: "bpmn-icon-end-event-error",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:ErrorEventDefinition"
    }
  },
  {
    label: "Cancel end event",
    actionName: "replace-with-cancel-end",
    className: "bpmn-icon-end-event-cancel",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:CancelEventDefinition"
    }
  },
  {
    label: "Compensation end event",
    actionName: "replace-with-compensation-end",
    className: "bpmn-icon-end-event-compensation",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition"
    }
  },
  {
    label: "Signal end event",
    actionName: "replace-with-signal-end",
    className: "bpmn-icon-end-event-signal",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition"
    }
  },
  {
    label: "Terminate end event",
    actionName: "replace-with-terminate-end",
    className: "bpmn-icon-end-event-terminate",
    target: {
      type: "bpmn:EndEvent",
      eventDefinitionType: "bpmn:TerminateEventDefinition"
    }
  }
];
var GATEWAY = [
  {
    label: "Exclusive gateway",
    actionName: "replace-with-exclusive-gateway",
    className: "bpmn-icon-gateway-xor",
    target: {
      type: "bpmn:ExclusiveGateway"
    }
  },
  {
    label: "Parallel gateway",
    actionName: "replace-with-parallel-gateway",
    className: "bpmn-icon-gateway-parallel",
    target: {
      type: "bpmn:ParallelGateway"
    }
  },
  {
    label: "Inclusive gateway",
    actionName: "replace-with-inclusive-gateway",
    className: "bpmn-icon-gateway-or",
    target: {
      type: "bpmn:InclusiveGateway"
    }
  },
  {
    label: "Complex gateway",
    actionName: "replace-with-complex-gateway",
    className: "bpmn-icon-gateway-complex",
    target: {
      type: "bpmn:ComplexGateway"
    }
  },
  {
    label: "Event-based gateway",
    actionName: "replace-with-event-based-gateway",
    className: "bpmn-icon-gateway-eventbased",
    target: {
      type: "bpmn:EventBasedGateway",
      instantiate: false,
      eventGatewayType: "Exclusive"
    }
  }
  // Gateways deactivated until https://github.com/bpmn-io/bpmn-js/issues/194
  // {
  //   label: 'Event based instantiating Gateway',
  //   actionName: 'replace-with-exclusive-event-based-gateway',
  //   className: 'bpmn-icon-exclusive-event-based',
  //   target: {
  //     type: 'bpmn:EventBasedGateway'
  //   },
  //   options: {
  //     businessObject: { instantiate: true, eventGatewayType: 'Exclusive' }
  //   }
  // },
  // {
  //   label: 'Parallel Event based instantiating Gateway',
  //   actionName: 'replace-with-parallel-event-based-instantiate-gateway',
  //   className: 'bpmn-icon-parallel-event-based-instantiate-gateway',
  //   target: {
  //     type: 'bpmn:EventBasedGateway'
  //   },
  //   options: {
  //     businessObject: { instantiate: true, eventGatewayType: 'Parallel' }
  //   }
  // }
];
var SUBPROCESS_EXPANDED = [
  {
    label: "Transaction",
    actionName: "replace-with-transaction",
    className: "bpmn-icon-transaction",
    target: {
      type: "bpmn:Transaction",
      isExpanded: true
    }
  },
  {
    label: "Event sub-process",
    actionName: "replace-with-event-subprocess",
    className: "bpmn-icon-event-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      triggeredByEvent: true,
      isExpanded: true
    }
  },
  {
    label: "Ad-hoc sub-process",
    actionName: "replace-with-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: true
    }
  },
  {
    label: "Sub-process (collapsed)",
    actionName: "replace-with-collapsed-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: false
    }
  }
];
var AD_HOC_SUBPROCESS_EXPANDED = [
  {
    label: "Sub-process",
    actionName: "replace-with-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: true
    }
  },
  {
    label: "Transaction",
    actionName: "replace-with-transaction",
    className: "bpmn-icon-transaction",
    target: {
      type: "bpmn:Transaction",
      isExpanded: true
    }
  },
  {
    label: "Event sub-process",
    actionName: "replace-with-event-subprocess",
    className: "bpmn-icon-event-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      triggeredByEvent: true,
      isExpanded: true
    }
  },
  {
    label: "Ad-hoc sub-process (collapsed)",
    actionName: "replace-with-collapsed-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: false
    }
  }
];
var TRANSACTION = [
  {
    label: "Transaction",
    actionName: "replace-with-transaction",
    className: "bpmn-icon-transaction",
    target: {
      type: "bpmn:Transaction",
      isExpanded: true
    }
  },
  {
    label: "Sub-process",
    actionName: "replace-with-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: true
    }
  },
  {
    label: "Ad-hoc sub-process",
    actionName: "replace-with-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: true
    }
  },
  {
    label: "Event sub-process",
    actionName: "replace-with-event-subprocess",
    className: "bpmn-icon-event-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      triggeredByEvent: true,
      isExpanded: true
    }
  }
];
var EVENT_SUB_PROCESS = TRANSACTION;
var TASK = [
  {
    label: "Task",
    actionName: "replace-with-task",
    className: "bpmn-icon-task",
    target: {
      type: "bpmn:Task"
    }
  },
  {
    label: "User task",
    actionName: "replace-with-user-task",
    className: "bpmn-icon-user",
    target: {
      type: "bpmn:UserTask"
    }
  },
  {
    label: "Service task",
    actionName: "replace-with-service-task",
    className: "bpmn-icon-service",
    target: {
      type: "bpmn:ServiceTask"
    }
  },
  {
    label: "Send task",
    actionName: "replace-with-send-task",
    className: "bpmn-icon-send",
    target: {
      type: "bpmn:SendTask"
    }
  },
  {
    label: "Receive task",
    actionName: "replace-with-receive-task",
    className: "bpmn-icon-receive",
    target: {
      type: "bpmn:ReceiveTask"
    }
  },
  {
    label: "Manual task",
    actionName: "replace-with-manual-task",
    className: "bpmn-icon-manual",
    target: {
      type: "bpmn:ManualTask"
    }
  },
  {
    label: "Business rule task",
    actionName: "replace-with-rule-task",
    className: "bpmn-icon-business-rule",
    target: {
      type: "bpmn:BusinessRuleTask"
    }
  },
  {
    label: "Script task",
    actionName: "replace-with-script-task",
    className: "bpmn-icon-script",
    target: {
      type: "bpmn:ScriptTask"
    }
  },
  {
    label: "Call activity",
    actionName: "replace-with-call-activity",
    className: "bpmn-icon-call-activity",
    target: {
      type: "bpmn:CallActivity"
    }
  },
  {
    label: "Sub-process (collapsed)",
    actionName: "replace-with-collapsed-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: false
    }
  },
  {
    label: "Sub-process (expanded)",
    actionName: "replace-with-expanded-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:SubProcess",
      isExpanded: true
    }
  },
  {
    label: "Ad-hoc sub-process (collapsed)",
    actionName: "replace-with-collapsed-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-collapsed",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: false
    }
  },
  {
    label: "Ad-hoc sub-process (expanded)",
    actionName: "replace-with-ad-hoc-subprocess",
    className: "bpmn-icon-subprocess-expanded",
    target: {
      type: "bpmn:AdHocSubProcess",
      isExpanded: true
    }
  }
];
var DATA_OBJECT_REFERENCE = [
  {
    label: "Data store reference",
    actionName: "replace-with-data-store-reference",
    className: "bpmn-icon-data-store",
    target: {
      type: "bpmn:DataStoreReference"
    }
  }
];
var DATA_STORE_REFERENCE = [
  {
    label: "Data object reference",
    actionName: "replace-with-data-object-reference",
    className: "bpmn-icon-data-object",
    target: {
      type: "bpmn:DataObjectReference"
    }
  }
];
var BOUNDARY_EVENT = [
  {
    label: "Message boundary event",
    actionName: "replace-with-message-boundary",
    className: "bpmn-icon-intermediate-event-catch-message",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Timer boundary event",
    actionName: "replace-with-timer-boundary",
    className: "bpmn-icon-intermediate-event-catch-timer",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Escalation boundary event",
    actionName: "replace-with-escalation-boundary",
    className: "bpmn-icon-intermediate-event-catch-escalation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Conditional boundary event",
    actionName: "replace-with-conditional-boundary",
    className: "bpmn-icon-intermediate-event-catch-condition",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Error boundary event",
    actionName: "replace-with-error-boundary",
    className: "bpmn-icon-intermediate-event-catch-error",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ErrorEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Cancel boundary event",
    actionName: "replace-with-cancel-boundary",
    className: "bpmn-icon-intermediate-event-catch-cancel",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:CancelEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Signal boundary event",
    actionName: "replace-with-signal-boundary",
    className: "bpmn-icon-intermediate-event-catch-signal",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Compensation boundary event",
    actionName: "replace-with-compensation-boundary",
    className: "bpmn-icon-intermediate-event-catch-compensation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition",
      cancelActivity: true
    }
  },
  {
    label: "Message boundary event (non-interrupting)",
    actionName: "replace-with-non-interrupting-message-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-message",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Timer boundary event (non-interrupting)",
    actionName: "replace-with-non-interrupting-timer-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-timer",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Escalation boundary event (non-interrupting)",
    actionName: "replace-with-non-interrupting-escalation-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-escalation",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Conditional boundary event (non-interrupting)",
    actionName: "replace-with-non-interrupting-conditional-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-condition",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      cancelActivity: false
    }
  },
  {
    label: "Signal boundary event (non-interrupting)",
    actionName: "replace-with-non-interrupting-signal-boundary",
    className: "bpmn-icon-intermediate-event-catch-non-interrupting-signal",
    target: {
      type: "bpmn:BoundaryEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      cancelActivity: false
    }
  }
];
var EVENT_SUB_PROCESS_START_EVENT = [
  {
    label: "Message start event",
    actionName: "replace-with-message-start",
    className: "bpmn-icon-start-event-message",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Timer start event",
    actionName: "replace-with-timer-start",
    className: "bpmn-icon-start-event-timer",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Conditional start event",
    actionName: "replace-with-conditional-start",
    className: "bpmn-icon-start-event-condition",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Signal start event",
    actionName: "replace-with-signal-start",
    className: "bpmn-icon-start-event-signal",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Error start event",
    actionName: "replace-with-error-start",
    className: "bpmn-icon-start-event-error",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ErrorEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Escalation start event",
    actionName: "replace-with-escalation-start",
    className: "bpmn-icon-start-event-escalation",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Compensation start event",
    actionName: "replace-with-compensation-start",
    className: "bpmn-icon-start-event-compensation",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:CompensateEventDefinition",
      isInterrupting: true
    }
  },
  {
    label: "Message start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-message-start",
    className: "bpmn-icon-start-event-non-interrupting-message",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:MessageEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Timer start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-timer-start",
    className: "bpmn-icon-start-event-non-interrupting-timer",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:TimerEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Conditional start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-conditional-start",
    className: "bpmn-icon-start-event-non-interrupting-condition",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:ConditionalEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Signal start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-signal-start",
    className: "bpmn-icon-start-event-non-interrupting-signal",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:SignalEventDefinition",
      isInterrupting: false
    }
  },
  {
    label: "Escalation start event (non-interrupting)",
    actionName: "replace-with-non-interrupting-escalation-start",
    className: "bpmn-icon-start-event-non-interrupting-escalation",
    target: {
      type: "bpmn:StartEvent",
      eventDefinitionType: "bpmn:EscalationEventDefinition",
      isInterrupting: false
    }
  }
];
var SEQUENCE_FLOW = [
  {
    label: "Sequence flow",
    actionName: "replace-with-sequence-flow",
    className: "bpmn-icon-connection"
  },
  {
    label: "Default flow",
    actionName: "replace-with-default-flow",
    className: "bpmn-icon-default-flow"
  },
  {
    label: "Conditional flow",
    actionName: "replace-with-conditional-flow",
    className: "bpmn-icon-conditional-flow"
  }
];
var PARTICIPANT = [
  {
    label: "Expanded pool/participant",
    actionName: "replace-with-expanded-pool",
    className: "bpmn-icon-participant",
    target: {
      type: "bpmn:Participant",
      isExpanded: true
    }
  },
  {
    label: function(element) {
      var label = "Empty pool/participant";
      if (element.children && element.children.length) {
        label += " (removes content)";
      }
      return label;
    },
    actionName: "replace-with-collapsed-pool",
    // TODO(@janstuemmel): maybe design new icon
    className: "bpmn-icon-lane",
    target: {
      type: "bpmn:Participant",
      isExpanded: false
    }
  }
];
var TYPED_EVENT = {
  "bpmn:MessageEventDefinition": [
    {
      label: "Message start event",
      actionName: "replace-with-message-start",
      className: "bpmn-icon-start-event-message",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:MessageEventDefinition"
      }
    },
    {
      label: "Message intermediate catch event",
      actionName: "replace-with-message-intermediate-catch",
      className: "bpmn-icon-intermediate-event-catch-message",
      target: {
        type: "bpmn:IntermediateCatchEvent",
        eventDefinitionType: "bpmn:MessageEventDefinition"
      }
    },
    {
      label: "Message intermediate throw event",
      actionName: "replace-with-message-intermediate-throw",
      className: "bpmn-icon-intermediate-event-throw-message",
      target: {
        type: "bpmn:IntermediateThrowEvent",
        eventDefinitionType: "bpmn:MessageEventDefinition"
      }
    },
    {
      label: "Message end event",
      actionName: "replace-with-message-end",
      className: "bpmn-icon-end-event-message",
      target: {
        type: "bpmn:EndEvent",
        eventDefinitionType: "bpmn:MessageEventDefinition"
      }
    }
  ],
  "bpmn:TimerEventDefinition": [
    {
      label: "Timer start event",
      actionName: "replace-with-timer-start",
      className: "bpmn-icon-start-event-timer",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:TimerEventDefinition"
      }
    },
    {
      label: "Timer intermediate catch event",
      actionName: "replace-with-timer-intermediate-catch",
      className: "bpmn-icon-intermediate-event-catch-timer",
      target: {
        type: "bpmn:IntermediateCatchEvent",
        eventDefinitionType: "bpmn:TimerEventDefinition"
      }
    }
  ],
  "bpmn:ConditionalEventDefinition": [
    {
      label: "Conditional start event",
      actionName: "replace-with-conditional-start",
      className: "bpmn-icon-start-event-condition",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:ConditionalEventDefinition"
      }
    },
    {
      label: "Conditional intermediate catch event",
      actionName: "replace-with-conditional-intermediate-catch",
      className: "bpmn-icon-intermediate-event-catch-condition",
      target: {
        type: "bpmn:IntermediateCatchEvent",
        eventDefinitionType: "bpmn:ConditionalEventDefinition"
      }
    }
  ],
  "bpmn:SignalEventDefinition": [
    {
      label: "Signal start event",
      actionName: "replace-with-signal-start",
      className: "bpmn-icon-start-event-signal",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:SignalEventDefinition"
      }
    },
    {
      label: "Signal intermediate catch event",
      actionName: "replace-with-signal-intermediate-catch",
      className: "bpmn-icon-intermediate-event-catch-signal",
      target: {
        type: "bpmn:IntermediateCatchEvent",
        eventDefinitionType: "bpmn:SignalEventDefinition"
      }
    },
    {
      label: "Signal intermediate throw event",
      actionName: "replace-with-signal-intermediate-throw",
      className: "bpmn-icon-intermediate-event-throw-signal",
      target: {
        type: "bpmn:IntermediateThrowEvent",
        eventDefinitionType: "bpmn:SignalEventDefinition"
      }
    },
    {
      label: "Signal end event",
      actionName: "replace-with-signal-end",
      className: "bpmn-icon-end-event-signal",
      target: {
        type: "bpmn:EndEvent",
        eventDefinitionType: "bpmn:SignalEventDefinition"
      }
    }
  ],
  "bpmn:ErrorEventDefinition": [
    {
      label: "Error start event",
      actionName: "replace-with-error-start",
      className: "bpmn-icon-start-event-error",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:ErrorEventDefinition"
      }
    },
    {
      label: "Error end event",
      actionName: "replace-with-error-end",
      className: "bpmn-icon-end-event-error",
      target: {
        type: "bpmn:EndEvent",
        eventDefinitionType: "bpmn:ErrorEventDefinition"
      }
    }
  ],
  "bpmn:EscalationEventDefinition": [
    {
      label: "Escalation start event",
      actionName: "replace-with-escalation-start",
      className: "bpmn-icon-start-event-escalation",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:EscalationEventDefinition"
      }
    },
    {
      label: "Escalation intermediate throw event",
      actionName: "replace-with-escalation-intermediate-throw",
      className: "bpmn-icon-intermediate-event-throw-escalation",
      target: {
        type: "bpmn:IntermediateThrowEvent",
        eventDefinitionType: "bpmn:EscalationEventDefinition"
      }
    },
    {
      label: "Escalation end event",
      actionName: "replace-with-escalation-end",
      className: "bpmn-icon-end-event-escalation",
      target: {
        type: "bpmn:EndEvent",
        eventDefinitionType: "bpmn:EscalationEventDefinition"
      }
    }
  ],
  "bpmn:CompensateEventDefinition": [
    {
      label: "Compensation start event",
      actionName: "replace-with-compensation-start",
      className: "bpmn-icon-start-event-compensation",
      target: {
        type: "bpmn:StartEvent",
        eventDefinitionType: "bpmn:CompensateEventDefinition"
      }
    },
    {
      label: "Compensation intermediate throw event",
      actionName: "replace-with-compensation-intermediate-throw",
      className: "bpmn-icon-intermediate-event-throw-compensation",
      target: {
        type: "bpmn:IntermediateThrowEvent",
        eventDefinitionType: "bpmn:CompensateEventDefinition"
      }
    },
    {
      label: "Compensation end event",
      actionName: "replace-with-compensation-end",
      className: "bpmn-icon-end-event-compensation",
      target: {
        type: "bpmn:EndEvent",
        eventDefinitionType: "bpmn:CompensateEventDefinition"
      }
    }
  ]
};
var replaceOptions = /* @__PURE__ */ Object.freeze({
  __proto__: null,
  AD_HOC_SUBPROCESS_EXPANDED,
  BOUNDARY_EVENT,
  DATA_OBJECT_REFERENCE,
  DATA_STORE_REFERENCE,
  END_EVENT,
  EVENT_SUB_PROCESS,
  EVENT_SUB_PROCESS_START_EVENT,
  GATEWAY,
  INTERMEDIATE_EVENT,
  PARTICIPANT,
  SEQUENCE_FLOW,
  START_EVENT,
  START_EVENT_SUB_PROCESS,
  SUBPROCESS_EXPANDED,
  TASK,
  TRANSACTION,
  TYPED_EVENT
});
var ALL_OPTIONS = Object.values(replaceOptions);
function getReplaceOptionGroups() {
  return ALL_OPTIONS;
}
function RemoveTemplateReplaceProvider(popupMenu, translate, elementTemplates) {
  this._popupMenu = popupMenu;
  this._translate = translate;
  this._elementTemplates = elementTemplates;
  this.register();
}
RemoveTemplateReplaceProvider.$inject = [
  "popupMenu",
  "translate",
  "elementTemplates"
];
RemoveTemplateReplaceProvider.prototype.register = function() {
  this._popupMenu.registerProvider("bpmn-replace", this);
};
RemoveTemplateReplaceProvider.prototype.getPopupMenuEntries = function(element) {
  return (entries) => {
    let entrySet = Object.entries(entries);
    if (this._elementTemplates && this._elementTemplates.get(element)) {
      this.addPlainElementEntry(element, entrySet, this._translate, this._elementTemplates);
    }
    return entrySet.reduce((entries2, [key, value]) => {
      entries2[key] = value;
      return entries2;
    }, {});
  };
};
RemoveTemplateReplaceProvider.prototype.addPlainElementEntry = function(element, entries, translate, elementTemplates) {
  const replaceOption = this.getPlainEntry(element, entries, translate, elementTemplates);
  if (!replaceOption) {
    return;
  }
  const [
    insertIndex,
    entry
  ] = replaceOption;
  entries.splice(insertIndex, 0, [entry.id, entry]);
};
RemoveTemplateReplaceProvider.prototype.getPlainEntry = function(element, entries, translate, elementTemplates) {
  const {
    options,
    option,
    optionIndex
  } = findReplaceOptions(element) || {};
  if (!options) {
    return null;
  }
  const entry = {
    id: "replace-remove-element-template",
    action: () => {
      elementTemplates.removeTemplate(element);
    },
    label: translate(option.label),
    className: option.className
  };
  const previousIndex = getOptionIndex(options, optionIndex - 1, entries);
  if (previousIndex) {
    return [
      previousIndex + 1,
      entry
    ];
  }
  const nextIndex = getOptionIndex(options, optionIndex + 1, entries);
  if (nextIndex) {
    return [
      nextIndex,
      entry
    ];
  }
  return [
    0,
    entry
  ];
};
function findReplaceOptions(element) {
  const isSameType = (element2, option) => option.target && !isDifferentType(element2)(option);
  return getReplaceOptionGroups().reduce((result, options) => {
    if (result) {
      return result;
    }
    const optionIndex = options.findIndex((option) => isSameType(element, option));
    if (optionIndex === -1) {
      return;
    }
    return {
      options,
      option: options[optionIndex],
      optionIndex
    };
  }, null);
}
function getOptionIndex(options, index, entries) {
  const option = options[index];
  if (!option) {
    return false;
  }
  return entries.findIndex(
    ([key]) => key === option.actionName
  );
}
var RemoveTemplatesModule = {
  __init__: ["removeTemplateReplaceProvider"],
  removeTemplateReplaceProvider: ["type", RemoveTemplateReplaceProvider]
};
export {
  index$1 as CreateAppendAnythingModule,
  RemoveTemplatesModule
};
//# sourceMappingURL=/assets/create_append_anything.js.map
