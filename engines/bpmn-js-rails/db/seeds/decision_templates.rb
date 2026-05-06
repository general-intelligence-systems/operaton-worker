# frozen_string_literal: true

discount_dmn = <<~DMN
  <?xml version="1.0" encoding="UTF-8"?>
  <definitions xmlns="https://www.omg.org/spec/DMN/20191111/MODEL/"
               xmlns:dmndi="https://www.omg.org/spec/DMN/20191111/DMNDI/"
               xmlns:dc="http://www.omg.org/spec/DMN/20180521/DC/"
               id="Definitions_1"
               name="definitions"
               namespace="http://camunda.org/schema/1.0/dmn">
    <decision id="DiscountDecision" name="Discount Decision">
      <decisionTable id="DecisionTable_1" hitPolicy="FIRST">
        <input id="Input_1" label="Order Total">
          <inputExpression id="InputExpression_1" typeRef="double">
            <text>orderTotal</text>
          </inputExpression>
        </input>
        <input id="Input_2" label="Customer Type">
          <inputExpression id="InputExpression_2" typeRef="string">
            <text>customerType</text>
          </inputExpression>
        </input>
        <output id="Output_1" label="Discount %" name="discount" typeRef="double" />
        <rule id="Rule_1">
          <inputEntry id="UnaryTests_1"><text>&gt;= 1000</text></inputEntry>
          <inputEntry id="UnaryTests_2"><text>"vip"</text></inputEntry>
          <outputEntry id="LiteralExpression_1"><text>20</text></outputEntry>
        </rule>
        <rule id="Rule_2">
          <inputEntry id="UnaryTests_3"><text>&gt;= 500</text></inputEntry>
          <inputEntry id="UnaryTests_4"><text>"vip"</text></inputEntry>
          <outputEntry id="LiteralExpression_2"><text>15</text></outputEntry>
        </rule>
        <rule id="Rule_3">
          <inputEntry id="UnaryTests_5"><text>&gt;= 1000</text></inputEntry>
          <inputEntry id="UnaryTests_6"><text></text></inputEntry>
          <outputEntry id="LiteralExpression_3"><text>10</text></outputEntry>
        </rule>
        <rule id="Rule_4">
          <inputEntry id="UnaryTests_7"><text></text></inputEntry>
          <inputEntry id="UnaryTests_8"><text></text></inputEntry>
          <outputEntry id="LiteralExpression_4"><text>0</text></outputEntry>
        </rule>
      </decisionTable>
    </decision>
    <dmndi:DMNDI>
      <dmndi:DMNDiagram id="DMNDiagram_1">
        <dmndi:DMNShape id="DMNShape_1" dmnElementRef="DiscountDecision">
          <dc:Bounds height="80" width="180" x="250" y="300" />
        </dmndi:DMNShape>
      </dmndi:DMNDiagram>
    </dmndi:DMNDI>
  </definitions>
DMN

BpmnJsRails::DecisionTemplate.find_or_create_by!(name: "Discount Decision") do |t|
  t.description = "Calculates discount percentage based on order total and customer type"
  t.xml = discount_dmn
end

BpmnJsRails::DecisionTemplate.find_or_create_by!(name: "Blank Decision") do |t|
  t.description = "An empty decision table"
  t.xml = BpmnJsRails::Decision::DEFAULT_XML
end

puts "  Seeded 2 decision templates"
