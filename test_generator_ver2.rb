require_relative 'spinel_submit_ver2'
require 'rbconfig'

def assert(condition, message)
  raise message unless condition
end

assert(SpinelSubmit.default_output('a.rb') == './a_sub.rb', 'default output for a.rb failed')
assert(SpinelSubmit.default_output('src/abc.f.rb') == 'src/abc.f_sub.rb', 'source directory or filename did not survive')
assert(SpinelSubmit.default_output('F.RB') == './F_sub.rb', 'uppercase extension failed')

# Dummy ELF header, not an executable. This only tests the payload packaging,
# source comments, size limit and Ruby syntax, not Linux execution.
payload = "\x7fELF\x02\x01".b + "\0".b * 58
payload.setbyte(18, 62)
payload << (0..255).to_a.pack('C*')
source = "# encoding: UTF-8\nputs '日本語'\n__END__\n{data}\n"
code = SpinelSubmit.make_wrapper(payload, [['main.rb', source]], 'https://atcoder.jp/contests/example/submissions/1', 'test version', 'https://example.org/generator')
assert(code.start_with?(SpinelSubmit::MARKER), 'marker missing')
assert(code.include?("# puts '日本語'\n# __END__\n# {data}"), 'source comment preservation failed')
assert(code.include?('https://atcoder.jp/contests/example/submissions/1'), 'URL missing')
assert(code.include?('https://example.org/generator'), 'generator URL missing')
encoded = code[/<<~'SPINEL_BINARY_BASE64'\)\n(.*?)\nSPINEL_BINARY_BASE64/m, 1]
assert(encoded && Zlib::Inflate.inflate(Base64.decode64(encoded)) == payload, 'binary round trip mismatch')
assert(SpinelSubmit.ensure_size!(code) <= SpinelSubmit::LIMIT, 'size check failed')
begin
  SpinelSubmit.ensure_size!('x' * (SpinelSubmit::LIMIT + 1))
  raise 'oversize payload unexpectedly accepted'
rescue RuntimeError => e
  raise unless e.message.include?('Submission too large')
end
Dir.mktmpdir('spinel-generator-test-') do |dir|
  target = File.join(dir, 'submission.rb')
  SpinelSubmit.write_output(target, code, false)
  assert(File.binread(target) == code.b, 'output does not match generated source')
  assert(system(RbConfig.ruby, '-c', target), 'syntax check failed')
  SpinelSubmit.write_output(target, code, false)
  assert(File.binread(target) == code.b, 'regeneration failed')
  other = File.join(dir, 'existing.rb')
  File.write(other, 'puts 1')
  begin
    SpinelSubmit.write_output(other, code, false)
    raise 'unrelated file unexpectedly overwritten'
  rescue RuntimeError => e
    raise unless e.message.include?('already exists')
  end
  assert(File.read(other) == 'puts 1', 'original file changed')
end
assert(!File.binread(File.join(__dir__, 'setup.sh')).include?("\r\n"), 'setup.sh requires LF line endings')
assert(!File.binread(File.join(__dir__, 'spinel_submit_ver2.rb')).include?("\r\n"), 'installed Ruby script requires LF line endings')
puts 'Generator checks passed (payload, comments, size, syntax, overwrite protection).'
