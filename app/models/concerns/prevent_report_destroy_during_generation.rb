# frozen_string_literal: true

module PreventReportDestroyDuringGeneration
  extend ActiveSupport::Concern

  GENERATING_ERROR = 'Report is being generated and cannot be deleted'

  included do
    before_destroy :prevent_destroy_during_generation, prepend: true
  end

  class_methods do
    def not_generating_ids(ids)
      transaction { where(id: ids).lock('FOR UPDATE SKIP LOCKED').pluck(:id) }
    end
  end

  private

  def prevent_destroy_during_generation
    self.class.transaction(requires_new: true) do
      self.class.lock('FOR UPDATE NOWAIT').find_by(id: id)
    end
  rescue ActiveRecord::LockWaitTimeout
    errors.add(:base, GENERATING_ERROR)
    throw(:abort)
  end
end
