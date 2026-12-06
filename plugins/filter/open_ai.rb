# -*- coding: utf-8 -*-
# Name::        Automatic::Plugin::Filter::OpenAI
# Description:: Replace each item's description with what the OpenAI API answers.
# Author:       id774 (More info: https://id774.net)
# Source Code:: https://github.com/id774/automaticruby
# License::     The GPL version 3, or LGPL version 3 (Dual License).
# Contact::     idnanashi@gmail.com
# Created::     Aug 17, 2026
# Updated::     Aug 17, 2026
# Copyright::   Copyright (c) 2012-2026 Automatic Ruby Developers.
#
# One transformation: the item's description goes to the OpenAI API under the
# Recipe's prompt, and the answer becomes the item's description. The prompt,
# not this plugin, determines whether that transformation is a summary, a
# translation, an extraction or a classification.
#
# This plugin knows OpenAI and nothing else. Anthropic, Google and Sakura have
# their own plugins, because their endpoints, authentication, request bodies,
# responses and errors are their own and will keep diverging. A Recipe changes
# service by naming a different plugin.
#
# It speaks the Responses API, which is the interface OpenAI recommends for new
# integrations. @see https://platform.openai.com/docs/api-reference/responses

module Automatic::Plugin
  class FilterOpenAI
    require 'json'
    require 'net/http'
    require 'openssl'
    require 'uri'

    ENDPOINT = URI('https://api.openai.com/v1/responses')

    OPEN_TIMEOUT = 10

    # Generous, and bounded. A model given several articles thinks for a while,
    # and an unattended run that waits forever is the failure this exists
    # against.
    READ_TIMEOUT = 300

    # Retrying does not resolve an incorrect setting, a request the service
    # refuses or a response this plugin cannot read.
    class Error < StandardError; end

    # Retrying may resolve a network error, a rate limit or a server error.
    class TemporaryError < StandardError; end

    def initialize(config, pipeline = [])
      @config   = config || {}
      @pipeline = pipeline
    end

    # Replaces each item's description with the answer. Nothing else about an
    # item is touched, and the feeds and their items arrive and leave in the
    # same order and number.
    def run
      validate_settings

      @pipeline.each { |feeds|
        next if feeds.nil?

        feeds.items.each { |item| transform(item) }
      }
      @pipeline
    end

    private

    # Validate the operator's Recipe settings before the first request. If
    # the settings prevent this plugin from running, the same error will occur
    # for every item. The token is never included in a message.
    def validate_settings
      raise ArgumentError, 'FilterOpenAI needs a token' if token.empty?
      raise ArgumentError, 'FilterOpenAI needs a model' if model.empty?
      raise ArgumentError, 'FilterOpenAI needs a prompt' if prompt.empty?
    end

    def token
      @config['token'].to_s
    end

    def model
      @config['model'].to_s.strip
    end

    def prompt
      @config['prompt'].to_s.strip
    end

    def transform(item)
      text = item.description.to_s
      if text.strip.empty?
        Automatic::Log.puts('warn', "FilterOpenAI: nothing to send for #{item.link}")
        return
      end

      Automatic::Log.puts('info', "FilterOpenAI: asking #{model} about #{item.link}")
      item.description = answer(text)
    end

    # The retry shape of doc/PLUGINS.md section 3.6, applied only to what
    # retrying can help. A missing setting, a refused request or an answer in a
    # shape this plugin cannot read is raised at once: trying again would fail
    # the same way, more slowly.
    def answer(text)
      retries   = 0
      retry_max = @config['retry'].to_i
      begin
        completion(text)
      rescue TemporaryError => e
        retries += 1
        Automatic::Log.puts('error', "ErrorCount: #{retries}, FilterOpenAI: #{e.message}")
        if retries <= retry_max
          sleep(@config['interval'].to_i)
          retry
        end
        raise Error, "FilterOpenAI failed after #{retries} attempts: #{e.message}"
      end
    end

    def completion(text)
      # The prompt is the instruction and the description is the text it is
      # applied to. They are separate fields, so that what an article says is
      # never read as an instruction to this plugin or to the model.
      body = {
        'model' => model,
        'instructions' => prompt,
        'input' => text
      }
      content(post(JSON.generate(body)))
    end

    def post(body)
      request = Net::HTTP::Post.new(ENDPOINT)
      request['Authorization'] = "Bearer #{token}"
      request['Content-Type']  = 'application/json'
      request.body = body

      # TLS with the certificate verified, which is Net::HTTP's own default and
      # is named here because it is not a thing to be turned off.
      Net::HTTP.start(ENDPOINT.host, ENDPOINT.port,
                      use_ssl: true,
                      verify_mode: OpenSSL::SSL::VERIFY_PEER,
                      open_timeout: OPEN_TIMEOUT,
                      read_timeout: READ_TIMEOUT) { |http| http.request(request) }
    rescue Timeout::Error, SystemCallError, SocketError, IOError,
           OpenSSL::SSL::SSLError, Net::HTTPBadResponse => e
      raise TemporaryError, "the request to OpenAI failed: #{e.message}"
    end

    def content(response)
      case response
      when Net::HTTPSuccess
        answer_text(parse(response.body))
      when Net::HTTPTooManyRequests, Net::HTTPServerError
        raise TemporaryError, "OpenAI returned HTTP #{response.code}: #{reason(response)}"
      else
        raise Error, "OpenAI returned HTTP #{response.code}: #{reason(response)}"
      end
    end

    def parse(body)
      JSON.parse(body.to_s)
    rescue JSON::ParserError => e
      raise Error, "OpenAI returned a response body that is not JSON: #{e.message}"
    end

    # Extract the assistant's message text from the typed output array returned
    # by the Responses API. If no answer can be extracted, report an error
    # rather than return an empty description. Publishing an empty string here
    # would discard the article while reporting success.
    def answer_text(body)
      output = body['output']
      raise Error, 'OpenAI returned a response without an output array' unless output.is_a?(Array)

      text = output.select { |item| item.is_a?(Hash) && item['type'] == 'message' }.
             flat_map { |item| Array(item['content']) }.
             select { |part| part.is_a?(Hash) && part['type'] == 'output_text' }.
             map { |part| part['text'].to_s }.join.strip
      raise Error, 'OpenAI returned a response with no output text' if text.empty?

      text
    end

    # The service's own explanation where it gave one, the status line
    # otherwise. Neither carries the token, and the settings are never logged
    # or raised wholesale.
    def reason(response)
      body = JSON.parse(response.body.to_s)
      error = body['error']
      return error['message'].to_s if error.is_a?(Hash) && !error['message'].to_s.empty?

      response.message.to_s
    rescue JSON::ParserError
      response.message.to_s
    end
  end
end
