# frozen_string_literal: true

require "stringio"
require "protocol/websocket/framer"

describe "RFC 6455 §5.2 framer extended length and mask validation" do
	it "raises EOFError instead of NoMethodError on truncated 16-bit masked header" do
		framer = Protocol::WebSocket::Framer.new(StringIO.new([0x82, 0x80 | 126, 0x01].pack("C*")))
		expect{framer.read_frame}.to raise_exception(EOFError)
	end

	it "raises EOFError instead of NoMethodError on truncated 64-bit header" do
		framer = Protocol::WebSocket::Framer.new(StringIO.new([0x82, 127, 0x00, 0x01].pack("C*")))
		expect{framer.read_frame}.to raise_exception(EOFError)
	end

	it "raises EOFError on truncated 4-byte masking key" do
		framer = Protocol::WebSocket::Framer.new(StringIO.new([0x82, 0x80 | 1, 0xAA, 0xBB].pack("C*")))
		expect{framer.read_frame}.to raise_exception(EOFError)
	end

	it "rejects 64-bit payload length with most significant bit set (2**63)" do
		raw = [0x82, 127].pack("CC") + [1 << 63].pack("Q>")
		framer = Protocol::WebSocket::Framer.new(StringIO.new(raw))
		expect{framer.read_frame}.to raise_exception(Protocol::WebSocket::ProtocolError)
	end
end
