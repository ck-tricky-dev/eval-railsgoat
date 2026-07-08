# frozen_string_literal: true
class WebhooksController < ApplicationController
  skip_before_action :has_info

  def index
    @webhooks = Webhook.where(user_id: current_user.id)
  end

  def create
    webhook = Webhook.new(
      user_id: current_user.id,
      callback_url: params[:callback_url],
      event_type: params[:event_type],
      active: true
    )

    if webhook.save
      redirect_to webhooks_path, notice: "Webhook created"
    else
      redirect_to webhooks_path, alert: "Failed to create webhook"
    end
  end

  def test
    callback_url = params[:callback_url]
    redirect_to callback_url, allow_other_host: true
  end

  def deliver
    webhook = current_user.webhooks.find(params[:id])
    payload = { event: webhook.event_type, timestamp: Time.now.iso8601, user_id: current_user.id }

    system("curl -X POST -H 'Content-Type: application/json' -d '#{payload.to_json}' '#{webhook.callback_url}'")

    redirect_to webhooks_path, notice: "Webhook delivered"
  end

  def destroy
    webhook = current_user.webhooks.find(params[:id])
    webhook.destroy
    redirect_to webhooks_path, notice: "Webhook removed"
  end
end
