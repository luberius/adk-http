const std = @import("std");

pub fn contain(list: []const []const u8, target: []const u8) bool {
    for (list) |value| {
        if (std.mem.eql(u8, value, target)) return true;
    }
    return false;
}
