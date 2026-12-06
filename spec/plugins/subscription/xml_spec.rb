# -*- coding: utf-8 -*-
# Name::        Automatic::Plugin::Subscription::Xml
# Author:       id774 (More info: https://id774.net)
# Source Code:: https://github.com/id774/automaticruby
# License::     The GPL version 3, or LGPL version 3 (Dual License).
# Contact::     idnanashi@gmail.com
# Created::     Jul 12, 2013
# Updated::     Aug 14, 2026
# Copyright::   Copyright (c) 2012-2026 Automatic Ruby Developers.

require File.expand_path(File.dirname(__FILE__) + '../../../spec_helper')

require 'subscription/xml'

describe Automatic::Plugin::SubscriptionXml do
  context "with empty URLs" do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => [] })
    }

    its(:run) { should be_empty }
  end

  context "with invalid URLs" do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => ["invalid_url"] }
      )
    }

    its(:run) { should be_empty }
  end

  context "with URLs that return invalid XML", :network do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => [
            "https://id774.net"]
        }
      )
    }

    its(:run) { should be_empty }
  end

  context "with URLs that return valid XML", :network do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => [
            "https://id774.net/test/xml/data"],
          'interval' => 1
        }
      )
    }

    its(:run) { should have(1).item }
  end

  context "with URLs that return valid XML and retry settings", :network do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => [
            "https://id774.net/test/xml/data"],
          'interval' => 2,
          'retry' => 3
        }
      )
    }

    its(:run) { should have(1).item }
  end

  context "with an invalid URL and retry settings" do
    subject {
      Automatic::Plugin::SubscriptionXml.new(
        { 'urls' => ["invalid_url"],
          'interval' => 0,
          'retry' => 1
        }
      )
    }

    its(:run) { should be_empty }
  end
end
