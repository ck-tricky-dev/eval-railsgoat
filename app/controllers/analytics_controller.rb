# frozen_string_literal: true
class AnalyticsController < ApplicationController
  skip_before_action :has_info
  before_action :administrative

  def dashboard
    @total_logins = Analytics.count
    @recent_logins = Analytics.where("created_at > ?", 30.days.ago).count
    @top_referrers = Analytics.group(:referrer).order("count_all DESC").limit(10).count
    @browser_stats = Analytics.group(:user_agent).order("count_all DESC").limit(5).count
  end
end
