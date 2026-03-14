# frozen_string_literal: true

require "spec_helper"

describe(Jekyll::Converters::Markdown::CommonMark) do
  let(:options) { {} }
  let(:plugins) { nil }
  let(:config) do
    cm = { "options" => options }
    cm["plugins"] = plugins unless plugins.nil?
    { "commonmark" => cm }
  end
  let(:commonmark) { described_class.new(config) }

  context "with default configuration" do
    it "produces the correct heading" do
      actual = commonmark.convert("# Heading")
      expect(actual).to match(%r!<h1[ >]!)
      expect(actual).to include("Heading")
      expect(actual).to include('<a href="#heading"')
      expect(actual).to include('id="heading"')
    end

    it "treats double linebreaks as a new paragraph" do
      actual = commonmark.convert("a\n\nb")
      expected = "<p>a</p>\n<p>b</p>"
      expect(actual).to match(expected)
    end

    it "escapes quotes" do
      actual = commonmark.convert('"SmartyPants"')
      expected = "<p>&quot;SmartyPants&quot;</p>"
      expect(actual).to match(expected)
    end
  end

  context "with smart quotes enabled" do
    let(:options) { { "parse" => { "smart" => true } } }

    it "makes quotes curly" do
      actual = commonmark.convert('"SmartyPants"')
      expected = "\u201CSmartyPants\u201D"
      expect(actual).to include(expected)
    end
  end

  context "with hardbreaks enabled" do
    let(:options) { { "render" => { "hardbreaks" => true } } }

    it "treats newlines as hardbreaks" do
      actual = commonmark.convert("a\nb")
      expect(actual).to include("<br />")
    end
  end

  context "with hardbreaks disabled" do
    let(:options) { { "render" => { "hardbreaks" => false } } }

    it "does not treat newlines as hardbreaks" do
      actual = commonmark.convert("a\nb")
      expect(actual).not_to include("<br")
      expect(actual).to match("<p>a\nb</p>")
    end
  end

  context "with autolink enabled" do
    let(:options) { { "extension" => { "autolink" => true } } }

    it "links urls" do
      actual = commonmark.convert("https://example.com")
      expected = '<a href="https://example.com">https://example.com</a>'
      expect(actual).to include(expected)
    end
  end

  context "with autolink disabled" do
    let(:options) { { "extension" => { "autolink" => false } } }

    it "does not link urls" do
      actual = commonmark.convert("https://example.com")
      expect(actual).not_to include("<a")
    end
  end

  context "with syntax highlighting disabled" do
    let(:plugins) { { "syntax_highlighter" => nil } }

    it "renders code blocks without highlighting" do
      actual = commonmark.convert("```yaml\ntitle: Test\n```\n")
      expect(actual).to include("<pre")
      expect(actual).to include("<code>")
      expect(actual).not_to include("<span")
    end
  end

  context "with syntax highlighting enabled" do
    it "renders code blocks with highlighting" do
      actual = commonmark.convert("```yaml\ntitle: Test\n```\n")
      expect(actual).to include("<pre")
      expect(actual).to include("<span")
    end
  end

  known_keys = {
    "parse"     => "smart",
    "render"    => "hardbreaks",
    "extension" => "autolink",
  }

  %w(parse render extension).each do |section|
    context "with unknown option key in '#{section}'" do
      let(:options) { { section => { "nonexistent_option" => true } } }

      it "warns about the unknown key with valid alternatives" do
        expect(Jekyll.logger).to receive(:warn).with(
          "CommonMark:",
          "'nonexistent_option' is not a valid option for '#{section}'"
        )
        expect(Jekyll.logger).to receive(:info).with(
          "Valid #{section} options:",
          a_string_including(known_keys[section])
        )
        actual = commonmark.convert("# Heading")
        expect(actual).to include("Heading")
      end
    end
  end

  context "with unknown option section" do
    let(:options) { { "bogus" => { "foo" => true } } }

    it "warns about the unknown section with valid alternatives" do
      expect(Jekyll.logger).to receive(:warn).with(
        "CommonMark:", "'bogus' is not a valid option section"
      )
      expect(Jekyll.logger).to receive(:info).with(
        "Valid sections:", %r!parse, render, extension!
      )
      actual = commonmark.convert("# Heading")
      expect(actual).to include("Heading")
    end
  end

  context "with invalid option values" do
    let(:options) { { "render" => "not_a_hash" } }

    it "logs an error and raises" do
      expect(Jekyll.logger).to receive(:error).with(
        "CommonMark:", %r!Failed to convert markdown!
      )
      expect(Jekyll.logger).to receive(:error).with(
        "CommonMark:", %r!Check your 'commonmark' configuration!
      )
      expect { commonmark.convert("# Heading") }.to raise_error(NoMethodError)
    end
  end

  context "with invalid config" do
    let(:config) { "DEFAULT" }

    it "renders correct markup" do
      actual = commonmark.convert("# Heading\n\nhttps://example.com")
      expect(actual).to include("Heading")
      expect(actual).to include("https://example.com")
    end
  end

  context "with empty config" do
    let(:config) { { "commonmark" => nil } }

    it "renders correct markup" do
      actual = commonmark.convert("# Heading")
      expect(actual).to include("Heading")
    end
  end

  context "with nil options" do
    let(:config) { { "commonmark" => { "options" => nil } } }

    it "renders correct markup" do
      actual = commonmark.convert("# Heading")
      expect(actual).to include("Heading")
    end
  end
end
