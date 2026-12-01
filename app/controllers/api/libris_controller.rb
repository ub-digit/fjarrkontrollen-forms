require 'rest-client'
class Api::LibrisController < ApplicationController
  def show
    isbn = params[:id]
    # remove any hyphen, dash  and whitespace
    isbn = isbn.gsub(/[-\u2013\s]/, '')
    if isbn.blank?
      render json: {error: "Invalid ISBN"}, status: 400
      return
    end
    begin
      response = RestClient.get "https://libris.kb.se/api/sv/supersearch?_q=isbn%3A(#{URI.encode_www_form_component(isbn)})&_limit=1"
      data = JSON.parse(response.body)
      json = {}
      item = data['items'].first
      # If no items are found, return an error
      if item.nil?
        render json: {error: "No book found for ISBN #{isbn}"}, status: 404
        return
      end

      # Concat main title and subtitle to get the full title
      title_block = item['card-heading']['_display'].first['_value'] rescue nil
      main_title = title_block['_display'].find { |d| d['_prop'] == 'mainTitle' }['_value'] rescue nil
      subtitle = title_block['_display'].find { |d| d['_prop'] == 'subtitle' }['_value'] rescue nil
      json[:title] = [main_title, subtitle].compact.join(' : ') rescue nil

      # Get authors, if more than one, take the first five, coma separated
      contributions = item['card-body']['_display'].select { |d| d['_prop'] == 'contribution' }.map { |c| c['_value'] }.flatten rescue []
      authors = contributions.map do |contribution|
        agent = contribution['_display'].find { |d| d['_prop'] == 'agent' }['_value'] rescue nil
        given_name = agent['_display'].find { |d| d['_prop'] == 'givenName' }['_value'] rescue nil
        family_name = agent['_display'].find { |d| d['_prop'] == 'familyName' }['_value'] rescue nil
        [given_name, family_name].compact.join(' ')
      end.compact.first(5)
      json[:authors] = authors.join(', ') rescue nil

      # Get publication year
      publication_block = item['web-card-footer']['_display'].find { |d| d['_prop'] == 'hasInstance' }['_value'] rescue nil
      publication_info = publication_block['_display'].find { |d| d['_prop'] == 'publication' }['_value'] rescue nil
      year = publication_info['_display'].find { |d| d['_prop'] == 'year' }['_value'] rescue nil
      json[:pubyear] = year rescue nil

      json[:isbn] = isbn

      render json: json, status: 200
    rescue RestClient::Exception => e
      render json: {error: e.message}, status: e.http_code
    end
  end
end