# frozen_string_literal: true

class GatewayDecorator < BillingDecorator
  delegate_all
  decorates Gateway

  decorates_association :contractor, with: ContractorDecorator
  decorates_association :scheduler, with: SystemSchedulerDecorator

  def decorated_display_name
    if !enabled?
      h.content_tag(:font, display_name, color: :red)
    elsif locked?
      h.content_tag(:font, display_name, color: :orange)
    else
      display_name
    end
  end

  def decorated_termination_display_name
    if !enabled? || !allow_termination
      h.content_tag(:font, display_name, color: :red)
    elsif locked?
      h.content_tag(:font, display_name, color: :orange)
    else
      display_name
    end
  end

  def decorated_origination_display_name
    if !enabled? || !allow_origination
      h.content_tag(:font, display_name, color: :red)
    else
      display_name
    end
  end

  def formatted_contact_params
    contact_params&.join(';')
  end
end
