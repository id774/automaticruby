# -*- coding: utf-8 -*-
# Name::        Automatic::Plugin::Filter::Ignore
# Author:       id774 (More info: https://id774.net)
# Source Code:: https://github.com/id774/automaticruby
# License::     The GPL version 3, or LGPL version 3 (Dual License).
# Contact::     idnanashi@gmail.com
# Created::     Feb 24, 2012
# Updated::     Jan 19, 2013
# Copyright::   Copyright (c) 2012-2026 Automatic Ruby Developers.

require File.expand_path(File.dirname(__FILE__) + '../../../spec_helper')

require 'filter/ignore'

describe Automatic::Plugin::FilterIgnore do

  context "with exclusion by title" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'title' => [""],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com", "foo" }
          feed { item "http://google.com", "hi" }
        })
    }

    describe "#run" do
      its(:run) { should have(0).feeds }
    end
  end

  context "with exclusion by title" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'title' => ["foo"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com", "foo" }
          feed { item "http://google.com", "hi" }
        })
    }

    describe "#run" do
      its(:run) { should have(1).feeds }
    end
  end

  context "with exclusion by title" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'title' => ["o"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com", "foo" }
          feed { item "http://google.com", "hi" }
        })
    }

    describe "#run" do
      its(:run) { should have(1).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["comment"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(2).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["comment"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com/comment" }
        })
    }

    describe "#run" do
      its(:run) { should have(1).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["hoge"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(2).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["hoge"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com/hoge" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(1).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["github"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(1).feeds }
    end
  end

  context "with exclusion by links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => [""],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(0).feeds }
    end
  end

  context "with exclusion by description" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'description' => ["comment"],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(2).feeds }
    end
  end

  context "with exclusion by description" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'description' => [""],
      },
        AutomaticSpec.generate_pipeline {
          feed { item "http://github.com" }
          feed { item "http://google.com" }
        })
    }

    describe "#run" do
      its(:run) { should have(0).feeds }
    end
  end

  context "with exclusion by description" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'description' => ["bbb"],
      },
        AutomaticSpec.generate_pipeline {
          # url, title, description, pubDate, author, source, enclosure
          feed {
            item "http://hogefuga.com", "",
            "aaabbbccc"
          }
          feed {
            item "http://aaabbbccc.com", "",
            "hogefugahoge"
          }
          feed {
            item "http://aaabbbccc.com", "",
            "aaaccc"
          }
          feed {
            item "http://aaaccc.com", "",
            "aaabbbccc"
          }
        }
      )}

    describe "#run" do
      its(:run) { should have(2).feeds }
    end
  end

  context "with exclusion by description" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'description' => ["aaaa"],
      },
        AutomaticSpec.generate_pipeline {
          feed {
            item "http://hogefuga.com", "",
            "aaaabbbccc"
          }
          feed {
            item "http://aaaabbbccc.com", "",
            "hogefugahoge"
          }
          feed {
            item "http://aaabbbccc.com", "",
            "aaaaaaaaaacccdd"
          }
          feed {
            item "http://aaaaccc.com", "",
            "aabbbccc"
          }
          feed {
            item "http://aaaaccc.com", "",
            "aabbbcccdd"
          }
        }
      )}

    describe "#run" do
      its(:run) { should have(3).feeds }
    end
  end

  context "when excluding individual items by their links" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'link' => ["dddd"],
      },
        AutomaticSpec.generate_pipeline {
          feed {
            item "http://hogefuga.com", "",
            "aaaabbbccc"
            item "http://hogefuga.com", "",
            "aaaabbbcccdddd"
          }
          feed {
            item "http://aaaabbbccc.com", "",
            "hogefugahoge"
          }
          feed {
            item "http://aaabbbcccdddd.com", "",
            "aaaaaaaaaacccdd"
          }
          feed {
            item "http://aaaaccc.com", "",
            "aabbbccc"
            item "http://aabbcccdddd.com", "",
            "aabbbcccddd"
          }
          feed {
            item "http://cccdddd.com", "",
            "aabbbcccdd"
          }
        }
      )}

    describe "#run" do
      its(:run) { should have(3).feeds }
    end
  end

  context "when excluding individual items by their descriptions" do
    subject {
      Automatic::Plugin::FilterIgnore.new({
        'description' => ["aaaa"],
      },
        AutomaticSpec.generate_pipeline {
          feed {
            item "http://hogefuga.com", "",
            "aaaabbbccc"
          }
          feed {
            item "http://aaaabbbccc.com", "",
            "hogefugahoge"
          }
          feed {
            item "http://aaabbbccc.com", "",
            "aaaaaaaaaacccdd"
          }
          feed {
            item "http://aaccc.com", "",
            "aaaabbbccc"
            item "http://aabbccc.com", "",
            "aabbbccc"
          }
          feed {
            item "http://cccddd.com", "",
            "aabbbcccdd"
          }
        }
      )}

    describe "#run" do
      its(:run) { should have(3).feeds }
    end
  end
end
