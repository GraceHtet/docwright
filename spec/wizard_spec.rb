# frozen_string_literal: true

require "rails_helper"
require "tmpdir"
require "stringio"

RSpec.describe Docwright::Wizard do
  let(:tmpdir) { Dir.mktmpdir }

  before { @original_stdin = $stdin }

  after do
    $stdin = @original_stdin
    FileUtils.rm_rf(tmpdir)
  end

  def run_wizard(input)
    original_stdout = $stdout
    $stdin = StringIO.new(input)
    $stdout = StringIO.new
    Dir.chdir(tmpdir) { described_class.new.run }
    $stdout.string
  ensure
    $stdout = original_stdout
  end

  def write_file(rel_path, content)
    path = File.join(tmpdir, rel_path)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end

  describe "first run" do
    it "shows the welcome message when .docwright.yml is missing, even if docs/ exists" do
      write_file("docs/notes.md", "my own notes")

      output = run_wizard("n\n")

      expect(output).to include("DocWright — Rails Documentation Generator")
    end

    it "hides the welcome message when .docwright.yml exists" do
      write_file(".docwright.yml", "features: []\n")

      output = run_wizard("n\n")

      expect(output).not_to include("DocWright — Rails Documentation Generator")
    end
  end

  describe "config file" do
    it "creates .docwright.yml from the template when it is missing" do
      run_wizard("n\n")

      content = File.read(File.join(tmpdir, ".docwright.yml"))
      expect(content).to eq(described_class::DOCWRIGHT_YML_TEMPLATE)
    end

    it "does not overwrite an existing .docwright.yml" do
      write_file(".docwright.yml", "features: []\n")

      run_wizard("n\n")

      content = File.read(File.join(tmpdir, ".docwright.yml"))
      expect(content).to eq("features: []\n")
    end
  end
end
