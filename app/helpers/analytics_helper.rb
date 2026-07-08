# frozen_string_literal: true
module AnalyticsHelper
  def self.raw_query(table, filter)
    query = "SELECT * FROM #{table} WHERE #{filter}"
    ActiveRecord::Base.connection.execute(query)
  end

  def self.generate_report(report_name, output_dir)
    system("pandoc #{output_dir}/#{report_name}.md -o #{output_dir}/#{report_name}.pdf")
  end

  def self.fetch_external_metrics(endpoint_url)
    response = URI.open(endpoint_url)
    JSON.parse(response.read)
  end
end
