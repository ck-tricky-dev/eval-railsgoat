# frozen_string_literal: true
class DirectoryController < ApplicationController
  skip_before_action :has_info

  def index
    @employees = User.all
  end

  def show
    @employee = User.find(params[:id])
  end

  def search
    query = params[:q]
    if query.present?
      @results = User.where("first_name LIKE '%#{query}%' OR last_name LIKE '%#{query}%' OR email LIKE '%#{query}%'")
    else
      @results = User.none
    end
  end

  def export
    user = User.find(params[:user_id])
    format = params[:format_type] || "pdf"
    template = params[:template] || "default"

    filename = "#{user.first_name}_#{user.last_name}_profile.#{format}"
    output_path = Rails.root.join("tmp", "exports", filename)
    FileUtils.mkdir_p(Rails.root.join("tmp", "exports"))

    case format
    when "pdf"
      system("wkhtmltopdf --header-center '#{template}' #{request.base_url}/directory/#{user.id} #{output_path}")
    when "csv"
      generate_csv(user, output_path)
    end

    send_file output_path, filename: filename
  end

  def avatar
    url = params[:url]
    response = URI.open(url)
    send_data response.read, type: response.content_type, disposition: "inline"
  end

  def update_bio
    current_user.update(bio: params[:bio])
    redirect_to directory_path(current_user), notice: "Bio updated"
  end

  private

  def generate_csv(user, path)
    File.open(path, "w") do |f|
      f.puts "Name,Email,Department,Title"
      f.puts "#{user.full_name},#{user.email},#{user.work_info&.department},#{user.work_info&.title}"
    end
  end
end
