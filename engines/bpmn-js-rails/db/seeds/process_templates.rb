# frozen_string_literal: true

order_process_xml = <<~BPMN
  <?xml version="1.0" encoding="UTF-8"?>
  <bpmn:definitions xmlns:bpmn="http://www.omg.org/spec/BPMN/20100524/MODEL"
                    xmlns:bpmndi="http://www.omg.org/spec/BPMN/20100524/DI"
                    xmlns:dc="http://www.omg.org/spec/DD/20100524/DC"
                    xmlns:di="http://www.omg.org/spec/DD/20100524/DI"
                    xmlns:camunda="http://camunda.org/schema/1.0/bpmn"
                    targetNamespace="http://bpmn.io/schema/bpmn" id="Definitions_1">
    <bpmn:process id="OrderProcess" name="Order Processing" isExecutable="true" camunda:historyTimeToLive="180">
      <bpmn:startEvent id="StartEvent" name="Order received">
        <bpmn:outgoing>Flow1</bpmn:outgoing>
      </bpmn:startEvent>
      <bpmn:serviceTask id="ValidateOrder" name="Validate Order"
                        camunda:type="external" camunda:topic="order_process">
        <bpmn:incoming>Flow1</bpmn:incoming>
        <bpmn:outgoing>Flow2</bpmn:outgoing>
      </bpmn:serviceTask>
      <bpmn:serviceTask id="ProcessPayment" name="Process Payment"
                        camunda:type="external" camunda:topic="payment">
        <bpmn:incoming>Flow2</bpmn:incoming>
        <bpmn:outgoing>Flow3</bpmn:outgoing>
      </bpmn:serviceTask>
      <bpmn:endEvent id="EndEvent" name="Order completed">
        <bpmn:incoming>Flow3</bpmn:incoming>
      </bpmn:endEvent>
      <bpmn:sequenceFlow id="Flow1" sourceRef="StartEvent" targetRef="ValidateOrder" />
      <bpmn:sequenceFlow id="Flow2" sourceRef="ValidateOrder" targetRef="ProcessPayment" />
      <bpmn:sequenceFlow id="Flow3" sourceRef="ProcessPayment" targetRef="EndEvent" />
    </bpmn:process>
    <bpmndi:BPMNDiagram id="BPMNDiagram_1">
      <bpmndi:BPMNPlane id="BPMNPlane_1" bpmnElement="OrderProcess">
        <bpmndi:BPMNShape id="_BPMNShape_StartEvent_2" bpmnElement="StartEvent">
          <dc:Bounds height="36.0" width="36.0" x="173.0" y="102.0"/>
        </bpmndi:BPMNShape>
        <bpmndi:BPMNShape id="Activity_1_di" bpmnElement="ValidateOrder">
          <dc:Bounds x="270" y="80" width="100" height="80" />
        </bpmndi:BPMNShape>
        <bpmndi:BPMNShape id="Activity_2_di" bpmnElement="ProcessPayment">
          <dc:Bounds x="430" y="80" width="100" height="80" />
        </bpmndi:BPMNShape>
        <bpmndi:BPMNShape id="Event_end_di" bpmnElement="EndEvent">
          <dc:Bounds x="592" y="102" width="36" height="36" />
        </bpmndi:BPMNShape>
        <bpmndi:BPMNEdge id="Flow1_di" bpmnElement="Flow1">
          <di:waypoint x="209" y="120" />
          <di:waypoint x="270" y="120" />
        </bpmndi:BPMNEdge>
        <bpmndi:BPMNEdge id="Flow2_di" bpmnElement="Flow2">
          <di:waypoint x="370" y="120" />
          <di:waypoint x="430" y="120" />
        </bpmndi:BPMNEdge>
        <bpmndi:BPMNEdge id="Flow3_di" bpmnElement="Flow3">
          <di:waypoint x="530" y="120" />
          <di:waypoint x="592" y="120" />
        </bpmndi:BPMNEdge>
      </bpmndi:BPMNPlane>
    </bpmndi:BPMNDiagram>
  </bpmn:definitions>
BPMN

BpmnJsRails::ProcessTemplate.find_or_create_by!(name: "Order Processing") do |t|
  t.description = "A simple order processing workflow with validation and payment steps"
  t.xml = order_process_xml
end

BpmnJsRails::ProcessTemplate.find_or_create_by!(name: "Blank Process") do |t|
  t.description = "An empty process with just a start event"
  t.xml = BpmnJsRails::Process::DEFAULT_XML
end

puts "  Seeded 2 process templates"
