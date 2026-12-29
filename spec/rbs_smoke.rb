require 'xls_function'
raise 'wrong evaluation' unless XlsFunction.evaluate('LEFT("abcde", 1)') == 'a'
raise 'variant mismatch' unless XlsFunction.evaluate('VALUE(x)', variants: { 'x' => '12' }) == 12
raise 'functions metadata' unless XlsFunction.functions.values.all? { |x| x.keys.sort == %i[class description proc] && x[:proc].is_a?(Proc) }
raise 'locale mismatch' unless XlsFunction.current_locale.is_a?(Symbol)
XlsFunction.locale = 'en'
XlsFunction.locale = :ja
XlsFunction.verbose = true
XlsFunction.verbose = nil
old_logger = XlsFunction.logger
sink = Object.new
sink.define_singleton_method(:write) { |log| log }
XlsFunction.logger = sink
raise 'logger mismatch' unless XlsFunction.logger.equal?(sink)
XlsFunction.logger = old_logger
parser = Object.new
def parser.parse(input); input; end
transform = Object.new
def transform.apply(input, _context); Struct.new(:evaluate).new(input); end
XlsFunction.use_parser_factory { parser }
XlsFunction.use_transform_factory { transform }
raise 'factory mismatch' unless XlsFunction.evaluate('  example  ') == 'example'
XlsFunction.use_parser_factory
XlsFunction.use_transform_factory
raise 'reset mismatch' unless XlsFunction.evaluate('LEFT("abcde", 1)') == 'a'
%i[value! num! na div0!].each do |method|
  error = XlsFunction::ErrorValue.public_send(method, ' details')
  raise 'error mismatch' unless error.error? && error.error_info == ' details' && error.to_s.end_with?(' details')
end
puts 'Public API signature runtime smoke: passed'
