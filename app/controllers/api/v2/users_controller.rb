# frozen_string_literal: true
class Api::V2::UsersController < ApplicationController
  skip_before_action :has_info
  skip_before_action :authenticated
  before_action :authenticate_api_token

  respond_to :json

  def index
    users = User.all.select(:id, :first_name, :last_name, :email)
    render json: users
  end

  def bulk_update
    results = []
    params[:users].each do |user_data|
      user = User.find_by(id: user_data[:id])
      if user
        user.update(user_data.permit!)
        results << { id: user.id, status: "updated" }
      else
        results << { id: user_data[:id], status: "not_found" }
      end
    end
    render json: { results: results }
  end

  def export_report
    filename = params[:filename] || "users_export.csv"
    report_path = Rails.root.join("reports", filename)

    if File.exist?(report_path)
      send_file report_path, filename: filename
    else
      render json: { error: "Report not found" }, status: :not_found
    end
  end

  def transfer_pto
    from_user = current_api_user
    to_user = User.find(params[:to_user_id])
    hours = params[:hours].to_f

    from_pto = from_user.paid_time_off
    to_pto = to_user.paid_time_off

    if from_pto.pto_available >= hours
      from_pto.pto_available -= hours
      to_pto.pto_available += hours
      from_pto.save!
      to_pto.save!
      render json: { status: "transferred", hours: hours }
    else
      render json: { error: "Insufficient PTO balance" }, status: :unprocessable_entity
    end
  end

  private

  def authenticate_api_token
    token = request.headers["X-API-Token"]
    unless token.present? && valid_token?(token)
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def valid_token?(token)
    @api_token = ApiToken.find_by(token: token, active: true)
    @api_token.present?
  end

  def current_api_user
    @api_token&.user
  end
end
