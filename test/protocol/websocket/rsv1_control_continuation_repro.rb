# frozen_string_literal: true

require "stringio"
require "protocol/websocket/connection"
require "protocol/websocket/extension/compression"

describe "RFC 7692 §6 RSV1 validation on control and continuation frames" do
	it "rejects a PING control frame with RSV1 set even when permessage-deflate is enabled" do
		raw = [0x80 | 0x40 | 0x09, 0x00].pack("C*")
		connection = Protocol::WebSocket::Connection.new(Protocol::WebSocket::Framer.new(StringIO.new(raw)))
		Protocol::WebSocket::Extension::Compression.server(connection)

		expect{connection.read_frame}.to raise_exception(Protocol::WebSocket::ProtocolError)
	end

	it "rejects a continuation frame with RSV1 set even when permessage-deflate is enabled" do
		raw = [0x01, 0x01, 0x61, 0x80 | 0x40 | 0x00, 0x01, 0x62].pack("C*")
		connection = Protocol::WebSocket::Connection.new(Protocol::WebSocket::Framer.new(StringIO.new(raw)))
		Protocol::WebSocket::Extension::Compression.server(connection)

		expect{connection.read}.to raise_exception(Protocol::WebSocket::ProtocolError)
	end
end
