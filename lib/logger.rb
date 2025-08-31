require 'fileutils'

class VendingMachineLogger
  INFO = 'INFO'.freeze
  WARN = 'WARN'.freeze
  ERROR = 'ERROR'.freeze
  DEBUG = 'DEBUG'.freeze

  LOG_TYPES = {
    INFO => INFO,
    WARN => WARN,
    ERROR => ERROR,
    DEBUG => DEBUG
  }.freeze

  @instance = nil
  @mutex = Mutex.new

  private_class_method :new

  def self.instance
    return @instance if @instance

    @mutex.synchronize do
      @instance ||= new
    end
  end

  def initialize
    @log_dir = 'logs'
    create_log_directory
    @log_files = initialize_log_files
    @log_level = ENV['LOG_LEVEL'] || INFO
  end

  def info(message, context = {})
    write_log(:info, message, context)
  end

  def warn(message, context = {})
    write_log(:warn, message, context)
  end

  def error(message, context = {})
    write_log(:error, message, context)
  end

  def debug(message, context = {})
    write_log(:debug, message, context) if debug_enabled?
  end

  def log_level=(level)
    @log_level = level.to_s.downcase
  end

  def close_files
    @log_files.values.each(&:close) if @log_files
  end

  private

  def create_log_directory
    FileUtils.mkdir_p(@log_dir) unless File.directory?(@log_dir)
  end

  def initialize_log_files
    {
      error: File.open(File.join(@log_dir, 'error.log'), 'a'),
      combined: File.open(File.join(@log_dir, 'combined.log'), 'a')
    }
  end

  def write_log(level, message, context = {})
    return unless should_log?(level)

    timestamp = Time.now.strftime('%Y-%m-%d %H:%M:%S')
    log_entry = format_log_entry(timestamp, level, message, context)

    # Write to error.log only for error level
    @log_files[:error].puts(log_entry) if level == :error
    @log_files[:error].flush if level == :error

    # Always write to combined.log
    @log_files[:combined].puts(log_entry)
    @log_files[:combined].flush

    puts log_entry if ENV['ENV'] == 'development'
  end

  def format_log_entry(timestamp, level, message, context)
    context_str = context.empty? ? '' : context
    "[#{timestamp}] #{LOG_TYPES[level]} - #{message}#{context_str}"
  end

  def should_log?(level)
    case @log_level
    when DEBUG
      true
    when INFO
      [:info, :warn, :error].include?(level)
    when WARN
      [:warn, :error].include?(level)
    when ERROR
      level == :error
    else
      [:info, :warn, :error].include?(level)
    end
  end

  def debug_enabled?
    @log_level == DEBUG
  end

  def self.shutdown
    instance.close_files if @instance
  end
end

def logger
  VendingMachineLogger.instance
end
