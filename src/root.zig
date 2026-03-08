const std = @import("std");
const Socket = std.Io.net.Socket;
const Protocol = std.Io.net.Protocol;
const Stream = std.Io.net.Stream;

pub const Server = struct {
    host: []const u8,
    port: u16,
    addr: std.Io.net.IpAddress,
    io: std.Io,

    pub fn init(io: std.Io) !Server {
        const host: []const u8 = "127.0.0.1";
        const port: u16 = 6969;
        const addr = try std.Io.net.IpAddress.parseIp4(
            host, port
        );

        return .{.host = host, .port = port, .addr = addr, .io = io};
    }

    pub fn listen(self: Server) !std.Io.net.Server {
        std.debug.print("Server Addr: {s}:{any}", .{self.host, self.port});
        return try self.addr.listen(
            self.io,
            .{.mode=Socket.Mode.stream, .protocol=Protocol.tcp}
        );
    }
};

pub fn read_request(io: std.Io, conn: Stream, buffer: []u8) !usize {
    var temp_buffer: [2048]u8 = undefined;
    var reader = conn.reader(io, &temp_buffer);
    const r = &reader.interface;

    _ = try r.peek(1);
    const n = r.end - r.seek;
    const len = @min(n, buffer.len);
    @memcpy(buffer[0..len], r.buffer[r.seek .. r.seek + len]);
    r.toss(len);

    return len;
}

pub fn write_response(io: std.Io, conn: Stream) !void {
    const response_string = "HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n";
    var writer = conn.writer(io, &.{});
    _ = try writer.interface.write(response_string);
}
 
