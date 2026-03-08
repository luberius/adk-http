const std = @import("std");
const adk_http = @import("adk_http");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const server = try adk_http.Server.init(io);
    var listening = try server.listen();
    const connection = try listening.accept(io);
    defer connection.close(io);

    var req_buffer: [2048]u8 = undefined;
    @memset(req_buffer[0..], 0);
    const len = try adk_http.read_request(
        io,
        connection,
        req_buffer[0..]
    );

    std.debug.print("\n", .{});
    std.debug.print("{s}\n", .{req_buffer[0..len]});

    try adk_http.write_response(
        io,
        connection
    );
}
