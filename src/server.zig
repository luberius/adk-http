const std = @import("std");
const Socket = std.Io.net.Socket;
const Protocol = std.Io.net.Protocol;
const Stream = std.Io.net.Stream;
const mem = std.mem;
const ascii = std.ascii;

const string = @import("string.zig");

pub const Server = struct {
    host: []const u8,
    port: u16,
    addr: std.Io.net.IpAddress,
    io: std.Io,

    pub fn init(io: std.Io) !Server {
        const host: []const u8 = "127.0.0.1";
        const port: u16 = 6969;
        const addr = try std.Io.net.IpAddress.parseIp4(host, port);

        return .{ .host = host, .port = port, .addr = addr, .io = io };
    }

    pub fn listen(self: Server) !std.Io.net.Server {
        std.debug.print("Server Addr: {s}:{any}", .{ self.host, self.port });
        return try self.addr.listen(self.io, .{ .mode = Socket.Mode.stream, .protocol = Protocol.tcp });
    }
};

pub const Context = struct {
    rawHeader: [4096]u8 = undefined,
    rawHeaderLen: usize = 0,
    rawBody: [8132]u8 = undefined,
    rawBodyLen: usize = 0,
    host: []const u8 = "",
    method: []const u8 = "",
    version: []const u8 = "",
    path: []const u8 = "",
    keep_alive: bool = true,
    content_length: ?usize = null,

    pub fn reset(self: *Context) void {
        self.rawHeaderLen = 0;
        self.rawBodyLen = 0;
        self.host = "";
        self.method = "";
        self.version = "";
        self.path = "";
        self.keep_alive = true;
        self.content_length = null;
    }
};

pub fn read_request(io: std.Io, conn: Stream, ctx: *Context) !void {
    ctx.reset();

    var temp_buffer: [2048]u8 = undefined;
    var reader = conn.reader(io, &temp_buffer);
    const r = &reader.interface;

    const firstLine = try r.takeDelimiterInclusive('\n');

    if (ctx.rawHeaderLen + firstLine.len > ctx.rawHeader.len) return error.RequestTooLarge;

    @memcpy(ctx.rawHeader[ctx.rawHeaderLen .. ctx.rawHeaderLen + firstLine.len], firstLine);
    ctx.rawHeaderLen += firstLine.len;

    const cleanedFirstLine = mem.trimEnd(u8, ctx.rawHeader[0..ctx.rawHeaderLen], "\n\r");

    var parts = mem.splitScalar(u8, cleanedFirstLine, ' ');
    ctx.method = parts.next() orelse return error.BadRequest;
    ctx.path = parts.next() orelse return error.BadRequest;
    ctx.version = parts.next() orelse return error.BadRequest;

    if (parts.next() != null) return error.BadRequest;

    const availableMethods = [_][]const u8{ "GET", "POST", "OPTIONS", "DELETE", "PUT", "PATCH" };

    if (!string.contain(&availableMethods, ctx.method)) return error.BadRequest;

    while (true) {
        const line = try r.takeDelimiterInclusive('\n');
        if (ctx.rawHeaderLen + line.len > ctx.rawHeader.len) return error.RequestTooLarge;

        const old_len = ctx.rawHeaderLen;
        ctx.rawHeaderLen += line.len;

        @memcpy(ctx.rawHeader[old_len..ctx.rawHeaderLen], line);

        const cleanedLine = mem.trimEnd(u8, ctx.rawHeader[old_len..ctx.rawHeaderLen], "\n\r");

        if (cleanedLine.len == 0) break;

        const colon = mem.indexOfScalar(u8, cleanedLine, ':') orelse return error.BadRequest;
        const headerTag = cleanedLine[0..colon];
        const headerValueRaw = cleanedLine[colon + 1 ..];
        const headerValue = mem.trim(u8, headerValueRaw, " ");

        if (ascii.eqlIgnoreCase(headerTag, "Host")) ctx.host = headerValue;
        if (ascii.eqlIgnoreCase(headerTag, "Connection") and ascii.eqlIgnoreCase(headerValue, "close")) ctx.keep_alive = false;
        if (ascii.eqlIgnoreCase(headerTag, "Content-Length")) ctx.content_length = std.fmt.parseInt(usize, headerValue, 10) catch return error.BadRequest;
    }

    // read body
    if (mem.eql(u8, ctx.method, "GET")) return;
    const len = ctx.content_length orelse return;
    if (len > ctx.rawBody.len) return error.RequestTooLarge;

    while (ctx.rawBodyLen < len) {
        _ = try r.peek(1);

        const unread = r.end - r.seek;
        if (unread == 0) return error.EndOfStream;

        const nToRead = @min(unread, len - ctx.rawBodyLen);

        @memcpy(ctx.rawBody[ctx.rawBodyLen .. ctx.rawBodyLen + nToRead], r.buffer[r.seek .. r.seek + nToRead]);
        r.toss(nToRead);
        ctx.rawBodyLen += nToRead;

        if (ctx.rawBodyLen == ctx.content_length) break;
    }
}

pub fn parseBody(_: *Context) !void {
    // stub
}

pub fn write_response(io: std.Io, conn: Stream) !void {
    const response_string = "HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n";
    var writer = conn.writer(io, &.{});
    _ = try writer.interface.write(response_string);
}
