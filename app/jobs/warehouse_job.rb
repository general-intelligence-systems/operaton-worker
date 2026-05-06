# frozen_string_literal: true

class WarehouseJob < OperatonJob
  self.operaton_topic = "warehouse"

  def execute
    # Auto-completes via base class after_perform hook
  end
end
