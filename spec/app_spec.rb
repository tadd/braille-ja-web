# -*- coding: utf-8 -*-
ENV['RACK_ENV'] = 'test'

require_relative '../app'

require 'rspec/core'
require 'rack/test'
require 'json'

describe 'Braille-ja Web' do
  include Rack::Test::Methods

  def app
    Sinatra::Application
  end

  describe 'API' do
    it "translates" do
      get '/translate', text: 'あ'
      expect(last_response).to be_ok
      expect(last_response.content_type).to match %r|application/json|
      expect(JSON.parse(last_response.body)['translated']).to eq '⠁'
    end

    it "translates 100 Japanese characters" do
      get '/translate', text: 'あ' * 100
      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)['translated']).to eq('⠁' * 100)
    end

    [101, 10000].each do |length|
      it "returns a client error for #{length} characters" do
        get '/translate', text: 'あ' * length
        expect(last_response.status).to eq 400
        expect(JSON.parse(last_response.body)['error']).to match /too long/
      end
    end

    it "returns client error unless text specified" do
      get '/translate' # without params
      expect(last_response).to be_client_error
      expect(JSON.parse(last_response.body)['error']).to match /required/
    end

    it 'pings' do
      get '/ping'
      expect(last_response).to be_ok
      expect(last_response.body).to eq 'pong'
      expect(last_response.content_type).to match %r|text/plain|
    end
  end
end
