# frozen_string_literal: true

require "stringio"
require "protocol/websocket/connection"

describe "RFC 6455 §7.4.1 / §8.1 invalid UTF-8 status code 1007" do
	it "raises ProtocolError with code 1007 (INVALID_PAYLOAD) on invalid UTF-8 text frame" do
		frame = Protocol::WebSocket::TextFrame.new(true, [0xFF, 0xFE].pack("C*"))
		error = nil
		begin
			frame.read_message(frame.unpack)
		rescue Protocol::WebSocket::ProtocolError => e
			error = e
		end

		expect(error).to be_a(Protocol::WebSocket::ProtocolError)
		expect(error.code).to be == Protocol::WebSocket::Error::INVALID_PAYLOAD
	end

	it "raises ProtocolError with code 1007 (INVALID_PAYLOAD) on invalid UTF-8 close reason" do
		frame = Protocol::WebSocket::CloseFrame.new(true, [1000].pack("n") + [0xFF, 0xFE].pack("C*"))
		error = nil
		begin
			frame.unpack
		rescue Protocol::WebSocket::ProtocolError => e
			error = e
		end

		expect(error).to be_a(Protocol::WebSocket::ProtocolError)
		expect(error.code).to be == Protocol::WebSocket::Error::INVALID_PAYLOAD
	end
end
