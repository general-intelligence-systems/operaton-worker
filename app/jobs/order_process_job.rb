# frozen_string_literal: true

class OrderProcessJob < OperatonJob
  self.operaton_topic = "order_process"

  def execute
    # Auto-completes via base class after_perform hook
  end
end
