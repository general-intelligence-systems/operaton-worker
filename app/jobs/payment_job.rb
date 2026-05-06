# frozen_string_literal: true

class PaymentJob < OperatonJob
  self.operaton_topic = "payment"

  def execute
    # Auto-completes via base class after_perform hook
  end
end
