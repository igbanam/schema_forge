# frozen_string_literal: true

require "fileutils"

module SchemaForge
  module Writer
    module_function

    def write(output_dir, source_path, content)
      FileUtils.mkdir_p(output_dir)
      base = File.basename(source_path, ".*")
      target = File.join(output_dir, "#{base}.rb")
      File.write(target, content)
      target
    end
  end
end
