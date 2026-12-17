RSpec.describe Foobara::CommandConnectors::Foob do
  let(:argv) do
    [
      "g",
      "ruby-project",
      "-n",
      project_name,
      "--output_directory",
      output_directory,
      "--description",
      description,
      "--author_names",
      "Somebody",
      "--author_emails",
      "some@email.com"
    ]
  end
  let(:project_name) { "some-test-project" }
  let(:output_directory) { "#{__dir__}/../tmp/fake_project_generated_from_test_suite" }
  let(:description) { "some fake project generated from the test suite." }
  let(:foob) { described_class.new(program_name: "foob") }
  let(:response) { foob.run(argv, exit: false) }

  before do
    # rubocop:disable RSpec/AnyInstance
    allow_any_instance_of(
      Foobara::Generators::EmptyRubyProjectGenerator::WriteEmptyRubyProjectToDisk
    ).to receive(:push_to_github).and_return(nil)
    allow_any_instance_of(
      Foobara::Generators::EmptyRubyProjectGenerator::WriteEmptyRubyProjectToDisk
    ).to receive(:git_commit).and_return(nil)
    allow_any_instance_of(
      Foobara::Generators::EmptyRubyProjectGenerator::WriteEmptyRubyProjectToDisk
    ).to receive(:rbenv_bundler_on).and_return(nil)
    allow_any_instance_of(
      Foobara::Generators::EmptyRubyProjectGenerator::WriteEmptyRubyProjectToDisk
    ).to receive(:bundle_install).and_return(nil)

    # rubocop:enable RSpec/AnyInstance

    FileUtils.rm_rf output_directory
  end

  it "can generate thing" do
    expect(response.status).to be(0)

    gemspec_contents = File.read("#{output_directory}/some-test-project.gemspec")

    expect(gemspec_contents).to match(/spec.name = "some-test-project"/)
  end

  context "when calling without inputs" do
    let(:argv) { [] }

    it "gives help output" do
      expect(response.status).to be(0)

      expect(response.request.action).to eq("help")
    end
  end

  context "when the action prefix matches multiple actions" do
    let(:argv) { [""] }

    it "treats it as a command name" do
      expect(response.status).to_not be(0)
      expect(response.request.action).to eq("run")
      expect(response.request.argument).to eq("")
    end
  end

  context "when the action prefix matches no actions" do
    let(:argv) { ["not-an-action"] }

    it "treats it as a command name" do
      expect(response.status).to_not be(0)
      expect(response.request.action).to eq("run")
      expect(response.request.argument).to eq("not-an-action")
    end
  end

  context "when giving g but nothing else" do
    let(:argv) { ["g"] }

    it "gives help output" do
      expect(response.status).to_not be(0)

      expect(response.body).to include("Usage: foob generate")
    end
  end

  context "when generator key is bad" do
    let(:argv) { ["g", "bad-key"] }

    it "gives relevant error" do
      expect(response.status).to_not be(0)

      expect(response.body).to include("Generator not found: bad-key")
    end
  end

  context "when generator key is correct but not arguments" do
    let(:argv) { ["generate", "ruby-project"] }

    it "gives relevant error" do
      expect(response.status).to_not be(0)

      expect(response.body).to include("Missing required attribute")
    end
  end

  context "when asking for help with a generator key" do
    let(:argv) do
      ["help", "ruby-project"]
    end

    it "gives relevant help" do
      expect(response.status).to be(0)

      expect(response.body).to include("--output-directory")
    end

    context "when generator key is bad" do
      let(:argv) { ["help", "bad-key"] }

      it "gives relevant error" do
        expect(response.status).to be(0)

        expect(response.body).to include("WARNING: Unexpected argument: bad-key")
      end
    end
  end

  context "when asking for the version of foob" do
    let(:argv) { ["--version"] }

    it "gives version number" do
      expect(response.status).to be(0)
      expect(response.body).to eq(Foobara::Foob::VERSION)
    end

    context "with short option" do
      let(:argv) { ["v"] }

      it "gives version number" do
        expect(response.status).to be(0)
        expect(response.body).to eq(Foobara::Foob::VERSION)
      end
    end
  end

  describe "#generator_key_to_command_class" do
    let(:foob) { described_class.new }
    let(:generator_class) { foob.generator_key_to_command_class(generator_key) }

    context "when generator has an array of keys" do
      before do
        stub_class(:GeneratorWithArrayOfKeys, Foobara::Generators::WriteGeneratedFilesToDisk) do
          class << self
            def generator_key
              ["not_deprecated", "deprecated"]
            end
          end
        end
      end

      context "when using the first key" do
        let(:generator_key) { "not_deprecated" }

        it "is not deprecated" do
          expect(generator_class).to be(GeneratorWithArrayOfKeys)
        end
      end

      context "when not using the first key" do
        before { allow(foob).to receive(:warn) }

        let(:generator_key) { "deprecated" }

        it "is not deprecated" do
          expect(generator_class).to be(GeneratorWithArrayOfKeys)
        end
      end
    end
  end

  context "when asking for help without --verbose" do
    let(:argv) { ["help"] }

    it "shows only the basic global options" do
      expect(response.body).to include("--help", "--verbose", "--version")
      expect(response.body).to_not include("--entity-depth", "--stdin", "--list")
    end
  end

  context "when asking for help with --verbose after the action" do
    let(:argv) { ["help", "--verbose"] }

    it "shows all global options" do
      expect(response.body).to include("--entity-depth", "--stdin", "--list")
    end
  end

  context "when asking for help with --verbose before the action" do
    let(:argv) { ["--verbose", "help"] }

    it "shows all global options" do
      expect(response.body).to include("--entity-depth", "--stdin", "--list")
    end
  end
end
