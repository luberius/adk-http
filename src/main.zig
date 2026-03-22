const std = @import("std");
const adk_http = @import("server.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const server = try adk_http.Server.init(io);
    var listening = try server.listen();
    const connection = try listening.accept(io);
    defer connection.close(io);

    var ctx = adk_http.Context{};

    try adk_http.read_request(io, connection, &ctx);

    std.debug.print("method: {s}\n", .{ctx.method});
    std.debug.print("path: {s}\n", .{ctx.path});
    std.debug.print("version: {s}\n", .{ctx.version});
    std.debug.print("host: {s}\n", .{ctx.host});
    std.debug.print("header len: {d}\n", .{ctx.rawHeaderLen});
    std.debug.print("body len: {d}\n", .{ctx.rawBodyLen});

    if (ctx.content_length) |len| {
        std.debug.print("content-length: {d}\n", .{len});
    }

    std.debug.print("body: {s}\n", .{ctx.rawBody[0..ctx.rawBodyLen]});

    try adk_http.write_response(io, connection);
}
